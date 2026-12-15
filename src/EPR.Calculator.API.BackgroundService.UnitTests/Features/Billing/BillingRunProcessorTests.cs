using EPR.Calculator.API.BackgroundService.Builder;
using EPR.Calculator.API.BackgroundService.Features.BillingRuns;
using EPR.Calculator.API.BackgroundService.Features.BillingRuns.Contexts;
using EPR.Calculator.API.BackgroundService.Features.Common;
using EPR.Calculator.API.BackgroundService.UnitTests.TestHelpers;
using EPR.Calculator.API.BackgroundService.UnitTests.TestHelpers.Fixtures;
using EPR.Calculator.API.Data;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.BackgroundService.UnitTests.Features.Billing;

/// <summary>
///     Uses SQLite rather than the in-memory provider, as the processor uses ExecuteUpdate, which the in-memory provider
///     doesn't support.
/// </summary>
[TestCategory(TestCategories.BillingRuns)]
[TestClass]
public class BillingRunProcessorTests
{
    private SqliteConnection connection = null!;
    private ApplicationDBContext dbContext = null!;
    private IFixture fixture = null!;
    private Mock<IBillingBuilder> resultBuilder = null!;
    private Mock<IBillingRunFinalizer> finalizer = null!;
    private BillingRunContext runContext = null!;
    private BillingRunProcessor processor = null!;

    [TestInitialize]
    public void Init()
    {
        connection = new SqliteConnection("Data Source=:memory:");
        connection.Open();

        dbContext = new ApplicationDBContext(new DbContextOptionsBuilder<ApplicationDBContext>().UseSqlite(connection).Options);
        dbContext.Database.EnsureCreated();

        fixture = TestFixtures.New();
        fixture.Inject(dbContext);
        resultBuilder = fixture.Freeze<Mock<IBillingBuilder>>();
        finalizer = fixture.Freeze<Mock<IBillingRunFinalizer>>();
        runContext = fixture.Create<BillingRunContext>();
        processor = fixture.Create<BillingRunProcessor>();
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
        resultBuilder
            .Setup(b => b.BuildAsync(It.IsAny<BillingRunContext>(), It.IsAny<CancellationToken>()))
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
