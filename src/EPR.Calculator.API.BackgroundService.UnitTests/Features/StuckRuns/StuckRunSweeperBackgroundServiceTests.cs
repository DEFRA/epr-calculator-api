using EPR.Calculator.API.BackgroundService.Features.StuckRuns;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging.Abstractions;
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

    [TestInitialize]
    public void Init()
    {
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
    public async Task SweepAsync_MarksBillingRunsStartedOverTimeoutAgo()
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
    }

    [TestMethod]
    public async Task SweepAsync_DoesNotThrow_WhenSweepFails()
    {
        // Arrange - the database is unavailable
        var service = CreateService(now: Cutoff);
        await dbContext.Database.EnsureDeletedAsync();

        // Act & Assert
        await Should.NotThrowAsync(() => service.SweepAsync(CancellationToken.None));
    }

    private StuckRunSweeperBackgroundService CreateService(DateTime now)
    {
        var services = new ServiceCollection()
            .AddDbContext<ApplicationDBContext>(options => options.UseSqlite(connection))
            .BuildServiceProvider();

        return new StuckRunSweeperBackgroundService(
            services.GetRequiredService<IServiceScopeFactory>(),
            new FakeTimeProvider(new DateTimeOffset(now)),
            NullLogger<StuckRunSweeperBackgroundService>.Instance);
    }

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
