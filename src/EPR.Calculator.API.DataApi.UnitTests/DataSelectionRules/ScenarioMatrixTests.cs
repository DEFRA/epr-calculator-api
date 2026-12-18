using System.Globalization;
using System.Reflection;
using EPR.Calculator.Api.DataApi.Models;

namespace EPR.Calculator.API.DataApi.UnitTests.DataSelectionRules;

/// <summary>
///     Runs every scenario in TestData/data-selection-scenarios.csv through the real data selection
///     pipeline and checks each Expect row. See <see cref="ScenarioMatrixLoader" /> for the sheet's layout.
/// </summary>
[TestClass]
public class ScenarioMatrixTests
{
    private static readonly string CsvPath = Path.Combine(AppContext.BaseDirectory, "TestData", "data-selection-scenarios.csv");

    private static readonly Lazy<IReadOnlyDictionary<string, ScenarioMatrixLoader.MatrixScenario>> ScenariosByName = new(() =>
        ScenarioMatrixLoader.Load(CsvPath).ToDictionary(s => s.Name));

    // Passes each scenario's name rather than the scenario itself, so Test Explorer can list every row.
    public static IEnumerable<object[]> Scenarios() => ScenariosByName.Value.Keys.Select(name => new object[] { name });

    public static string ScenarioName(MethodInfo _, object[] data) => (string)data[0];

    [TestMethod]
    [DynamicData(nameof(Scenarios), DynamicDataDisplayName = nameof(ScenarioName))]
    public async Task Scenario(string name)
    {
        var scenario = ScenariosByName.Value[name];
        var results = await scenario.Data.Run(scenario.RunYear, scenario.CutOff);

        var failures = new List<string>();
        foreach (var expected in scenario.Expectations)
            failures.AddRange(Check(expected, results).Select(f => $"line {expected.LineNumber}, {Who(expected.Producer, expected.Subsidiary)}: {f}"));

        var described = scenario.Expectations.Select(e => (e.Producer, e.Subsidiary)).ToHashSet();
        failures.AddRange(results
            .Where(r => !described.Contains((r.OrganisationId, ParseSubsidiary(r.SubsidiaryId))))
            .Select(r => $"{Who(r.OrganisationId, ParseSubsidiary(r.SubsidiaryId))} is in the results ({Describe(r)}) but has no Expect row"));

        failures.ShouldBeEmpty($"Scenario '{scenario.Name}' (line {scenario.LineNumber})");
    }

    private static IEnumerable<string> Check(ScenarioMatrixLoader.Expectation expected, IReadOnlyList<ProducerRecord> results)
    {
        var matches = results.Where(r => r.OrganisationId == expected.Producer && ParseSubsidiary(r.SubsidiaryId) == expected.Subsidiary).ToList();

        if (string.Equals(expected.Result, "Not in results", StringComparison.OrdinalIgnoreCase))
        {
            if (matches.Count > 0)
                yield return $"expected not to be in the results, but was ({Describe(matches[0])})";
            yield break;
        }

        var times = expected.Times ?? 1;
        if (matches.Count != times)
        {
            yield return matches.Count == 0
                ? "expected to be in the results, but isn't"
                : $"expected {Times(times)} in the results, but appears {Times(matches.Count)}";
            yield break;
        }

        foreach (var failure in matches.SelectMany(actual => CheckRecord(expected, actual)).Distinct())
            yield return failure;
    }

    private static IEnumerable<string> CheckRecord(ScenarioMatrixLoader.Expectation expected, ProducerRecord actual)
    {
        switch (expected.Result.ToLowerInvariant())
        {
            case "included":
                if (actual.IsError)
                    yield return $"expected Included, but has error(s): {string.Join("; ", actual.Errors.Select(e => e.ErrorCode))}";
                if (!Same(expected.Messages ?? [], actual.Warnings.Select(w => w.ErrorCode)))
                    yield return $"expected warnings [{string.Join("; ", expected.Messages ?? [])}], but got [{string.Join("; ", actual.Warnings.Select(w => w.ErrorCode))}]";
                break;

            case "error":
                if (!actual.IsError)
                    yield return "expected Error, but was included in the calculation";
                else if (expected.Messages is not null && !Same(expected.Messages, actual.Errors.Select(e => e.ErrorCode)))
                    yield return $"expected errors [{string.Join("; ", expected.Messages)}], but got [{string.Join("; ", actual.Errors.Select(e => e.ErrorCode))}]";
                break;

            default:
                yield return $"unknown Result '{expected.Result}' (expected Included, Error or Not in results)";
                yield break;
        }

        if (expected.RegistrationFile is { } file && actual.TradingName != file)
            yield return $"expected registration file '{file}' to be used, but was '{actual.TradingName}'";

        if (expected.PackagingFiles is { } expectedFiles && !Same(expectedFiles, PackagingFiles(actual)))
            yield return $"expected packaging files [{List(expectedFiles)}] to be used, but got [{List(PackagingFiles(actual))}]";

        if (expected.Name is { } name && actual.ProducerName != name)
            yield return $"expected name '{name}', but was '{actual.ProducerName}'";

        switch (expected.ErrorShown?.ToLowerInvariant())
        {
            case null:
                break;
            case "always" when actual.Errors.Any(e => !e.HasPom):
                yield return "expected error to always be shown, but it's only shown if invoiced earlier";
                break;
            case "if invoiced" when actual.Errors.Any(e => e.HasPom):
                yield return "expected error to be shown only if invoiced earlier, but it's always shown";
                break;
            case "always" or "if invoiced":
                break;
            default:
                yield return $"unknown Error shown '{expected.ErrorShown}' (expected Always or If invoiced)";
                break;
        }
    }

    /// <summary>
    ///     The packaging files whose lines are charged. The test labels each packaging line with its file name in the
    ///     material field (see <see cref="DataSelectionScenario" />), so the reported materials are the file names.
    /// </summary>
    private static IEnumerable<string> PackagingFiles(ProducerRecord actual) =>
        actual.ReportedMaterials.Select(m => m.MaterialCode).Distinct();

    private static string List(IEnumerable<string> items)
    {
        var list = items.ToList();
        return list.Count == 0 ? "(none)" : string.Join("; ", list);
    }

    private static bool Same(IEnumerable<string> expected, IEnumerable<string> actual) =>
        expected.Order(StringComparer.Ordinal).SequenceEqual(actual.Order(StringComparer.Ordinal));

    private static int? ParseSubsidiary(string? subsidiaryId) =>
        int.TryParse(subsidiaryId, CultureInfo.InvariantCulture, out var s) ? s : null;

    private static string Who(int producer, int? subsidiary) =>
        subsidiary is null ? $"producer {producer}" : $"producer {producer} subsidiary {subsidiary}";

    private static string Times(int n) => n == 1 ? "once" : $"{n} times";

    private static string Describe(ProducerRecord r) =>
        r.IsError
            ? $"Error: {string.Join("; ", r.Errors.Select(e => e.ErrorCode))}"
            : $"Included, packaging files [{List(PackagingFiles(r))}]";
}
