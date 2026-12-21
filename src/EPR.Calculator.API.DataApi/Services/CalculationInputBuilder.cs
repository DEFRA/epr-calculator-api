using System.Diagnostics;
using EPR.Calculator.Api.DataApi.Alignment;
using EPR.Calculator.Api.DataApi.CommonDataApi.Entities;
using EPR.Calculator.Api.DataApi.Models;
using EPR.Calculator.Api.DataApi.ObligationDetermination;
using EPR.Calculator.Api.DataApi.PomEligibility;

namespace EPR.Calculator.Api.DataApi.Services;

/// <summary>What goes into the calculation, built from the files that count.</summary>
internal sealed class CalculationInput(
    IReadOnlyList<ProducerRecord> producers,
    Func<ILookup<(int OrganisationId, string? SubsidiaryId), PayCalPom>> matchPackagingUsed)
{
    private readonly Lazy<ILookup<(int OrganisationId, string? SubsidiaryId), PayCalPom>> packagingUsed = new(matchPackagingUsed);

    /// <summary>Every producer (and subsidiary) record: those in the calculation, and those that only carry errors or warnings.</summary>
    public IReadOnlyList<ProducerRecord> Producers { get; } = producers;

    /// <summary>
    ///     For each producer (or subsidiary) in the calculation, the packaging lines its record comes from: large-organisation
    ///     lines that make a complete year, whatever their packaging type. Only chargeable lines are in its
    ///     <see cref="ProducerRecord.ReportedMaterials" />, so a line can be used without anything being charged for it.
    ///     Worked out on first use, as a calculation run doesn't need it.
    /// </summary>
    public ILookup<(int OrganisationId, string? SubsidiaryId), PayCalPom> PackagingUsed => packagingUsed.Value;
}

/// <summary>
///     Stage 2 of <see cref="ProducerDataService" />: given the files that count (from <see cref="FileSelectionStage" />),
///     decides what goes into the calculation - organisation size, a complete H1 and H2 year, chargeable packaging,
///     obligation, errors and warnings - and aligns the result into producers ready for calculation. Pure and synchronous.
/// </summary>
internal sealed class CalculationInputBuilder(
    IProducerObligationDeterminer obligationDeterminer,
    IPomEligibilityFilter pomEligibilityFilter,
    IOrganisationPeriodFlagsCalculator organisationPeriodFlagsCalculator,
    IProducerErrorDetector errorDetector,
    IProducerPomAligner aligner)
{
    private const string ErrorStatus = "E";
    private const string HouseholdDrinksContainersType = "HDC";
    private const string GlassMaterial = "GL";
    private const string LargeOrganisationSize = "L";
    private static readonly HashSet<string> ReportablePackagingTypes = ["HH", "CW", "PB"];
    private static readonly HashSet<string> ValidRagRatings = ["R", "A", "G", "R-M", "A-M", "G-M"];

    public CalculationInput Build(SelectedFiles files, IReadOnlyList<string> materialCodes) =>
        DataApiTelemetry.Trace(typeof(ProducerDataService), nameof(Build), () => BuildCore(files, materialCodes));

    private CalculationInput BuildCore(SelectedFiles files, IReadOnlyList<string> materialCodes)
    {
        // Obligation determination needs every row for the run up front, since it aggregates across rows
        // (per producer/submission period) rather than deciding a row in isolation. An organisation whose
        // registration that counts isn't large drops out here.
        var rawOrganisations = obligationDeterminer.Determine(
            files.Organisations.Where(o => o.OrganisationSize == LargeOrganisationSize).ToList());
        var rawPoms = files.Poms;

        // POMs aren't filtered on whether their organisation has a registration: every POM that has
        // both halves reaches error detection, which matches it to a registration on organisation +
        // subsidiary + submitter and raises "Missing Registration Data" when there's none. A POM that
        // matches a Cancelled registration raises no such error, and is still never billed because
        // the producer is Not Obligated.
        //
        // Only Large POM rows reach the H1 and H2 gate, so a Small H2 file can't make a Large H1 file eligible.
        var largePoms = rawPoms.Where(p => p.OrganisationSize == LargeOrganisationSize).ToList();
        var eligiblePoms = pomEligibilityFilter.Filter(largePoms);
        var organisationsWithPeriodFlags = organisationPeriodFlagsCalculator.ApplyPeriodFlags(rawOrganisations, rawPoms);

        var organisations = organisationsWithPeriodFlags.Select(ValidateOrganisation).ToImmutableList();
        // sp_GetPaycalPomData applied the reportable-packaging filter upstream of every consumer, error
        // detection included - but only after file selection, the large-organisation filter and eligibility.
        var poms = eligiblePoms
            .Where(IsReportablePackaging)
            .Select(NormalisePom)
            .ToImmutableList();

        var detection = errorDetector.Detect(organisations, poms);

        var matchedPoms = poms
            .Where(p => !detection.UnmatchedKeys.Contains((p.OrganisationId, p.SubsidiaryId)))
            .ToImmutableList();

        var dedupedOrganisations = aligner.DedupeOrganisations(organisations);
        var aligned = aligner.Align(dedupedOrganisations, matchedPoms, materialCodes).ToImmutableList();

        return new CalculationInput(
            MergeProducerRecords(dedupedOrganisations, aligned, detection.Errors),
            // The same lines as matchedPoms, before the chargeable-packaging filter.
            () => aligner.MatchPoms(
                dedupedOrganisations,
                eligiblePoms.Where(p => !detection.UnmatchedKeys.Contains((p.OrganisationId, p.SubsidiaryId))).ToList()));
    }

    /// <summary>
    ///     Combines the aligner's per-obligated-organisation output with detection's error/warning
    ///     results into the final per-organisation record set. Three sources feed the result:
    ///     obligated organisations (from <paramref name="aligned" />, keyed by (OrganisationId,
    ///     SubsidiaryId) since detection doesn't distinguish submitters), "E"-status organisations
    ///     (which the aligner never looks at, since it only iterates obligated ones), and "orphan"
    ///     errors - almost always "Missing Registration Data", which is
    ///     POM-driven and can reference an org/subsidiary combo with no exact registration match.
    /// </summary>
    private static IReadOnlyList<ProducerRecord> MergeProducerRecords(
        IReadOnlyList<FlaggedOrganisation> dedupedOrganisations,
        IReadOnlyList<ProducerRecord> aligned,
        IReadOnlyList<OrganisationCalculationError> errors)
    {
        var alignedByKey = aligned.ToLookup(r => (r.OrganisationId, r.SubsidiaryId));
        var errorsByKey = errors.ToLookup(e => (e.OrganisationId, e.SubsidiaryId));

        var records = new List<ProducerRecord>(aligned.Count);
        var coveredKeys = new HashSet<(int OrganisationId, string? SubsidiaryId)>();

        foreach (var key in alignedByKey.Select(g => g.Key))
        {
            coveredKeys.Add(key);
            var (hardErrors, warnings) = SplitErrors(errorsByKey[key]);

            foreach (var record in alignedByKey[key])
                records.Add(record with { Errors = hardErrors, Warnings = warnings });
        }

        // "E"-status organisations: never obligated, so the aligner never produces a record for them.
        foreach (var organisation in dedupedOrganisations.Where(o => o.ObligationStatus == ErrorStatus))
        {
            var key = (organisation.Org.OrganisationId, organisation.Org.SubsidiaryId);
            coveredKeys.Add(key);
            var (hardErrors, warnings) = SplitErrors(errorsByKey[key]);
            records.Add(ToProducerRecord(organisation, hardErrors, warnings));
        }

        // Orphan errors: a key with no aligned or "E"-status row at all (e.g. a POM submitted under a
        // subsidiary/submitter combo that doesn't match any registration). Only an exact
        // (OrganisationId, SubsidiaryId) match supplies identity fields - a registration for the
        // parent organisation doesn't tell us the subsidiary's own name or leaver code, so an
        // unmatched subsidiary falls back to an empty identity rather than borrowing the parent's.
        foreach (var key in errorsByKey.Select(g => g.Key))
        {
            if (!coveredKeys.Add(key))
                continue;

            var (hardErrors, warnings) = SplitErrors(errorsByKey[key]);
            var matchingOrganisationRow = dedupedOrganisations.FirstOrDefault(o => o.Org.OrganisationId == key.OrganisationId && o.Org.SubsidiaryId == key.SubsidiaryId);

            records.Add(matchingOrganisationRow is not null
                ? ToProducerRecord(matchingOrganisationRow with { Org = matchingOrganisationRow.Org with { SubmitterId = null } }, hardErrors, warnings)
                : ToOrphanProducerRecord(key, hardErrors, warnings));
        }

        return records;
    }

    private static (IReadOnlyList<ProducerCalculationError> HardErrors, IReadOnlyList<ProducerCalculationError> Warnings) SplitErrors(
        IEnumerable<OrganisationCalculationError> errors)
    {
        var list = errors.Select(e => e.Error).ToImmutableList();
        return (list.Where(e => !e.IsWarning).ToImmutableList(), list.Where(e => e.IsWarning).ToImmutableList());
    }

    private static ProducerRecord ToProducerRecord(
        FlaggedOrganisation organisation,
        IReadOnlyList<ProducerCalculationError> errors,
        IReadOnlyList<ProducerCalculationError> warnings) => new()
    {
        OrganisationId = organisation.Org.OrganisationId,
        SubsidiaryId = organisation.Org.SubsidiaryId,
        ProducerName = organisation.Org.OrganisationName,
        TradingName = organisation.Org.TradingName,
        DaysObligated = organisation.NumDaysObligated,
        JoinerDate = organisation.Org.JoinerDate,
        LeaverDate = organisation.Org.LeaverDate,
        StatusCode = organisation.Org.StatusCode,
        Errors = errors,
        Warnings = warnings,
        ReportedMaterials = []
    };

    private static ProducerRecord ToOrphanProducerRecord(
        (int OrganisationId, string? SubsidiaryId) key,
        IReadOnlyList<ProducerCalculationError> errors,
        IReadOnlyList<ProducerCalculationError> warnings) => new()
    {
        OrganisationId = key.OrganisationId,
        SubsidiaryId = key.SubsidiaryId,
        ProducerName = string.Empty,
        Errors = errors,
        Warnings = warnings,
        ReportedMaterials = []
    };

    // Downstream stages rely on SubmitterId being well-formed, so reject a bad row up front rather
    // than letting them null-check it.
    private static FlaggedOrganisation ValidateOrganisation(FlaggedOrganisation r)
    {
        if (!Guid.TryParse(r.Org.SubmitterId, out _))
            throw Invalid(nameof(PayCalOrganisation), nameof(r.Org.SubmitterId), r.Org.SubmitterId);

        return r;
    }

    /// <summary>
    ///     The reportable-packaging rule from <c>sp_GetPaycalPomData</c>'s final WHERE clause: household,
    ///     consumer waste and public bin count regardless of material; household drinks containers count
    ///     only for glass. Applied upstream of both error detection and alignment, matching where the
    ///     stored procedure applied it.
    /// </summary>
    private static bool IsReportablePackaging(PayCalPom pom) =>
        pom.PackagingType is not null &&
        (ReportablePackagingTypes.Contains(pom.PackagingType) ||
         (pom.PackagingType == HouseholdDrinksContainersType && pom.PackagingMaterial == GlassMaterial));

    private static PayCalPom NormalisePom(PayCalPom r)
    {
        if (!Guid.TryParse(r.SubmitterId, out _))
            throw Invalid(nameof(PayCalPom), nameof(r.SubmitterId), r.SubmitterId);

        return r with { RamRagRating = SafeParseRamRagRating(r) };
    }

    private static FormatException Invalid(string entity, string property, object? value) =>
        new($"Invalid {entity}.{property}: {value}");

    private static string? SafeParseRamRagRating(PayCalPom pom)
    {
        if (string.IsNullOrWhiteSpace(pom.RamRagRating))
            return null;

        var trimmed = pom.RamRagRating.Trim();
        if (ValidRagRatings.Contains(trimmed))
            return trimmed;

        Activity.Current?.AddEvent(new ActivityEvent("InvalidRagRating", tags: new ActivityTagsCollection
        {
            ["OrganisationId"] = pom.OrganisationId,
            ["SubsidiaryId"] = pom.SubsidiaryId,
            ["SubmitterId"] = pom.SubmitterId,
            ["RamRagRating"] = pom.RamRagRating,
            ["PackagingMaterial"] = pom.PackagingMaterial
        }));

        return "R"; // Treat as Red when the value can't be recognised.
    }
}
