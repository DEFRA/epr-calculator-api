using EPR.Calculator.API.BackgroundService.Exporter.CsvExporter;
using EPR.Calculator.API.BackgroundService.Exporter.JsonExporter;
using EPR.Calculator.API.BackgroundService.Features.BillingRuns.Contexts;
using EPR.Calculator.API.BackgroundService.Models;
using EPR.Calculator.API.BackgroundService.Options;
using EPR.Calculator.API.BackgroundService.Services;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;

namespace EPR.Calculator.API.BackgroundService.Features.BillingRuns.Outputs;

public interface IBillingFileGenerator
{
    /// <summary>
    ///     Serializes the calcResult to CSV/JSON billing files and exports them.
    /// </summary>
    Task<BillingFileResult> SerializeAndExport(BillingRunContext runContext, CalcResult calcResult, CancellationToken cancellationToken);
}

public class BillingFileGenerator(
    ApplicationDBContext dbContext,
    IOptions<BlobStorageUploadOptions> blobStorageUploadOptions,
    IBillingFileExporter exporter,
    IBillingFileJsonWriter jsonWriter,
    IStorageUploadService storageUploadService,
    ILogger<BillingFileGenerator> logger)
    : IBillingFileGenerator
{
    [ActivityTrace]
    public async Task<BillingFileResult> SerializeAndExport(BillingRunContext runContext, CalcResult calcResult, CancellationToken cancellationToken)
    {
        var csvMetaData = await HandleCsvFile(runContext, calcResult, cancellationToken);
        logger.LogInformation($"{nameof(HandleCsvFile)} Completed. File: {{Filename}}", csvMetaData.FileName);

        var jsonMetaData = await HandleJsonFile(runContext, calcResult, csvMetaData, cancellationToken);
        logger.LogInformation($"{nameof(HandleJsonFile)} Completed. File: {{Filename}}", jsonMetaData.BillingJsonFileName);

        return new BillingFileResult
        {
            CsvMetadata = csvMetaData,
            JsonMetadata = jsonMetaData
        };
    }

    private async Task<CalculatorRunCsvFileMetadata> HandleCsvFile(
        BillingRunContext runContext,
        CalcResult calcResults,
        CancellationToken ct)
    {
        var csvFilename = await GetAvailableCsvFilename(runContext, ct);
        var csvContent = await exporter.Export(runContext, calcResults);

        var request = new IStorageUploadService.Request
        {
            FileName = csvFilename,
            Content = csvContent,
            ContainerName = blobStorageUploadOptions.Value.BillingFileCsvContainer,
            Overwrite = true
        };

        var csvBlobUri = await storageUploadService.UploadFileContentAsync(request, ct);

        return new CalculatorRunCsvFileMetadata
        {
            BlobUri = csvBlobUri,
            CalculatorRunId = runContext.RunId,
            FileName = csvFilename,
            FileType = CsvFileType.Billing
        };
    }

    /// <summary>
    ///     The billing CSV file name, with a counter appended (_2, _3 etc.) if the run already has a file with that name,
    ///     so an earlier billing file isn't overwritten.
    /// </summary>
    private async Task<string> GetAvailableCsvFilename(BillingRunContext runContext, CancellationToken ct)
    {
        var csvFilename = new CalcResultsAndBillingFileName(runContext.RunId, runContext.RunName, runContext.ProcessingStartedAt.UtcDateTime, true);

        var existingFileNames = await dbContext.CalculatorRunCsvFileMetadata
            .AsNoTracking()
            .Where(m => m.CalculatorRunId == runContext.RunId && m.FileName.StartsWith(csvFilename.Stem))
            .Select(m => m.FileName)
            .ToListAsync(ct);

        return csvFilename.NextAvailable(existingFileNames);
    }

    private async Task<CalculatorRunBillingFileMetadata> HandleJsonFile(
        BillingRunContext runContext,
        CalcResult calcResults,
        CalculatorRunCsvFileMetadata csvMetaData,
        CancellationToken ct)
    {
        var jsonFilename = new CalcResultsAndBillingFileName(runContext.RunId);

        var request = new IStorageUploadService.StreamRequest
        {
            FileName = jsonFilename,
            ContainerName = blobStorageUploadOptions.Value.BillingFileJsonContainer,
            Overwrite = true,
            UseUtf8Bom = false
        };

        await storageUploadService.UploadFileStreamAsync(
            request,
            (stream, token) => jsonWriter.WriteTo(stream, runContext, calcResults, token),
            ct);

        return new CalculatorRunBillingFileMetadata
        {
            CalculatorRunId = runContext.RunId,
            BillingCsvFileName = csvMetaData.FileName,
            BillingFileCreatedBy = runContext.User,
            BillingFileCreatedDate = runContext.ProcessingStartedAt.UtcDateTime,
            BillingJsonFileName = jsonFilename
        };
    }
}
