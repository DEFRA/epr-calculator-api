using System.Globalization;
using System.Text;

namespace EPR.Calculator.API.DataApi.UnitTests.DataSelectionRules;

/// <summary>
///     Reads TestData/data-selection-scenarios.csv - a spreadsheet of data selection scenarios that can be
///     reviewed and extended in Excel. Columns are found by their header name, so they can be reordered.
/// </summary>
/// <remarks>
///     <para>
///         A row with a <b>Scenario</b> name starts a new scenario, with optional <b>Run year</b> (default 2026),
///         <b>Cut-off</b>, <b>Late after month</b> (default 12) and <b>Free riders</b> (On or Off, default Off). <b>Notes</b> is for people and isn't read.
///     </para>
///     <para>The rows that follow it have a <b>Row</b> type:</para>
///     <list type="bullet">
///         <item><b>Registration</b> - a registration file row.</item>
///         <item><b>Packaging</b> - one line of a packaging file. <b>Period</b> H1/H2 means that half of the year before the run year; P0 is a whole-year file for that year.</item>
///         <item>
///             <b>Expect</b> - an expected outcome for a producer/subsidiary. <b>Result</b> is Included, Error or
///             Not in results; <b>Error or warning</b> lists every error (for Error) or warning (for Included),
///             separated by semicolons; <b>Registration file used</b> is the registration file that counts; <b>Packaging files charged</b> lists every
///             packaging file whose lines are charged, separated by semicolons, or (none); <b>Name</b> is the producer
///             name; <b>Error shown</b> is Always or If invoiced; <b>Times</b> is how often the producer appears
///             (default 1). Blank means "don't check".
///         </item>
///     </list>
///     <para>
///         Defaults for blank cells: submitted directly, original, approved (Granted for an original registration,
///         Accepted for a registration resubmission or any packaging file), created 2026-01-15, large, HH. A packaging
///         file defaults to pom-&lt;Period&gt; (e.g. pom-H1), with -resubmission on the end for a resubmission.
///     </para>
///     <para>Write (blank) for a Name that is deliberately empty.</para>
///     <para>Every producer in a scenario's results must have an Expect row.</para>
/// </remarks>
public static class ScenarioMatrixLoader
{
    public sealed record Expectation(
        int LineNumber,
        int Producer,
        int? Subsidiary,
        string Result,
        IReadOnlyList<string>? Messages,
        string? RegistrationFile,
        IReadOnlyList<string>? PackagingFiles,
        string? ErrorShown,
        string? Name,
        int? Times);

    public sealed record MatrixScenario(
        string Name,
        int LineNumber,
        int RunYear,
        DateTime? CutOff,
        DataSelectionScenario Data,
        IReadOnlyList<Expectation> Expectations)
    {
        public override string ToString() => Name;
    }

    private static readonly string[] DateFormats = ["yyyy-MM-dd", "yyyy-MM-ddTHH:mm", "yyyy-MM-ddTHH:mm:ss", "dd/MM/yyyy", "dd/MM/yyyy HH:mm"];

    public static IReadOnlyList<MatrixScenario> Load(string csvPath)
    {
        var lines = File.ReadAllLines(csvPath);
        var header = SplitCsvLine(lines[0]).Select(h => h.Trim()).ToList();
        var scenarios = new List<MatrixScenario>();

        Builder? current = null;
        for (var i = 1; i < lines.Length; i++)
        {
            var lineNumber = i + 1;
            var cells = SplitCsvLine(lines[i]);
            string? Cell(string column)
            {
                var index = header.IndexOf(column);
                if (index < 0)
                    throw new FormatException($"{Path.GetFileName(csvPath)} has no '{column}' column");
                return index < cells.Length && !string.IsNullOrWhiteSpace(cells[index]) ? cells[index].Trim() : null;
            }

            if (cells.All(string.IsNullOrWhiteSpace))
                continue;

            try
            {
                if (Cell("Scenario") is { } name)
                {
                    if (current is not null)
                        scenarios.Add(current.Build());

                    current = new Builder(name, lineNumber, int.Parse(Cell("Run year") ?? "2026", CultureInfo.InvariantCulture), ParseDate(Cell("Cut-off")));
                    if (Cell("Late after month") is { } month)
                        current.LateSubmissionsAfterMonth = int.Parse(month, CultureInfo.InvariantCulture);
                    current.EnableFreeRiders = Cell("Free riders") switch
                    {
                        null or "Off" => false,
                        "On" => true,
                        var other => throw new FormatException($"Free riders must be On or Off, not '{other}'")
                    };
                    continue;
                }

                if (current is null)
                    throw new FormatException("row comes before the first Scenario");

                current.AddRow(Cell, lineNumber);
            }
            catch (Exception ex) when (ex is FormatException or OverflowException)
            {
                throw new FormatException($"{Path.GetFileName(csvPath)} line {lineNumber}: {ex.Message}", ex);
            }
        }

        if (current is not null)
            scenarios.Add(current.Build());

        return scenarios;
    }

    private sealed class Builder(string name, int lineNumber, int runYear, DateTime? cutOff)
    {
        private const string DefaultCreated = "2026-01-15";
        private readonly DataSelectionScenario data = new();
        private readonly List<Expectation> expectations = [];

        public int LateSubmissionsAfterMonth
        {
            set => data.LateSubmissionsAfterMonth = value;
        }

        public bool EnableFreeRiders
        {
            set => data.EnableFreeRiders = value;
        }

        public MatrixScenario Build() => new(name, lineNumber, runYear, cutOff, data, expectations);

        public void AddRow(Func<string, string?> cell, int line)
        {
            var producer = int.Parse(cell("Producer") ?? throw new FormatException("Producer is required"), CultureInfo.InvariantCulture);
            var subsidiary = cell("Subsidiary") is { } s ? int.Parse(s, CultureInfo.InvariantCulture) : (int?)null;
            var submitter = cell("Submitter") ?? $"Producer {producer} (direct)";
            var isResubmission = cell("Resubmission") is { } r && (r.Equals("Yes", StringComparison.OrdinalIgnoreCase) || r.Equals("Y", StringComparison.OrdinalIgnoreCase));

            switch (cell("Row"))
            {
                case "Registration":
                    data.Registrations.Add(new RegistrationSubmission
                    {
                        Producer = producer,
                        Subsidiary = subsidiary,
                        Submitter = submitter,
                        File = cell("File") ?? $"reg-{producer}-{submitter}{(isResubmission ? "-resubmission" : "")}",
                        IsResubmission = isResubmission,
                        Status = cell("Status") ?? (isResubmission ? DataSelectionScenario.Accepted : DataSelectionScenario.Granted),
                        Created = ParseDate(cell("Created") ?? DefaultCreated)!.Value,
                        Size = cell("Size") ?? "L",
                        LeaverCode = cell("Leaver code"),
                        JoinerDate = cell("Joiner date"),
                        Name = Blankable(cell("Name"))
                    });
                    break;

                case "Packaging":
                    var sheetPeriod = cell("Period") ?? throw new FormatException("Period is required for Packaging");
                    data.Packaging.Add(new PackagingSubmission
                    {
                        Producer = producer,
                        Subsidiary = subsidiary,
                        Submitter = submitter,
                        File = cell("File") ?? $"pom-{sheetPeriod}{(isResubmission ? "-resubmission" : "")}",
                        IsResubmission = isResubmission,
                        Status = cell("Status") ?? DataSelectionScenario.Accepted,
                        Created = ParseDate(cell("Created") ?? DefaultCreated)!.Value,
                        Period = ToPeriod(sheetPeriod),
                        Size = cell("Size") ?? "L",
                        PackagingType = cell("Type") ?? "HH"
                    });
                    break;

                case "Expect":
                    if (cell("File") is not null)
                        throw new FormatException("File isn't used on an Expect row - put the expected registration file in Registration file used");

                    expectations.Add(new Expectation(
                        line,
                        producer,
                        subsidiary,
                        cell("Result") ?? throw new FormatException("Result is required for Expect"),
                        SplitList(cell("Error or warning")),
                        cell("Registration file used"),
                        cell("Packaging files charged") is { } files
                            ? files.Equals("(none)", StringComparison.OrdinalIgnoreCase) ? [] : SplitList(files)
                            : null,
                        cell("Error shown"),
                        Blankable(cell("Name")),
                        cell("Times") is { } times ? int.Parse(times, CultureInfo.InvariantCulture) : null));
                    break;

                default:
                    throw new FormatException($"unknown Row type '{cell("Row")}' (expected Registration, Packaging or Expect)");
            }
        }

        private static string[]? SplitList(string? value) =>
            value?.Split(';', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries);

        private static string? Blankable(string? value) =>
            value?.Equals("(blank)", StringComparison.OrdinalIgnoreCase) == true ? string.Empty : value;

        private string ToPeriod(string period) => period switch
        {
            "H1" or "H2" or "P0" => $"{runYear - 1}-{period}",
            _ => period
        };
    }

    private static DateTime? ParseDate(string? value) =>
        value is null
            ? null
            : DateTime.ParseExact(value, DateFormats, CultureInfo.InvariantCulture, DateTimeStyles.AdjustToUniversal | DateTimeStyles.AssumeUniversal);

    private static string[] SplitCsvLine(string line)
    {
        var cells = new List<string>();
        var cell = new StringBuilder();
        var inQuotes = false;

        for (var i = 0; i < line.Length; i++)
        {
            var c = line[i];
            if (inQuotes)
            {
                if (c == '"' && i + 1 < line.Length && line[i + 1] == '"')
                {
                    cell.Append('"');
                    i++;
                }
                else if (c == '"')
                    inQuotes = false;
                else
                    cell.Append(c);
            }
            else if (c == '"')
                inQuotes = true;
            else if (c == ',')
            {
                cells.Add(cell.ToString());
                cell.Clear();
            }
            else
                cell.Append(c);
        }

        cells.Add(cell.ToString());
        return cells.ToArray();
    }
}
