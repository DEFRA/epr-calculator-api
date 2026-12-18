using EPR.Calculator.API.BackgroundService.Features.StuckRuns;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;
using Microsoft.Extensions.Time.Testing;

namespace EPR.Calculator.API.BackgroundService.UnitTests.Features.StuckRuns;

/// <summary>
///     Uses SQLite rather than the in-memory provider, as sweeps are conditional ExecuteUpdates, which the in-memory
///     provider doesn't support.
/// </summary>
[TestClass]
public class StuckRunSweeperBackgroundServiceTests
{
    private static readonly DateTime Cutoff = new(2026, 1, 1, 12, 0, 0, DateTimeKind.Utc);

    private SqliteConnection connection = null!;
    private ApplicationDBContext dbContext = null!;
    private Mock<ILogger<StuckRunSweeperBackgroundService>> logger = null!;

    [TestInitialize]
    public void Init()
    {
        logger = new Mock<ILogger<StuckRunSweeperBackgroundService>>();

        connection = new SqliteConnection("Data Source=:memory:");
        connection.Open();

        dbContext = new ApplicationDBContext(new DbContextOptionsBuilder<ApplicationDBContext>().UseSqlite(connection).Options);
        dbContext.Database.EnsureCreated();
        dbContext.CalculatorRunRelativeYears.Add(new CalculatorRunRelativeYear { Value = new RelativeYear(2024) });
        dbContext.SaveChanges();
    }

    [TestCleanup]
    public void TearDown()
    {
        dbContext.Dispose();
        connection.Dispose();
    }

    [TestMethod]
    [DataRow(-1)]
    [DataRow(null)] 
    public async Task MarkStuckBillingRunsAsErrored_MarksStartedRun_WhenStartedBeforeCutoff(int? startedMinutesFromCutoff)
    {
        // Arrange
        await SeedRunAsync(1, BillingRunStatus.Started, StartedAt(startedMinutesFromCutoff));

        // Act
        var count = await StuckRunSweeperBackgroundService.MarkStuckBillingRunsAsErrored(dbContext, Cutoff, CancellationToken.None);

        // Assert
        count.ShouldBe(1);
        (await GetStatusAsync(1)).ShouldBe(BillingRunStatus.Errored);
    }

    [TestMethod]
    [DataRow(0)]
    [DataRow(1)]
    public async Task MarkStuckBillingRunsAsErrored_LeavesStartedRun_WhenNotStartedBeforeCutoff(int startedMinutesFromCutoff)
    {
        // Arrange
        await SeedRunAsync(1, BillingRunStatus.Started, StartedAt(startedMinutesFromCutoff));

        // Act
        var count = await StuckRunSweeperBackgroundService.MarkStuckBillingRunsAsErrored(dbContext, Cutoff, CancellationToken.None);

        // Assert
        count.ShouldBe(0);
        (await GetStatusAsync(1)).ShouldBe(BillingRunStatus.Started);
    }

    [TestMethod]
    [DataRow(BillingRunStatus.None)]
    [DataRow(BillingRunStatus.Completed)]
    [DataRow(BillingRunStatus.Errored)]
    public async Task MarkStuckBillingRunsAsErrored_LeavesRunNotStarted(BillingRunStatus billingRunStatus)
    {
        // Arrange
        await SeedRunAsync(1, billingRunStatus, StartedAt(-60));

        // Act
        var count = await StuckRunSweeperBackgroundService.MarkStuckBillingRunsAsErrored(dbContext, Cutoff, CancellationToken.None);

        // Assert
        count.ShouldBe(0);
        (await GetStatusAsync(1)).ShouldBe(billingRunStatus);
    }

    [TestMethod]
    public async Task SweepAsync_MarksBillingRunsStartedOverTimeoutAgo_AndLogsWarning()
    {
        // Arrange
        await SeedRunAsync(1, BillingRunStatus.Started, Cutoff.AddMinutes(-1));
        await SeedRunAsync(2, BillingRunStatus.Started, Cutoff.AddMinutes(1));
        var service = CreateService(now: Cutoff + StuckRunSweeperBackgroundService.BillingRunTimeout);

        // Act
        await service.SweepAsync(CancellationToken.None);

        // Assert
        (await GetStatusAsync(1)).ShouldBe(BillingRunStatus.Errored);
        (await GetStatusAsync(2)).ShouldBe(BillingRunStatus.Started);
        VerifyLogged(LogLevel.Warning, Times.Once());
    }

    [TestMethod]
    public async Task SweepAsync_LogsNothing_WhenNoRunsAreStuck()
    {
        // Arrange
        await SeedRunAsync(1, BillingRunStatus.Started, Cutoff);
        var service = CreateService(now: Cutoff);

        // Act
        await service.SweepAsync(CancellationToken.None);

        // Assert
        (await GetStatusAsync(1)).ShouldBe(BillingRunStatus.Started);
        VerifyLogged(LogLevel.Warning, Times.Never());
        VerifyLogged(LogLevel.Error, Times.Never());
    }

    [TestMethod]
    public async Task SweepAsync_LogsErrorWithoutThrowing_WhenSweepFails()
    {
        // Arrange - the sweep's query will fail
        var service = CreateService(now: Cutoff);
        await dbContext.Database.ExecuteSqlRawAsync("DROP TABLE calculator_run");

        // Act & Assert
        await Should.NotThrowAsync(() => service.SweepAsync(CancellationToken.None));
        VerifyLogged(LogLevel.Error, Times.Once());
    }

    [TestMethod]
    public async Task SweepAsync_Throws_WhenShuttingDown()
    {
        // Arrange - the cancellation is left to propagate, so the host stops as normal
        var service = CreateService(now: Cutoff);
        using var stopping = new CancellationTokenSource();
        await stopping.CancelAsync();

        // Act & Assert
        await Should.ThrowAsync<OperationCanceledException>(() => service.SweepAsync(stopping.Token));
        VerifyLogged(LogLevel.Error, Times.Never());
    }

    private StuckRunSweeperBackgroundService CreateService(DateTime now)
    {
        var services = new ServiceCollection()
            .AddDbContext<ApplicationDBContext>(options => options.UseSqlite(connection))
            .BuildServiceProvider();

        return new StuckRunSweeperBackgroundService(
            services.GetRequiredService<IServiceScopeFactory>(),
            new FakeTimeProvider(new DateTimeOffset(now)),
            logger.Object);
    }

    private void VerifyLogged(LogLevel level, Times times) =>
        logger.Verify(l => l.Log(
            level,
            It.IsAny<EventId>(),
            It.IsAny<It.IsAnyType>(),
            It.IsAny<Exception?>(),
            It.IsAny<Func<It.IsAnyType, Exception?, string>>()), times);

    private static DateTime? StartedAt(int? minutesFromCutoff) =>
        minutesFromCutoff is { } minutes ? Cutoff.AddMinutes(minutes) : null;

    private async Task SeedRunAsync(int id, BillingRunStatus billingRunStatus, DateTime? billingRunStartedAt)
    {
        dbContext.CalculatorRuns.Add(new CalculatorRun
        {
            Id = id,
            Name = $"Run {id}",
            RelativeYear = new RelativeYear(2024),
            Classification = RunClassification.Initial,
            BillingRunStatus = billingRunStatus,
            BillingRunStartedAt = billingRunStartedAt,
        });

        await dbContext.SaveChangesAsync();
        dbContext.ChangeTracker.Clear();
    }

    private Task<BillingRunStatus> GetStatusAsync(int id) =>
        dbContext.CalculatorRuns.AsNoTracking().Where(r => r.Id == id).Select(r => r.BillingRunStatus).SingleAsync();
}
