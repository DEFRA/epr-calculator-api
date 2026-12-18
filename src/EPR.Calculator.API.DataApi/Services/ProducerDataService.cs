using System.Diagnostics;
using EPR.Calculator.Api.DataApi.CommonDataApi;
using EPR.Calculator.Api.DataApi.CommonDataApi.LoadTables;
using EPR.Calculator.Api.DataApi.Models;
using Microsoft.Extensions.Options;

namespace EPR.Calculator.Api.DataApi.Services;

/// <summary>
///     Produces the full set of data a calculator run needs from organisation/POM data, in a single
///     call: streams the raw common-data-api data, applies every business rule (file selection,
///     obligation determination, POM eligibility, period flags, error/warning detection), and aligns
///     the result into producers ready for calculation. Performs no database access outside of the
///     streams themselves - persisting the result is the caller's responsibility.
/// </summary>
public interface IProducerDataService
{
    Task<IReadOnlyList<ProducerRecord>> GetProducerData(
        int relativeYear,
        DateTimeOffset? cutOffDate,
        IReadOnlyList<string> materialCodes,
        CancellationToken cancellationToken = default);
}

/// <summary>
///     Runs the two stages in turn: <see cref="FileSelectionStage" /> (which files count) then
///     <see cref="CalculationInputBuilder" /> (what goes into the calculation).
/// </summary>
internal sealed class ProducerDataService(
    IPayCalDataSource dataSource,
    ProducerDataPipelineServices pipeline,
    ILoadTableRefresher loadTableRefresher,
    IOptions<DataApiLoadOptions> loadOptions
) : IProducerDataService
{
    private readonly FileSelectionStage fileSelection = new(dataSource, pipeline.AcceptedFileSelector);
    private readonly CalculationInputBuilder calculationInput = new(
        pipeline.ObligationDeterminer,
        pipeline.PomEligibilityFilter,
        pipeline.OrganisationPeriodFlagsCalculator,
        pipeline.ErrorDetector,
        pipeline.Aligner);

    public async Task<IReadOnlyList<ProducerRecord>> GetProducerData(
        int relativeYear,
        DateTimeOffset? cutOffDate,
        IReadOnlyList<string> materialCodes,
        CancellationToken cancellationToken = default)
    {
        using var activity = DataApiTelemetry.StartActivity(typeof(ProducerDataService), nameof(GetProducerData));
        var allocatedBefore = DataApiTelemetry.CaptureMemoryMetrics ? GC.GetTotalAllocatedBytes() : 0;

        // If either stream fails, both should cancel.
        using var linkedCts = CancellationTokenSource.CreateLinkedTokenSource(cancellationToken);
        var linkedCt = linkedCts.Token;

        try
        {
            var result = await GetProducerDataCore(relativeYear, cutOffDate, materialCodes, linkedCt);
            activity?.SetStatus(ActivityStatusCode.Ok);
            return result;
        }
        catch (OperationCanceledException)
        {
            throw;
        }
        catch (Exception ex) when (!linkedCt.IsCancellationRequested)
        {
            activity?.SetStatus(ActivityStatusCode.Error, ex.Message);
            activity?.AddException(ex);
            await linkedCts.CancelAsync();
            throw;
        }
        finally
        {
            if (DataApiTelemetry.CaptureMemoryMetrics)
            {
                activity?.SetTag("allocated_bytes", GC.GetTotalAllocatedBytes() - allocatedBefore);
                activity?.SetTag("heap_bytes", GC.GetTotalMemory(forceFullCollection: false));
            }
        }
    }

    private async Task<IReadOnlyList<ProducerRecord>> GetProducerDataCore(
        int relativeYear,
        DateTimeOffset? cutOffDate,
        IReadOnlyList<string> materialCodes,
        CancellationToken cancellationToken)
    {
        // The streams below always read the load tables (dataSource is LoadTableDataSource). When
        // this option is on, refresh them from the RPD source first; when off, read them as they
        // already stand - e.g. to run several calculations against the same staged snapshot without
        // re-querying RPD each time.
        if (loadOptions.Value.Enabled)
            await loadTableRefresher.RefreshAsync(relativeYear, cancellationToken);

        var files = await fileSelection.SelectFiles(relativeYear, cutOffDate, cancellationToken);
        return calculationInput.Build(files, materialCodes).Producers;
    }
}
