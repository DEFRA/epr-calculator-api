using System.Globalization;
using System.Text;

namespace EPR.Calculator.API.DataApi.UnitTests.DataSelectionRules;

/// <summary>
///     A suite's scenarios, read from its sheet in TestData the first time they're needed. If the sheet can't be read,
///     the suite has a single scenario that fails with the reason, rather than the test run failing without saying why.
/// </summary>
public sealed class ScenarioSuite<T>(string fileName, IReadOnlyCollection<string> knownColumns, Func<ScenarioSheet.Scenario, T> build, Func<T, string> nameOf)
{
    private const string Unreadable = "(the sheet can't be read)";

    private readonly Lazy<(IReadOnlyDictionary<string, T> Scenarios, Exception? Error)> loaded = new(() =>
    {
        try
        {
            return (ScenarioSheet.Load(Path.Combine(AppContext.BaseDirectory, "TestData", fileName), knownColumns, build).ToDictionary(nameOf), null);
        }
        catch (Exception ex) when (ex is FormatException or IOException)
        {
            return (new Dictionary<string, T>(), ex);
        }
    });

    /// <summary>Each scenario's name, as test data. Names rather than scenarios, so Test Explorer can list every one.</summary>
    public IEnumerable<object[]> Names() =>
        loaded.Value.Error is null ? loaded.Value.Scenarios.Keys.Select(name => new object[] { name }) : [[Unreadable]];

    public T this[string name] =>
        loaded.Value.Error is { } error ? throw new FormatException(error.Message, error) : loaded.Value.Scenarios[name];
}

/// <summary>
///     Reads a scenario spreadsheet (CSV): a row with a <b>Scenario</b> name starts a scenario, and the rows after it
///     belong to it until the next one. Columns are found by their header name, so they can be reordered. Each sheet
///     only has the columns its suite needs: a header the suite doesn't know fails the run, and a column the sheet
///     doesn't have reads as blank.
/// </summary>
public static class ScenarioSheet
{
    private static readonly string[] DateFormats = ["yyyy-MM-dd", "yyyy-MM-ddTHH:mm", "yyyy-MM-ddTHH:mm:ss", "dd/MM/yyyy", "dd/MM/yyyy HH:mm"];

    /// <summary>One row of the sheet. Reading a column returns null for a blank cell.</summary>
    public sealed class Row(int lineNumber, List<string> header, string[] cells)
    {
        public int LineNumber { get; } = lineNumber;

        public string? this[string column]
        {
            get
            {
                var index = header.IndexOf(column);
                return index >= 0 && index < cells.Length && !string.IsNullOrWhiteSpace(cells[index]) ? cells[index].Trim() : null;
            }
        }

        public string Required(string column, string rowType) =>
            this[column] ?? throw new FormatException($"{column} is required for {rowType}");

        public int? Int(string column) =>
            this[column] is { } value ? int.Parse(value, CultureInfo.InvariantCulture) : null;

        public bool YesNo(string column) =>
            this[column] is { } value && (value.Equals("Yes", StringComparison.OrdinalIgnoreCase) || value.Equals("Y", StringComparison.OrdinalIgnoreCase));

        /// <summary><c>On</c> or <c>Off</c>, with blank meaning Off.</summary>
        public bool OnOff(string column) => this[column] switch
        {
            null or "Off" => false,
            "On" => true,
            var other => throw new FormatException($"{column} must be On or Off, not '{other}'")
        };

        /// <summary>A list separated by semicolons, with <c>(none)</c> for an empty list. Null if blank.</summary>
        public IReadOnlyList<string>? List(string column) =>
            this[column] is not { } value ? null
            : value.Equals("(none)", StringComparison.OrdinalIgnoreCase) ? []
            : value.Split(';', StringSplitOptions.TrimEntries | StringSplitOptions.RemoveEmptyEntries);

        /// <summary>Text where <c>(blank)</c> means deliberately empty.</summary>
        public string? Blankable(string column) =>
            this[column] is { } value && value.Equals("(blank)", StringComparison.OrdinalIgnoreCase) ? string.Empty : this[column];

        public DateTime? Date(string column) => ParseDate(this[column]);
    }

    /// <summary>A scenario: the row with its name (which also holds its settings) and the rows under it.</summary>
    public sealed record Scenario(string Name, Row Settings, IReadOnlyList<Row> Rows)
    {
        public int LineNumber => Settings.LineNumber;
    }

    /// <summary>
    ///     Reads the sheet and turns each scenario into a <typeparamref name="T" /> with <paramref name="build" />. Any
    ///     <see cref="FormatException" /> is reported with the file name and line number it came from.
    /// </summary>
    public static IReadOnlyList<T> Load<T>(string csvPath, IReadOnlyCollection<string> knownColumns, Func<Scenario, T> build)
    {
        var fileName = Path.GetFileName(csvPath);
        var lines = File.ReadAllLines(csvPath);
        var header = SplitCsvLine(lines[0]).Select(h => h.Trim()).ToList();

        var unknown = header.Where(h => h.Length > 0 && !knownColumns.Contains(h) && h != "Scenario").ToList();
        if (unknown.Count > 0)
            throw new FormatException($"{fileName} has columns this suite doesn't use: {string.Join(", ", unknown)}");

        var scenarios = new List<(string Name, Row Settings, List<Row> Rows)>();
        for (var i = 1; i < lines.Length; i++)
        {
            var cells = SplitCsvLine(lines[i]);
            if (cells.All(string.IsNullOrWhiteSpace))
                continue;

            var row = new Row(i + 1, header, cells);
            if (row["Scenario"] is { } name)
                scenarios.Add((name, row, []));
            else if (scenarios.Count == 0)
                throw new FormatException($"{fileName} line {row.LineNumber}: row comes before the first Scenario");
            else
                scenarios[^1].Rows.Add(row);
        }

        var duplicate = scenarios.GroupBy(s => s.Name).FirstOrDefault(g => g.Count() > 1);
        if (duplicate is not null)
            throw new FormatException($"{fileName}: more than one scenario is called '{duplicate.Key}'");

        return scenarios.Select(s =>
        {
            var lineNumber = s.Settings.LineNumber;
            try
            {
                return build(new Scenario(s.Name, s.Settings, s.Rows));
            }
            catch (CurrentRowException ex)
            {
                throw new FormatException($"{fileName} line {ex.LineNumber}: {ex.InnerException!.Message}", ex.InnerException);
            }
            catch (Exception ex) when (ex is FormatException or OverflowException)
            {
                throw new FormatException($"{fileName} line {lineNumber}: {ex.Message}", ex);
            }
        }).ToList();
    }

    /// <summary>Runs <paramref name="read" /> for each row, so a bad cell is reported against its own line.</summary>
    public static IEnumerable<T> EachRow<T>(IEnumerable<Row> rows, Func<Row, T> read)
    {
        foreach (var row in rows)
        {
            T result;
            try
            {
                result = read(row);
            }
            catch (Exception ex) when (ex is FormatException or OverflowException)
            {
                throw new CurrentRowException(row.LineNumber, ex);
            }

            yield return result;
        }
    }

    public static DateTime? ParseDate(string? value) =>
        value is null
            ? null
            : DateTime.ParseExact(value, DateFormats, CultureInfo.InvariantCulture, DateTimeStyles.AdjustToUniversal | DateTimeStyles.AssumeUniversal);

    private sealed class CurrentRowException(int lineNumber, Exception inner) : Exception(inner.Message, inner)
    {
        public int LineNumber { get; } = lineNumber;
    }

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
