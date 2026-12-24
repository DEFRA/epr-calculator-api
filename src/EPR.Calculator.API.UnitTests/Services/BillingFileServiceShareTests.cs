using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Services;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.UnitTests.Services;

/// <summary>
///     Uses SQLite rather than the in-memory provider, as sharing a billing file is a conditional ExecuteUpdate.
/// </summary>
[TestClass]
public class BillingFileServiceShareTests
{
    private const int RunId = 1;

    private readonly DateTime sharedAt = new(2026, 12, 24, 10, 0, 0, DateTimeKind.Utc);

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
        });
        dbContext.CalculatorRunBillingFileMetadata.Add(new CalculatorRunBillingFileMetadata
        {
            CalculatorRunId = RunId,
            BillingCsvFileName = "1-billing.csv",
            BillingJsonFileName = "1-billing.json",
            BillingFileCreatedDate = DateTime.UtcNow,
            BillingFileCreatedBy = "Test user",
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
    [DataRow(RunClassification.Initial)]
    [DataRow(RunClassification.Recalculation)]
    public async Task TryMarkBillingFileSharedAsync_MarksItShared_WhenItCanBeShared(RunClassification classification)
    {
        // Arrange
        await SetRunAsync(s => s.SetProperty(r => r.Classification, classification));

        // Act
        var shared = await service.TryMarkBillingFileSharedAsync(RunId, "Test user", sharedAt, CancellationToken.None);

        // Assert
        shared.ShouldBeTrue();
        var run = await dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == RunId);
        run.IsBillingFileShared.ShouldBeTrue();
        run.BillingFileSharedBy.ShouldBe("Test user");
        run.BillingFileSharedAt.ShouldBe(sharedAt);
    }

    [TestMethod]
    [DataRow(RunClassification.None)]
    [DataRow(RunClassification.Test)]
    [DataRow(RunClassification.Deleted)]
    public async Task TryMarkBillingFileSharedAsync_LeavesTheRun_WhenItIsNoLongerOfficial(RunClassification classification)
    {
        // Arrange
        await SetRunAsync(s => s.SetProperty(r => r.Classification, classification));

        // Act
        var shared = await service.TryMarkBillingFileSharedAsync(RunId, "Test user", sharedAt, CancellationToken.None);

        // Assert
        shared.ShouldBeFalse();
        await ShouldNotBeSharedAsync();
    }

    [TestMethod]
    public async Task TryMarkBillingFileSharedAsync_LeavesTheRun_WhenItsBillingFileIsGenerating()
    {
        // Arrange
        await SetRunAsync(s => s.SetProperty(r => r.BillingRunStatus, BillingRunStatus.Started));

        // Act
        var shared = await service.TryMarkBillingFileSharedAsync(RunId, "Test user", sharedAt, CancellationToken.None);

        // Assert
        shared.ShouldBeFalse();
        await ShouldNotBeSharedAsync();
    }

    [TestMethod]
    public async Task TryMarkBillingFileSharedAsync_LeavesTheRun_WhenItHasNoDraftBillingFile()
    {
        // Arrange
        await dbContext.CalculatorRunBillingFileMetadata.Where(m => m.CalculatorRunId == RunId).ExecuteDeleteAsync();

        // Act
        var shared = await service.TryMarkBillingFileSharedAsync(RunId, "Test user", sharedAt, CancellationToken.None);

        // Assert
        shared.ShouldBeFalse();
        await ShouldNotBeSharedAsync();
    }

    [TestMethod]
    public async Task TryMarkBillingFileSharedAsync_ReturnsFalse_WhenAlreadyShared()
    {
        // Arrange
        await SetRunAsync(s => s.SetProperty(r => r.IsBillingFileShared, true));

        // Act
        var shared = await service.TryMarkBillingFileSharedAsync(RunId, "Test user", sharedAt, CancellationToken.None);

        // Assert
        shared.ShouldBeFalse();
    }

    private Task<int> SetRunAsync(Action<Microsoft.EntityFrameworkCore.Query.UpdateSettersBuilder<CalculatorRun>> setters) =>
        dbContext.CalculatorRuns.Where(r => r.Id == RunId).ExecuteUpdateAsync(setters);

    private async Task ShouldNotBeSharedAsync()
    {
        var run = await dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == RunId);
        run.IsBillingFileShared.ShouldBeFalse();
        run.BillingFileSharedBy.ShouldBeNull();
    }
}
