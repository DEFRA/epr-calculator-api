using System.Text.Json.Serialization;

namespace EPR.Calculator.API.Data.DataTypes;

/// <summary>
///     The kind of CSV file a run's <see cref="DataModels.CalculatorRunCsvFileMetadata" /> describes.
/// </summary>
/// <remarks>
///     ⚠️ This is persisted as a string, do NOT use numeric representation/comparison as values may change.
/// </remarks>
[JsonConverter(typeof(JsonStringEnumConverter))]
public enum CsvFileType
{
    /// <summary>
    ///     Indicates that the enum value itself was unknown/invalid.
    /// </summary>
    /// <remarks>
    ///     This shouldn't be encountered in practice; it means the given enum value was not one of the below.
    ///     This typically occurs when the value was corrupted/omitted during (de)serialization across boundaries.
    /// </remarks>
    Unknown = 0,

    /// <summary>
    ///     The results file, written by the calculation run. A run has at most one.
    /// </summary>
    Results,

    /// <summary>
    ///     A billing file, written by a billing run. A run has one per billing run.
    /// </summary>
    Billing
}
