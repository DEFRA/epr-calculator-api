using EPR.Calculator.Api.DataApi.AcceptedFileSelection;
using EPR.Calculator.Api.DataApi.CommonDataApi;
using EPR.Calculator.Api.DataApi.CommonDataApi.Entities;

namespace EPR.Calculator.Api.DataApi.Services;

/// <summary>
///     The registration and packaging files that count for a run: for each organisation/submitter, the
///     winning registration file's rows, and for each half of the year the winning POM file's rows.
/// </summary>
/// <param name="Organisations">The winning registration files' rows, in a fixed order (later stages pick the first of several rows).</param>
/// <param name="Poms">The winning POM files' rows.</param>
internal sealed record SelectedFiles(IReadOnlyList<PayCalOrganisation> Organisations, IReadOnlyList<PayCalPom> Poms);

/// <summary>
///     Stage 1 of <see cref="ProducerDataService" />: streams every candidate registration and POM file and keeps only the
///     files that count (see <see cref="IAcceptedFileSelector" />). Decides nothing else - organisation size, a complete
///     year, obligation and errors are all <see cref="CalculationInputBuilder" />'s concern.
/// </summary>
internal sealed class FileSelectionStage(IPayCalDataSource dataSource, IAcceptedFileSelector acceptedFileSelector)
{
    public async Task<SelectedFiles> SelectFiles(int relativeYear, DateTimeOffset? cutOffDate, CancellationToken cancellationToken)
    {
        var orgsTask = SelectOrganisationFiles(relativeYear, cutOffDate, cancellationToken);
        var pomsTask = SelectPomFiles(relativeYear, cutOffDate, cancellationToken);

        await Task.WhenAll(orgsTask, pomsTask);

        return new SelectedFiles(orgsTask.Result, pomsTask.Result);
    }

    private async Task<IReadOnlyList<PayCalOrganisation>> SelectOrganisationFiles(int relativeYear, DateTimeOffset? cutOffDate, CancellationToken cancellationToken)
    {
        var rawOrganisations = await DataApiTelemetry.TraceAsync(typeof(ProducerDataService), "BufferOrganisationStream", async () =>
        {
            var buffer = new List<PayCalOrganisation>();
            await foreach (var organisation in dataSource.StreamOrganisations(relativeYear, cancellationToken).WithCancellation(cancellationToken))
                buffer.Add(organisation);
            // The source has no guaranteed order and later stages pick the first of several rows, so fix the order here.
            return buffer
                .OrderBy(o => o.OrganisationId)
                .ThenBy(o => o.SubsidiaryId, StringComparer.Ordinal)
                .ThenBy(o => o.SubmitterId, StringComparer.Ordinal)
                .ThenBy(o => o.CreatedDateTime)
                .ThenBy(o => o.FileName, StringComparer.Ordinal)
                .ToList();
        });

        // Every candidate file is streamed unfiltered - pick the winning file per org/submitter/period
        // (honouring the cut-off date). The latest file is chosen regardless of size.
        return acceptedFileSelector.SelectLatestOrganisationFiles(rawOrganisations, relativeYear, cutOffDate);
    }

    private async Task<IReadOnlyList<PayCalPom>> SelectPomFiles(int relativeYear, DateTimeOffset? cutOffDate, CancellationToken cancellationToken)
    {
        // The raw POM stream is one row per line item and mostly superseded resubmission files; buffering
        // all of it costs ~1 GB+ at production volume. Instead take two passes: the first keeps only the
        // per-file metadata and picks the winning file per org/submitter/period; the second re-streams and
        // buffers only the winners' line items.
        var winningFileNames = await DataApiTelemetry.TraceAsync(typeof(ProducerDataService), "SelectPomFiles", async () =>
        {
            var candidates = new Dictionary<(int?, string?, string?, string?), PomFileCandidate>();
            await foreach (var pom in dataSource.StreamPoms(relativeYear, cancellationToken).WithCancellation(cancellationToken))
                candidates.TryAdd(
                    (pom.OrganisationId, pom.SubmitterId, pom.SubmissionPeriod, pom.FileName),
                    new PomFileCandidate(pom.OrganisationId, pom.SubmitterId, pom.SubmissionPeriod, pom.FileName, pom.IsResubmission, pom.RegulatorStatus, pom.CreatedDateTime));

            return acceptedFileSelector.SelectWinningPomFileNames(candidates.Values, relativeYear, cutOffDate);
        });

        return await DataApiTelemetry.TraceAsync(typeof(ProducerDataService), "BufferPomStream", async () =>
        {
            var buffer = new List<PayCalPom>();
            await foreach (var pom in dataSource.StreamPoms(relativeYear, cancellationToken).WithCancellation(cancellationToken))
                if (winningFileNames.TryGetValue((pom.OrganisationId, pom.SubmitterId, pom.SubmissionPeriod), out var winner) &&
                    pom.FileName == winner)
                    buffer.Add(pom);
            return buffer;
        });
    }
}
