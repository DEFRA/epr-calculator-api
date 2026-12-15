using EPR.Calculator.API.BackgroundService.Exceptions;
using EPR.Calculator.API.BackgroundService.Features.CalculatorRuns.Contexts;
using EPR.Calculator.API.BackgroundService.UnitTests.TestHelpers;
using EPR.Calculator.API.BackgroundService.UnitTests.TestHelpers.Fixtures;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.BackgroundService.UnitTests.Features.Calculator.Contexts;

[TestCategory(TestCategories.CalculatorRuns)]
[TestClass]
public class CalculatorRunContextBuilderTests
{
    private const int RunId = 1;

    private SqliteConnection connection = null!;
    private ApplicationDBContext dbContext = null!;
    private CalculatorRunContextBuilder builder = null!;

    [TestInitialize]
    public void Init()
    {
        connection = new SqliteConnection("Data Source=:memory:");
        connection.Open();

        dbContext = new ApplicationDBContext(new DbContextOptionsBuilder<ApplicationDBContext>().UseSqlite(connection).Options);
        dbContext.Database.EnsureCreated();
        dbContext.CalculatorRunRelativeYears.Add(new CalculatorRunRelativeYear { Value = new RelativeYear(2024) });
        dbContext.SaveChanges();

        var fixture = TestFixtures.New();
        fixture.Inject(dbContext);
        builder = fixture.Create<CalculatorRunContextBuilder>();
    }

    [TestCleanup]
    public void TearDown()
    {
        dbContext.Dispose();
        connection.Dispose();
    }

    [TestMethod]
    public async Task Build_MarksRunAsErrored_WhenRunIsInvalid()
    {
        // Arrange - already classified, so not a new run
        await SeedRunAsync(RunClassification.Test);

        // Act & Assert
        await Should.ThrowAsync<RunContextException>(() => builder.Build(RunId, "Test User", CancellationToken.None));
        (await GetStatusAsync()).ShouldBe(CalculationRunStatus.Errored);
    }

    [TestMethod]
    public async Task Build_MarksRunAsErrored_WhenCancelled()
    {
        // Arrange - e.g. the host is shutting down
        await SeedRunAsync(RunClassification.None);
        using var cancellation = new CancellationTokenSource();
        await cancellation.CancelAsync();

        // Act & Assert
        await Should.ThrowAsync<OperationCanceledException>(() => builder.Build(RunId, "Test User", cancellation.Token));
        (await GetStatusAsync()).ShouldBe(CalculationRunStatus.Errored);
    }

    private async Task SeedRunAsync(RunClassification classification)
    {
        dbContext.CalculatorRuns.Add(new CalculatorRun
        {
            Id = RunId,
            Name = "Test run",
            RelativeYear = new RelativeYear(2024),
            Classification = classification,
            CalculationRunStatus = CalculationRunStatus.None,
        });

        await dbContext.SaveChangesAsync();
        dbContext.ChangeTracker.Clear();
    }

    private Task<CalculationRunStatus> GetStatusAsync() =>
        dbContext.CalculatorRuns.AsNoTracking().Where(r => r.Id == RunId).Select(r => r.CalculationRunStatus).SingleAsync();
}
