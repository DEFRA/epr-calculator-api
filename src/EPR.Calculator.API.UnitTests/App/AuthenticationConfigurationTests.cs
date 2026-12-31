using EPR.Calculator.API.App;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Hosting;
using Microsoft.Extensions.Options;
using Moq;

namespace EPR.Calculator.API.UnitTests.App;

/// <summary>
/// The journey tests in waste-disposal-fee-journey-tests sign users in through an Entra ID stub, using the
/// Oidc option in the local environment. These check it's used there, and only there.
/// </summary>
[TestClass]
public class AuthenticationConfigurationTests
{
    private const string StubAuthority = "https://entra-stub.localhost:8443/v2.0";
    private const string TenantId = "00000000-0000-0000-0000-000000000001";

    [TestMethod]
    public void AddPayCalAuthentication_UsesTheOidcAuthority_WhenEnabledLocally()
    {
        var options = JwtBearerOptionsFor("local", oidcEnabled: "true");

        options.Authority.ShouldBe(StubAuthority);
        options.TokenValidationParameters.ValidateAudience.ShouldBeFalse();
    }

    [TestMethod]
    [DataRow("local", null)]
    [DataRow("local", "false")]
    [DataRow("Development", "true")]
    [DataRow("Production", "true")]
    public void AddPayCalAuthentication_UsesEntraId_UnlessEnabledLocally(string environmentName, string? oidcEnabled)
    {
        var options = JwtBearerOptionsFor(environmentName, oidcEnabled);

        options.Authority.ShouldNotBe(StubAuthority);
        options.Authority.ShouldStartWith($"https://login.microsoftonline.com/{TenantId}");
    }

    private static JwtBearerOptions JwtBearerOptionsFor(string environmentName, string? oidcEnabled)
    {
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["AzureAd:Instance"] = "https://login.microsoftonline.com/",
                ["AzureAd:TenantId"] = TenantId,
                ["AzureAd:ClientId"] = "00000000-0000-0000-0000-000000000002",
                ["Oidc:Enabled"] = oidcEnabled,
                ["Oidc:Authority"] = StubAuthority,
            })
            .Build();
        var environment = new Mock<IHostEnvironment>();
        environment.SetupGet(e => e.EnvironmentName).Returns(environmentName);

        var services = new ServiceCollection();
        services.AddSingleton<IConfiguration>(configuration);
        services.AddLogging();
        services.AddPayCalAuthentication(configuration, environment.Object);

        return services.BuildServiceProvider()
            .GetRequiredService<IOptionsMonitor<JwtBearerOptions>>()
            .Get(JwtBearerDefaults.AuthenticationScheme);
    }
}
