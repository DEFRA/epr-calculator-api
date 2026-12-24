using System.Globalization;
using CsvHelper;
using CsvHelper.Configuration;
using EPR.Calculator.API.BackgroundService.Features.BillingRuns;
using EPR.Calculator.API.BackgroundService.Features.BillingRuns.Contexts;
using EPR.Calculator.API.BackgroundService.Features.CalculatorRuns;
using EPR.Calculator.API.BackgroundService.Features.CalculatorRuns.Contexts;
using EPR.Calculator.API.BackgroundService.Telemetry;
using EPR.Calculator.API.Controllers;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Data.Utils;
using EPR.Calculator.API.Dtos;
using EPR.Calculator.Api.DataApi.CommonDataApi.Entities;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging;

namespace EPR.Calculator.API.IntegrationTests;

[TestCategory("IntegrationTests")]
[TestProperty("Category", "IntegrationTest")] // pipeline should use TestCategory not Category
[TestClass]
[DoNotParallelize]
public class CalculatorRunIntegrationTests : BaseIntegrationTest
{
    [TestMethod]
    public async Task IntegrationTest_2025() => await RunTest("test2025", new RelativeYear(2025), "some-user");

    [TestMethod]
    public async Task IntegrationTest_2026() => await RunTest("test2026", new RelativeYear(2026), "some-user");

    private async static Task RunTest(string name, RelativeYear relativeYear, String rundBy)
    {
        await using var db = await Provider
            .CreateScope()
            .ServiceProvider
            .GetRequiredService<IDbContextFactory<ApplicationDBContext>>()
            .CreateDbContextAsync();

        var calculatorRunId = await SeedCalculatorRun(db, name, relativeYear, "TestData/defaultParams.csv", "TestData/lapcap.csv");

        var fakeOrganisationsStream = Provider.GetRequiredService<FakeStreamOrganisationsRequestHandler>();
        fakeOrganisationsStream.Organisations = Organisations($"TestData/{relativeYear}-organisation-data.csv", relativeYear);

        var fakePomsStream = Provider.GetRequiredService<FakeStreamPomsRequestHandler>();
        fakePomsStream.Poms = () => StreamPoms($"TestData/{relativeYear}-pom-data.csv");

        var fakeBlobStorageUploadService = Provider.GetRequiredService<FakeBlobStorageUploadService>();

        var calculatorRunResult = await PerformCalculatorRun(db, calculatorRunId, rundBy);
        {
            var contents      = fakeBlobStorageUploadService.Get(calculatorRunResult.ExportResult.CsvMetadata.FileName);
            var actualLines   = string.Join(Environment.NewLine, contents.Split(Environment.NewLine, StringSplitOptions.None                                   )).Trim().Split(Environment.NewLine);
            var expectedLines = string.Join(Environment.NewLine, await File.ReadAllLinesAsync($"ExpectedData/{relativeYear}-results.csv")).Trim().Split(Environment.NewLine);

            actualLines.Length.ShouldBe(expectedLines.Length, $"Results CSV mismatch: {DisplayFullContents(contents)}");

            var ignoreLines = new List<int> {2, 3, 7, 8, 9}; // Ignore run id and date fields
            AssertLines(actualLines, expectedLines, ignoreLines, "Results CSV", contents);
        }

        await SeedAcceptOrRejectProducers(db, calculatorRunId, rundBy, $"TestData/{relativeYear}-accept-or-reject-producers.csv");

        var billingRunResult = await PerformBillingRun(db, calculatorRunId, rundBy);
        {
            var contents      = fakeBlobStorageUploadService.Get(billingRunResult.ExportResult.CsvMetadata.FileName);
            var actualLines   = string.Join(Environment.NewLine, contents.Split(Environment.NewLine, StringSplitOptions.None                                     )).Trim().Split(Environment.NewLine);
            var expectedLines = string.Join(Environment.NewLine, await File.ReadAllLinesAsync($"ExpectedData/{relativeYear}-billing.csv")).Trim().Split(Environment.NewLine);

            actualLines.Length.ShouldBe(expectedLines.Length, $"Billing CSV mismatch: {DisplayFullContents(contents)}");

            var ignoreLines = new List<int> {2, 3, 7, 8, 9}; // Ignore run id and date fields
            AssertLines(actualLines, expectedLines, ignoreLines, "Billing CSV", contents);
        }
        {   // TODO sort json fields before comparison?
            var contents      = fakeBlobStorageUploadService.Get(billingRunResult.ExportResult.JsonMetadata.BillingJsonFileName!);
            var actualLines   = string.Join(Environment.NewLine, contents.Split(Environment.NewLine, StringSplitOptions.None                                    )).Trim().Split(Environment.NewLine);
            var expectedLines = string.Join(Environment.NewLine, await File.ReadAllLinesAsync($"ExpectedData/{relativeYear}-billing.json")).Trim().Split(Environment.NewLine);

            actualLines.Length.ShouldBe(expectedLines.Length, $"Billing JSON mismatch: {DisplayFullContents(contents)}");

            var ignoreLines = new List<int> {4, 5, 9, 11, 13, 16}; // Ignore run id and date fields
            AssertLines(actualLines, expectedLines, ignoreLines, "Billing JSON", contents);
        }

        await ChangeToUnclassified(db, calculatorRunId, calculatorRunResult, billingRunResult, fakeBlobStorageUploadService);
    }

    private static async Task ChangeToUnclassified(
        ApplicationDBContext db,
        int runId,
        CalculatorRunResult calculatorRunResult,
        BillingRunResult billingRunResult,
        FakeBlobStorageUploadService blobs)
    {
        var result = await CallController<CalculatorNewController, IActionResult>(Provider, c => c.PutCalculatorRunStatus(
            new SetRunClassificationRequest { RunId = runId, Classification = RunClassification.None }));
        result.ShouldBeOfType<StatusCodeResult>().StatusCode.ShouldBe(201);

        db.ChangeTracker.Clear();
        var run = await db.CalculatorRuns.SingleAsync(r => r.Id == runId);
        run.Classification.ShouldBe(RunClassification.None);
        run.BillingRunStatus.ShouldBe(BillingRunStatus.None);

        (await db.ProducerResultFileSuggestedBillingInstruction.CountAsync(x => x.CalculatorRunId == runId)).ShouldBeGreaterThan(0);
        (await db.ProducerResultFileSuggestedBillingInstruction.AnyAsync(x => x.CalculatorRunId == runId
            && (x.BillingInstructionAcceptReject != null || x.ReasonForRejection != null || x.LastModifiedAcceptReject != null))).ShouldBeFalse();

        (await db.CalculatorRunBillingFileMetadata.AnyAsync(m => m.CalculatorRunId == runId)).ShouldBeFalse();
        (await db.CalculatorRunCsvFileMetadata.Where(m => m.CalculatorRunId == runId).Select(m => m.FileName).ToListAsync())
            .ShouldBe([calculatorRunResult.ExportResult.CsvMetadata.FileName]);

        blobs.Exists(calculatorRunResult.ExportResult.CsvMetadata.FileName).ShouldBeTrue();
        blobs.Exists(billingRunResult.ExportResult.CsvMetadata.FileName).ShouldBeFalse();
        blobs.Exists(billingRunResult.ExportResult.JsonMetadata.BillingJsonFileName).ShouldBeFalse();
    }

    private static void AssertLines(string[] actualLines, string[] expectedLines, List<int> ignoreLines, string label, string contents)
    {
        try
        {
            for (var i = 0; i < actualLines.Length; i++)
            {
                if (!ignoreLines.Contains(i + 1)) actualLines[i].ShouldBe(expectedLines[i], $"{label} mismatch at line {i + 1}");
            }
        }
        catch (Exception ex)
        {
            throw new Exception($"{ex.Message}; {DisplayFullContents(contents)}", ex); // Needs to be lazy as dramatically increases test time if added to ShouldBe message
        }
    }

    private static string DisplayFullContents(string contents) =>
        $"Full contents:\n>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>>\n{contents}<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<<";


    private static async Task<CalculatorRunResult> PerformCalculatorRun(ApplicationDBContext dbContext, int runId, string user)
    {
        await using var scope = Provider.CreateAsyncScope();
        var builder   = scope.ServiceProvider.GetRequiredService<ICalculatorRunContextBuilder>();
        var processor = scope.ServiceProvider.GetRequiredService<ICalculatorRunProcessor>();
        var logger    = scope.ServiceProvider.GetRequiredService<ILogger<CalculatorRunIntegrationTests>>();
        var telemetry = scope.ServiceProvider.GetRequiredService<ITelemetry<CalculatorRunIntegrationTests>>();

        var runContext = await builder.Build(runId, user, CancellationToken.None);

        using (logger.BeginRunScope(runContext))
        using (telemetry.BeginRunScope(runContext))
        {
            var runResult = await processor.Process(runContext, CancellationToken.None) as CalculatorRunResult;
            runResult?.Succeeded.ShouldBeTrue();

            var run = await dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == runId);
            run.Classification.ShouldBe(RunClassification.None);
            run.CalculationRunStatus.ShouldBe(CalculationRunStatus.Completed);
            run.BillingRunStatus.ShouldBe(BillingRunStatus.None);
            run.BillingRunStartedAt.ShouldBeNull();
            run.IsBillingFileShared.ShouldBeFalse();

            return runResult!;
        }
    }

    private static async Task<BillingRunResult> PerformBillingRun(ApplicationDBContext dbContext, int runId, string user)
    {
        // Simulates the billing run being started by a user in the FE, which claims the run (Started) before queuing it
        {
            var calcRun = await dbContext.CalculatorRuns.SingleAsync(r => r.Id == runId);
            calcRun.Classification = RunClassification.Initial;
            calcRun.BillingRunStatus = BillingRunStatus.Started;
            calcRun.BillingRunStartedAt = DateTime.UtcNow;
            await dbContext.SaveChangesAsync();
        }

        await using var scope = Provider.CreateAsyncScope();
        var builder   = scope.ServiceProvider.GetRequiredService<IBillingRunContextBuilder>();
        var processor = scope.ServiceProvider.GetRequiredService<IBillingRunProcessor>();
        var logger    = scope.ServiceProvider.GetRequiredService<ILogger<CalculatorRunIntegrationTests>>();
        var telemetry = scope.ServiceProvider.GetRequiredService<ITelemetry<CalculatorRunIntegrationTests>>();

        var runContext = await builder.Build(runId, user, CancellationToken.None);

        using (logger.BeginRunScope(runContext))
        using (telemetry.BeginRunScope(runContext))
        {
            var runResult = await processor.Process(runContext, CancellationToken.None) as BillingRunResult;
            runResult?.Succeeded.ShouldBeTrue();

            var run = await dbContext.CalculatorRuns.AsNoTracking().SingleAsync(r => r.Id == runId);
            run.Classification.ShouldBe(RunClassification.Initial);
            run.CalculationRunStatus.ShouldBe(CalculationRunStatus.Completed);
            run.BillingRunStatus.ShouldBe(BillingRunStatus.Completed);
            run.BillingRunStartedAt.ShouldNotBeNull();
            run.IsBillingFileShared.ShouldBeFalse();

            return runResult!;
        }
    }

    private static CsvReader SlurpCsv(string csvPath) =>
        new(new StreamReader(csvPath), new CsvConfiguration(CultureInfo.InvariantCulture)
        {
            HeaderValidated = null,
            MissingFieldFound = null
        });

    private async static Task<int> SeedCalculatorRun(ApplicationDBContext db, String name, RelativeYear relativeYear, String defaultParamsPath, String lapcapPath)
    {
        var oldDefaultSettings = await db.DefaultParameterSettings
            .Where(x => x.EffectiveTo == null && x.RelativeYear == relativeYear)
            .ToListAsync();

        oldDefaultSettings.ForEach(x => { x.EffectiveTo = DateTime.UtcNow; }); // side effecting db update

        var parameterMaster = new DefaultParameterSettingMaster
        {
            RelativeYear = relativeYear,
            EffectiveFrom = Now,
            EffectiveTo = null
        };

        db.DefaultParameterSettings.Add(parameterMaster);
        await db.SaveChangesAsync();
        db.DefaultParameterSettingDetail.AddRange(DefaultParameterSettingDetails(defaultParamsPath, parameterMaster.Id));
        await db.SaveChangesAsync();

        var oldLapcapSettings = await db.LapcapDataMaster
            .Where(x => x.EffectiveTo == null && x.RelativeYear == relativeYear)
            .ToListAsync();

        oldLapcapSettings.ForEach(x => { x.EffectiveTo = DateTime.UtcNow; }); // side effecting db update

        var lapcap = new LapcapDataMaster
        {
            RelativeYear  = relativeYear,
            EffectiveFrom = Now,
            EffectiveTo   = null
        };
        db.LapcapDataMaster.Add(lapcap);
        await db.SaveChangesAsync();
        var templates = await db.LapcapDataTemplateMaster.ToImmutableListAsync();
        db.LapcapDataDetail.AddRange(LapcapDataDetails(lapcapPath, lapcap, templates));
        await db.SaveChangesAsync();

        var run = new CalculatorRun
        {
            Name                            = name,
            RelativeYear                    = relativeYear,
            Classification                  = RunClassification.None,
            CalculationRunStatus            = CalculationRunStatus.None,
            BillingRunStatus                = BillingRunStatus.None,
            CreatedBy                       = "some-user",
            CreatedAt                       = Now,
            DefaultParameterSettingMasterId = parameterMaster.Id,
            LapcapDataMasterId              = lapcap.Id
        };
        db.CalculatorRuns.Add(run);
        await db.SaveChangesAsync();

        return run.Id;
    }

    private static async Task SeedAcceptOrRejectProducers(ApplicationDBContext db, int calculatorRunId, string modifiedBy, string csvPath)
    {
        var csvRows     = SlurpCsv(csvPath).GetRecords<dynamic>().ToImmutableList();
        var producerIds = csvRows.Select(x => int.Parse(x.producer_id)).ToHashSet();
        var dbRows      = await db.ProducerResultFileSuggestedBillingInstruction
                            .Where(x => x.CalculatorRunId == calculatorRunId && producerIds.Contains(x.ProducerId))
                            .ToListAsync();

        foreach (var dbRow in dbRows)
        {
            var csvRow = csvRows.Single(x => int.Parse(x.producer_id) == dbRow.ProducerId);

            dbRow.BillingInstructionAcceptReject = csvRow.billing_status;
            dbRow.ReasonForRejection             = csvRow.rejected_reason == "NULL" ? null : csvRow.rejected_reason;
            dbRow.LastModifiedAcceptReject       = Now;
            dbRow.LastModifiedAcceptRejectBy     = modifiedBy;
        }

        await db.SaveChangesAsync();
    }
}
