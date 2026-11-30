using EPR.Calculator.Api.DataApi.CommonDataApi.Entities;

namespace EPR.Calculator.Api.DataApi.PomEligibility;

/// <summary>
///     Filters raw POM rows down to those eligible for alignment: those whose organisation/submitter
///     has submitted both halves of the year. Operates on the whole set of POMs for a run at once,
///     since eligibility depends on cross-row aggregation.
/// </summary>
/// <remarks>
///     Registration is deliberately not checked here. <see cref="Alignment.ProducerErrorDetector" />
///     matches POMs to registrations and raises "Missing Registration Data" for those with none, so
///     dropping them here would hide that error.
/// </remarks>
internal interface IPomEligibilityFilter
{
    /// <summary>
    ///     Returns only the POMs whose organisation/submitter/submission-period-year has submitted both
    ///     H1 and H2.
    /// </summary>
    IReadOnlyList<PayCalPom> Filter(IReadOnlyList<PayCalPom> poms);
}

internal sealed class PomEligibilityFilter : IPomEligibilityFilter
{
    public IReadOnlyList<PayCalPom> Filter(IReadOnlyList<PayCalPom> poms) =>
        DataApiTelemetry.Trace(typeof(PomEligibilityFilter), nameof(Filter), () =>
        {
            // Parse each POM's submission period once, not once per group-key lookup - this runs over
            // every POM row for the run.
            var eligiblePeriods = poms
                .Select(p => (Pom: p, Year: ParseYear(p.SubmissionPeriod)))
                .Where(x => x.Year is not null)
                .GroupBy(x => (x.Pom.OrganisationId, x.Pom.SubmitterId, Year: x.Year!.Value))
                .Where(g =>
                    g.Any(x => SubmissionPeriodClassification.IsH1(x.Pom.SubmissionPeriod!, g.Key.Year)) &&
                    g.Any(x => SubmissionPeriodClassification.IsH2(x.Pom.SubmissionPeriod!, g.Key.Year)))
                .Select(g => g.Key)
                .ToHashSet();

            return poms
                .Where(p =>
                    SubmissionPeriodClassification.TryParseYear(p.SubmissionPeriod, out var year) &&
                    eligiblePeriods.Contains((p.OrganisationId, p.SubmitterId, year)))
                .ToList();
        });

    private static int? ParseYear(string? submissionPeriod) =>
        SubmissionPeriodClassification.TryParseYear(submissionPeriod, out var year) ? year : null;
}
