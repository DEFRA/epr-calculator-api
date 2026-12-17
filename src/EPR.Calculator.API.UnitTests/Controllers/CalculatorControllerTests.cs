using System.Security.Claims;
using System.Security.Principal;
using EPR.Calculator.API.BackgroundService;
using EPR.Calculator.API.Controllers;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Dtos;
using EPR.Calculator.API.Enums;
using EPR.Calculator.API.Services;
using EPR.Calculator.API.Validators;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Diagnostics;

namespace EPR.Calculator.API.UnitTests.Controllers
{
    [TestClass]
    public class CalculatorControllerTests : BaseControllerTest
    {
        [TestInitialize]
        public void Setup()
        {
            CalculatorController.ControllerContext = CreateAuthenticatedControllerContext();
        }

        [TestMethod]
        public async Task Create_Returns_Accepted_When_Data_Is_Valid()
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            AddDefaultParameterSettings(relativeYear);
            AddLapcapData(relativeYear);

            var request = new CreateCalculatorRunDto
            {
                CalculatorRunName = "Test calculator run",
                RelativeYear = relativeYear,
            };

            // Act
            var result = await CalculatorController.Create(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status202Accepted);
        }

        [TestMethod]
        public async Task Create_Returns_FailedDependency_When_DefaultParameterSettings_And_LapcapData_Missing()
        {
            // Arrange - relative year 2024 has no default parameter settings or lapcap data seeded.
            var request = new CreateCalculatorRunDto
            {
                CalculatorRunName = "Test calculator run",
                RelativeYear = new RelativeYear(2024),
            };

            // Act
            var result = await CalculatorController.Create(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status424FailedDependency);
            result.Value.ShouldBe(string.Format(CommonResources.DataNotAvaialbleForRelativeYear, 2024));
        }

        [TestMethod]
        public async Task Create_Returns_FailedDependency_When_DefaultParameterSettings_Missing()
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            AddLapcapData(relativeYear);

            var request = new CreateCalculatorRunDto
            {
                CalculatorRunName = "Test calculator run",
                RelativeYear = relativeYear,
            };

            // Act
            var result = await CalculatorController.Create(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status424FailedDependency);
            result.Value.ShouldBe(string.Format(CommonResources.DefaultParameterNotAvailable, 2024));
        }

        [TestMethod]
        public async Task Create_Returns_FailedDependency_When_LapcapData_Missing()
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            AddDefaultParameterSettings(relativeYear);

            var request = new CreateCalculatorRunDto
            {
                CalculatorRunName = "Test calculator run",
                RelativeYear = relativeYear,
            };

            // Act
            var result = await CalculatorController.Create(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status424FailedDependency);
            result.Value.ShouldBe(string.Format(CommonResources.LapcapDataNotAvailable, 2024));
        }

        [TestMethod]
        public async Task Create_Returns_BadRequest_When_RelativeYear_Invalid()
        {
            // Arrange
            var request = new CreateCalculatorRunDto
            {
                CalculatorRunName = "Test calculator run",
                RelativeYear = new RelativeYear(-1),
            };

            // Act
            var result = await CalculatorController.Create(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status400BadRequest);
        }

        [TestMethod]
        [DataRow(CalculationRunStatus.None)] // Queued, but not yet started by the background service
        [DataRow(CalculationRunStatus.Started)]
        public async Task Create_Returns_UnprocessableEntity_When_AnotherRun_Is_Already_Running(CalculationRunStatus calculationRunStatus)
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            AddDefaultParameterSettings(relativeYear);
            AddLapcapData(relativeYear);

            DbContext.CalculatorRuns.Add(new CalculatorRun
            {
                Name = "Run In Progress",
                RelativeYear = relativeYear,
                CreatedBy = "Test user",
                CreatedAt = DateTime.UtcNow,
                Classification = RunClassification.None,
                CalculationRunStatus = calculationRunStatus,
                BillingRunStatus = BillingRunStatus.None,
            });
            DbContext.SaveChanges();

            var request = new CreateCalculatorRunDto
            {
                CalculatorRunName = "Test calculator run",
                RelativeYear = relativeYear,
            };

            // Act
            var result = await CalculatorController.Create(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status422UnprocessableEntity);
            var message = result.Value?.GetType().GetProperty("Message")?.GetValue(result.Value) as string;
            message.ShouldBe(CommonResources.CalculationAlreadyRunning);
        }

        [TestMethod]
        public async Task Create_Returns_BadRequest_When_Name_Already_Exists()
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            AddDefaultParameterSettings(relativeYear);
            AddLapcapData(relativeYear);
            AddCompletedRun("Existing run", relativeYear);

            var request = new CreateCalculatorRunDto
            {
                CalculatorRunName = "Existing run",
                RelativeYear = relativeYear,
            };

            // Act
            var result = await CalculatorController.Create(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status400BadRequest);
            result.Value.ShouldBe(string.Format(CommonResources.CalculatorRunNameExists, "Existing run"));
        }

        [TestMethod]
        [DataRow("Q1x2", "Q1_2")]   // _ would match any one character
        [DataRow("Q1 2026", "Q1%")] // % would match anything
        public async Task Create_Returns_Accepted_When_Name_Only_Matches_An_Existing_Name_As_A_Like_Pattern(string existingName, string requestedName)
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            AddDefaultParameterSettings(relativeYear);
            AddLapcapData(relativeYear);
            AddCompletedRun(existingName, relativeYear);

            var request = new CreateCalculatorRunDto
            {
                CalculatorRunName = requestedName,
                RelativeYear = relativeYear,
            };

            // Act
            var result = await CalculatorController.Create(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status202Accepted);
        }

        [TestMethod]
        [DataRow("Requested run")] // A double click
        [DataRow("Another run")]   // Another user
        public async Task Create_Returns_UnprocessableEntity_And_Queues_Nothing_When_A_Concurrent_Request_Creates_A_Run_First(string concurrentRunName)
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            AddDefaultParameterSettings(relativeYear);
            AddLapcapData(relativeYear);

            var queue = new Mock<IBackgroundTaskQueue>();
            var controller = CreateCalculatorControllerWithConcurrentRequest(queue, NewRun(concurrentRunName, relativeYear, CalculationRunStatus.None));

            // Act
            var result = await controller.Create(new CreateCalculatorRunDto { CalculatorRunName = "Requested run", RelativeYear = relativeYear }) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status422UnprocessableEntity);
            var message = result.Value?.GetType().GetProperty("Message")?.GetValue(result.Value) as string;
            message.ShouldBe(CommonResources.CalculationAlreadyRunning);
            queue.Verify(q => q.QueueAsync(It.IsAny<BackgroundServiceMessage>(), It.IsAny<CancellationToken>()), Times.Never);
        }

        [TestMethod]
        public async Task Create_Returns_BadRequest_And_Queues_Nothing_When_A_Concurrent_Request_Takes_The_Name()
        {
            // Arrange - the concurrent run has already finished, so only the name conflicts
            var relativeYear = new RelativeYear(2024);
            AddDefaultParameterSettings(relativeYear);
            AddLapcapData(relativeYear);

            var queue = new Mock<IBackgroundTaskQueue>();
            var controller = CreateCalculatorControllerWithConcurrentRequest(queue, NewRun("Requested run", relativeYear, CalculationRunStatus.Completed));

            // Act
            var result = await controller.Create(new CreateCalculatorRunDto { CalculatorRunName = "Requested run", RelativeYear = relativeYear }) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status400BadRequest);
            result.Value.ShouldBe(string.Format(CommonResources.CalculatorRunNameExists, "Requested run"));
            queue.Verify(q => q.QueueAsync(It.IsAny<BackgroundServiceMessage>(), It.IsAny<CancellationToken>()), Times.Never);
        }

        [TestMethod]
        public async Task Create_Rethrows_When_Save_Fails_For_Another_Reason()
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            AddDefaultParameterSettings(relativeYear);
            AddLapcapData(relativeYear);

            var queue = new Mock<IBackgroundTaskQueue>();
            var controller = CreateCalculatorControllerWithConcurrentRequest(queue, concurrentRun: null);

            // Act & Assert
            await Should.ThrowAsync<DbUpdateException>(() =>
                controller.Create(new CreateCalculatorRunDto { CalculatorRunName = "Requested run", RelativeYear = relativeYear }));
            queue.Verify(q => q.QueueAsync(It.IsAny<BackgroundServiceMessage>(), It.IsAny<CancellationToken>()), Times.Never);
        }

        [TestMethod]
        public async Task GetCalculatorRuns_Returns_Ok_With_Matching_Runs_When_RelativeYear_Matches()
        {
            // Act
            var result = await CalculatorController.GetCalculatorRuns(new CalculatorRunsQueryDto { RelativeYear = new RelativeYear(2024) }, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status200OK);
            var runs = (result.Value as CalculatorRunsPageDto)?.Records;
            runs.ShouldNotBeNull();
            runs.ShouldNotBeEmpty();
        }

        [TestMethod]
        public async Task GetCalculatorRuns_Returns_Ok_With_Empty_List_When_RelativeYear_Does_Not_Match()
        {
            // Act
            var result = await CalculatorController.GetCalculatorRuns(new CalculatorRunsQueryDto { RelativeYear = new RelativeYear(2022) }, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status200OK);
            var runs = (result.Value as CalculatorRunsPageDto)?.Records;
            runs.ShouldNotBeNull();
            runs.ShouldBeEmpty();
        }

        [TestMethod]
        public async Task GetCalculatorRuns_Returns_Ok_With_Matching_Runs_When_Full_Name_Matches()
        {
            // Act
            var result = await CalculatorController.GetCalculatorRuns(new CalculatorRunsQueryDto { RunName = "Test Run 1" }, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status200OK);
            var runs = (result.Value as CalculatorRunsPageDto)?.Records;
            runs.ShouldNotBeNull();
            runs.Count.ShouldBe(1);
        }

        [TestMethod]
        public async Task GetCalculatorRuns_Returns_Ok_With_Matching_Runs_When_Full_Name_Matches_Case_Insenstive()
        {
            // Act
            var result = await CalculatorController.GetCalculatorRuns(new CalculatorRunsQueryDto { RunName = "TEST RUN 1" }, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status200OK);
            var runs = (result.Value as CalculatorRunsPageDto)?.Records;
            runs.ShouldNotBeNull();
            runs.Count.ShouldBe(1);
        }

        [TestMethod]
        public async Task GetCalculatorRuns_Returns_Ok_With_Matching_Runs_When_Partial_Name_Matches()
        {
            // Act
            var result = await CalculatorController.GetCalculatorRuns(new CalculatorRunsQueryDto { RunName = "%Run%" }, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status200OK);
            var runs = (result.Value as CalculatorRunsPageDto)?.Records;
            runs.ShouldNotBeNull();
            runs.Count.ShouldBe(2);
        }

        [TestMethod]
        public async Task GetCalculatorRuns_Returns_Ok_With_Empty_List_When_Name_Does_Not_Match()
        {
            // Act
            var result = await CalculatorController.GetCalculatorRuns(new CalculatorRunsQueryDto { RunName = "some bad name" }, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status200OK);
            var runs = (result.Value as CalculatorRunsPageDto)?.Records;
            runs.ShouldNotBeNull();
            runs.ShouldBeEmpty();
        }

        [TestMethod]
        public async Task GetCalculatorRuns_LeavesOutDeletedRunsUnlessAskedFor()
        {
            // Act
            var withoutDeleted = await GetRunsPage(new CalculatorRunsQueryDto { RunName = "Test Calculated Result" });
            var withDeleted = await GetRunsPage(new CalculatorRunsQueryDto { RunName = "Test Calculated Result", IncludeDeleted = true });

            // Assert
            withoutDeleted.TotalRecords.ShouldBe(1);
            withoutDeleted.Records.ShouldAllBe(r => r.RunClassification != RunClassification.Deleted);
            withDeleted.TotalRecords.ShouldBe(2);
        }

        [TestMethod]
        public async Task GetCalculatorRuns_ByDefault_ReturnsTheFirstPageNewestFirst()
        {
            // Arrange
            AddRuns(12);

            // Act
            var page = await GetRunsPage(new CalculatorRunsQueryDto { RelativeYear = new RelativeYear(2025) });

            // Assert
            page.TotalRecords.ShouldBe(12);
            page.PageNumber.ShouldBe(1);
            page.PageSize.ShouldBe(10);
            page.Records.Select(r => r.RunName).ShouldBe(Enumerable.Range(2, 10).Reverse().Select(i => $"Paging run {i}"));
        }

        [TestMethod]
        public async Task GetCalculatorRuns_WhenOldestFirst_ReturnsTheRequestedPageOldestFirst()
        {
            // Arrange
            AddRuns(12);

            // Act
            var page = await GetRunsPage(new CalculatorRunsQueryDto
            {
                RelativeYear = new RelativeYear(2025),
                PageNumber = 3,
                PageSize = 5,
                Sort = CalculatorRunsSort.Oldest
            });

            // Assert
            page.TotalRecords.ShouldBe(12);
            page.Records.Select(r => r.RunName).ShouldBe(["Paging run 10", "Paging run 11"]);
        }

        [TestMethod]
        public async Task GetCalculatorRuns_WhenRunsShareACreatedTime_OrdersThemById()
        {
            // Arrange
            var createdAt = new DateTime(2025, 5, 1, 9, 0, 0, DateTimeKind.Utc);
            var first = AddRun("Same time 1", createdAt);
            var second = AddRun("Same time 2", createdAt);

            // Act
            var newest = await GetRunsPage(new CalculatorRunsQueryDto { RelativeYear = new RelativeYear(2025) });
            var oldest = await GetRunsPage(new CalculatorRunsQueryDto { RelativeYear = new RelativeYear(2025), Sort = CalculatorRunsSort.Oldest });

            // Assert
            newest.Records.Select(r => r.RunId).ShouldBe([second.Id, first.Id]);
            oldest.Records.Select(r => r.RunId).ShouldBe([first.Id, second.Id]);
        }

        [TestMethod]
        public async Task GetCalculatorRuns_WhenPageIsPastTheEnd_ReturnsNoRecordsAndTheTotal()
        {
            // Arrange
            AddRuns(3);

            // Act
            var page = await GetRunsPage(new CalculatorRunsQueryDto { RelativeYear = new RelativeYear(2025), PageNumber = 2 });

            // Assert
            page.TotalRecords.ShouldBe(3);
            page.Records.ShouldBeEmpty();
        }

        [TestMethod]
        [DataRow(0, 10)]
        [DataRow(1, 0)]
        [DataRow(1, CalculatorRunsQueryDto.MaxPageSize + 1)]
        [DataRow(int.MaxValue / CalculatorRunsQueryDto.MaxPageSize + 1, 10)]
        public void CalculatorRunsQueryDto_WhenPageOrPageSizeIsOutOfRange_IsInvalid(int page, int pageSize)
        {
            // Arrange
            var query = new CalculatorRunsQueryDto { PageNumber = page, PageSize = pageSize };

            // Act
            var isValid = System.ComponentModel.DataAnnotations.Validator.TryValidateObject(
                query, new System.ComponentModel.DataAnnotations.ValidationContext(query), null, validateAllProperties: true);

            // Assert
            isValid.ShouldBeFalse();
        }

        private async Task<CalculatorRunsPageDto> GetRunsPage(CalculatorRunsQueryDto query)
        {
            var result = await CalculatorController.GetCalculatorRuns(query, CancellationToken.None) as OkObjectResult;
            result.ShouldNotBeNull();
            return result.Value.ShouldBeOfType<CalculatorRunsPageDto>();
        }

        private void AddRuns(int count)
        {
            for (var i = 0; i < count; i++)
                AddRun($"Paging run {i}", new DateTime(2025, 5, 1, 9, 0, 0, DateTimeKind.Utc).AddHours(i));
        }

        private CalculatorRun AddRun(string name, DateTime createdAt)
        {
            var run = new CalculatorRun
            {
                Name = name,
                Classification = RunClassification.Initial,
                RelativeYear = new RelativeYear(2025),
                CreatedAt = createdAt,
                CreatedBy = "Test user",
            };
            DbContext.CalculatorRuns.Add(run);
            DbContext.SaveChanges();
            return run;
        }

        [TestMethod]
        public async Task GetCalculatorRun_Returns_Ok_When_Found_By_Id()
        {
            // Arrange
            var run = new CalculatorRun
            {
                Name = "Run Found By Id",
                Classification = RunClassification.None,
                RelativeYear = new RelativeYear(2024),
                CreatedAt = DateTime.UtcNow,
                CreatedBy = "Test user",
                CalculationRunStatus = CalculationRunStatus.Errored,
            };
            DbContext.CalculatorRuns.Add(run);
            DbContext.SaveChanges();

            // Act
            var result = await CalculatorController.GetCalculatorRun(run.Id, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            var runDto = result.Value as CalculatorRunDto;
            runDto.ShouldNotBeNull();
            runDto.RunId.ShouldBe(run.Id);
            runDto.RunClassification.ShouldBe(RunClassification.None);
            runDto.RunStatus.ShouldBe(RunStatus.CalculationFailed);
            runDto.UpdatedAt.ShouldBeNull();
            runDto.UpdatedBy.ShouldBeNull();
        }



        [TestMethod]
        public async Task GetCalculatorRun_Returns_Ok_With_BillingFile_Details_When_Present()
        {
            // Arrange
            var run = new CalculatorRun
            {
                Name = "Run With Billing File",
                Classification = RunClassification.Initial,
                CalculationRunStatus = CalculationRunStatus.Completed,
                BillingRunStatus = BillingRunStatus.Completed,
                IsBillingFileShared = true,
                BillingFileSharedAt = DateTime.UtcNow,
                BillingFileSharedBy = "Test user",
                RelativeYear = new RelativeYear(2024),
                CreatedAt = DateTime.UtcNow,
                CreatedBy = "Test user",
            };
            DbContext.CalculatorRuns.Add(run);
            DbContext.SaveChanges();

            DbContext.CalculatorRunBillingFileMetadata.Add(new CalculatorRunBillingFileMetadata
            {
                BillingCsvFileName = "test.csv",
                BillingJsonFileName = "test.json",
                BillingFileCreatedBy = "Test user",
                BillingFileCreatedDate = DateTime.UtcNow,
                CalculatorRunId = run.Id,
            });
            DbContext.SaveChanges();

            // Act
            var result = await CalculatorController.GetCalculatorRun(run.Id, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            var runDto = result.Value as CalculatorRunDto;
            runDto.ShouldNotBeNull();
            runDto.RunClassification.ShouldBe(RunClassification.Initial);
            runDto.BillingFile?.IsShared.ShouldBe(true);
            runDto.BillingFile.ShouldNotBeNull();
            runDto.BillingFile.CsvFileName.ShouldBe("test.csv");
            runDto.BillingFile.JsonFileName.ShouldBe("test.json");
        }

        [TestMethod]
        public async Task GetCalculatorRun_Returns_NotFound_When_Not_Found_By_Id()
        {
            // Act
            var result = await CalculatorController.GetCalculatorRun(999999, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status404NotFound);
            result.Value.ShouldBe(string.Format(CommonResources.UnableToFindRun, 999999));
        }

        [TestMethod]
        public async Task RelativeYears_Returns_Ok_With_Available_Years()
        {
            // Act
            var result = await CalculatorController.RelativeYears() as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            var years = result.Value as IReadOnlyCollection<RelativeYear>;
            years.ShouldNotBeNull();
            years.ShouldContain(new RelativeYear(2024));
        }

        [TestMethod]
        public async Task ClassificationByRelativeYear_Returns_Options_For_Valid_RelativeYear()
        {
            // Arrange
            var relativeYear = new RelativeYear(2024);
            var request = new CalcRelativeYearRequestDto { RunId = Random.Shared.Next(), RelativeYearValue = relativeYear.Value };

            ImmutableHashSet<RunClassification> expectedClassifications =
            [
                RunClassification.Initial,
                RunClassification.Test
            ];

            var mockValidator = new Mock<ICalcRelativeYearRequestDtoDataValidator>();
            mockValidator
                .Setup(v => v.Validate(request, It.IsAny<CancellationToken>()))
                .ReturnsAsync(new ValidationResultDto<ErrorDto> { IsInvalid = false });

            var mockAvailableClassificationsService = new Mock<IAvailableClassificationsService>();
            mockAvailableClassificationsService
                .Setup(s => s.GetAvailableClassifications(request, It.IsAny<CancellationToken>()))
                .ReturnsAsync([..expectedClassifications]);

            var controller = CreateCalculatorController(
                validator: mockValidator.Object,
                availableClassificationsService: mockAvailableClassificationsService.Object);

            // Act
            var result = await controller.ClassificationByRelativeYear(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status200OK);
            var response = result.Value as RelativeYearClassificationResponseDto;
            response.ShouldNotBeNull();
            response.RelativeYear.ShouldBe(relativeYear);
            response.Classifications.ShouldBe(expectedClassifications);
        }

        [TestMethod]
        public async Task ClassificationByRelativeYear_Returns_BadRequest_When_Validation_Fails()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto { RunId = Random.Shared.Next(), RelativeYearValue = 2025 };

            var mockValidator = new Mock<ICalcRelativeYearRequestDtoDataValidator>();
            mockValidator
                .Setup(v => v.Validate(request, It.IsAny<CancellationToken>()))
                .ReturnsAsync(new ValidationResultDto<ErrorDto>
                {
                    IsInvalid = true,
                    Errors = new List<ErrorDto> { new() { Message = "Invalid relative year format." } },
                });

            var controller = CreateCalculatorController(validator: mockValidator.Object);

            // Act
            var result = await controller.ClassificationByRelativeYear(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status400BadRequest);
            var errors = result.Value as List<ErrorDto>;
            errors.ShouldNotBeNull();
            errors[0].Message.ShouldBe("Invalid relative year format.");
        }

        [TestMethod]
        public async Task ClassificationByRelativeYear_Returns_NotFound_When_No_Classifications()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto { RunId = Random.Shared.Next(), RelativeYearValue = 2024 };

            var mockValidator = new Mock<ICalcRelativeYearRequestDtoDataValidator>();
            mockValidator
                .Setup(v => v.Validate(request, It.IsAny<CancellationToken>()))
                .ReturnsAsync(new ValidationResultDto<ErrorDto> { IsInvalid = false });

            var mockAvailableClassificationsService = new Mock<IAvailableClassificationsService>();
            mockAvailableClassificationsService
                .Setup(s => s.GetAvailableClassifications(request, It.IsAny<CancellationToken>()))
                .ReturnsAsync([]);

            var controller = CreateCalculatorController(
                validator: mockValidator.Object,
                availableClassificationsService: mockAvailableClassificationsService.Object);

            // Act
            var result = await controller.ClassificationByRelativeYear(request) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status404NotFound);
            result.Value.ShouldBe(CommonResources.NoClassificationsFound);
        }

        [TestMethod]
        public async Task ClassificationByRelativeYear_Throws_When_Validator_Throws()
        {
            // Arrange
            var request = new CalcRelativeYearRequestDto { RunId = Random.Shared.Next(), RelativeYearValue = 2024 };

            var mockValidator = new Mock<ICalcRelativeYearRequestDtoDataValidator>();
            mockValidator
                .Setup(v => v.Validate(request, It.IsAny<CancellationToken>()))
                .Throws(new Exception());

            var controller = CreateCalculatorController(validator: mockValidator.Object);

            // Act & Assert
            await Should.ThrowAsync<Exception>(async () => await controller.ClassificationByRelativeYear(request));
        }

        [TestMethod]
        public async Task DeleteCalculatorRun_Returns_NoContent_When_Run_Does_Not_Exist()
        {
            // Arrange
            var mockRunStatusValidator = new Mock<IRunClassificationValidator>();
            var controller = CreateCalculatorController(runStatusValidator: mockRunStatusValidator.Object);

            // Act
            var result = await controller.DeleteCalculatorRun(999, CancellationToken.None) as NoContentResult;

            // Assert
            result.ShouldNotBeNull();
            mockRunStatusValidator.Verify(
                v => v.ValidateAsync(It.IsAny<CalculatorRun>(), It.IsAny<RunClassification>(), It.IsAny<CancellationToken>()),
                Times.Never);
        }

        [TestMethod]
        public async Task DeleteCalculatorRun_Returns_NoContent_When_Run_Already_Deleted()
        {
            // Arrange
            var run = AddCalculatorRun(RunClassification.Deleted);

            var mockRunStatusValidator = new Mock<IRunClassificationValidator>();
            var controller = CreateCalculatorController(runStatusValidator: mockRunStatusValidator.Object);

            // Act
            var result = await controller.DeleteCalculatorRun(run.Id, CancellationToken.None) as NoContentResult;

            // Assert
            result.ShouldNotBeNull();
            mockRunStatusValidator.Verify(
                v => v.ValidateAsync(It.IsAny<CalculatorRun>(), It.IsAny<RunClassification>(), It.IsAny<CancellationToken>()),
                Times.Never);
        }

        [TestMethod]
        public async Task DeleteCalculatorRun_Returns_UnprocessableEntity_When_Run_Status_Validation_Fails()
        {
            // Arrange
            var run = AddCalculatorRun(RunClassification.None);

            var mockRunStatusValidator = new Mock<IRunClassificationValidator>();
            mockRunStatusValidator
                .Setup(v => v.ValidateAsync(It.IsAny<CalculatorRun>(), It.IsAny<RunClassification>(), It.IsAny<CancellationToken>()))
                .ReturnsAsync(new GenericValidationResultDto
                {
                    Errors = new List<string> { "Run cannot be deleted." },
                });

            var controller = CreateCalculatorController(runStatusValidator: mockRunStatusValidator.Object);

            // Act
            var result = await controller.DeleteCalculatorRun(run.Id, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status422UnprocessableEntity);
            var errors = result.Value as List<string>;
            errors.ShouldNotBeNull();
            errors[0].ShouldBe("Run cannot be deleted.");
            DbContext.CalculatorRuns.Single(r => r.Id == run.Id)
                .Classification.ShouldBe(RunClassification.None);
        }

        [TestMethod]
        public async Task DeleteCalculatorRun_Returns_UnprocessableEntity_When_Designated_Runs_Validation_Fails()
        {
            // Arrange
            var run = AddCalculatorRun(RunClassification.None);

            var mockRunStatusValidator = new Mock<IRunClassificationValidator>();
            mockRunStatusValidator
                .Setup(v => v.ValidateAsync(It.IsAny<CalculatorRun>(), It.IsAny<RunClassification>(), It.IsAny<CancellationToken>()))
                .ReturnsAsync(new GenericValidationResultDto{Errors = ["Test"]});

            var controller = CreateCalculatorController(runStatusValidator: mockRunStatusValidator.Object);

            // Act
            var result = await controller.DeleteCalculatorRun(run.Id, CancellationToken.None) as ObjectResult;

            // Assert
            result.ShouldNotBeNull();
            result.StatusCode.ShouldBe(StatusCodes.Status422UnprocessableEntity);
            var errors = result.Value as List<string>;
            errors.ShouldNotBeNull();
            errors[0].ShouldBe("Test");
            DbContext.CalculatorRuns.Single(r => r.Id == run.Id)
                .Classification.ShouldBe(RunClassification.None);
        }

        [TestMethod]
        public async Task DeleteCalculatorRun_Marks_Run_As_Deleted_When_Validation_Passes()
        {
            // Arrange
            var run = AddCalculatorRun(RunClassification.None);
            var designatedRuns = new List<CalculatorRunDto>();

            var mockRunStatusValidator = new Mock<IRunClassificationValidator>();
            mockRunStatusValidator
                .Setup(v => v.ValidateAsync(
                    It.Is<CalculatorRun>(r => r.Id == run.Id),
                    It.Is<RunClassification>(x => x == RunClassification.Deleted),
                    It.IsAny<CancellationToken>()))
                .ReturnsAsync(new GenericValidationResultDto());

            var controller = CreateCalculatorController(runStatusValidator: mockRunStatusValidator.Object);

            // Act
            var result = await controller.DeleteCalculatorRun(run.Id, CancellationToken.None) as NoContentResult;

            // Assert
            result.ShouldNotBeNull();
            var deletedRun = DbContext.CalculatorRuns.Single(r => r.Id == run.Id);
            deletedRun.Classification.ShouldBe(RunClassification.Deleted);
            deletedRun.UpdatedBy.ShouldBe("TestUser");
            deletedRun.UpdatedAt.ShouldNotBeNull();
        }

        private static ControllerContext CreateAuthenticatedControllerContext(string userName = "TestUser")
        {
            var identity = new GenericIdentity(userName);
            identity.AddClaim(new Claim("name", userName));
            var principal = new ClaimsPrincipal(identity);

            return new ControllerContext { HttpContext = new DefaultHttpContext { User = principal } };
        }

        private CalculatorController CreateCalculatorController(
            ICalcRelativeYearRequestDtoDataValidator? validator = null,
            IAvailableClassificationsService? availableClassificationsService = null,
            IRunClassificationValidator? runStatusValidator = null)
        {
            return new CalculatorController(
                DbContext,
                Mock.Of<IBlobStorageService>(),
                Mock.Of<IBackgroundTaskQueue>(),
                runStatusValidator ?? Mock.Of<IRunClassificationValidator>(),
                validator ?? Mock.Of<ICalcRelativeYearRequestDtoDataValidator>(),
                availableClassificationsService ?? Mock.Of<IAvailableClassificationsService>())
            {
                ControllerContext = CreateAuthenticatedControllerContext(),
            };
        }

        /// <summary>
        ///     A controller whose save of the new run fails as if a concurrent request (e.g. a double click) saved
        ///     <paramref name="concurrentRun" /> first, after this request's checks passed: the run is added, then the save
        ///     throws the <see cref="DbUpdateException" /> the database's unique indexes would.
        /// </summary>
        private CalculatorController CreateCalculatorControllerWithConcurrentRequest(Mock<IBackgroundTaskQueue> queue, CalculatorRun? concurrentRun)
        {
            var options = new DbContextOptionsBuilder<ApplicationDBContext>()
                .UseInMemoryDatabase(databaseName: DatabaseName)
                .ConfigureWarnings(x => x.Ignore(InMemoryEventId.TransactionIgnoredWarning))
                .AddInterceptors(new ConcurrentRequestInterceptor(DbContext, concurrentRun))
                .Options;

            return new CalculatorController(
                new ApplicationDBContext(options),
                Mock.Of<IBlobStorageService>(),
                queue.Object,
                Mock.Of<IRunClassificationValidator>(),
                Mock.Of<ICalcRelativeYearRequestDtoDataValidator>(),
                Mock.Of<IAvailableClassificationsService>())
            {
                ControllerContext = CreateAuthenticatedControllerContext(),
            };
        }

        private static CalculatorRun NewRun(string name, RelativeYear relativeYear, CalculationRunStatus calculationRunStatus) => new()
        {
            Name = name,
            RelativeYear = relativeYear,
            CreatedBy = "Another user",
            CreatedAt = DateTime.UtcNow,
            Classification = RunClassification.None,
            CalculationRunStatus = calculationRunStatus,
            BillingRunStatus = BillingRunStatus.None,
        };

        private CalculatorRun AddCalculatorRun(RunClassification classification)
        {
            var run = new CalculatorRun
            {
                Name = "Test run to delete",
                RelativeYear = new RelativeYear(2024),
                CreatedBy = "Test user",
                CreatedAt = DateTime.UtcNow,
                Classification = classification,
            };
            DbContext.CalculatorRuns.Add(run);
            DbContext.SaveChanges();
            return run;
        }

        private void AddDefaultParameterSettings(RelativeYear relativeYear, DateTime? effectiveTo = null)
        {
            DbContext.DefaultParameterSettings.Add(new DefaultParameterSettingMaster
            {
                RelativeYear = relativeYear,
                CreatedBy = "Test user",
                CreatedAt = DateTime.UtcNow,
                EffectiveFrom = DateTime.UtcNow,
                EffectiveTo = effectiveTo,
            });
            DbContext.SaveChanges();
        }

        private void AddCompletedRun(string name, RelativeYear relativeYear)
        {
            DbContext.CalculatorRuns.Add(new CalculatorRun
            {
                Name = name,
                RelativeYear = relativeYear,
                CreatedBy = "Test user",
                CreatedAt = DateTime.UtcNow,
                Classification = RunClassification.Test,
                CalculationRunStatus = CalculationRunStatus.Completed,
                BillingRunStatus = BillingRunStatus.None,
            });
            DbContext.SaveChanges();
        }

        private void AddLapcapData(RelativeYear relativeYear, DateTime? effectiveTo = null)
        {
            DbContext.LapcapDataMaster.Add(new LapcapDataMaster
            {
                RelativeYear = relativeYear,
                CreatedBy = "Test user",
                CreatedAt = DateTime.UtcNow,
                EffectiveFrom = DateTime.UtcNow,
                EffectiveTo = effectiveTo,
            });
            DbContext.SaveChanges();
        }

        private sealed class ConcurrentRequestInterceptor(ApplicationDBContext otherRequest, CalculatorRun? concurrentRun) : SaveChangesInterceptor
        {
            public override ValueTask<InterceptionResult<int>> SavingChangesAsync(
                DbContextEventData eventData,
                InterceptionResult<int> result,
                CancellationToken cancellationToken = default)
            {
                if (concurrentRun is not null)
                {
                    otherRequest.CalculatorRuns.Add(concurrentRun);
                    otherRequest.SaveChanges();
                }

                throw new DbUpdateException("Cannot insert duplicate key row in object 'dbo.calculator_run'.");
            }
        }
    }
}
