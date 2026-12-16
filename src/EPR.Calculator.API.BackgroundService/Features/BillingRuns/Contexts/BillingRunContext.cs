using EPR.Calculator.API.BackgroundService.Features.Common;

namespace EPR.Calculator.API.BackgroundService.Features.BillingRuns.Contexts;

/// <summary>
///     A context used exclusively for billing runs.
/// </summary>
public record BillingRunContext : RunContext
{
    /// <inheritdoc />
    public override RunType RunType => RunType.Billing;

    /// <summary>
    ///     The collection of producer IDs that were accepted by the user for billing.
    /// </summary>
    public required ImmutableHashSet<int> AcceptedProducerIds { get; init; }

    /// <summary>
    ///     The collection of producer IDs whose cancellation was accepted by the user.
    ///     Only these producers' cancellations are sent in the billing file.
    /// </summary>
    public required ImmutableHashSet<int> AcceptedCancelProducerIds { get; init; }
}
