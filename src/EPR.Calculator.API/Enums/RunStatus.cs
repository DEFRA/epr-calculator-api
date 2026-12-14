using System.Text.Json.Serialization;

namespace EPR.Calculator.API.Enums;

[JsonConverter(typeof(JsonStringEnumConverter))]
public enum RunStatus
{
    Unknown = 0,
    CalculationRunning,
    CalculationFailed,
    AwaitingClassification,
    TestRunCompleted,
    AcceptOrRejectBillingInstructions,
    GenerateBillingFile,
    BillingFileGenerating,
    BillingFileGenerationFailed,
    ShareBillingFile,
    Completed
}
