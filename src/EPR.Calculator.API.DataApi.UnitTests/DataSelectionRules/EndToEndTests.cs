using System.Reflection;

namespace EPR.Calculator.API.DataApi.UnitTests.DataSelectionRules;

/// <summary>
///     A handful of end-to-end scenarios, in TestData/end-to-end-scenarios.csv: what was submitted, all the way through to
///     what goes into the calculation. The rules themselves are tested in <see cref="FileSelectionTests" /> and
///     <see cref="CalculatorRequirementsTests" />; these show the two work together - for example that the files that count
///     are the ones charged, and that a producer with no registration that counts gets an error. Expect rows are the same
///     as in <see cref="CalculatorRequirementsTests" />. See the README.
/// </summary>
[TestClass]
public class EndToEndTests
{
    private static readonly string[] Columns =
    [
        "Run year", "Cut-off", "Late after month", "Free riders", "Notes",
        "Row", "Producer", "Subsidiary", "Submitter", "Name", "File", "Resubmission", "Status", "Created", "Size", "Leaver code", "Joiner date",
        "Period", "Type",
        "Result", "Error or warning", "Error shown", "Registration file used", "Packaging files used", "Charged from", "Times"
    ];

    private static readonly ScenarioSuite<CalculatorRequirementsTests.Case> Suite =
        new("end-to-end-scenarios.csv", Columns, sheet => CalculatorRequirementsTests.Build(sheet, filesThatCountOnly: false), c => c.Name);

    public static IEnumerable<object[]> Scenarios() => Suite.Names();

    public static string ScenarioName(MethodInfo _, object[] data) => (string)data[0];

    [TestMethod]
    [DynamicData(nameof(Scenarios), DynamicDataDisplayName = nameof(ScenarioName))]
    public async Task Scenario(string name)
    {
        var scenario = Suite[name];
        var input = await scenario.Data.Run(scenario.RunYear, scenario.CutOff);
        CalculatorRequirementsTests.Failures(scenario, input).ShouldBeEmpty($"Scenario '{scenario.Name}' (line {scenario.LineNumber})");
    }
}
