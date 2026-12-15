using System.Linq.Expressions;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Dtos;
using EPR.Calculator.API.Enums;

namespace EPR.Calculator.API.Mappers;

public static class CalcRunMapper
{
    private const string NoActionPlaceholder = "-";
    private static readonly RunClassification[] BillableClassifications = [RunClassification.Initial, RunClassification.Recalculation];

    // tech debt: SpecifyKind should be at the EF level
    public static readonly Expression<Func<CalculatorRun, CalculatorRunDto>> ToDto = run => WithRunStatus(
        new CalculatorRunDto
        {
            RunId = run.Id,
            RelativeYear = run.RelativeYear,
            RunName = run.Name,
            RunClassification = run.Classification,
            CreatedAt = run.CreatedAt,
            CreatedBy = run.CreatedBy,
            UpdatedAt = run.UpdatedAt,
            UpdatedBy = run.UpdatedBy,
            RunStatus = RunStatus.Unknown,
            BillingFile = run.CalculatorRunBillingFileMetadata
                .OrderByDescending(m => m.BillingFileCreatedDate)
                .Select(m => new CalculatorRunDto.BillingFileDto
                {
                    Id = m.Id,
                    IsLatest = run.ProducerResultFileSuggestedBillingInstruction
                        .Where(x => x.LastModifiedAcceptReject != null)
                        .All(x => x.LastModifiedAcceptReject <= m.BillingFileCreatedDate),
                    CsvFileName = m.BillingCsvFileName,
                    JsonFileName = m.BillingJsonFileName,
                    CreatedAt = m.BillingFileCreatedDate,
                    CreatedBy = m.BillingFileCreatedBy,
                    IsShared = run.IsBillingFileShared,
                    SharedAt = run.BillingFileSharedAt,
                    SharedBy = run.BillingFileSharedBy
                })
                .FirstOrDefault()
        },
        run.CalculationRunStatus,
        run.BillingRunStatus,
        // Count rather than Any: SQL Server plans EXISTS as a whole-table scan instead of seeking the calculator_run_id index
        new BillingDecisionCounts
        {
            Accepted = !run.IsBillingFileShared && BillableClassifications.Contains(run.Classification)
                ? run.ProducerResultFileSuggestedBillingInstruction.Count(x => x.BillingInstructionAcceptReject!.Trim() == nameof(BillingStatus.Accepted))
                : 0,
            Pending = !run.IsBillingFileShared && BillableClassifications.Contains(run.Classification)
                ? run.ProducerResultFileSuggestedBillingInstruction.Count(x => string.IsNullOrWhiteSpace(x.BillingInstructionAcceptReject)
                    && !string.IsNullOrWhiteSpace(x.SuggestedBillingInstruction)
                    && x.SuggestedBillingInstruction.Trim() != NoActionPlaceholder)
                : 0
        });

    private static CalculatorRunDto WithRunStatus(
        CalculatorRunDto run,
        CalculationRunStatus calculationRunStatus,
        BillingRunStatus billingRunStatus,
        BillingDecisionCounts decisions) =>
        run with { RunStatus = GetRunStatus(run, calculationRunStatus, billingRunStatus, decisions) };

    private static RunStatus GetRunStatus(
        CalculatorRunDto run,
        CalculationRunStatus calculationRunStatus,
        BillingRunStatus billingRunStatus,
        BillingDecisionCounts decisions) => (run, calculationRunStatus, billingRunStatus) switch
    {
        (_, CalculationRunStatus.Errored, _) => RunStatus.CalculationFailed,
        (_, CalculationRunStatus.None or CalculationRunStatus.Started, _) => RunStatus.CalculationRunning,
        ({ BillingFile.IsShared: true }, _, _) => RunStatus.Completed,
        ({ RunClassification: RunClassification.None }, CalculationRunStatus.Completed, _) => RunStatus.AwaitingClassification,
        ({ RunClassification: RunClassification.Test }, _, _) => RunStatus.TestRunCompleted,
        ({ RunClassification: not (RunClassification.Initial or RunClassification.Recalculation) }, _, _) => RunStatus.Unknown,
        (_, _, BillingRunStatus.Errored) => RunStatus.BillingFileGenerationFailed,
        (_, _, BillingRunStatus.Started) => RunStatus.BillingFileGenerating,
        _ when decisions.Pending > 0 || decisions.Accepted == 0 => RunStatus.AcceptOrRejectBillingInstructions,
        ({ BillingFile.IsLatest: true }, _, _) => RunStatus.ShareBillingFile,
        _ => RunStatus.GenerateBillingFile
    };

    private sealed record BillingDecisionCounts
    {
        public required int Accepted { get; init; }
        public required int Pending { get; init; }
    }
}
