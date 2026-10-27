namespace EPR.Calculator.API.Options;

[UsedImplicitly(ImplicitUseTargetFlags.WithMembers)]
public record FeatureFlagOptions
{
    public const string SectionKey = "FeatureFlags";

    /// <summary>
    ///     Whether runs include late submissions (free riders) - Pending original submissions created after
    ///     <c>CalculatorDataApi:LateSubmissionsAfterMonth</c> in the relative year - when selecting registration
    ///     and POM files. Off until the rest of RPD is ready for free riders.
    /// </summary>
    public bool EnableFreeRiders { get; init; }

    /// <summary>
    ///     Whether the results/billing file download endpoints serve the files the runs wrote to blob storage, rather than
    ///     building them from the database.
    /// </summary>
    public bool DownloadFromBlobStorage { get; init; }
}
