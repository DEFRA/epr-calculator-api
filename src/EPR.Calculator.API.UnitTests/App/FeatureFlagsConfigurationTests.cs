using EPR.Calculator.API.App;
using EPR.Calculator.API.Options;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Options;

namespace EPR.Calculator.API.UnitTests.App;

[TestClass]
public class FeatureFlagsConfigurationTests
{
    [TestMethod]
    [DataRow(null, false)]
    [DataRow("false", false)]
    [DataRow("true", true)]
    public void AddPayCalFeatureFlags_BindsEnableFreeRiders_DefaultingToOff(string? enableFreeRiders, bool expected)
    {
        // FeatureFlags:EnableFreeRiders is what the FeatureFlags__EnableFreeRiders environment variable binds to.
        var services = new ServiceCollection();
        services.AddSingleton<IConfiguration>(new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?> { ["FeatureFlags:EnableFreeRiders"] = enableFreeRiders })
            .Build());

        services.AddPayCalFeatureFlags();

        services.BuildServiceProvider().GetRequiredService<IOptions<FeatureFlagOptions>>().Value.EnableFreeRiders.ShouldBe(expected);
    }
}
