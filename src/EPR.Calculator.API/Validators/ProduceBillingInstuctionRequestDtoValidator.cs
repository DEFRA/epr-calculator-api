using EPR.Calculator.API.BackgroundService.Features.BillingRuns.Constants;
using EPR.Calculator.API.Dtos;
using FluentValidation;

namespace EPR.Calculator.API.Validators
{
    public class ProduceBillingInstuctionRequestDtoValidator : AbstractValidator<ProduceBillingInstuctionRequestDto>
    {
        public ProduceBillingInstuctionRequestDtoValidator()
        {
            this.RuleFor(x => x.OrganisationIds)
                .Must(ids => ids != null && ids.Any())
                .WithMessage(CommonResources.OrganisationIdRequired);

            this.RuleFor(x => x.Status)
                .Cascade(CascadeMode.Stop)
                .NotEmpty()
                .WithMessage(CommonResources.StatusRequired)
                // Exact match only: this value is stored as sent and compared case-sensitively elsewhere,
                // so variants such as "accepted", " Accepted " or "0" must not get through.
                .Must(value => value is BillingConstants.Action.Accepted or BillingConstants.Action.Rejected)
                .WithMessage(CommonResources.InvalidStatusValue);

            this.RuleFor(x => x.ReasonForRejection)
                .NotEmpty()
                .When(x => x.Status == BillingConstants.Action.Rejected)
                .WithMessage(CommonResources.ReasonForRejectionRequired);
        }
    }
}