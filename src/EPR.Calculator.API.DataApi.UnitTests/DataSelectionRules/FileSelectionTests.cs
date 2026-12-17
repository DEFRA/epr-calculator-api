using System.Reflection;
using EPR.Calculator.Api.DataApi.PomEligibility;

namespace EPR.Calculator.API.DataApi.UnitTests.DataSelectionRules;

/// <summary>
///     Suite 1: which files count. Runs every scenario in TestData/file-selection-scenarios.csv through the real file
///     selection rules and checks which registration, H1 and H2 file counts for each producer and submitter. What
///     happens to a producer once its files are chosen is <see cref="CalculatorRequirementsTests" />' concern. See the
///     README for the sheet's layout.
/// </summary>
[TestClass]
public class FileSelectionTests
{
    private static readonly string[] Columns =
    [
        "Run year", "Cut-off", "Late after month", "Free riders", "Notes",
        "Row", "Producer", "Submitter", "File", "Resubmission", "Status", "Created", "Size", "Period",
        "Registration file", "H1 file", "H2 file"
    ];

    private static readonly ScenarioSuite<Case> Suite = new("file-selection-scenarios.csv", Columns, Build, c => c.Name);

    public static IEnumerable<object[]> Scenarios() => Suite.Names();

    public static string ScenarioName(MethodInfo _, object[] data) => (string)data[0];

    [TestMethod]
    [DynamicData(nameof(Scenarios), DynamicDataDisplayName = nameof(ScenarioName))]
    public void Scenario(string name)
    {
        var scenario = Suite[name];
        var selected = scenario.Data.SelectFiles(scenario.RunYear, scenario.CutOff);
        var actual = FilesThatCount(scenario, selected);

        var failures = new List<string>();
        foreach (var expected in scenario.Expectations)
        {
            var files = actual.GetValueOrDefault((expected.Producer, expected.Submitter)) ?? new Files([], [], []);
            failures.AddRange(new[]
                {
                    Check("registration file", expected.RegistrationFiles, files.Registration),
                    Check("H1 file", expected.H1Files, files.H1),
                    Check("H2 file", expected.H2Files, files.H2)
                }
                .OfType<string>()
                .Select(f => $"line {expected.LineNumber}, producer {expected.Producer} ({expected.Submitter}): {f}"));
        }

        var described = scenario.Expectations.Select(e => (e.Producer, e.Submitter)).ToHashSet();
        failures.AddRange(actual
            .Where(a => !described.Contains(a.Key))
            .Select(a => $"producer {a.Key.Producer} ({a.Key.Submitter}) has files that count " +
                         $"(registration [{List(a.Value.Registration)}], H1 [{List(a.Value.H1)}], H2 [{List(a.Value.H2)}]) but has no Expect row"));

        failures.ShouldBeEmpty($"Scenario '{scenario.Name}' (line {scenario.LineNumber})");
    }

    private static string? Check(string what, IReadOnlyList<string>? expected, IReadOnlyList<string> actual) =>
        expected is null || expected.Order(StringComparer.Ordinal).SequenceEqual(actual.Order(StringComparer.Ordinal))
            ? null
            : $"expected {what} [{List(expected)}], but got [{List(actual)}]";

    /// <summary>
    ///     The files that count for each producer and submitter: those with any selected row. A whole-year (P0) file
    ///     counts for both halves. Listing every file with a selected row, rather than one per half, means a file
    ///     merged line by line with an earlier one would show up as two.
    /// </summary>
    private static Dictionary<(int Producer, string Submitter), Files> FilesThatCount(Case scenario, SelectedFiles selected)
    {
        var submitterNames = scenario.Data.Registrations.Select(r => r.Submitter)
            .Concat(scenario.Data.Packaging.Select(p => p.Submitter))
            .Distinct()
            .ToDictionary(DataSelectionScenario.SubmitterId);

        var registrations = selected.Registrations
            .Select(o => (Key: (o.OrganisationId, submitterNames[o.SubmitterId!]), o.FileName));
        var packaging = selected.Packaging
            .Select(p => (Key: (p.OrganisationId, submitterNames[p.SubmitterId!]), p.FileName, p.SubmissionPeriod));

        return registrations.Select(r => r.Key).Concat(packaging.Select(p => p.Key)).Distinct().ToDictionary(
            key => key,
            key => new Files(
                Distinct(registrations.Where(r => r.Key == key).Select(r => r.FileName)),
                Distinct(packaging.Where(p => p.Key == key && Covers(p.SubmissionPeriod, "H1")).Select(p => p.FileName)),
                Distinct(packaging.Where(p => p.Key == key && Covers(p.SubmissionPeriod, "H2")).Select(p => p.FileName))));
    }

    private static bool Covers(string? period, string half)
    {
        if (!SubmissionPeriodClassification.TryParseYear(period, out var year))
            return false;
        return SubmissionPeriodClassification.IsWholeYear(period!, year) ||
               (half == "H1" ? SubmissionPeriodClassification.IsH1(period!, year) : SubmissionPeriodClassification.IsH2(period!, year));
    }

    private static List<string> Distinct(IEnumerable<string?> files) => files.OfType<string>().Distinct().ToList();

    private static string List(IReadOnlyList<string> items) => items.Count == 0 ? "(none)" : string.Join("; ", items);

    private sealed record Files(IReadOnlyList<string> Registration, IReadOnlyList<string> H1, IReadOnlyList<string> H2);

    private sealed record Expectation(
        int LineNumber,
        int Producer,
        string Submitter,
        IReadOnlyList<string>? RegistrationFiles,
        IReadOnlyList<string>? H1Files,
        IReadOnlyList<string>? H2Files);

    private sealed record Case(string Name, int LineNumber, int RunYear, DateTime? CutOff, DataSelectionScenario Data, IReadOnlyList<Expectation> Expectations)
    {
        public override string ToString() => Name;
    }

    private static Case Build(ScenarioSheet.Scenario sheet)
    {
        var settings = sheet.Settings;
        var runYear = settings.Int("Run year") ?? 2026;
        var data = new DataSelectionScenario
        {
            LateSubmissionsAfterMonth = settings.Int("Late after month") ?? 12,
            EnableFreeRiders = settings["Free riders"] switch
            {
                null or "Off" => false,
                "On" => true,
                var other => throw new FormatException($"Free riders must be On or Off, not '{other}'")
            }
        };

        var expectations = ScenarioSheet.EachRow(sheet.Rows, row =>
        {
            if (data.TryAddRow(row, runYear))
                return null;

            if (row["Row"] != "Expect")
                throw new FormatException($"unknown Row type '{row["Row"]}' (expected Registration, Packaging or Expect)");
            if (row["File"] is not null)
                throw new FormatException("File isn't used on an Expect row - put the expected file in Registration file, H1 file or H2 file");

            var producer = row.Int("Producer") ?? throw new FormatException("Producer is required");
            return new Expectation(
                row.LineNumber,
                producer,
                DataSelectionScenario.SubmitterName(row, producer),
                row.List("Registration file"),
                row.List("H1 file"),
                row.List("H2 file"));
        }).OfType<Expectation>().ToList();

        return new Case(sheet.Name, sheet.LineNumber, runYear, settings.Date("Cut-off"), data, expectations);
    }
}
