using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Enums;
using EPR.Calculator.API.Mappers;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.UnitTests.Mappers;

[TestClass]
public class CalcRunMapperTests
{
    private static readonly DateTime DraftCreatedAt = DateTime.UtcNow.AddDays(-1);

    // Not the shared PayCal database: these tests add running runs, which would stop other tests creating runs
    private readonly ApplicationDBContext DbContext = new(new DbContextOptionsBuilder<ApplicationDBContext>()
        .UseInMemoryDatabase(Guid.NewGuid().ToString())
        .Options);

    [TestMethod]
    [DataRow(CalculationRunStatus.None, RunStatus.CalculationRunning)]
    [DataRow(CalculationRunStatus.Started, RunStatus.CalculationRunning)]
    [DataRow(CalculationRunStatus.Errored, RunStatus.CalculationFailed)]
    public async Task RunStatus_FollowsTheCalculation_UntilItCompletes(CalculationRunStatus calculationRunStatus, RunStatus expected)
    {
        var run = AddRun(RunClassification.Initial, calculationRunStatus);

        (await GetRunStatus(run)).ShouldBe(expected);
    }

    [TestMethod]
    [DataRow(RunClassification.None, RunStatus.AwaitingClassification)]
    [DataRow(RunClassification.Test, RunStatus.TestRunCompleted)]
    [DataRow(RunClassification.Deleted, RunStatus.Unknown)]
    public async Task RunStatus_WhenNotBillable_FollowsTheClassification(RunClassification classification, RunStatus expected)
    {
        var run = AddRun(classification, decisions: ["Pending"]);

        (await GetRunStatus(run)).ShouldBe(expected);
    }

    [TestMethod]
    public async Task RunStatus_WhenShared_IsCompleted()
    {
        var run = AddRun(RunClassification.Recalculation, isShared: true, draftCreatedAt: DraftCreatedAt, decisions: ["Accepted"]);

        (await GetRunStatus(run)).ShouldBe(RunStatus.Completed);
    }

    [TestMethod]
    [DataRow(BillingRunStatus.Errored, RunStatus.BillingFileGenerationFailed)]
    [DataRow(BillingRunStatus.Started, RunStatus.BillingFileGenerating)]
    public async Task RunStatus_FollowsTheBillingRun(BillingRunStatus billingRunStatus, RunStatus expected)
    {
        var run = AddRun(RunClassification.Initial, billingRunStatus: billingRunStatus, decisions: ["Accepted"]);

        (await GetRunStatus(run)).ShouldBe(expected);
    }

    [TestMethod]
    [DataRow(new string[0], false, false, RunStatus.AcceptOrRejectBillingInstructions)]
    [DataRow(new[] { "Pending", "NoAction" }, false, false, RunStatus.AcceptOrRejectBillingInstructions)]
    [DataRow(new[] { "Pending", "Accepted" }, false, false, RunStatus.AcceptOrRejectBillingInstructions)]
    [DataRow(new[] { "Rejected", "NoAction" }, false, false, RunStatus.AcceptOrRejectBillingInstructions)]
    [DataRow(new[] { "NoAction" }, false, false, RunStatus.AcceptOrRejectBillingInstructions)]
    [DataRow(new[] { "Rejected" }, true, false, RunStatus.AcceptOrRejectBillingInstructions)]
    [DataRow(new[] { "Accepted", "Rejected", "NoAction" }, false, false, RunStatus.GenerateBillingFile)]
    [DataRow(new[] { "Accepted" }, true, true, RunStatus.GenerateBillingFile)]
    [DataRow(new[] { "Accepted" }, true, false, RunStatus.ShareBillingFile)]
    public async Task RunStatus_FollowsTheBillingDecisions(string[] decisions, bool hasDraft, bool decidedAfterDraft, RunStatus expected)
    {
        var run = AddRun(
            RunClassification.Initial,
            draftCreatedAt: hasDraft ? DraftCreatedAt : null,
            decidedAt: decidedAfterDraft ? DraftCreatedAt.AddHours(1) : DraftCreatedAt.AddHours(-1),
            decisions: decisions);

        (await GetRunStatus(run)).ShouldBe(expected);
    }

    private async Task<RunStatus> GetRunStatus(CalculatorRun run) =>
        (await DbContext.CalculatorRuns.Where(r => r.Id == run.Id).Select(CalcRunMapper.ToDto).SingleAsync()).RunStatus;

    /// <param name="decisions">Accepted, Rejected, Pending or NoAction for each producer.</param>
    private CalculatorRun AddRun(
        RunClassification classification,
        CalculationRunStatus calculationRunStatus = CalculationRunStatus.Completed,
        BillingRunStatus billingRunStatus = BillingRunStatus.None,
        bool isShared = false,
        DateTime? draftCreatedAt = null,
        DateTime? decidedAt = null,
        string[]? decisions = null)
    {
        var run = new CalculatorRun
        {
            Name = $"Run {Guid.NewGuid()}",
            Classification = classification,
            CalculationRunStatus = calculationRunStatus,
            BillingRunStatus = billingRunStatus,
            IsBillingFileShared = isShared,
            RelativeYear = new RelativeYear(2024),
            CreatedAt = DateTime.UtcNow,
            CreatedBy = "Test user"
        };
        DbContext.CalculatorRuns.Add(run);
        DbContext.SaveChanges();

        if (draftCreatedAt is { } createdAt)
        {
            DbContext.CalculatorRunBillingFileMetadata.Add(new CalculatorRunBillingFileMetadata
            {
                CalculatorRunId = run.Id,
                BillingCsvFileName = "billing.csv",
                BillingJsonFileName = "billing.json",
                BillingFileCreatedBy = "Test user",
                BillingFileCreatedDate = createdAt
            });
        }

        DbContext.ProducerResultFileSuggestedBillingInstruction.AddRange((decisions ?? []).Select((decision, i) => new ProducerResultFileSuggestedBillingInstruction
        {
            CalculatorRunId = run.Id,
            ProducerId = i + 1,
            SuggestedBillingInstruction = decision == "NoAction" ? "-" : "INITIAL",
            BillingInstructionAcceptReject = decision is "Accepted" or "Rejected" ? decision : null,
            LastModifiedAcceptReject = decision is "Accepted" or "Rejected" ? decidedAt ?? DateTime.UtcNow : null
        }));
        DbContext.SaveChanges();

        return run;
    }
}
