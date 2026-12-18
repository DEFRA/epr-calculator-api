using System.Globalization;
using System.Reflection;
using EPR.Calculator.Api.DataApi.Models;
using EPR.Calculator.Api.DataApi.Services;

namespace EPR.Calculator.API.DataApi.UnitTests.DataSelectionRules;

/// <summary>
///     Suite 2: what goes into the calculation. Runs every scenario in TestData/calculator-requirements-scenarios.csv
///     through the whole data selection pipeline and checks what happens to each producer. Each scenario's files are
///     the ones that count - which files count is <see cref="FileSelectionTests" />' concern - so the sheet has no
///     columns for dates, resubmissions or approval. See the README for the sheet's layout.
/// </summary>
[TestClass]
public class CalculatorRequirementsTests
{
    private static readonly string[] Columns =
    [
        "Run year", "Notes",
        "Row", "Producer", "Subsidiary", "Submitter", "Name", "File", "Status", "Size", "Leaver code", "Joiner date", "Period", "Type",
        "Result", "Error or warning", "Error shown", "Registration file used", "Packaging files used", "Charged from", "Times"
    ];

    private static readonly ScenarioSuite<Case> Suite = new("calculator-requirements-scenarios.csv", Columns, sheet => Build(sheet, filesThatCountOnly: true), c => c.Name);

    public static IEnumerable<object[]> Scenarios() => Suite.Names();

    public static string ScenarioName(MethodInfo _, object[] data) => (string)data[0];

    [TestMethod]
    [DynamicData(nameof(Scenarios), DynamicDataDisplayName = nameof(ScenarioName))]
    public void Scenario(string name)
    {
        var scenario = Suite[name];
        var input = scenario.Data.BuildCalculationInput(scenario.RunYear);
        Failures(scenario, input).ShouldBeEmpty($"Scenario '{scenario.Name}' (line {scenario.LineNumber})");
    }

    /// <summary>Everything about <paramref name="input" /> that doesn't match the scenario's Expect rows.</summary>
    internal static List<string> Failures(Case scenario, CalculationInput input)
    {
        var results = input.Producers;
        var failures = new List<string>();
        foreach (var expected in scenario.Expectations)
            failures.AddRange(Check(expected, input).Select(f => $"line {expected.LineNumber}, {Who(expected.Producer, expected.Subsidiary)}: {f}"));

        var described = scenario.Expectations.Select(e => (e.Producer, e.Subsidiary)).ToHashSet();
        failures.AddRange(results
            .Where(r => !described.Contains((r.OrganisationId, ParseSubsidiary(r.SubsidiaryId))))
            .Select(r => $"{Who(r.OrganisationId, ParseSubsidiary(r.SubsidiaryId))} is in the results ({Describe(r)}) but has no Expect row"));
        return failures;
    }

    private static IEnumerable<string> Check(Expectation expected, CalculationInput input)
    {
        var matches = input.Producers.Where(r => r.OrganisationId == expected.Producer && ParseSubsidiary(r.SubsidiaryId) == expected.Subsidiary).ToList();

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

        var used = FilesUsed(input, matches[0]);
        if (expected.PackagingFilesUsed is { } expectedUsed && !Same(expectedUsed, used))
            yield return $"expected packaging files [{List(expectedUsed)}] to be used, but got [{List(used)}]";
    }

    private static IEnumerable<string> CheckRecord(Expectation expected, ProducerRecord actual)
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

        if (expected.ChargedFrom is { } expectedFiles && !Same(expectedFiles, ChargedFrom(actual)))
            yield return $"expected to be charged from [{List(expectedFiles)}], but was charged from [{List(ChargedFrom(actual))}]";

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

    /// <summary>The packaging files the producer's record comes from, whatever their packaging type.</summary>
    private static List<string> FilesUsed(CalculationInput input, ProducerRecord actual) =>
        input.PackagingUsed[(actual.OrganisationId, actual.SubsidiaryId)].Select(p => p.FileName).OfType<string>().Distinct().ToList();

    /// <summary>
    ///     The packaging files with lines that are charged. The test labels each packaging line with its file name in the
    ///     material field (see <see cref="DataSelectionScenario" />), so the reported materials are the file names.
    /// </summary>
    private static IEnumerable<string> ChargedFrom(ProducerRecord actual) =>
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
            : $"Included, charged from [{List(ChargedFrom(r))}]";

    internal sealed record Expectation(
        int LineNumber,
        int Producer,
        int? Subsidiary,
        string Result,
        IReadOnlyList<string>? Messages,
        string? RegistrationFile,
        IReadOnlyList<string>? PackagingFilesUsed,
        IReadOnlyList<string>? ChargedFrom,
        string? ErrorShown,
        string? Name,
        int? Times);

    internal sealed record Case(string Name, int LineNumber, int RunYear, DateTime? CutOff, DataSelectionScenario Data, IReadOnlyList<Expectation> Expectations)
    {
        public override string ToString() => Name;
    }

    /// <summary>
    ///     Reads a scenario. With <paramref name="filesThatCountOnly" />, every file must be one that counts, so the only
    ///     Status allowed is a cancelled registration; otherwise (<see cref="EndToEndTests" />) any status is allowed.
    /// </summary>
    internal static Case Build(ScenarioSheet.Scenario sheet, bool filesThatCountOnly)
    {
        var settings = sheet.Settings;
        var runYear = settings.Int("Run year") ?? 2026;
        var data = new DataSelectionScenario
        {
            LateSubmissionsAfterMonth = settings.Int("Late after month") ?? 12,
            EnableFreeRiders = settings.OnOff("Free riders")
        };

        var expectations = ScenarioSheet.EachRow(sheet.Rows, row =>
        {
            // Only files that count are described here, so a status is only needed to say a registration was cancelled.
            if (filesThatCountOnly && row["Status"] is { } status && !(row["Row"] == "Registration" && status == "Cancelled"))
                throw new FormatException($"Status '{status}' isn't used here: every file in this sheet is one that counts. " +
                                          "Only a Registration can have a Status, and only Cancelled. Which files count belongs in file-selection-scenarios.csv");

            if (data.TryAddRow(row, runYear))
                return null;

            if (row["Row"] != "Expect")
                throw new FormatException($"unknown Row type '{row["Row"]}' (expected Registration, Packaging or Expect)");
            if (row["File"] is not null)
                throw new FormatException("File isn't used on an Expect row - put the expected registration file in Registration file used");
            // Only a producer in the calculation uses packaging: for any other result, the outcome says it all.
            if (row["Result"] is { } result && !result.Equals("Included", StringComparison.OrdinalIgnoreCase))
                foreach (var column in new[] { "Packaging files used", "Charged from" })
                    if (row[column] is not null)
                        throw new FormatException($"{column} is only for an Included result: a producer that's {result} has no packaging in the calculation");

            return new Expectation(
                row.LineNumber,
                row.Int("Producer") ?? throw new FormatException("Producer is required"),
                row.Int("Subsidiary"),
                row.Required("Result", "Expect"),
                row.List("Error or warning"),
                row["Registration file used"],
                row.List("Packaging files used"),
                row.List("Charged from"),
                row["Error shown"],
                row.Blankable("Name"),
                row.Int("Times"));
        }).OfType<Expectation>().ToList();

        if (filesThatCountOnly)
            OnlyFilesThatCount(data);

        return new Case(sheet.Name, sheet.LineNumber, runYear, settings.Date("Cut-off"), data, expectations);
    }

    /// <summary>
    ///     This sheet skips file selection, so it must only describe files that count: one registration file per producer and
    ///     submitter, and one packaging file per half (a whole-year P0 file being both).
    /// </summary>
    private static void OnlyFilesThatCount(DataSelectionScenario data)
    {
        var registrations = data.Registrations.GroupBy(r => (r.Producer, r.Submitter)).FirstOrDefault(g => g.Select(r => r.File).Distinct().Count() > 1);
        if (registrations is not null)
            throw new FormatException($"producer {registrations.Key.Producer} ({registrations.Key.Submitter}) has more than one registration file. " +
                                      "Only the file that counts belongs here: which file counts belongs in file-selection-scenarios.csv");

        var packaging = data.Packaging
            .SelectMany(p => (p.Period.EndsWith("-P0", StringComparison.Ordinal) ? new[] { "H1", "H2" } : [p.Period[^2..]]).Select(half => (p.Producer, p.Submitter, Half: half, p.File)))
            .GroupBy(p => (p.Producer, p.Submitter, p.Half))
            .FirstOrDefault(g => g.Select(p => p.File).Distinct().Count() > 1);
        if (packaging is not null)
            throw new FormatException($"producer {packaging.Key.Producer} ({packaging.Key.Submitter}) has more than one packaging file for {packaging.Key.Half}. " +
                                      "Only the file that counts belongs here: which file counts belongs in file-selection-scenarios.csv");
    }
}
