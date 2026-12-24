using System.Security.Claims;
using System.Security.Principal;
using EPR.Calculator.API.Controllers;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Dtos;
using EPR.Calculator.API.Services;
using EPR.Calculator.API.Validators;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;
using Microsoft.Extensions.Logging;

namespace EPR.Calculator.API.UnitTests.Controllers
{
    [TestClass]
    public class PutCalculatorRunStatusNewTest
    {
        private readonly Mock<IRunClassificationValidator> mockValidator;
        private readonly Mock<IBillingFileService> mockBillingFileService = new();
        private readonly ApplicationDBContext context;

        private readonly CalculatorNewController calculatorNewControllerUnderTest;

        public PutCalculatorRunStatusNewTest()
        {
            var dbContextOptions = new DbContextOptionsBuilder<ApplicationDBContext>()
                .UseInMemoryDatabase(databaseName: Guid.NewGuid().ToString())
                .ConfigureWarnings(x => x.Ignore(InMemoryEventId.TransactionIgnoredWarning))
                .Options;
            this.context = new ApplicationDBContext(dbContextOptions);
            this.context.Database.EnsureCreated();

            this.mockValidator = new Mock<IRunClassificationValidator>();

            this.mockBillingFileService
                .Setup(x => x.TryChangeClassificationAsync(
                    It.IsAny<int>(), It.IsAny<RunClassification>(), It.IsAny<RunClassification>(), It.IsAny<string>(), It.IsAny<bool>(), It.IsAny<CancellationToken>()))
                .ReturnsAsync(true);

            this.calculatorNewControllerUnderTest = new CalculatorNewController(
                this.context,
                this.mockValidator.Object,
                this.mockBillingFileService.Object,
                Mock.Of<IInvoiceDetailsService>(),
                Mock.Of<ILogger<CalculatorNewController>>());

            this.context.CalculatorRuns.Add(new CalculatorRun
            {
                RelativeYear = new RelativeYear(2024),
                Name = "Name",
                Id = 1,
            });
            this.context.SaveChanges();
        }

        public TestContext TestContext { get; set; }

        [TestCleanup]
        public void CleanUp()
        {
            this.context.Database.EnsureDeleted();
        }

        [TestMethod]
        public void CallingPutCalculatorRunStatusMethod_ShouldReturn201SuccessCode_WhenAllValidationPassed()
        {
            // Act
            var request = new SetRunClassificationRequest
            {
                Classification = RunClassification.Initial,
                RunId = 1,
            };

            var identity = new GenericIdentity("TestUser");
            identity.AddClaim(new Claim("name", "TestUser"));
            var principal = new ClaimsPrincipal(identity);

            var userContext = new DefaultHttpContext()
            {
                User = principal,
            };

            this.calculatorNewControllerUnderTest.ControllerContext = new ControllerContext
            {
                HttpContext = userContext,
            };

            // Setup
            this.mockValidator.Setup(
                x => x.ValidateAsync(
                    It.IsAny<CalculatorRun>(),
                    It.IsAny<RunClassification>(),
                    It.IsAny<CancellationToken>()))
                .ReturnsAsync(new GenericValidationResultDto());

            // Act
            var task = this.calculatorNewControllerUnderTest.PutCalculatorRunStatus(request, CancellationToken.None);
            task.Wait(TestContext.CancellationTokenSource.Token);

            // Assert
            var result = task.Result as StatusCodeResult;
            Assert.IsNotNull(result);
            Assert.AreEqual(201, result.StatusCode);

            this.mockValidator.Verify(
                x => x.ValidateAsync(
                    It.IsAny<CalculatorRun>(),
                    request.Classification,
                    It.IsAny<CancellationToken>()),
                Times.Once());
        }

        [TestMethod]
        public void CallingPutCalculatorRunStatusMethod_ShouldReturn422FailureCode_WhenClassificationRunValidationFailed()
        {
            // Arrange
            var request = new SetRunClassificationRequest
            {
                Classification = RunClassification.Initial,
                RunId = 1,
            };

            var identity = new GenericIdentity("TestUser");
            identity.AddClaim(new Claim("name", "TestUser"));
            var principal = new ClaimsPrincipal(identity);

            var userContext = new DefaultHttpContext()
            {
                User = principal,
            };

            this.calculatorNewControllerUnderTest.ControllerContext = new ControllerContext
            {
                HttpContext = userContext,
            };

            // Setup
            this.mockValidator.Setup(
                x => x.ValidateAsync(
                    It.IsAny<CalculatorRun>(),
                    It.IsAny<RunClassification>(),
                    It.IsAny<CancellationToken>()))
                .ReturnsAsync(new GenericValidationResultDto
                {
                    Errors = [ "Some error" ],
                });

            // Act
            var task = this.calculatorNewControllerUnderTest.PutCalculatorRunStatus(request, CancellationToken.None);
            task.Wait(TestContext.CancellationTokenSource.Token);

            // Assert
            var result = task.Result as ObjectResult;
            Assert.IsNotNull(result);
            Assert.AreEqual(422, result.StatusCode);
            Assert.IsNotNull(result.Value);
            var errors = result.Value as IEnumerable<string>;
            Assert.IsNotNull(errors);
            Assert.AreEqual("Some error", errors.First());

            this.mockValidator.Verify(
                x => x.ValidateAsync(
                    It.IsAny<CalculatorRun>(),
                    request.Classification,
                    It.IsAny<CancellationToken>()),
                Times.Once());
        }

        [TestMethod]
        [DataRow(RunClassification.Initial, RunClassification.None, true)]
        [DataRow(RunClassification.Recalculation, RunClassification.None, true)]
        [DataRow(RunClassification.Initial, RunClassification.Test, true)]
        [DataRow(RunClassification.Recalculation, RunClassification.Test, true)]
        [DataRow(RunClassification.Test, RunClassification.None, true)]
        [DataRow(RunClassification.Test, RunClassification.Initial, true)]
        [DataRow(RunClassification.Test, RunClassification.Recalculation, true)]
        [DataRow(RunClassification.Test, RunClassification.Deleted, false)]
        [DataRow(RunClassification.None, RunClassification.Initial, true)]
        [DataRow(RunClassification.None, RunClassification.Recalculation, true)]
        [DataRow(RunClassification.Initial, RunClassification.Deleted, false)]
        public async Task PutCalculatorRunStatus_ResetsBilling_OnlyForChangesThatCanLeaveDecisionsBehind(
            RunClassification from, RunClassification to, bool resets)
        {
            // Arrange
            var run = this.context.CalculatorRuns.Single(r => r.Id == 1);
            run.Classification = from;
            this.context.SaveChanges();
            this.SetupValidRequest();

            // Act
            var result = await this.calculatorNewControllerUnderTest.PutCalculatorRunStatus(
                new SetRunClassificationRequest { RunId = 1, Classification = to }, CancellationToken.None) as StatusCodeResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(201);
            this.mockBillingFileService.Verify(
                x => x.TryChangeClassificationAsync(1, from, to, "TestUser", resets, It.IsAny<CancellationToken>()),
                Times.Once());
            this.mockBillingFileService.Verify(
                x => x.ResetBillingAsync(1, It.IsAny<CancellationToken>()),
                resets ? Times.Once() : Times.Never());
        }

        [TestMethod]
        public async Task PutCalculatorRunStatus_Returns422_AndResetsNothing_WhenTheRunHasChangedSinceItWasChecked()
        {
            // Arrange
            var run = this.context.CalculatorRuns.Single(r => r.Id == 1);
            run.Classification = RunClassification.Initial;
            this.context.SaveChanges();
            this.SetupValidRequest();
            this.mockBillingFileService
                .Setup(x => x.TryChangeClassificationAsync(
                    It.IsAny<int>(), It.IsAny<RunClassification>(), It.IsAny<RunClassification>(), It.IsAny<string>(), It.IsAny<bool>(), It.IsAny<CancellationToken>()))
                .ReturnsAsync(false);

            // Act
            var result = await this.calculatorNewControllerUnderTest.PutCalculatorRunStatus(
                new SetRunClassificationRequest { RunId = 1, Classification = RunClassification.None }, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(422);
            result.Value.ShouldBe(string.Format(CommonResources.RunChangedSinceChecked, 1));
            this.mockBillingFileService.Verify(x => x.ResetBillingAsync(It.IsAny<int>(), It.IsAny<CancellationToken>()), Times.Never());
            this.mockBillingFileService.Verify(
                x => x.DeleteBillingFilesAsync(It.IsAny<IReadOnlyList<CalculatorRunBillingFileMetadata>>(), It.IsAny<CancellationToken>()), Times.Never());
        }

        [TestMethod]
        public async Task PutCalculatorRunStatus_DeletesTheRemovedBillingFiles()
        {
            // Arrange
            var run = this.context.CalculatorRuns.Single(r => r.Id == 1);
            run.Classification = RunClassification.Initial;
            this.context.SaveChanges();
            this.SetupValidRequest();

            List<CalculatorRunBillingFileMetadata> removed =
            [
                new() { BillingCsvFileName = "1.csv", BillingJsonFileName = "1.json", BillingFileCreatedDate = DateTime.UtcNow, BillingFileCreatedBy = "Test" },
            ];
            this.mockBillingFileService
                .Setup(x => x.ResetBillingAsync(1, It.IsAny<CancellationToken>()))
                .ReturnsAsync(removed);

            // Act
            await this.calculatorNewControllerUnderTest.PutCalculatorRunStatus(
                new SetRunClassificationRequest { RunId = 1, Classification = RunClassification.None }, CancellationToken.None);

            // Assert
            this.mockBillingFileService.Verify(x => x.DeleteBillingFilesAsync(removed, It.IsAny<CancellationToken>()), Times.Once());
        }

        private void SetupValidRequest()
        {
            this.mockValidator
                .Setup(x => x.ValidateAsync(It.IsAny<CalculatorRun>(), It.IsAny<RunClassification>(), It.IsAny<CancellationToken>()))
                .ReturnsAsync(new GenericValidationResultDto());

            this.calculatorNewControllerUnderTest.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext { User = new ClaimsPrincipal(new GenericIdentity("TestUser")) },
            };
        }
    }
}
