using EPR.Calculator.Api.DataApi.CommonDataApi.Entities;
using EPR.Calculator.Api.DataApi.Models;
using EPR.Calculator.Api.DataApi.PomEligibility;

namespace EPR.Calculator.Api.DataApi.Alignment;

internal interface IProducerPomAligner
{
    /// <summary>
    ///     Dedupes multiple registrations per organisation/subsidiary/submitter down to one row each,
    ///     preferring the row with <see cref="FlaggedOrganisation.HasH2" /> set. Applies no other
    ///     filtering - the result includes every organisation regardless of obligation status.
    /// </summary>
    IReadOnlyList<FlaggedOrganisation> DedupeOrganisations(IReadOnlyCollection<FlaggedOrganisation> organisations);

    /// <summary>
    ///     Aligns organisation and POM data into producer records: filters to obligated organisations,
    ///     matches POMs to their organisation, and aggregates reported weights by material and RAG
    ///     rating. Yields a record for every obligated organisation, even one with no POM data of its
    ///     own (e.g. a holding company whose subsidiaries report on its behalf) - <see cref="ProducerRecord.ReportedMaterials" />
    ///     is empty in that case. <see cref="ProducerRecord.Errors" /> and <see cref="ProducerRecord.Warnings" />
    ///     are left unset - it's the caller's job to attach detection results.
    /// </summary>
    /// <param name="organisations">Deduped organisation rows (see <see cref="DedupeOrganisations" />) to align.</param>
    /// <param name="poms">POM rows to align.</param>
    /// <param name="materialCodes">
    ///     The known material codes, in the order reported materials should be produced.
    /// </param>
    IEnumerable<ProducerRecord> Align(
        IReadOnlyCollection<FlaggedOrganisation> organisations,
        IReadOnlyCollection<PayCalPom> poms,
        IReadOnlyList<string> materialCodes);

    /// <summary>
    ///     The POM rows <see cref="Align" /> would match to each organisation it yields a record for, keyed by
    ///     organisation/subsidiary - matched the same way, but without aggregating them. Lets a caller see which
    ///     packaging a producer's record comes from, including packaging it filtered out before aligning.
    /// </summary>
    ILookup<(int OrganisationId, string? SubsidiaryId), PayCalPom> MatchPoms(
        IReadOnlyCollection<FlaggedOrganisation> organisations,
        IReadOnlyCollection<PayCalPom> poms);
}

internal sealed class ProducerPomAligner : IProducerPomAligner
{
    private const string ObligatedStatus = "O";

    public IReadOnlyList<FlaggedOrganisation> DedupeOrganisations(IReadOnlyCollection<FlaggedOrganisation> organisations) =>
        organisations
            .GroupBy(o => (o.Org.OrganisationId, o.Org.SubsidiaryId, o.Org.SubmitterId))
            // PERF: MaxBy is O(n) and avoids the OrderByDescending(...).First() O(n log n) sort + allocation per group.
            .Select(grp => grp.MaxBy(o => o.HasH2)!)
            .ToImmutableList();

    public IEnumerable<ProducerRecord> Align(
        IReadOnlyCollection<FlaggedOrganisation> organisations,
        IReadOnlyCollection<PayCalPom> poms,
        IReadOnlyList<string> materialCodes) =>
        DataApiTelemetry.Trace(typeof(ProducerPomAligner), nameof(Align),
            () => AlignCore(organisations, poms, materialCodes).ToList());

    public ILookup<(int OrganisationId, string? SubsidiaryId), PayCalPom> MatchPoms(
        IReadOnlyCollection<FlaggedOrganisation> organisations,
        IReadOnlyCollection<PayCalPom> poms) =>
        Match(organisations, poms)
            .SelectMany(m => m.Poms.Select(p => (Key: (m.Organisation.Org.OrganisationId, m.Organisation.Org.SubsidiaryId), Pom: p)))
            .ToLookup(x => x.Key, x => x.Pom);

    /// <summary>Each organisation that gets a record (obligated, and named), with the POM rows that belong to it.</summary>
    private static IEnumerable<(FlaggedOrganisation Organisation, IEnumerable<PayCalPom> Poms)> Match(
        IReadOnlyCollection<FlaggedOrganisation> organisations,
        IReadOnlyCollection<PayCalPom> poms)
    {
        var obligatedOrganisations = organisations
            .Where(o => o.ObligationStatus == ObligatedStatus && !string.IsNullOrWhiteSpace(o.Org.OrganisationName));

        // PERF: pre-build an O(1) lookup of POMs keyed by (OrganisationId, SubsidiaryId, SubmitterId).
        // We also pre-apply the PackagingType filter here so each per-organisation
        // slice is ready to group by material code directly.
        var pomsByOrgSubSubmitter = poms
            .Where(p => p.PackagingType is not null)
            .ToLookup(p => (OrganisationId: p.OrganisationId, p.SubsidiaryId, p.SubmitterId));

        return obligatedOrganisations.Select(organisation =>
            (organisation, pomsByOrgSubSubmitter[(organisation.Org.OrganisationId, organisation.Org.SubsidiaryId, organisation.Org.SubmitterId)]));
    }

    private static IEnumerable<ProducerRecord> AlignCore(
        IReadOnlyCollection<FlaggedOrganisation> organisations,
        IReadOnlyCollection<PayCalPom> poms,
        IReadOnlyList<string> materialCodes)
    {
        foreach (var (organisation, orgPoms) in Match(organisations, poms))
        {

            var pomsByMaterial = orgPoms
                .GroupBy(p => p.PackagingMaterial!)
                .ToImmutableDictionary(grp => grp.Key,
                    grp => grp.ToImmutableList(),
                    StringComparer.OrdinalIgnoreCase);

            // No POM data of its own - e.g. a holding company whose subsidiaries report on its behalf.
            // Still yielded (with no reported materials) so callers that need the org's identity don't
            // have to fall back to a separate, unfiltered organisation population.
            var reportedMaterials = pomsByMaterial.Count == 0
                ? []
                : GetReportedMaterials(materialCodes, pomsByMaterial).ToImmutableList();

            yield return new ProducerRecord
            {
                OrganisationId = organisation.Org.OrganisationId,
                SubsidiaryId = organisation.Org.SubsidiaryId,
                TradingName = organisation.Org.TradingName,
                ProducerName = organisation.Org.OrganisationName,
                DaysObligated = organisation.NumDaysObligated,
                JoinerDate = organisation.Org.JoinerDate,
                LeaverDate = organisation.Org.LeaverDate,
                StatusCode = organisation.Org.StatusCode,
                Errors = [],
                Warnings = [],
                ReportedMaterials = reportedMaterials
            };
        }
    }

    private static IEnumerable<ProducerMaterial> GetReportedMaterials(
        IReadOnlyList<string> materialCodes,
        ImmutableDictionary<string, ImmutableList<PayCalPom>> pomsByMaterial)
    {
        foreach (var materialCode in materialCodes)
        {
            if (!pomsByMaterial.TryGetValue(materialCode, out var materialPoms))
                continue;

            // PERF: ValueTuple key avoids the anonymous-type allocation per group.
            foreach (var poms in materialPoms.GroupBy(p => (p.SubmissionPeriod, p.PackagingType)))
            {
                // PERF: single pass over the group computing every weight breakdown
                double total = 0d,
                    red = 0d,
                    amber = 0d,
                    green = 0d,
                    redMedical = 0d,
                    amberMedical = 0d,
                    greenMedical = 0d;

                foreach (var pom in poms)
                {
                    var weight = pom.PackagingMaterialWeight ?? 0d;
                    total += weight;

                    switch (pom.RamRagRating)
                    {
                        case "R": red += weight; break;
                        case "A": amber += weight; break;
                        case "G": green += weight; break;
                        case "R-M": redMedical += weight; break;
                        case "A-M": amberMedical += weight; break;
                        case "G-M": greenMedical += weight; break;
                    }
                }

                yield return new ProducerMaterial
                {
                    MaterialCode = materialCode,
                    PackagingType = poms.Key.PackagingType!,
                    SubmissionPeriod = poms.Key.SubmissionPeriod,
                    TotalWeight = total,
                    RedWeight = red,
                    AmberWeight = amber,
                    GreenWeight = green,
                    RedMedicalWeight = redMedical,
                    AmberMedicalWeight = amberMedical,
                    GreenMedicalWeight = greenMedical
                };
            }
        }
    }
}
