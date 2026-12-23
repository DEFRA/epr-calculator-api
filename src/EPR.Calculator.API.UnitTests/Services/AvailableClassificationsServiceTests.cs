using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Dtos;
using EPR.Calculator.API.Services;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.UnitTests.Services
{
    /// <summary>
    /// Unit tests for <see cref="AvailableClassificationsService"/>.
    /// Note: .ToString()! is safe here because all enum values are decorated with Description.
    /// </summary>
    [TestClass]
    public class AvailableClassificationsServiceTests
    {
        // Fields, no underscores per SonarQube
        private ApplicationDBContext dbContext = null!;
        private AvailableClassificationsService service = null!;

        public TestContext TestContext { get; set; }

        /// <summary>
        /// Sets up a fresh in-memory context and service for each test.
        /// </summary>
        [TestInitialize]
        public void Setup()
        {
            var options = new DbContextOptionsBuilder<ApplicationDBContext>()
                .UseInMemoryDatabase(Guid.NewGuid().ToString())
                .Options;

            dbContext = new ApplicationDBContext(options);

            // Add dummy RelativeYear for navigation property
            dbContext.CalculatorRunRelativeYears.Add(new CalculatorRunRelativeYear
            {
                Value = new RelativeYear(2024)
            });

            dbContext.SaveChanges();

            service = new AvailableClassificationsService(dbContext);
        }

        [TestCleanup]
        public void Cleanup()
        {
            dbContext.Dispose();
        }

        [TestMethod]
        public async Task ReturnsInitialAndTestRun_WhenNoOtherRunsInYear()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto
            {
                RunId = 1,
                RelativeYearValue = 2024,
            };

            AddRunToDb(RunClassification.None, requestId: request.RunId, isComplete: false);

            // Act
            var result = await service.GetAvailableClassifications(request, TestContext.CancellationToken);

            // Assert
            result.ShouldBe([RunClassification.Test, RunClassification.Initial]);
        }

        [TestMethod]
        public async Task ReturnsInitialAndTestRun_WhenTheOnlyOtherRunInYearWasDeleted()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto
            {
                RunId = 1,
                RelativeYearValue = 2024,
            };

            AddRunToDb(RunClassification.None, requestId: request.RunId, isComplete: false);
            AddRunToDb(RunClassification.Deleted, requestId: 2, isComplete: false);

            // Act
            var result = await service.GetAvailableClassifications(request, TestContext.CancellationToken);

            // Assert
            result.ShouldBe([RunClassification.Test, RunClassification.Initial]);
        }

        [TestMethod]
        public async Task ReturnsTestRun_WhenOnlyDesignatedNotComplete()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto
            {
                RunId = 99,
                RelativeYearValue = 2024,
            };

            AddRunToDb(RunClassification.Initial, requestId: 10, isComplete: false);
            AddRunToDb(RunClassification.None, requestId: request.RunId, isComplete: false);

            // Act
            var result = await service.GetAvailableClassifications(request, TestContext.CancellationToken);

            // Assert
            result.ShouldBe([RunClassification.Test]);
        }

        [TestMethod]
        public async Task ReturnsInterimFinalFinalRecalcTest_WhenHasInitialRunCompleted()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto
            {
                RunId = 999,
                RelativeYearValue = 2024,
            };

            AddRunToDb(RunClassification.Initial, requestId: 10, isComplete: true);

            await Task.Delay(3, TestContext.CancellationToken); // ensure different CreatedAt timestamps
            AddRunToDb(RunClassification.None, requestId: request.RunId, isComplete: false);

            // Act
            var result = await service.GetAvailableClassifications(request, TestContext.CancellationToken);

            // Assert
            result.ShouldBe([RunClassification.Test, RunClassification.Recalculation]);
        }

        [TestMethod]
        public async Task ReturnsTestRun_WhenHasInitialRunCompletedAndCurrentUnclassifiedRunIsOlder()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto
            {
                RunId = 999,
                RelativeYearValue = 2024,
            };

            AddRunToDb(RunClassification.None, requestId: request.RunId, isComplete: false);
            AddRunToDb(RunClassification.Initial, requestId: 10, isComplete: true);

            // Act
            var result = await service.GetAvailableClassifications(request, TestContext.CancellationToken);

            // Assert
            result.ShouldBe([RunClassification.Test]);
        }

        [TestMethod]
        public async Task ReturnsTestRun_WhenHasCompletedRunsAndCurrentUnclassifiedRunIsOlder()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto
            {
                RunId = 999,
                RelativeYearValue = 2024,
            };

            AddRunToDb(RunClassification.None, requestId: request.RunId, isComplete: false);
            AddRunToDb(RunClassification.Initial, requestId: 10, isComplete: true);
            AddRunToDb(RunClassification.Recalculation, requestId: 11, isComplete: true);

            // Act
            var result = await service.GetAvailableClassifications(request, TestContext.CancellationToken);

            // Assert
            result.ShouldBe([RunClassification.Test]);
        }

        [TestMethod]
        public async Task ReturnsInterimFinalTest_WhenHasFinalRecalcButNoFinalRun()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto
            {
                RunId = 888,
                RelativeYearValue = 2024,
            };

            AddRunToDb(RunClassification.Initial, requestId: 10, isComplete: true);

            await Task.Delay(3, TestContext.CancellationToken); // ensure different CreatedAt timestamps
            AddRunToDb(RunClassification.None, requestId: request.RunId, isComplete: false);

            // Act
            var result = await service.GetAvailableClassifications(request, TestContext.CancellationToken);

            // Assert
            result.ShouldBe([RunClassification.Test, RunClassification.Recalculation]);
        }

        [TestMethod]
        public async Task ReturnsInterimTest_WhenHasFinalRun()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto
            {
                RunId = 777,
                RelativeYearValue = 2024,
            };

            AddRunToDb(RunClassification.Initial, requestId: 10, isComplete: true);

            await Task.Delay(3, TestContext.CancellationToken); // ensure different CreatedAt timestamps
            AddRunToDb(RunClassification.None, requestId: request.RunId, isComplete: false);

            // Act
            var result = await service.GetAvailableClassifications(request, TestContext.CancellationToken);

            // Assert
            result.ShouldBe([RunClassification.Test, RunClassification.Recalculation]);
        }

        /// <summary>
        /// Helper method to add a CalculatorRun to the database.
        /// </summary>
        /// <param name="classification">Classification enum value.</param>
        /// <param name="requestId">Run Id.</param>
        /// <param name="isComplete">If run is completed.</param>
        private void AddRunToDb(RunClassification classification, int requestId, bool isComplete)
        {
            var currentTime = DateTime.UtcNow;
            string userName = "TestUser";

            var run = new CalculatorRun
            {
                Id = requestId,
                Classification = classification,
                CalculationRunStatus = CalculationRunStatus.Completed,
                BillingRunStatus = BillingRunStatus.Completed,
                IsBillingFileShared = true,
                BillingFileSharedAt = currentTime.AddMicroseconds(2), // ensure it's after CreatedAt
                BillingFileSharedBy = "Test user",
                Name = "Test",
                RelativeYear = new RelativeYear(2024),
                CreatedBy = userName,
                CreatedAt = currentTime,
            };

            dbContext.CalculatorRuns.Add(run);

            if (isComplete)
            {
                run.IsBillingFileShared = true;

                dbContext.CalculatorRunBillingFileMetadata.Add(new CalculatorRunBillingFileMetadata
                {
                    CalculatorRunId = requestId,
                    BillingJsonFileName = "ignored",
                    BillingCsvFileName = "ignored",
                    BillingFileCreatedBy = userName,
                    BillingFileCreatedDate = currentTime.AddMicroseconds(1)
                });
            }

            dbContext.SaveChanges();
        }
    }
}
