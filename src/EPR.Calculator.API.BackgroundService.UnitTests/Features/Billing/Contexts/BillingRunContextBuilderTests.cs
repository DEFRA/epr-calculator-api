using EPR.Calculator.API.BackgroundService.Exceptions;
using EPR.Calculator.API.BackgroundService.Features.BillingRuns.Constants;
using EPR.Calculator.API.BackgroundService.Features.BillingRuns.Contexts;
using EPR.Calculator.API.BackgroundService.UnitTests.TestHelpers;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using Microsoft.Extensions.Time.Testing;

namespace EPR.Calculator.API.BackgroundService.UnitTests.Features.Billing.Contexts;

[TestCategory(TestCategories.BillingRuns)]
[TestClass]
public class BillingRunContextBuilderTests : TestsFor<BillingRunContextBuilder>
{
    private FakeTimeProvider timeProvider = null!;

    protected override void TestInitialize()
    {
        dbContext.CalculatorRuns.Add(new CalculatorRun
        {
            Id = 1,
            Name = "Valid test run",
            Classification = RunClassification.Initial,
            CalculationRunStatus = CalculationRunStatus.Completed,
            BillingRunStatus = BillingRunStatus.Started,
            DefaultParameterSettingMasterId = 1,
            LapcapDataMasterId = 1,
            OrgPomDataLoadedAt = DateTime.UtcNow,
            ProducerResultFileSuggestedBillingInstruction =
            {
                new ProducerResultFileSuggestedBillingInstruction
                {
                    ProducerId = 1,
                    BillingInstructionAcceptReject = BillingConstants.Action.Accepted,
                    SuggestedBillingInstruction = BillingConstants.Suggestion.Initial
                },
                new ProducerResultFileSuggestedBillingInstruction
                {
                    ProducerId = 2,
                    BillingInstructionAcceptReject = BillingConstants.Action.Accepted,
                    SuggestedBillingInstruction = BillingConstants.Suggestion.Cancel
                },
                new ProducerResultFileSuggestedBillingInstruction
                {
                    ProducerId = 3,
                    BillingInstructionAcceptReject = null,
                    SuggestedBillingInstruction = BillingConstants.Suggestion.Cancel
                },
                new ProducerResultFileSuggestedBillingInstruction
                {
                    ProducerId = 4,
                    BillingInstructionAcceptReject = BillingConstants.Action.Rejected,
                    ReasonForRejection = "Reason",
                    SuggestedBillingInstruction = BillingConstants.Suggestion.Cancel
                },
                new ProducerResultFileSuggestedBillingInstruction
                {
                    ProducerId = 5,
                    BillingInstructionAcceptReject = BillingConstants.Action.Rejected,
                    SuggestedBillingInstruction = BillingConstants.Suggestion.Cancel
                }
            }
        });

        dbContext.SaveChanges();

        timeProvider = (FakeTimeProvider) fixture.Freeze<TimeProvider>();
    }

    [TestMethod]
    public async Task Should_build()
    {
        var now = new DateTimeOffset(2026, 1, 1, 0, 0, 0, TimeSpan.Zero);
        timeProvider.SetUtcNow(now);

        var result = await testSubject.Build(1, "Test User", CancellationToken.None);

        result.RunId.ShouldBe(1);
        result.User.ShouldBe("Test User");
        result.ProcessingStartedAt.ShouldBe(now);
    }

    [TestMethod]
    public async Task Should_only_include_accepted_cancellations()
    {
        var result = await testSubject.Build(1, "Test User", CancellationToken.None);

        // Pending (3), rejected with a reason (4) and rejected without one (5) are all left out
        result.AcceptedCancelProducerIds.ShouldBe([2]);
        result.AcceptedProducerIds.ShouldBe([1]);
    }

    [TestMethod]
    public async Task Should_handle_no_run()
    {
        await Should.ThrowAsync<RunContextException>(async () => await testSubject.Build(2, "Test User", CancellationToken.None));
    }

    [TestMethod]
    public async Task Should_handle_validation_failure()
    {
        await Should.ThrowAsync<RunContextException>(async () => await testSubject.Build(1, null, CancellationToken.None));

        var run = dbContext.CalculatorRuns
            .Single(x => x.Id == 1);

        run.BillingRunStatus.ShouldBe(BillingRunStatus.Errored);
    }
}
