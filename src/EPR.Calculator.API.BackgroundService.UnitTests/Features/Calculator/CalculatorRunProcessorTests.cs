using EPR.Calculator.API.BackgroundService.Features.CalculatorRuns;
using EPR.Calculator.API.BackgroundService.Features.CalculatorRuns.Contexts;
using EPR.Calculator.API.BackgroundService.Features.Common;
using EPR.Calculator.API.BackgroundService.UnitTests.TestHelpers;
using EPR.Calculator.API.BackgroundService.UnitTests.TestHelpers.Fixtures;
using EPR.Calculator.API.Data;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.BackgroundService.UnitTests.Features.Calculator;

/// <summary>
///     Uses SQLite rather than the in-memory provider, as the processor uses ExecuteUpdate, which the in-memory provider
///     doesn't support.
/// </summary>
[TestCategory(TestCategories.CalculatorRuns)]
[TestClass]
public class CalculatorRunProcessorTests
{
    private SqliteConnection connection = null!;
    private ApplicationDBContext dbContext = null!;
    private IFixture fixture = null!;
    private Mock<ICalculatorRunDataInitializer> dataInitializer = null!;
    private Mock<ICalculatorRunFinalizer> finalizer = null!;
    private CalculatorRunContext runContext = null!;
    private CalculatorRunProcessor processor = null!;

    [TestInitialize]
    public void Init()
    {
        connection = new SqliteConnection("Data Source=:memory:");
        connection.Open();

        dbContext = new ApplicationDBContext(new DbContextOptionsBuilder<ApplicationDBContext>().UseSqlite(connection).Options);
        dbContext.Database.EnsureCreated();

        fixture = TestFixtures.New();
        fixture.Inject(dbContext);
        dataInitializer = fixture.Freeze<Mock<ICalculatorRunDataInitializer>>();
        finalizer = fixture.Freeze<Mock<ICalculatorRunFinalizer>>();
        runContext = fixture.Create<CalculatorRunContext>();
        processor = fixture.Create<CalculatorRunProcessor>();
    }

    [TestCleanup]
    public void TearDown()
    {
        dbContext.Dispose();
        connection.Dispose();
    }

    [TestMethod]
    public async Task Process_FinalizesAsErrored_WhenProcessingFails()
    {
        // Arrange
        var exception = new InvalidOperationException("Processing failed");
        dataInitializer
            .Setup(i => i.Initialize(It.IsAny<CalculatorRunContext>(), It.IsAny<CancellationToken>()))
            .ThrowsAsync(exception);

        // Act
        var result = await processor.Process(runContext, CancellationToken.None);

        // Assert
        result.ShouldBeOfType<BadResult>().Exception.ShouldBe(exception);
        finalizer.Verify(f => f.FinalizeAsErrored(runContext, CancellationToken.None), Times.Once);
    }

    [TestMethod]
    public async Task Process_FinalizesAsErroredWithoutTheCancelledToken_WhenCancelled()
    {
        // Arrange - e.g. the host is shutting down
        using var cancellation = new CancellationTokenSource();
        await cancellation.CancelAsync();

        // Act
        var result = await processor.Process(runContext, cancellation.Token);

        // Assert
        result.ShouldBeOfType<BadResult>().Exception.ShouldBeAssignableTo<OperationCanceledException>();
        finalizer.Verify(f => f.FinalizeAsErrored(runContext, CancellationToken.None), Times.Once);
    }
}
