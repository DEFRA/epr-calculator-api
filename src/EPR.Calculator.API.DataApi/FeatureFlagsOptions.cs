namespace EPR.Calculator.Api.DataApi;

/// <summary>
///     Feature flags that gate DataApi behaviour, bound from <c>FeatureFlags</c>. Every flag defaults to off.
/// </summary>
internal sealed record FeatureFlagsOptions
{
    public const string SectionKey = "FeatureFlags";

    /// <summary>
    ///     Whether late submissions (free riders) are selected - Pending original submissions created after
    ///     <see cref="CalculatorDataApiOptions.LateSubmissionsAfterMonth" /> in the relative year. Off until
    ///     the rest of RPD is ready for free riders; while off, Pending submissions are never selected.
    /// </summary>
    public bool EnableFreeRiders { get; init; }
}
