using System.Globalization;
using System.Runtime.CompilerServices;
using System.Security.Cryptography;
using System.Text;
using EPR.Calculator.Api.DataApi;
using EPR.Calculator.Api.DataApi.AcceptedFileSelection;
using EPR.Calculator.Api.DataApi.Alignment;
using EPR.Calculator.Api.DataApi.CommonDataApi;
using EPR.Calculator.Api.DataApi.CommonDataApi.Entities;
using EPR.Calculator.Api.DataApi.CommonDataApi.LoadTables;
using EPR.Calculator.Api.DataApi.Models;
using EPR.Calculator.Api.DataApi.ObligationDetermination;
using EPR.Calculator.Api.DataApi.PomEligibility;
using EPR.Calculator.Api.DataApi.Services;
using Microsoft.Extensions.Logging.Abstractions;
using Microsoft.Extensions.Options;

namespace EPR.Calculator.API.DataApi.UnitTests.DataSelectionRules;

/// <summary>A registration file row, as a producer (or its compliance scheme) submitted it.</summary>
public sealed record RegistrationSubmission
{
    public required int Producer { get; init; }
    public int? Subsidiary { get; init; }
    public required string Submitter { get; init; }
    public required string File { get; init; }
    public bool IsResubmission { get; init; }

    /// <summary>An original registration is Granted when approved; a resubmission is Accepted.</summary>
    public required string? Status { get; init; }

    public required DateTime Created { get; init; }
    public string Size { get; init; } = "L";
    public string? LeaverCode { get; init; }
    public string? JoinerDate { get; init; }
    public string? Name { get; init; }
}

/// <summary>One line of a packaging (POM) file, as a producer (or its compliance scheme) submitted it.</summary>
public sealed record PackagingSubmission
{
    public required int Producer { get; init; }
    public int? Subsidiary { get; init; }
    public required string Submitter { get; init; }
    public required string File { get; init; }
    public bool IsResubmission { get; init; }
    public string? Status { get; init; } = DataSelectionScenario.Accepted;
    public required DateTime Created { get; init; }
    public required string Period { get; init; }
    public string? Size { get; init; } = "L";
    public string PackagingType { get; init; } = "HH";
}

/// <summary>The registration and packaging files that count, as chosen by the file selection rules.</summary>
internal sealed record SelectedFiles(IReadOnlyList<PayCalOrganisation> Registrations, IReadOnlyList<PayCalPom> Packaging);

/// <summary>
///     The raw registration and packaging submissions for a scenario, run through the real DataApi
///     data-selection code - every rule component is the production one; only the upstream data
///     feed is replaced by the in-memory submissions.
/// </summary>
/// <remarks>
///     Test-only conventions, so outcomes can be observed:
///     <list type="bullet">
///         <item>A registration's trading name is set to its file name, so a result shows which registration file was used.</item>
///         <item>
///             Each packaging line is labelled with its file name, so the results show which packaging files were used.
///             The results don't record files, only materials, so the test puts the file name in the material field.
///             Weights aren't of interest, so every line is 1 kg.
///         </item>
///         <item>Submitters are referred to by name (e.g. "Scheme A"); each name maps to a fixed GUID.</item>
///     </list>
/// </remarks>
public sealed class DataSelectionScenario
{
    public const string Accepted = "Accepted";
    public const string Granted = "Granted";

    private static readonly DateTime DefaultCreated = new(2026, 1, 15, 0, 0, 0, DateTimeKind.Utc);

    /// <summary>
    ///     Pending original submissions created after the end of this month of the relative year count as late
    ///     submissions. Matches the production configuration (12 - i.e. created on or after 1 January of the
    ///     following year).
    /// </summary>
    public int LateSubmissionsAfterMonth { get; set; } = 12;

    /// <summary>
    ///     Whether late Pending originals (free riders) count at all. Off by default, as in production.
    /// </summary>
    public bool EnableFreeRiders { get; set; }

    public List<RegistrationSubmission> Registrations { get; } = [];

    public List<PackagingSubmission> Packaging { get; } = [];

    /// <summary>The submitter a sheet row means: its Submitter, or the producer itself if blank.</summary>
    public static string SubmitterName(ScenarioSheet.Row row, int producer) => row["Submitter"] ?? $"Producer {producer} (direct)";

    /// <summary>
    ///     Adds a Registration or Packaging row from a scenario sheet, filling blank cells with the defaults described in
    ///     the README. Returns false for any other kind of row.
    /// </summary>
    public bool TryAddRow(ScenarioSheet.Row row, int runYear)
    {
        var rowType = row["Row"];
        if (rowType is not ("Registration" or "Packaging"))
            return false;

        var producer = row.Int("Producer") ?? throw new FormatException("Producer is required");
        var subsidiary = row.Int("Subsidiary");
        var submitter = SubmitterName(row, producer);
        var isResubmission = row.YesNo("Resubmission");
        var created = row.Date("Created") ?? DefaultCreated;

        if (rowType == "Registration")
        {
            Registrations.Add(new RegistrationSubmission
            {
                Producer = producer,
                Subsidiary = subsidiary,
                Submitter = submitter,
                File = row["File"] ?? $"reg-{producer}-{submitter}{(isResubmission ? "-resubmission" : "")}",
                IsResubmission = isResubmission,
                Status = row["Status"] ?? (isResubmission ? Accepted : Granted),
                Created = created,
                Size = row["Size"] ?? "L",
                LeaverCode = row["Leaver code"],
                JoinerDate = row["Joiner date"],
                Name = row.Blankable("Name")
            });
            return true;
        }

        var sheetPeriod = row.Required("Period", "Packaging");
        Packaging.Add(new PackagingSubmission
        {
            Producer = producer,
            Subsidiary = subsidiary,
            Submitter = submitter,
            File = row["File"] ?? $"pom-{sheetPeriod}{(isResubmission ? "-resubmission" : "")}",
            IsResubmission = isResubmission,
            Status = row["Status"] ?? Accepted,
            Created = created,
            // H1, H2 and P0 are for the year before the run; anything else (e.g. 2024-P3) is used as written.
            Period = sheetPeriod is "H1" or "H2" or "P0" ? $"{runYear - 1}-{sheetPeriod}" : sheetPeriod,
            Size = row["Size"] ?? "L",
            PackagingType = row["Type"] ?? "HH"
        });
        return true;
    }

    public static string SubmitterId(string submitterName) =>
        new Guid(MD5.HashData(Encoding.UTF8.GetBytes(submitterName))).ToString();

    private static string DefaultName(int producer, int? subsidiary) =>
        subsidiary is null ? $"Producer {producer}" : $"Producer {producer} subsidiary {subsidiary}";

    /// <summary>
    ///     Runs only the file selection rules: which registration and packaging files count, before anything else
    ///     (size, a complete year, obligation, errors) is considered. Used by <see cref="FileSelectionTests" />.
    /// </summary>
    internal SelectedFiles SelectFiles(int relativeYear, DateTime? cutOff)
    {
        var selector = NewSelector();
        var cutOffDate = EndOfCutOffDay(cutOff);
        var organisations = selector.SelectLatestOrganisationFiles(
            Registrations.Select(r => ToOrganisation(r, relativeYear)).ToList(), relativeYear, cutOffDate);
        var poms = selector.SelectLatestPomFiles(Packaging.Select(ToPom).ToList(), relativeYear, cutOffDate);
        return new SelectedFiles(organisations, poms);
    }

    /// <summary>
    ///     Runs the whole data selection pipeline, from the submitted files to the producers ready for calculation.
    ///     Used by <see cref="CalculatorRequirementsTests" />.
    /// </summary>
    public async Task<IReadOnlyList<ProducerRecord>> Run(int relativeYear, DateTime? cutOff)
    {
        var service = new ProducerDataService(
            new InMemoryDataSource(
                Registrations.Select(r => ToOrganisation(r, relativeYear)).ToList(),
                Packaging.Select(ToPom).ToList()),
            new ProducerDataPipelineServices(
                NewSelector(),
                new ProducerObligationDeterminer(),
                new PomEligibilityFilter(),
                new OrganisationPeriodFlagsCalculator(),
                new ProducerErrorDetector(),
                new ProducerPomAligner()),
            Mock.Of<ILoadTableRefresher>(),
            Options.Create(new DataApiLoadOptions { Enabled = false }));

        var cutOffDate = EndOfCutOffDay(cutOff);
        // Each packaging line's material is its file name (see remarks). The calculator only reports materials it's
        // told about, so pass the file names as the list of materials.
        var materialCodes = Packaging.Select(p => p.File).Distinct().ToList();
        return await service.GetProducerData(relativeYear, cutOffDate, materialCodes);
    }

    private AcceptedFileSelector NewSelector() =>
        new(
            Options.Create(new CalculatorDataApiOptions { LateSubmissionsAfterMonth = LateSubmissionsAfterMonth, EnableFreeRiders = EnableFreeRiders }),
            NullLogger<AcceptedFileSelector>.Instance);

    // A run's cut-off is a date; CalculatorDataApiService passes it on as the very end of that day,
    // so files created at any time on the cut-off date itself still count.
    private static DateTimeOffset? EndOfCutOffDay(DateTime? cutOff) =>
        cutOff is { } d
            ? new DateTimeOffset(DateTime.SpecifyKind(d.Date.AddDays(1).AddTicks(-1), DateTimeKind.Utc))
            : null;

    private static PayCalOrganisation ToOrganisation(RegistrationSubmission r, int relativeYear) => new()
    {
        OrganisationId = r.Producer,
        SubsidiaryId = r.Subsidiary?.ToString(CultureInfo.InvariantCulture),
        SubmitterId = SubmitterId(r.Submitter),
        OrganisationName = r.Name ?? DefaultName(r.Producer, r.Subsidiary),
        TradingName = r.File,
        StatusCode = r.LeaverCode,
        JoinerDate = r.JoinerDate,
        RegulatorStatus = r.Status,
        SubmissionPeriodYear = relativeYear,
        OrganisationSize = r.Size,
        FileName = r.File,
        IsResubmission = r.IsResubmission,
        CreatedDateTime = r.Created
    };

    private static PayCalPom ToPom(PackagingSubmission p) => new()
    {
        OrganisationId = p.Producer,
        SubsidiaryId = p.Subsidiary?.ToString(CultureInfo.InvariantCulture),
        SubmitterId = SubmitterId(p.Submitter),
        SubmissionPeriod = p.Period,
        PackagingType = p.PackagingType,
        PackagingMaterial = p.File,
        PackagingMaterialWeight = 1,
        OrganisationSize = p.Size,
        RegulatorStatus = p.Status,
        FileName = p.File,
        IsResubmission = p.IsResubmission,
        CreatedDateTime = p.Created
    };

    private sealed class InMemoryDataSource(IReadOnlyList<PayCalOrganisation> organisations, IReadOnlyList<PayCalPom> poms) : IPayCalDataSource
    {
        public IAsyncEnumerable<PayCalOrganisation> StreamOrganisations(int relativeYear, CancellationToken cancellationToken = default) =>
            Stream(organisations, cancellationToken);

        public IAsyncEnumerable<PayCalPom> StreamPoms(int relativeYear, CancellationToken cancellationToken = default) =>
            Stream(poms, cancellationToken);

        private static async IAsyncEnumerable<T> Stream<T>(IReadOnlyList<T> items, [EnumeratorCancellation] CancellationToken cancellationToken)
        {
            await Task.Yield();
            foreach (var item in items)
            {
                cancellationToken.ThrowIfCancellationRequested();
                yield return item;
            }
        }
    }
}
