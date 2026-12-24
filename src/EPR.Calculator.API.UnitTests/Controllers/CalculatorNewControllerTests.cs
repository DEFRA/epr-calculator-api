using System.Net;
using System.Security.Claims;
using System.Security.Principal;
using EPR.Calculator.API.Controllers;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Services;
using EPR.Calculator.API.Validators;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Infrastructure;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.Logging;

namespace EPR.Calculator.API.UnitTests.Controllers
{
    [TestClass]
    public class CalculatorNewControllerTests
    {
        private const int CalculatorRunId = 1;

        private Mock<IBillingFileService> mockBillingFileService = null!;
        private ApplicationDBContext context = null!;
        private CalculatorNewController controller = null!;

        [TestInitialize]
        public void Setup()
        {
            var dbContextOptions = new DbContextOptionsBuilder<ApplicationDBContext>()
                .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
                .ConfigureWarnings(x => x.Ignore(InMemoryEventId.TransactionIgnoredWarning))
                .Options;
            context = new ApplicationDBContext(dbContextOptions);
            context.Database.EnsureCreated();

            mockBillingFileService = new Mock<IBillingFileService>();
            mockBillingFileService
                .Setup(x => x.TryMarkBillingFileSharedAsync(CalculatorRunId, It.IsAny<string>(), It.IsAny<DateTime>(), It.IsAny<CancellationToken>()))
                .ReturnsAsync(true);

            controller = new CalculatorNewController(
                context,
                Mock.Of<IRunClassificationValidator>(),
                mockBillingFileService.Object,
                Mock.Of<IInvoiceDetailsService>(),
                Mock.Of<ILogger<CalculatorNewController>>())
            {
                ControllerContext = CreateAuthenticatedControllerContext(),
            };

            context.CalculatorRuns.Add(new CalculatorRun
            {
                Id = CalculatorRunId,
                Classification = RunClassification.Initial,
                RelativeYear = new RelativeYear(2024),
                Name = "Test calculator run",
            });
            context.SaveChanges();
        }

        [TestCleanup]
        public void CleanUp()
        {
            context.Database.EnsureDeleted();
        }

        [TestMethod]
        public async Task PrepareBillingFileSendToFSS_Returns_Accepted_When_Successful()
        {
            // Arrange
            mockBillingFileService
                .Setup(x => x.MoveBillingJsonFile(CalculatorRunId, It.IsAny<CancellationToken>()))
                .ReturnsAsync(true);
            AddBillingFileMetadata(CalculatorRunId);

            // Act
            var result = await controller.PrepareBillingFileSendToFSS(CalculatorRunId, CancellationToken.None) as StatusCodeResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status202Accepted);
        }

        [TestMethod]
        public async Task PrepareBillingFileSendToFSS_Returns_UnprocessableEntity_When_BillingFile_Outdated()
        {
            // Arrange
            mockBillingFileService
                .Setup(x => x.MoveBillingJsonFile(CalculatorRunId, It.IsAny<CancellationToken>()))
                .ReturnsAsync(true);

            context.ProducerResultFileSuggestedBillingInstruction.Add(new ProducerResultFileSuggestedBillingInstruction
            {
                CalculatorRunId = CalculatorRunId,
                LastModifiedAcceptReject = DateTime.UtcNow.AddDays(1),
                SuggestedBillingInstruction = "ignored",
            });
            AddBillingFileMetadata(CalculatorRunId);

            // Act
            var result = await controller.PrepareBillingFileSendToFSS(CalculatorRunId, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status422UnprocessableEntity);
            result.Value.ShouldBe(CommonResources.BillingFileOutdated);
        }

        [TestMethod]
        public async Task PrepareBillingFileSendToFSS_Returns_UnprocessableEntity_When_Run_Not_Found()
        {
            // Act
            var result = await controller.PrepareBillingFileSendToFSS(-1, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status422UnprocessableEntity);
            result.Value.ShouldBe(string.Format(CommonResources.UnableToFindRun, -1));
        }

        [TestMethod]
        public async Task PrepareBillingFileSendToFSS_Returns_UnprocessableEntity_When_MoveBillingJsonFile_Fails()
        {
            // Arrange
            mockBillingFileService
                .Setup(x => x.MoveBillingJsonFile(CalculatorRunId, It.IsAny<CancellationToken>()))
                .ReturnsAsync(false);
            AddBillingFileMetadata(CalculatorRunId);

            // Act
            var result = await controller.PrepareBillingFileSendToFSS(CalculatorRunId, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status422UnprocessableEntity);
            result.Value.ShouldBe(string.Format(CommonResources.UnableToMoveBillingFile, CalculatorRunId));
        }

        [TestMethod]
        [DataRow(RunClassification.Initial)]
        [DataRow(RunClassification.Recalculation)]
        public async Task PrepareBillingFileSendToFSS_MarksTheBillingFileShared(RunClassification classification)
        {
            // Arrange
            var calculatorRun = context.CalculatorRuns.Single(run => run.Id == CalculatorRunId);
            calculatorRun.Classification = classification;

            mockBillingFileService
                .Setup(x => x.MoveBillingJsonFile(CalculatorRunId, It.IsAny<CancellationToken>()))
                .ReturnsAsync(true);
            AddBillingFileMetadata(CalculatorRunId);

            // Act
            var result = (IStatusCodeActionResult)await controller.PrepareBillingFileSendToFSS(CalculatorRunId, CancellationToken.None);

            // Assert
            result.StatusCode.ShouldBe((int)HttpStatusCode.Accepted);
            mockBillingFileService.Verify(
                x => x.TryMarkBillingFileSharedAsync(CalculatorRunId, "TestUser", It.IsAny<DateTime>(), It.IsAny<CancellationToken>()),
                Times.Once());
        }

        [TestMethod]
        public async Task PrepareBillingFileSendToFSS_Returns_UnprocessableEntity_When_Run_Changed_Since_Checked()
        {
            // Arrange
            mockBillingFileService
                .Setup(x => x.TryMarkBillingFileSharedAsync(CalculatorRunId, It.IsAny<string>(), It.IsAny<DateTime>(), It.IsAny<CancellationToken>()))
                .ReturnsAsync(false);
            AddBillingFileMetadata(CalculatorRunId);

            // Act
            var result = await controller.PrepareBillingFileSendToFSS(CalculatorRunId, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status422UnprocessableEntity);
            result.Value.ShouldBe(string.Format(CommonResources.RunChangedSinceChecked, CalculatorRunId));
            mockBillingFileService.Verify(x => x.MoveBillingJsonFile(It.IsAny<int>(), It.IsAny<CancellationToken>()), Times.Never());
        }

        [TestMethod]
        [DataRow(RunClassification.Unknown)]
        [DataRow(RunClassification.Test)]
        [DataRow(RunClassification.Deleted)]
        public async Task PrepareBillingFileSendToFSS_Returns_UnprocessableEntity_When_Classification_Invalid(RunClassification initialValue)
        {
            // Arrange
            var calculatorRun = context.CalculatorRuns.Single(run => run.Id == CalculatorRunId);
            calculatorRun.Classification = initialValue;
            AddBillingFileMetadata(CalculatorRunId);

            // Act
            var result = (ObjectResult)await controller.PrepareBillingFileSendToFSS(CalculatorRunId, CancellationToken.None);
            var newClassification = context.CalculatorRuns.Single(run => run.Id == CalculatorRunId).Classification;

            // Assert
            result.StatusCode.ShouldBe((int)HttpStatusCode.UnprocessableContent);
            newClassification.ShouldBe(initialValue);
            result.Value.ShouldBe(string.Format(CommonResources.UnableToChangeStatusToCompleted, initialValue));
        }

        private void AddBillingFileMetadata(int calculatorRunId)
        {
            context.CalculatorRunBillingFileMetadata.Add(new CalculatorRunBillingFileMetadata
            {
                BillingCsvFileName = "test.csv",
                BillingJsonFileName = "test.json",
                BillingFileCreatedBy = "Test user",
                BillingFileCreatedDate = DateTime.UtcNow,
                CalculatorRunId = calculatorRunId,
            });
            context.SaveChanges();
        }

        private static ControllerContext CreateAuthenticatedControllerContext()
        {
            var identity = new GenericIdentity("TestUser");
            identity.AddClaim(new Claim("name", "TestUser"));
            var principal = new ClaimsPrincipal(identity);

            return new ControllerContext { HttpContext = new DefaultHttpContext { User = principal } };
        }
    }
}
