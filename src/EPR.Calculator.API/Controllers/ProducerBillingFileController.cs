using System.Net;
using EPR.Calculator.API.BackgroundService;
using EPR.Calculator.API.Extensions;
using EPR.Calculator.API.Services;
using Microsoft.AspNetCore.Mvc;

namespace EPR.Calculator.API.Controllers;

[ApiController]
[Produces("application/json")]
[Route("v1")]
public class ProducerBillingFileController(
    IBillingFileService billingFileService,
    IBackgroundTaskQueue backgroundTaskQueue
) : ControllerBase
{
    /// <summary>
    ///     Accept or Reject billing for the matching list of organisation id and run id.
    /// </summary>
    [HttpPut]
    [Route("producerBillingInstructionsAccept/{runId}")]
    [ProducesResponseType(StatusCodes.Status202Accepted)]
    [ProducesResponseType(StatusCodes.Status400BadRequest)]
    [ProducesResponseType(StatusCodes.Status422UnprocessableEntity)]
    [ProducesResponseType(StatusCodes.Status500InternalServerError)]
    public async Task<IActionResult> ProducerBillingInstructions(
        int runId,
        CancellationToken cancellationToken = default)
    {
        var serviceProcessResponseDto = await billingFileService.StartGeneratingBillingFileAsync(
            runId,
            cancellationToken);

        if (serviceProcessResponseDto.StatusCode == HttpStatusCode.OK)
        {
            var message = new BackgroundServiceMessage
            {
                MessageType     = BackgroundServiceMessageType.Billing,
                CalculatorRunId = runId,
                Username        = User.GetName(),
            };

            try
            {
                await backgroundTaskQueue.QueueAsync(message, cancellationToken);
            }
            catch
            {
                // The run was claimed (Started) but won't be processed, so don't leave it stuck in Started
                await billingFileService.MarkBillingRunAsErroredAsync(runId, CancellationToken.None);
                throw;
            }
        }

        return new ObjectResult(serviceProcessResponseDto.Message)
        {
            StatusCode = (int)serviceProcessResponseDto.StatusCode
        };
    }
}
