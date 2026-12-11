using System.Net;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Services;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.UnitTests.Services
{
    /// <summary>
    ///     Tests for claiming a run for a billing run. These use SQLite rather than the in-memory provider, as claiming a
    ///     run is a conditional ExecuteUpdate, which the in-memory provider doesn't support.
    /// </summary>
    [TestClass]
    public class BillingFileServiceStartGeneratingTests
    {
        private const int RunId = 1;

        private SqliteConnection connection = null!;
        private ApplicationDBContext dbContext = null!;
        private BillingFileService service = null!;

        [TestInitialize]
        public void TestInitialize()
        {
            this.connection = new SqliteConnection("Data Source=:memory:");
            this.connection.Open();

            var options = new DbContextOptionsBuilder<ApplicationDBContext>()
                .UseSqlite(this.connection)
                .Options;

            this.dbContext = new ApplicationDBContext(options);
            this.dbContext.Database.EnsureCreated();

            this.service = new BillingFileService(this.dbContext, new Mock<IBlobStorageService>().Object);
        }

        [TestCleanup]
        public void TestCleanup()
        {
            this.dbContext.Dispose();
            this.connection.Dispose();
        }

        [TestMethod]
        [DataRow(BillingRunStatus.None)]
        [DataRow(BillingRunStatus.Completed)] // Regenerating the billing file
        [DataRow(BillingRunStatus.Errored)]   // Retrying the billing run
        public async Task ReturnsOk_AndClaimsRun_WhenRunIsEligible(BillingRunStatus billingRunStatus)
        {
            // Arrange
            await SeedRunAsync(billingRunStatus: billingRunStatus);
            var before = DateTime.UtcNow;

            // Act
            var result = await this.service.StartGeneratingBillingFileAsync(RunId, CancellationToken.None);

            // Assert
            Assert.AreEqual(HttpStatusCode.OK, result.StatusCode);

            var run = await GetRunAsync();
            Assert.AreEqual(BillingRunStatus.Started, run.BillingRunStatus);
            Assert.IsNotNull(run.BillingRunStartedAt);
            Assert.IsTrue(run.BillingRunStartedAt >= before.AddSeconds(-1));
        }

        [TestMethod]
        public async Task ReturnsOk_AndClaimsRun_WhenBillingRunIsStuck()
        {
            // Arrange - started over an hour ago, e.g. before an unclean shutdown of the processor
            var stuckSince = DateTime.UtcNow.AddHours(-2);
            await SeedRunAsync(billingRunStatus: BillingRunStatus.Started, billingRunStartedAt: stuckSince);

            // Act
            var result = await this.service.StartGeneratingBillingFileAsync(RunId, CancellationToken.None);

            // Assert
            Assert.AreEqual(HttpStatusCode.OK, result.StatusCode);

            var run = await GetRunAsync();
            Assert.AreEqual(BillingRunStatus.Started, run.BillingRunStatus);
            Assert.IsTrue(run.BillingRunStartedAt > stuckSince.AddHours(1));
        }

        [TestMethod]
        public async Task OnlyFirstRequestClaimsRun_WhenRequestedTwice()
        {
            // Arrange
            await SeedRunAsync(billingRunStatus: BillingRunStatus.Completed);

            // Act
            var first = await this.service.StartGeneratingBillingFileAsync(RunId, CancellationToken.None);
            var second = await this.service.StartGeneratingBillingFileAsync(RunId, CancellationToken.None);

            // Assert
            Assert.AreEqual(HttpStatusCode.OK, first.StatusCode);
            Assert.AreEqual(HttpStatusCode.UnprocessableContent, second.StatusCode);
            Assert.AreEqual(CommonResources.BillingRunAlreadyUnderway, second.Message);
        }

        [TestMethod]
        [DataRow(5)]
        [DataRow(null)] // Without a start time, it can never be considered stuck
        public async Task ReturnsUnprocessable_WhenBillingRunIsUnderway(int? startedMinutesAgo)
        {
            // Arrange
            DateTime? startedAt = startedMinutesAgo is { } minutes ? DateTime.UtcNow.AddMinutes(-minutes) : null;
            await SeedRunAsync(billingRunStatus: BillingRunStatus.Started, billingRunStartedAt: startedAt);

            // Act
            var result = await this.service.StartGeneratingBillingFileAsync(RunId, CancellationToken.None);

            // Assert
            Assert.AreEqual(HttpStatusCode.UnprocessableContent, result.StatusCode);
            Assert.AreEqual(CommonResources.BillingRunAlreadyUnderway, result.Message);

            var run = await GetRunAsync();
            Assert.AreEqual(startedAt, run.BillingRunStartedAt);
        }

        [TestMethod]
        public async Task ReturnsUnprocessable_WhenBillingFileAlreadyShared()
        {
            // Arrange
            await SeedRunAsync(billingRunStatus: BillingRunStatus.Completed, isBillingFileShared: true);

            // Act
            var result = await this.service.StartGeneratingBillingFileAsync(RunId, CancellationToken.None);

            // Assert
            Assert.AreEqual(HttpStatusCode.UnprocessableContent, result.StatusCode);
            Assert.AreEqual(CommonResources.InvalidRunStatusForAcceptAll, result.Message);
            Assert.AreEqual(BillingRunStatus.Completed, (await GetRunAsync()).BillingRunStatus);
        }

        [TestMethod]
        [DataRow(RunClassification.None)]
        [DataRow(RunClassification.Test)]
        [DataRow(RunClassification.Deleted)]
        public async Task ReturnsUnprocessable_WhenRunIsNotOfficial(RunClassification classification)
        {
            // Arrange
            await SeedRunAsync(classification: classification);

            // Act
            var result = await this.service.StartGeneratingBillingFileAsync(RunId, CancellationToken.None);

            // Assert
            Assert.AreEqual(HttpStatusCode.UnprocessableContent, result.StatusCode);
            Assert.AreEqual(CommonResources.InvalidRunStatusForAcceptAll, result.Message);
            Assert.AreEqual(BillingRunStatus.None, (await GetRunAsync()).BillingRunStatus);
        }

        [TestMethod]
        public async Task ReturnsUnprocessable_WhenRunDoesNotExist()
        {
            // Act
            var result = await this.service.StartGeneratingBillingFileAsync(999, CancellationToken.None);

            // Assert
            Assert.AreEqual(HttpStatusCode.UnprocessableContent, result.StatusCode);
            Assert.AreEqual(CommonResources.InvalidRunId, result.Message);
        }

        [TestMethod]
        public async Task MarkBillingRunAsErrored_MarksStartedRunAsErrored()
        {
            // Arrange
            await SeedRunAsync(billingRunStatus: BillingRunStatus.Started, billingRunStartedAt: DateTime.UtcNow);

            // Act
            await this.service.MarkBillingRunAsErroredAsync(RunId, CancellationToken.None);

            // Assert
            Assert.AreEqual(BillingRunStatus.Errored, (await GetRunAsync()).BillingRunStatus);
        }

        [TestMethod]
        public async Task MarkBillingRunAsErrored_LeavesRunNotStartedUnchanged()
        {
            // Arrange
            await SeedRunAsync(billingRunStatus: BillingRunStatus.Completed);

            // Act
            await this.service.MarkBillingRunAsErroredAsync(RunId, CancellationToken.None);

            // Assert
            Assert.AreEqual(BillingRunStatus.Completed, (await GetRunAsync()).BillingRunStatus);
        }

        private async Task SeedRunAsync(
            RunClassification classification = RunClassification.Initial,
            BillingRunStatus billingRunStatus = BillingRunStatus.None,
            DateTime? billingRunStartedAt = null,
            bool isBillingFileShared = false)
        {
            if (!await this.dbContext.CalculatorRunRelativeYears.AnyAsync())
                this.dbContext.CalculatorRunRelativeYears.Add(new CalculatorRunRelativeYear { Value = new RelativeYear(2024) });

            this.dbContext.CalculatorRuns.Add(new CalculatorRun
            {
                Id = RunId,
                Name = $"Run {RunId}",
                RelativeYear = new RelativeYear(2024),
                Classification = classification,
                BillingRunStatus = billingRunStatus,
                BillingRunStartedAt = billingRunStartedAt,
                IsBillingFileShared = isBillingFileShared,
            });

            await this.dbContext.SaveChangesAsync();
            this.dbContext.ChangeTracker.Clear();
        }

        private Task<CalculatorRun> GetRunAsync() =>
            this.dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == RunId);
    }
}
