using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Dtos;
using EPR.Calculator.API.Extensions;
using EPR.Calculator.API.Mappers;
using EPR.Calculator.API.Services;
using EPR.Calculator.API.Validators;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.Controllers;

[ApiController]
[Produces("application/json")]
[Route("V2")]
public class CalculatorNewController(
    ApplicationDBContext dbContext,
    IRunClassificationValidator runClassificationValidator,
    IBillingFileService billingFileService,
    IInvoiceDetailsService invoiceDetailsService,
    ILogger<CalculatorNewController> logger
) : ControllerBase
{
    [HttpPut]
    [Route("calculatorRuns")]
    [ProducesResponseType(StatusCodes.Status201Created)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status422UnprocessableEntity)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> PutCalculatorRunStatus([FromBody] SetRunClassificationRequest request, CancellationToken cancellationToken = default)
    {
        var run = await dbContext.CalculatorRuns.SingleOrDefaultAsync(x => x.Id == request.RunId, cancellationToken: cancellationToken);

        if (run == null)
        {
            return new ObjectResult(string.Format(CommonResources.UnableToFindRun, request.RunId))
                { StatusCode = StatusCodes.Status422UnprocessableEntity };
        }

        var validationResult = await runClassificationValidator.ValidateAsync(run, request.Classification, cancellationToken);

        if (validationResult.IsInvalid)
            return new ObjectResult(validationResult.Errors) { StatusCode = StatusCodes.Status422UnprocessableEntity };

        var resetBilling = ResetsBilling(run.Classification, request.Classification);

        await using var transaction = await dbContext.Database.BeginTransactionAsync(cancellationToken);

        if (!await billingFileService.TryChangeClassificationAsync(
                run.Id, run.Classification, request.Classification, User.GetName(), resetBilling, cancellationToken))
        {
            return new ObjectResult(string.Format(CommonResources.RunChangedSinceChecked, run.Id))
                { StatusCode = StatusCodes.Status422UnprocessableEntity };
        }

        IReadOnlyList<CalculatorRunBillingFileMetadata> removedBillingFiles = resetBilling
            ? await billingFileService.ResetBillingAsync(run.Id, cancellationToken)
            : [];

        await transaction.CommitAsync(cancellationToken);

        // Not cancellable: the reset is committed, so finish removing its files
        await billingFileService.DeleteBillingFilesAsync(removedBillingFiles, CancellationToken.None);

        return StatusCode(201);
    }

    [HttpPost]
    [Route("prepareBillingFileSendToFSS/{runId}")]
    [ProducesResponseType(StatusCodes.Status202Accepted)]
    [ProducesResponseType(StatusCodes.Status204NoContent)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status401Unauthorized)]
    [ProducesResponseType(StatusCodes.Status422UnprocessableEntity)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> PrepareBillingFileSendToFSS(int runId, CancellationToken cancellationToken = default)
    {
        var runDto = await dbContext.CalculatorRuns
            .Where(run => run.Id == runId)
            .Select(CalcRunMapper.ToDto)
            .SingleOrDefaultAsync(cancellationToken);

        if (runDto == null)
            return StatusCode(StatusCodes.Status422UnprocessableEntity, string.Format(CommonResources.UnableToFindRun, runId));

        if (runDto.BillingFile is not { IsLatest: true })
            return StatusCode(StatusCodes.Status422UnprocessableEntity, string.Format(CommonResources.BillingFileOutdated, runId));

        if (runDto.BillingFile is not { IsShared: false })
            return StatusCode(StatusCodes.Status422UnprocessableEntity, string.Format(CommonResources.BillingFileAlreadyShared, runId));

        if (runDto.RunClassification is not (RunClassification.Initial or RunClassification.Recalculation))
            return StatusCode(StatusCodes.Status422UnprocessableEntity, string.Format(CommonResources.UnableToChangeStatusToCompleted, runDto.RunClassification));

        await using var transaction = await dbContext.Database.BeginTransactionAsync(cancellationToken);

        try
        {
            var sharedBy = User.GetName();
            var sharedAt = DateTime.UtcNow;

            if (!await billingFileService.TryMarkBillingFileSharedAsync(runId, sharedBy, sharedAt, cancellationToken))
                return StatusCode(StatusCodes.Status422UnprocessableEntity, string.Format(CommonResources.RunChangedSinceChecked, runId));

            var affectedRows = await invoiceDetailsService
                .InsertInvoiceDetailsAtProducerLevel(runId, sharedAt, sharedBy, cancellationToken);

            logger.LogDebug("Inserting {RowsAffected} invoice details at producer level for run {RunId}", affectedRows, runId);

            var result = await billingFileService.MoveBillingJsonFile(runId, cancellationToken);

            if (!result)
                return StatusCode(StatusCodes.Status422UnprocessableEntity, string.Format(CommonResources.UnableToMoveBillingFile, runId));

            await transaction.CommitAsync(cancellationToken);

            return StatusCode(StatusCodes.Status202Accepted);
        }
        catch (Exception)
        {
            await transaction.RollbackAsync(cancellationToken);
            throw;
        }
    }

    private static bool ResetsBilling(RunClassification from, RunClassification to) =>
        (from, to) switch
        {
            (RunClassification.Initial or RunClassification.Recalculation, RunClassification.None or RunClassification.Test) => true,
            // An Unclassified or Test run can still hold decisions from when it was official
            (RunClassification.None or RunClassification.Test, RunClassification.Initial or RunClassification.Recalculation) => true,
            (RunClassification.Test, RunClassification.None) => true,
            _ => false,
        };
}
