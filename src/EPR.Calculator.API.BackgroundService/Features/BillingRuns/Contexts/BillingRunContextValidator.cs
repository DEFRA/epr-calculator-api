using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using FluentValidation;

namespace EPR.Calculator.API.BackgroundService.Features.BillingRuns.Contexts;

/// <summary>
///     Ensures the state of the CalculatorRun database entity is valid for billing file generation.
/// </summary>
public class BillingRunContextValidator : AbstractValidator<BillingRunContextBuilder.PreValidationContext>
{
    public BillingRunContextValidator()
    {
        RuleFor(ctx => ctx.User)
            .NotEmpty();

        RuleFor(ctx => ctx.StartedAt)
            .NotEqual(DateTimeOffset.MinValue);

        // Accepted Cancels count: a billing file with only cancellations still has to reach the FSS.
        RuleFor(ctx => ctx.HasAcceptedInstructions)
            .Equal(true)
            .WithMessage("No billing instructions have been accepted for this billing run");

        RuleFor(ctx => ctx.Run)
            .SetValidator(new RunValidator());
    }

    private sealed class RunValidator : AbstractValidator<CalculatorRun>
    {
        public RunValidator()
        {
            RuleFor(run => run.Classification)
                .Must(classification => classification is RunClassification.Initial or RunClassification.Recalculation)
                .WithMessage("Run must have an official classification.");

            RuleFor(run => run.CalculationRunStatus)
                .Must(status => status == CalculationRunStatus.Completed)
                .WithMessage($"Run calculation status must be {CalculationRunStatus.Completed}");

            RuleFor(run => run.BillingRunStatus)
                .Equal(BillingRunStatus.Started)
                .WithMessage($"Run billing status must be {BillingRunStatus.Started}");

            RuleFor(run => run.IsBillingFileShared)
                .Must(isBillingFileShared => !isBillingFileShared)
                .WithMessage("Run billing file has already been shared.");

            RuleFor(run => run.Name)
                .NotEmpty()
                .WithMessage("Run has no name");

            RuleFor(run => run.DefaultParameterSettingMasterId)
                .NotEmpty()
                .GreaterThan(0)
                .WithMessage($"Run is missing {nameof(DefaultParameterSettingMaster)}");

            RuleFor(run => run.LapcapDataMasterId)
                .NotEmpty()
                .GreaterThan(0)
                .WithMessage($"Run is missing {nameof(LapcapDataMaster)}");

            RuleFor(run => run.OrgPomDataLoadedAt)
                .NotEmpty()
                .WithMessage("Run is missing organisation/POM data");
        }
    }
}
