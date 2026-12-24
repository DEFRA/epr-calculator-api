using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Services;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.UnitTests.Services;

/// <summary>
///     Uses SQLite rather than the in-memory provider, as changing a classification is a conditional ExecuteUpdate.
/// </summary>
[TestClass]
public class BillingFileServiceChangeClassificationTests
{
    private const int RunId = 1;

    private SqliteConnection connection = null!;
    private ApplicationDBContext dbContext = null!;
    private BillingFileService service = null!;

    [TestInitialize]
    public void TestInitialize()
    {
        connection = new SqliteConnection("Data Source=:memory:");
        connection.Open();

        dbContext = new ApplicationDBContext(new DbContextOptionsBuilder<ApplicationDBContext>().UseSqlite(connection).Options);
        dbContext.Database.EnsureCreated();

        service = new BillingFileService(dbContext, new Mock<IBlobStorageService>().Object);

        dbContext.CalculatorRunRelativeYears.Add(new CalculatorRunRelativeYear { Value = new RelativeYear(2024) });
        dbContext.CalculatorRuns.Add(new CalculatorRun
        {
            Id = RunId,
            Name = "Run 1",
            Classification = RunClassification.Initial,
            RelativeYear = new RelativeYear(2024),
            BillingRunStatus = BillingRunStatus.Completed,
            BillingRunStartedAt = DateTime.UtcNow,
        });
        dbContext.SaveChanges();
        dbContext.ChangeTracker.Clear();
    }

    [TestCleanup]
    public void TestCleanup()
    {
        dbContext.Dispose();
        connection.Dispose();
    }

    [TestMethod]
    public async Task TryChangeClassificationAsync_ChangesTheRun_WhenItIsAsChecked()
    {
        // Act
        var changed = await service.TryChangeClassificationAsync(
            RunId, RunClassification.Initial, RunClassification.None, "Test user", resetBilling: false, CancellationToken.None);

        // Assert
        changed.ShouldBeTrue();
        var run = await dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == RunId);
        run.Classification.ShouldBe(RunClassification.None);
        run.UpdatedBy.ShouldBe("Test user");
        run.UpdatedAt.ShouldNotBeNull();
        run.BillingRunStatus.ShouldBe(BillingRunStatus.Completed);
    }

    [TestMethod]
    public async Task TryChangeClassificationAsync_ClearsTheBillingStatus_WhenResettingBilling()
    {
        // Act
        await service.TryChangeClassificationAsync(
            RunId, RunClassification.Initial, RunClassification.None, "Test user", resetBilling: true, CancellationToken.None);

        // Assert
        var run = await dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == RunId);
        run.BillingRunStatus.ShouldBe(BillingRunStatus.None);
        run.BillingRunStartedAt.ShouldBeNull();
    }

    [TestMethod]
    public async Task TryChangeClassificationAsync_LeavesTheRun_WhenItsClassificationHasChanged()
    {
        // Act
        var changed = await service.TryChangeClassificationAsync(
            RunId, RunClassification.Test, RunClassification.None, "Test user", resetBilling: true, CancellationToken.None);

        // Assert
        changed.ShouldBeFalse();
        await ShouldBeUnchangedAsync();
    }

    [TestMethod]
    public async Task TryChangeClassificationAsync_LeavesTheRun_WhenItsBillingFileHasBeenShared()
    {
        // Arrange
        await dbContext.CalculatorRuns.Where(r => r.Id == RunId).ExecuteUpdateAsync(s => s.SetProperty(r => r.IsBillingFileShared, true));

        // Act
        var changed = await service.TryChangeClassificationAsync(
            RunId, RunClassification.Initial, RunClassification.None, "Test user", resetBilling: true, CancellationToken.None);

        // Assert
        changed.ShouldBeFalse();
        await ShouldBeUnchangedAsync();
    }

    [TestMethod]
    public async Task TryChangeClassificationAsync_LeavesTheRun_WhenItsBillingFileIsGenerating()
    {
        // Arrange
        await dbContext.CalculatorRuns.Where(r => r.Id == RunId).ExecuteUpdateAsync(s => s.SetProperty(r => r.BillingRunStatus, BillingRunStatus.Started));

        // Act
        var changed = await service.TryChangeClassificationAsync(
            RunId, RunClassification.Initial, RunClassification.None, "Test user", resetBilling: true, CancellationToken.None);

        // Assert
        changed.ShouldBeFalse();
        var run = await dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == RunId);
        run.Classification.ShouldBe(RunClassification.Initial);
        run.BillingRunStatus.ShouldBe(BillingRunStatus.Started);
    }

    private async Task ShouldBeUnchangedAsync()
    {
        var run = await dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == RunId);
        run.Classification.ShouldBe(RunClassification.Initial);
        run.UpdatedBy.ShouldBeNull();
        run.BillingRunStatus.ShouldBe(BillingRunStatus.Completed);
    }
}
