using System.Diagnostics.CodeAnalysis;
using EPR.Calculator.API.BackgroundService;
using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Data.Queries;
using EPR.Calculator.API.Dtos;
using EPR.Calculator.API.Extensions;
using EPR.Calculator.API.Mappers;
using EPR.Calculator.API.Services;
using EPR.Calculator.API.Validators;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Microsoft.Identity.Web;

namespace EPR.Calculator.API.Controllers;

[ApiController]
[Produces("application/json")]
[Route("v1")]
[SuppressMessage("Major Code Smell", "S6960:Controllers should not have mixed responsibilities", Justification = "Legacy tech debt to be addressed later.")]
[SuppressMessage("Major Code Smell", "S107:Methods should not have too many parameters", Justification = "Legacy tech debt to be addressed later.")]
public class CalculatorController(
    ApplicationDBContext dbContext,
    IBlobStorageService blobStorage,
    IBackgroundTaskQueue backgroundTaskQueue,
    IRunClassificationValidator runClassificationValidator,
    ICalcRelativeYearRequestDtoDataValidator validator,
    IAvailableClassificationsService availableClassificationsService
) : ControllerBase
{
    [HttpPost]
    [Route("calculatorRun")]
    [ProducesResponseType(StatusCodes.Status202Accepted)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status422UnprocessableEntity)]
    [ProducesResponseType(StatusCodes.Status424FailedDependency)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> Create([FromBody] CreateCalculatorRunDto request)
    {
        if (await IsCalculationUnderwayAsync())
            return CalculationAlreadyRunning();

        var relativeYear = await dbContext.FindRelativeYearAsync(request.RelativeYear.Value);

        if (relativeYear is null)
        {
            return new ObjectResult(new { Message = CommonResources.InvalidRelativeYear })
            {
                StatusCode = StatusCodes.Status400BadRequest
            };
        }

        // Return failed dependency error if at least one of the dependent data not available for the relative year
        var dataPreCheckMessage = DataPreChecksBeforeInitialisingCalculatorRun(relativeYear.Value);
        if (!string.IsNullOrWhiteSpace(dataPreCheckMessage))
            return new ObjectResult(dataPreCheckMessage) { StatusCode = StatusCodes.Status424FailedDependency };

        if (!ValidateCalculatorRunName(request.CalculatorRunName, out var errorMessage))
            return InvalidCalculatorRunName(errorMessage);

        // Get active default parameter settings master
        var activeDefaultParameterSettingsMaster = await dbContext.DefaultParameterSettings
            .SingleAsync(x => x.EffectiveTo == null && x.RelativeYear == relativeYear.Value);

        // Get active lapcap data master
        var activeLapcapDataMaster = await dbContext.LapcapDataMaster
            .SingleAsync(data => data.RelativeYear == relativeYear.Value && data.EffectiveTo == null);

        // Setup calculator run details
        var calculatorRun = new CalculatorRun
        {
            CalculationRunStatus = CalculationRunStatus.None,
            BillingRunStatus = BillingRunStatus.None,
            Classification = RunClassification.None,
            Name = request.CalculatorRunName,
            RelativeYear = relativeYear.Value,
            CreatedBy = User.GetName(),
            CreatedAt = DateTime.UtcNow,
            DefaultParameterSettingMasterId = activeDefaultParameterSettingsMaster.Id,
            LapcapDataMasterId = activeLapcapDataMaster.Id
        };

        try
        {
            await SaveNewCalculatorRunAsync(calculatorRun);
        }
        catch (DbUpdateException)
        {
            // A concurrent request (e.g. a double click) got there first, so the unique indexes on calculator_run
            // rejected this one: one for an underway run, one for the name
            if (await IsCalculationUnderwayAsync())
                return CalculationAlreadyRunning();

            if (!ValidateCalculatorRunName(request.CalculatorRunName, out errorMessage))
                return InvalidCalculatorRunName(errorMessage);

            throw;
        }

        // Setup message
        var message = new BackgroundServiceMessage
        {
            MessageType     = BackgroundServiceMessageType.Result,
            CalculatorRunId = calculatorRun.Id,
            Username        = User.GetName(),
        };

        await backgroundTaskQueue.QueueAsync(message);

        // Return accepted status code: Accepted
        return new ObjectResult(null) { StatusCode = StatusCodes.Status202Accepted };
    }

    [HttpGet("calculatorRuns")]
    [ProducesResponseType(typeof(CalculatorRunsPageDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> GetCalculatorRuns(
        [FromQuery] CalculatorRunsQueryDto query,
        CancellationToken cancellationToken)
    {
        var relativeYear = query.RelativeYear;
        var runName = query.RunName;
        var includeDeleted = query.IncludeDeleted;

        var runs = dbContext.CalculatorRuns
            .Where(run => relativeYear == null || run.RelativeYear == relativeYear)
            .Where(run => runName == null || EF.Functions.Like(run.Name, runName)) // Safe for user-supplied query params (parameterised SQL). Supports LIKE wildcards: %, _.
            .Where(run => includeDeleted || run.Classification != RunClassification.Deleted);

        var totalRecords = await runs.CountAsync(cancellationToken);

        var orderedRuns = query.Sort == CalculatorRunsSort.Oldest
            ? runs.OrderBy(run => run.CreatedAt).ThenBy(run => run.Id)
            : runs.OrderByDescending(run => run.CreatedAt).ThenByDescending(run => run.Id);

        var records = await orderedRuns
            .Skip((query.PageNumber - 1) * query.PageSize)
            .Take(query.PageSize)
            .Select(CalcRunMapper.ToDto)
            .ToListAsync(cancellationToken);

        return Ok(new CalculatorRunsPageDto
        {
            Records = records,
            TotalRecords = totalRecords,
            PageNumber = query.PageNumber,
            PageSize = query.PageSize
        });
    }

    [HttpGet]
    [Route("calculatorRuns/{runId:int}")]
    [ProducesResponseType(typeof(CalculatorRunDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> GetCalculatorRun(int runId, CancellationToken cancellationToken)
    {
        var runDto = await dbContext.CalculatorRuns
            .Where(run => run.Id == runId)
            .Select(CalcRunMapper.ToDto)
            .SingleOrDefaultAsync(cancellationToken);

        if (runDto == null)
            return new NotFoundObjectResult(string.Format(CommonResources.UnableToFindRun, runId));

        return new ObjectResult(runDto);
    }

    [HttpGet]
    [Route("DownloadResult/{runId:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    public async Task<IResult> DownloadResultFile(int runId)
    {
        var csvFileMetadata = await dbContext.CalculatorRunCsvFileMetadata.SingleOrDefaultAsync(metadata => metadata.CalculatorRunId == runId && metadata.FileType == CsvFileType.Results);

        if (csvFileMetadata == null)
            return Results.NotFound(string.Format(CommonResources.NoCSVFileFound, runId));

        var stream = await blobStorage.OpenResultCsvStream(csvFileMetadata.FileName);

        if (stream == null)
            return Results.NotFound(string.Format(CommonResources.NoCSVFileFound, runId));

        return Results.File(stream, "text/csv", csvFileMetadata.FileName);
    }

    [HttpGet]
    [Route("RelativeYears")]
    [ProducesResponseType(typeof(IEnumerable<RelativeYearDto>), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> RelativeYears()
    {
        var relativeYears = await dbContext.CalculatorRunRelativeYears
            .Select(y => y.Value)
            .ToListAsync();

        return Ok(relativeYears);
    }

    [HttpGet]
    [Route("ClassificationByRelativeYear")]
    [ProducesResponseType(typeof(RelativeYearClassificationResponseDto), StatusCodes.Status200OK)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status404NotFound)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> ClassificationByRelativeYear([FromQuery] CalcRelativeYearRequestDto request, CancellationToken cancellationToken = default)
    {
        var validationResult = await validator.Validate(request, cancellationToken);

        if (validationResult.IsInvalid)
            return BadRequest(validationResult.Errors);

        var relativeYear = new RelativeYear(request.RelativeYearValue);
        var classifications = await availableClassificationsService.GetAvailableClassifications(request, cancellationToken);

        if (classifications.Count == 0)
            return NotFound(CommonResources.NoClassificationsFound);

        var runs = await dbContext.CalculatorRuns
            .WhereOfficialForYear(relativeYear)
            .Select(CalcRunMapper.ToDto)
            .ToListAsync(cancellationToken);

        var response = new RelativeYearClassificationResponseDto
        {
            RelativeYear = relativeYear,
            Classifications = classifications,
            ClassifiedRuns = runs
        };

        return Ok(response);
    }

    [HttpDelete]
    [Route("calculatorRuns/{runId:int}")]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status422UnprocessableEntity)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> DeleteCalculatorRun(int runId, CancellationToken cancellationToken)
    {
        var run = await dbContext.CalculatorRuns
            .SingleOrDefaultAsync(run => run.Id == runId, cancellationToken);

        if (run == null || run.Classification == RunClassification.Deleted)
            return NoContent();

        var validationResult = await runClassificationValidator.ValidateAsync(run, RunClassification.Deleted, cancellationToken);

        if (validationResult.IsInvalid)
            return new ObjectResult(validationResult.Errors) { StatusCode = StatusCodes.Status422UnprocessableEntity };

        run.Classification = RunClassification.Deleted;
        run.UpdatedAt = DateTime.UtcNow;
        run.UpdatedBy = User.GetDisplayName();

        dbContext.CalculatorRuns.Update(run);
        await dbContext.SaveChangesAsync(cancellationToken);

        return NoContent();
    }

    private string DataPreChecksBeforeInitialisingCalculatorRun(RelativeYear relativeYear)
    {
        // Get active default parameter settings for the given relative year
        var activeDefaultParameterSettings = dbContext.DefaultParameterSettings
            .SingleOrDefault(x => x.EffectiveTo == null && x.RelativeYear == relativeYear);

        // Get active Lapcap data for the given relative year
        var activeLapcapData = dbContext.LapcapDataMaster
            .SingleOrDefault(data => data.RelativeYear == relativeYear && data.EffectiveTo == null);

        // Return no active default paramater settings and lapcap data message
        if (activeDefaultParameterSettings == null && activeLapcapData == null)
            return string.Format(CommonResources.DataNotAvaialbleForRelativeYear, relativeYear);

        // Return no active default parameter settings found message
        if (activeDefaultParameterSettings == null)
            return string.Format(CommonResources.DefaultParameterNotAvailable, relativeYear);

        // Return no active lapcap data found message
        if (activeLapcapData == null)
            return string.Format(CommonResources.LapcapDataNotAvailable, relativeYear);

        // All good, return empty string
        return string.Empty;
    }

    private bool ValidateCalculatorRunName(string runName, [NotNullWhen(false)] out string? errorMessage)
    {
        errorMessage = null;

        if (int.TryParse(runName, out _))
            errorMessage = string.Format(CommonResources.CalculatorRunNameNotNumber);

        // Equality rather than LIKE, so the name is compared literally. It's case-insensitive as the database's collation
        // is, consistent with the unique index on calculator_run.name.
        if (dbContext.CalculatorRuns.Any(run => run.Name == runName))
            errorMessage = string.Format(CommonResources.CalculatorRunNameExists, runName);

        return errorMessage == null;
    }

    /// <summary>
    ///     Is a calculation run underway? Runs are queued as None, until the background service starts processing them.
    /// </summary>
    private Task<bool> IsCalculationUnderwayAsync() =>
        dbContext.CalculatorRuns
            .AnyAsync(run => run.CalculationRunStatus == CalculationRunStatus.None
                             || run.CalculationRunStatus == CalculationRunStatus.Started);

    private async Task SaveNewCalculatorRunAsync(CalculatorRun calculatorRun)
    {
        await using var transaction = await dbContext.Database.BeginTransactionAsync();

        try
        {
            await dbContext.CalculatorRuns.AddAsync(calculatorRun);
            await dbContext.SaveChangesAsync();
            await transaction.CommitAsync();
        }
        catch
        {
            await transaction.RollbackAsync();
            dbContext.Entry(calculatorRun).State = EntityState.Detached;
            throw;
        }
    }

    private static ObjectResult CalculationAlreadyRunning() =>
        new(new { Message = CommonResources.CalculationAlreadyRunning })
        {
            StatusCode = StatusCodes.Status422UnprocessableEntity
        };

    private static ObjectResult InvalidCalculatorRunName(string errorMessage) =>
        new(errorMessage)
        {
            StatusCode = StatusCodes.Status400BadRequest
        };
}
