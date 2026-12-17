using System.Diagnostics.CodeAnalysis;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataTypes;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using BackgroundServiceBase = Microsoft.Extensions.Hosting.BackgroundService;

namespace EPR.Calculator.API.BackgroundService.Features.StuckRuns;

/// <summary>
///     Periodically marks runs as errored once they've been started for longer than their timeout, i.e. they're stuck.
/// </summary>
/// <remarks>
///     Runs can get stuck if the processor stops before they complete (e.g. a crash), as the in-memory queue doesn't
///     survive. Sweeps on startup, then every <see cref="Interval" />. Each sweep is idempotent, so it's fine for every
///     instance of the app to run them. A failing sweep is logged and retried on the next tick, rather than stopping the host.
/// </remarks>
public class StuckRunSweeperBackgroundService(
    IServiceScopeFactory scopeFactory,
    TimeProvider timeProvider,
    ILogger<StuckRunSweeperBackgroundService> logger)
    : BackgroundServiceBase
{
    public static readonly TimeSpan Interval = TimeSpan.FromMinutes(5);

    /// <summary>
    ///     How long a billing run can be <see cref="BillingRunStatus.Started" /> before it's considered stuck.
    /// </summary>
    public static readonly TimeSpan BillingRunTimeout = TimeSpan.FromHours(1);

    /// <summary>
    ///     How long a calculation run can be <see cref="CalculationRunStatus.None" /> (queued) or
    ///     <see cref="CalculationRunStatus.Started" /> before it's considered stuck. Only one calculation run can be underway
    ///     at once, so a stuck one stops any other being created until it's swept.
    /// </summary>
    public static readonly TimeSpan CalculationRunTimeout = TimeSpan.FromHours(1);

    private static readonly TimeSpan SweepTimeout = TimeSpan.FromMinutes(1);

    [ExcludeFromCodeCoverage(Justification = "Timer loop only; the sweep itself is tested via SweepAsync")]
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        using var timer = new PeriodicTimer(Interval, timeProvider);

        do
        {
            await SweepAsync(stoppingToken);
        }
        while (await timer.WaitForNextTickAsync(stoppingToken));
    }

    internal async Task SweepAsync(CancellationToken stoppingToken)
    {
        using var scope = scopeFactory.CreateScope();
        var dbContext = scope.ServiceProvider.GetRequiredService<ApplicationDBContext>();
        var now = timeProvider.GetUtcNow().UtcDateTime;

        await Sweep("calculation", ct => MarkStuckCalculationRunsAsErrored(dbContext, now - CalculationRunTimeout, ct), stoppingToken);
        await Sweep("billing", ct => MarkStuckBillingRunsAsErrored(dbContext, now - BillingRunTimeout, ct), stoppingToken);
    }

    /// <summary>
    ///     Marks calculation runs still underway (queued as None, or Started) that were created before
    ///     <paramref name="createdBefore" /> as errored.
    /// </summary>
    internal static Task<int> MarkStuckCalculationRunsAsErrored(ApplicationDBContext dbContext, DateTime createdBefore, CancellationToken cancellationToken) =>
        dbContext.CalculatorRuns
            .Where(run => (run.CalculationRunStatus == CalculationRunStatus.None || run.CalculationRunStatus == CalculationRunStatus.Started)
                          && run.CreatedAt < createdBefore)
            .ExecuteUpdateAsync(s => s.SetProperty(run => run.CalculationRunStatus, CalculationRunStatus.Errored), cancellationToken);

    /// <summary>
    ///     Marks billing runs started before <paramref name="startedBefore" /> as errored. This is safe as database changes
    ///     aren't committed until the very end of a billing run. Started billing runs without a start time can't have been
    ///     started by this version, so are considered stuck too.
    /// </summary>
    internal static Task<int> MarkStuckBillingRunsAsErrored(ApplicationDBContext dbContext, DateTime startedBefore, CancellationToken cancellationToken) =>
        dbContext.CalculatorRuns
            .Where(run => run.BillingRunStatus == BillingRunStatus.Started
                          && (run.BillingRunStartedAt == null || run.BillingRunStartedAt < startedBefore))
            .ExecuteUpdateAsync(s => s.SetProperty(run => run.BillingRunStatus, BillingRunStatus.Errored), cancellationToken);

    private async Task Sweep(string runKind, Func<CancellationToken, Task<int>> markStuckRunsAsErrored, CancellationToken stoppingToken)
    {
        try
        {
            using var timeout = CancellationTokenSource.CreateLinkedTokenSource(stoppingToken);
            timeout.CancelAfter(SweepTimeout);

            var count = await markStuckRunsAsErrored(timeout.Token);

            if (count > 0)
                logger.LogWarning("Marked {Count} stuck {RunKind} run(s) as errored", count, runKind);
        }
        catch (Exception ex) when (!stoppingToken.IsCancellationRequested)
        {
            // When shutting down, the cancellation is left to propagate, so the host stops as normal
            logger.LogError(ex, "Failed to mark stuck {RunKind} runs as errored", runKind);
        }
    }
}
