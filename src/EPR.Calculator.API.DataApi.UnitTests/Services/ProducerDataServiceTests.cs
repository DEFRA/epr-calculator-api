using System.Globalization;
using System.Runtime.CompilerServices;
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
using Microsoft.Extensions.Options;

namespace EPR.Calculator.API.DataApi.UnitTests.Services;

/// <summary>
///     Unit tests for <see cref="ProducerDataService" /> - the single entry point that replaces separate
///     org/POM streaming calls plus in-process alignment/error-detection. Uses real
///     <see cref="ProducerErrorDetector" />/<see cref="ProducerPomAligner" /> instances (cheap, pure
///     components) alongside pass-through fakes for the rest, so these tests exercise the actual
///     ordering: streaming -> file selection -> obligation/eligibility/flags -> mapping -> error
///     detection -> excluding unmatched org/subs from alignment -> dedupe -> align.
/// </summary>
[TestClass]
public class ProducerDataServiceTests
{
    [TestMethod]
    public async Task GetProducerData_HappyPath_ReturnsProducerRecord()
    {
        var submitterId = Guid.NewGuid().ToString();

        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation
            {
                OrganisationId = 1,
                OrganisationName = "Org Co",
                SubmitterId = submitterId,
                SubmissionPeriodYear = 2024,
                RegulatorStatus = "Granted",
                OrganisationSize = "L"
            },
            ObligationStatus = "O",
            HasH1 = true,
            HasH2 = true
        };

        var pom = new PayCalPom
        {
            OrganisationId = 1,
            RegulatorStatus = "Accepted",
            OrganisationSize = "L",
            SubmitterId = submitterId,
            PackagingType = "HH",
            PackagingMaterial = "PL",
            SubmissionPeriod = "2024-P1",
            PackagingMaterialWeight = 1000
        };

        var service = CreateService(orgs: [org], poms: [pom]);

        var result = await service.GetProducerData(2024, cutOffDate: null, materialCodes: ["PL"]);

        result.Count.ShouldBe(1);
        result[0].OrganisationId.ShouldBe(1);
        result[0].ReportedMaterials.Count.ShouldBe(1);
        result[0].ReportedMaterials[0].MaterialCode.ShouldBe("PL");
        result[0].Errors.ShouldBeEmpty();
        result[0].Warnings.ShouldBeEmpty();
        result[0].IsError.ShouldBeFalse();
    }

    [TestMethod]
    public async Task GetProducerData_ObligationDeterminationRunsBeforeMapping()
    {
        var submitterId = Guid.NewGuid().ToString();
        var rawOrganisation = new PayCalOrganisation { OrganisationId = 1, OrganisationName = "Org Co", SubmitterId = submitterId, SubmissionPeriodYear = 2024, RegulatorStatus = "Granted", OrganisationSize = "L" };

        var mockDeterminer = new Mock<IProducerObligationDeterminer>();
        mockDeterminer
            .Setup(d => d.Determine(It.Is<IReadOnlyList<PayCalOrganisation>>(l => l.Count == 1 && l[0] == rawOrganisation)))
            .Returns([new DeterminedOrganisation { Org = rawOrganisation, ObligationStatus = "O", NumDaysObligated = 42 }]);

        var service = CreateService(orgsStream: ToAsyncEnumerable([rawOrganisation]), poms: [], determiner: mockDeterminer.Object);

        var result = await service.GetProducerData(2024, null, []);

        // The org only becomes a record at all because the determiner returned ObligationStatus "O" -
        // that's what the aligner requires - so its presence here, with the determiner's DaysObligated,
        // is itself evidence obligation determination ran before mapping.
        result.Count.ShouldBe(1);
        result[0].DaysObligated.ShouldBe(42);
        mockDeterminer.VerifyAll();
    }

    [TestMethod]
    public async Task GetProducerData_HardErroredOrganisation_HasNoReportedMaterials_ButHasError()
    {
        var submitterId = Guid.NewGuid().ToString();

        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation
            {
                OrganisationId = 1,
                OrganisationName = "Org Co",
                SubmitterId = submitterId,
                SubmissionPeriodYear = 2024,
                RegulatorStatus = "Granted",
                OrganisationSize = "L"
            },
            ObligationStatus = "E",
            ErrorCode = "some synapse error",
            HasH1 = false,
            HasH2 = false
        };

        var pom = new PayCalPom
        {
            OrganisationId = 1,
            RegulatorStatus = "Accepted",
            OrganisationSize = "L",
            SubmitterId = submitterId,
            PackagingType = "HH",
            PackagingMaterial = "PL",
            SubmissionPeriod = "2024-P1",
            PackagingMaterialWeight = 1000
        };

        var service = CreateService(orgs: [org], poms: [pom]);

        var result = await service.GetProducerData(2024, null, ["PL"]);

        // The org is obligation-status "E" and has a matching POM, so it's a hard error - it should
        // never reach Align, even though a matching POM exists.
        result.Count.ShouldBe(1);
        result[0].OrganisationId.ShouldBe(1);
        result[0].ReportedMaterials.ShouldBeEmpty();
        result[0].Errors.Count.ShouldBe(1);
        result[0].Errors[0].ErrorCode.ShouldBe("some synapse error");
        result[0].Errors[0].IsWarning.ShouldBeFalse();
        result[0].Errors[0].HasPom.ShouldBeTrue();
        result[0].IsError.ShouldBeTrue();
    }

    [TestMethod]
    public async Task GetProducerData_HardErroredOrganisation_WithNoPomMatch_IsStillReturnedAsError()
    {
        // DataApi can't see billing history, so it can't decide whether a no-POM-match error is still
        // worth surfacing (e.g. the organisation was invoiced in a previous run) - it always includes
        // it, flagged with HasPom = false, and leaves that decision to the caller.
        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation
            {
                OrganisationId = 1,
                OrganisationName = "Org Co",
                SubmitterId = Guid.NewGuid().ToString(),
                SubmissionPeriodYear = 2024,
                RegulatorStatus = "Granted",
                OrganisationSize = "L"
            },
            ObligationStatus = "E",
            ErrorCode = "some synapse error",
            HasH1 = false,
            HasH2 = false
        };

        var service = CreateService(orgs: [org], poms: []);

        var result = await service.GetProducerData(2024, null, []);

        result.Count.ShouldBe(1);
        result[0].OrganisationId.ShouldBe(1);
        result[0].ReportedMaterials.ShouldBeEmpty();
        result[0].Errors.Count.ShouldBe(1);
        result[0].Errors[0].HasPom.ShouldBeFalse();
    }

    [TestMethod]
    public async Task GetProducerData_ObligatedWarning_IsIncludedInBothProducersAndErrors()
    {
        var submitterId = Guid.NewGuid().ToString();

        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation
            {
                OrganisationId = 1,
                OrganisationName = "Org Co",
                SubmitterId = submitterId,
                SubmissionPeriodYear = 2024,
                RegulatorStatus = "Granted",
                OrganisationSize = "L"
            },
            ObligationStatus = "O",
            ErrorCode = "some warning",
            HasH1 = true,
            HasH2 = true
        };

        var pom = new PayCalPom
        {
            OrganisationId = 1,
            RegulatorStatus = "Accepted",
            OrganisationSize = "L",
            SubmitterId = submitterId,
            PackagingType = "HH",
            PackagingMaterial = "PL",
            SubmissionPeriod = "2024-P1",
            PackagingMaterialWeight = 1000
        };

        var service = CreateService(orgs: [org], poms: [pom]);

        var result = await service.GetProducerData(2024, null, ["PL"]);

        // A warning is kept in calculation - the org/sub should get both its POM data and the warning
        // on the same record.
        result.Count.ShouldBe(1);
        result[0].OrganisationId.ShouldBe(1);
        result[0].ReportedMaterials.Count.ShouldBe(1);
        result[0].Errors.ShouldBeEmpty();

        result[0].Warnings.Count.ShouldBe(1);
        result[0].Warnings[0].IsWarning.ShouldBeTrue();
        result[0].Warnings[0].ErrorCode.ShouldBe("some warning");
        result[0].Warnings[0].HasPom.ShouldBeTrue();

        // A warning alone must not flip IsError - it's the two-way split consumers rely on to tell a
        // genuine calculation participant apart from a row that exists only to carry error data.
        result[0].IsError.ShouldBeFalse();
    }

    [TestMethod]
    public async Task GetProducerData_NonReportablePackaging_DoesNotReachErrorDetectionOrAlignment()
    {
        // sp_GetPaycalPomData filtered out non-reportable packaging types before any consumer saw
        // them; a POM for a subsidiary with no registration must not raise "Missing Registration Data"
        // when it isn't a reportable type.
        var submitterId = Guid.NewGuid().ToString();

        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation
            {
                OrganisationId = 1, OrganisationName = "Org Co",
                SubmitterId = submitterId, RegulatorStatus = "Granted", SubmissionPeriodYear = 2024,
                OrganisationSize = "L"
            },
            ObligationStatus = "O", HasH1 = true, HasH2 = true
        };

        var reportablePom = new PayCalPom
        {
            OrganisationId = 1, RegulatorStatus = "Accepted", OrganisationSize = "L", SubmitterId = submitterId, PackagingType = "HH", PackagingMaterial = "PL",
            SubmissionPeriod = "2024-P1", PackagingMaterialWeight = 1000
        };
        var nonReportablePom = new PayCalPom
        {
            OrganisationId = 1, RegulatorStatus = "Accepted", OrganisationSize = "L", SubsidiaryId = "99", SubmitterId = submitterId, PackagingType = "NH",
            PackagingMaterial = "AL", SubmissionPeriod = "2024-P1", PackagingMaterialWeight = 500
        };

        var service = CreateService(orgs: [org], poms: [reportablePom, nonReportablePom]);

        var result = await service.GetProducerData(2024, null, ["PL"]);

        result.Count.ShouldBe(1);
        result[0].Errors.ShouldBeEmpty();
        result[0].Warnings.ShouldBeEmpty();
        result[0].ReportedMaterials.ShouldHaveSingleItem().MaterialCode.ShouldBe("PL");
    }

    [TestMethod]
    public async Task GetProducerData_WithUnrecognisedRamRagRating_TreatsWeightAsRed()
    {
        // A rating value that isn't one of the six known codes (unlike a blank/missing rating, which
        // is dropped from every bucket) is treated as Red rather than rejecting the row outright.
        var submitterId = Guid.NewGuid().ToString();

        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation
            {
                OrganisationId = 1, OrganisationName = "Org Co",
                SubmitterId = submitterId, SubmissionPeriodYear = 2024, RegulatorStatus = "Granted",
                OrganisationSize = "L"
            },
            ObligationStatus = "O", HasH1 = true, HasH2 = true
        };
        var pom = new PayCalPom
        {
            OrganisationId = 1, RegulatorStatus = "Accepted", OrganisationSize = "L", SubmitterId = submitterId, PackagingType = "HH", PackagingMaterial = "PL",
            SubmissionPeriod = "2024-P1", PackagingMaterialWeight = 1000, RamRagRating = "Not-A-Real-Rating"
        };

        var service = CreateService(orgs: [org], poms: [pom]);

        var result = await service.GetProducerData(2024, null, ["PL"]);

        var material = result.Single().ReportedMaterials.ShouldHaveSingleItem();
        material.TotalWeight.ShouldBe(1000d);
        material.RedWeight.ShouldBe(1000d);
        material.AmberWeight.ShouldBe(0d);
        material.GreenWeight.ShouldBe(0d);
    }

    [TestMethod]
    [DataRow("HH", "PL", true)]
    [DataRow("CW", "PL", true)]
    [DataRow("PB", "PL", true)]
    [DataRow("HDC", "GL", true)]
    [DataRow("HDC", "PL", false)]
    [DataRow("NH", "PL", false)]
    public async Task GetProducerData_ReportsPackagingOnlyWhenReportable(string packagingType, string material, bool expectedReported)
    {
        var submitterId = Guid.NewGuid().ToString();

        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation
            {
                OrganisationId = 1, OrganisationName = "Org Co",
                SubmitterId = submitterId, RegulatorStatus = "Granted", SubmissionPeriodYear = 2024,
                OrganisationSize = "L"
            },
            ObligationStatus = "O", HasH1 = true, HasH2 = true
        };
        var pom = new PayCalPom
        {
            OrganisationId = 1, RegulatorStatus = "Accepted", OrganisationSize = "L", SubmitterId = submitterId, PackagingType = packagingType, PackagingMaterial = material,
            SubmissionPeriod = "2024-P1", PackagingMaterialWeight = 1000
        };

        var service = CreateService(orgs: [org], poms: [pom]);

        var result = await service.GetProducerData(2024, null, [material]);

        result.Count.ShouldBe(1);
        (result[0].ReportedMaterials.Count > 0).ShouldBe(expectedReported);
    }

    [TestMethod]
    public async Task GetProducerData_PomWithNoRegistrationAtAll_StillReturnsMissingRegistrationError()
    {
        // No PayCalOrganisation at all for this org - the registration is missing entirely, not just
        // mismatched to a different subsidiary/submitter. There's no organisation row to attach the
        // error to, so it gets a best-effort empty identity rather than being silently dropped.
        var pom = new PayCalPom
        {
            OrganisationId = 99,
            RegulatorStatus = "Accepted",
            OrganisationSize = "L",
            SubsidiaryId = "SUB",
            SubmitterId = Guid.NewGuid().ToString(),
            PackagingType = "HH",
            PackagingMaterial = "PL",
            SubmissionPeriod = "2024-P1",
            PackagingMaterialWeight = 1000
        };

        var service = CreateService(orgs: [], poms: [pom]);

        var result = await service.GetProducerData(2024, null, ["PL"]);

        result.Count.ShouldBe(1);
        result[0].OrganisationId.ShouldBe(99);
        result[0].SubsidiaryId.ShouldBe("SUB");
        result[0].ProducerName.ShouldBe(string.Empty);
        result[0].ReportedMaterials.ShouldBeEmpty();
        result[0].Errors.Count.ShouldBe(1);
        result[0].Errors[0].ErrorCode.ShouldBe("Missing Registration Data");
        result[0].IsError.ShouldBeTrue();
    }

    [TestMethod]
    public async Task GetProducerData_PomForSubsidiaryWithNoRegistration_DoesNotBorrowParentsIdentity()
    {
        // The parent organisation itself has a registration - only the subsidiary the POM was
        // submitted under is missing one. The subsidiary's error record must not borrow the
        // parent's name/leaver code, since neither tells us anything true about the subsidiary.
        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation
            {
                OrganisationId = 1,
                OrganisationName = "Parent Co",
                StatusCode = "01",
                SubmitterId = Guid.NewGuid().ToString(),
                SubmissionPeriodYear = 2024,
                RegulatorStatus = "Granted",
                OrganisationSize = "L"
            },
            ObligationStatus = "O",
            HasH1 = true,
            HasH2 = true
        };

        var pom = new PayCalPom
        {
            OrganisationId = 1,
            RegulatorStatus = "Accepted",
            OrganisationSize = "L",
            SubsidiaryId = "SUB",
            SubmitterId = Guid.NewGuid().ToString(),
            PackagingType = "HH",
            PackagingMaterial = "PL",
            SubmissionPeriod = "2024-P1",
            PackagingMaterialWeight = 1000
        };

        var service = CreateService(orgs: [org], poms: [pom]);

        var result = await service.GetProducerData(2024, null, ["PL"]);

        var subsidiaryRecord = result.Single(r => r.SubsidiaryId == "SUB");
        subsidiaryRecord.ProducerName.ShouldBe(string.Empty);
        subsidiaryRecord.StatusCode.ShouldBeNull();
        subsidiaryRecord.Errors.ShouldHaveSingleItem().ErrorCode.ShouldBe("Missing Registration Data");

        var parentRecord = result.Single(r => r.SubsidiaryId is null);
        parentRecord.ProducerName.ShouldBe("Parent Co");
        parentRecord.StatusCode.ShouldBe("01");
    }

    [TestMethod]
    public async Task GetProducerData_OrdersOrganisationsDeterministicallyBeforeObligationDetermination()
    {
        const string submitterA = "00000000-0000-0000-0000-00000000000a";
        const string submitterB = "00000000-0000-0000-0000-00000000000b";
        var orgTwo = new PayCalOrganisation { OrganisationId = 2, OrganisationName = "Two", SubmitterId = submitterA, SubmissionPeriodYear = 2024, RegulatorStatus = "Granted", OrganisationSize = "L" };
        var orgOneSubmitterB = new PayCalOrganisation { OrganisationId = 1, OrganisationName = "One B", SubmitterId = submitterB, SubmissionPeriodYear = 2024, RegulatorStatus = "Granted", OrganisationSize = "L" };
        var orgOneSubmitterA = new PayCalOrganisation { OrganisationId = 1, OrganisationName = "One A", SubmitterId = submitterA, SubmissionPeriodYear = 2024, RegulatorStatus = "Granted", OrganisationSize = "L" };

        IReadOnlyList<PayCalOrganisation>? determined = null;
        var mockDeterminer = new Mock<IProducerObligationDeterminer>();
        mockDeterminer
            .Setup(d => d.Determine(It.IsAny<IReadOnlyList<PayCalOrganisation>>()))
            .Callback((IReadOnlyList<PayCalOrganisation> orgs) => determined = orgs)
            .Returns([]);

        var service = CreateService(orgsStream: ToAsyncEnumerable([orgTwo, orgOneSubmitterB, orgOneSubmitterA]), poms: [], determiner: mockDeterminer.Object);

        await service.GetProducerData(2024, null, []);

        determined.ShouldNotBeNull();
        determined.ShouldBe([orgOneSubmitterA, orgOneSubmitterB, orgTwo]);
    }

    [TestMethod]
    public async Task GetProducerData_PicksLatestRegistrationRegardlessOfSize_ThenKeepsOnlyLargeOrganisations()
    {
        var submitterId = Guid.NewGuid().ToString();
        // The original is Granted; the later resubmission is Accepted.
        PayCalOrganisation Registration(int organisationId, string fileName, int day, string size, bool isResubmission) => new()
        {
            OrganisationId = organisationId, OrganisationName = $"Org {organisationId}", SubmitterId = submitterId, SubmissionPeriodYear = 2024,
            RegulatorStatus = isResubmission ? "Accepted" : "Granted", IsResubmission = isResubmission,
            FileName = fileName, CreatedDateTime = new DateTime(2024, 1, day), OrganisationSize = size
        };

        var nowSmall = new[] { Registration(1, "org1-old", 1, "L", isResubmission: false), Registration(1, "org1-new", 2, "S", isResubmission: true) };
        var nowLarge = new[] { Registration(2, "org2-old", 1, "S", isResubmission: false), Registration(2, "org2-new", 2, "L", isResubmission: true) };

        IReadOnlyList<PayCalOrganisation>? determined = null;
        var mockDeterminer = new Mock<IProducerObligationDeterminer>();
        mockDeterminer
            .Setup(d => d.Determine(It.IsAny<IReadOnlyList<PayCalOrganisation>>()))
            .Callback((IReadOnlyList<PayCalOrganisation> orgs) => determined = orgs)
            .Returns([]);

        var service = CreateService(orgsStream: ToAsyncEnumerable([.. nowSmall, .. nowLarge]), poms: [], determiner: mockDeterminer.Object);

        await service.GetProducerData(2024, null, []);

        determined.ShouldNotBeNull();
        determined.ShouldBe([nowLarge[1]]);
    }

    [TestMethod]
    public async Task GetProducerData_SmallLineItemsInWinningPomFile_DoNotReachEligibility()
    {
        var submitterId = Guid.NewGuid().ToString();
        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation { OrganisationId = 1, OrganisationName = "Org Co", SubmitterId = submitterId, SubmissionPeriodYear = 2024, RegulatorStatus = "Granted", OrganisationSize = "L" },
            ObligationStatus = "O",
            HasH1 = true,
            HasH2 = true
        };
        PayCalPom LineItem(string? size, double weight) => new()
        {
            OrganisationId = 1, RegulatorStatus = "Accepted", SubmitterId = submitterId, SubmissionPeriod = "2024-P1", PackagingType = "HH", PackagingMaterial = "PL",
            PackagingMaterialWeight = weight, FileName = "pom-file", CreatedDateTime = new DateTime(2024, 1, 1), OrganisationSize = size
        };

        IReadOnlyList<PayCalPom>? eligibilityInput = null;
        var mockEligibilityFilter = new Mock<IPomEligibilityFilter>();
        mockEligibilityFilter
            .Setup(f => f.Filter(It.IsAny<IReadOnlyList<PayCalPom>>()))
            .Callback((IReadOnlyList<PayCalPom> poms) => eligibilityInput = poms)
            .Returns((IReadOnlyList<PayCalPom> poms) => poms);

        var service = CreateService(orgs: [org], poms: [LineItem("L", 1000), LineItem("S", 500), LineItem(null, 250)], eligibilityFilter: mockEligibilityFilter.Object);

        var result = await service.GetProducerData(2024, null, ["PL"]);

        eligibilityInput.ShouldNotBeNull();
        eligibilityInput.Select(p => p.OrganisationSize).ShouldBe(["L"]);
        result.Single().ReportedMaterials.Single().TotalWeight.ShouldBe(1000);
    }

    [TestMethod]
    public async Task GetProducerData_LaterSmallPomFile_ReplacesEarlierLargeFile()
    {
        var submitterId = Guid.NewGuid().ToString();
        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation { OrganisationId = 1, OrganisationName = "Org Co", SubmitterId = submitterId, SubmissionPeriodYear = 2024, RegulatorStatus = "Granted", OrganisationSize = "L" },
            ObligationStatus = "O",
            HasH1 = true,
            HasH2 = true
        };
        PayCalPom LineItem(string fileName, int day, string size) => new()
        {
            OrganisationId = 1, RegulatorStatus = "Accepted", SubmitterId = submitterId, SubmissionPeriod = "2024-P1", PackagingType = "HH", PackagingMaterial = "PL",
            PackagingMaterialWeight = 1000, FileName = fileName, CreatedDateTime = new DateTime(2024, 1, day), OrganisationSize = size
        };

        var service = CreateService(orgs: [org], poms: [LineItem("earlier-large", 1, "L"), LineItem("later-small", 2, "S")]);

        var result = await service.GetProducerData(2024, null, ["PL"]);

        result.Single().ReportedMaterials.ShouldBeEmpty();
    }

    [TestMethod]
    [DataRow("L", "HH", "L", "HH", new[] { "2024-P1", "2024-P4" }, DisplayName = "Large H1 and H2 with household: both halves calculated")]
    [DataRow("L", "HH", "S", "HH", new string[0], DisplayName = "Small H2: producer excluded")]
    [DataRow("S", "HH", "L", "HH", new string[0], DisplayName = "Small H1: producer excluded")]
    [DataRow("S", "HH", "S", "HH", new string[0], DisplayName = "Small H1 and H2: producer excluded")]
    [DataRow("L", "HH", "L", "NH", new[] { "2024-P1" }, DisplayName = "Large H2 with no household packaging: still counts, H1 calculated")]
    public async Task GetProducerData_ProducerIsCalculatedOnlyWhenH1AndH2FilesAreBothLarge(
        string h1Size, string h1PackagingType, string h2Size, string h2PackagingType, string[] expectedPeriods)
    {
        var submitterId = Guid.NewGuid().ToString();
        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation { OrganisationId = 1, OrganisationName = "Org Co", SubmitterId = submitterId, SubmissionPeriodYear = 2024, RegulatorStatus = "Granted", OrganisationSize = "L" },
            ObligationStatus = "O",
            // The real flags calculator reads every winning POM row whatever its size, so both are set.
            HasH1 = true,
            HasH2 = true
        };
        PayCalPom LineItem(string submissionPeriod, string fileName, int day, string size, string packagingType) => new()
        {
            OrganisationId = 1, RegulatorStatus = "Accepted", SubmitterId = submitterId, SubmissionPeriod = submissionPeriod, PackagingType = packagingType, PackagingMaterial = "PL",
            PackagingMaterialWeight = 100, FileName = fileName, CreatedDateTime = new DateTime(2024, 1, day), OrganisationSize = size
        };

        var service = CreateService(
            orgs: [org],
            poms: [LineItem("2024-P1", "h1-file", 1, h1Size, h1PackagingType), LineItem("2024-P4", "h2-file", 2, h2Size, h2PackagingType)],
            eligibilityFilter: new PomEligibilityFilter());

        var result = await service.GetProducerData(2024, null, ["PL"]);

        var record = result.Single();
        record.ReportedMaterials.Select(m => m.SubmissionPeriod).ShouldBe(expectedPeriods, ignoreOrder: true);
        record.ReportedMaterials.ShouldAllBe(m => m.TotalWeight == 100);
        record.Errors.ShouldBeEmpty();
        record.Warnings.ShouldBeEmpty();
    }

    [TestMethod]
    [DataRow("O", DisplayName = "Obligated: not calculated and no error")]
    [DataRow("E", DisplayName = "Not Obligated: no packaging data in the run, so not reported")]
    public async Task GetProducerData_LargeH1AndH2ReplacedBySmallWholeYearFile_ExcludesProducer(string obligationStatus)
    {
        var submitterId = Guid.NewGuid().ToString();
        var org = new FlaggedOrganisation
        {
            Org = new PayCalOrganisation { OrganisationId = 1, OrganisationName = "Org Co", SubmitterId = submitterId, SubmissionPeriodYear = 2026, RegulatorStatus = "Accepted", OrganisationSize = "L" },
            ObligationStatus = obligationStatus,
            ErrorCode = obligationStatus == "E" ? "Not Obligated" : null,
            HasH1 = true,
            HasH2 = false
        };
        PayCalPom LineItem(string submissionPeriod, int month, string size) => new()
        {
            OrganisationId = 1, RegulatorStatus = "Accepted", SubmitterId = submitterId, SubmissionPeriod = submissionPeriod, PackagingType = "HH", PackagingMaterial = "PL",
            PackagingMaterialWeight = 100, FileName = submissionPeriod, CreatedDateTime = new DateTime(2026, month, 1), OrganisationSize = size
        };

        var service = CreateService(
            orgs: [org],
            poms: [LineItem("2025-H1", 1, "L"), LineItem("2025-H2", 2, "L"), LineItem("2025-P0", 3, "S")],
            eligibilityFilter: new PomEligibilityFilter());

        var result = await service.GetProducerData(2026, null, ["PL"]);

        var record = result.Single();
        record.ReportedMaterials.ShouldBeEmpty();
        record.Warnings.ShouldBeEmpty();
        record.Errors.ShouldAllBe(e => !e.HasPom);
        record.Errors.Count.ShouldBe(obligationStatus == "E" ? 1 : 0);
    }

    [TestMethod]
    public async Task GetProducerData_WhenBothStreamsFail_Throws()
    {
        var service = CreateService(
            orgsStream: ThrowingAsyncEnumerable<PayCalOrganisation>(new InvalidOperationException("org stream failed")),
            pomsStream: ThrowingAsyncEnumerable<PayCalPom>(new InvalidOperationException("pom stream failed")));

        await Should.ThrowAsync<InvalidOperationException>(async () => await service.GetProducerData(2024, null, []));
    }

    [TestMethod]
    public async Task GetProducerData_WhenAlreadyCancelled_Throws()
    {
        var service = CreateService(orgs: [], poms: []);

        using var cts = new CancellationTokenSource();
        await cts.CancelAsync();

        await Should.ThrowAsync<OperationCanceledException>(async () => await service.GetProducerData(2024, null, [], cts.Token));
    }

    [TestMethod]
    public async Task GetProducerData_WhenLoadTableEnabled_RefreshesLoadTablesFirst()
    {
        var refresher = new Mock<ILoadTableRefresher>();
        var service = CreateService(orgs: [], poms: [], loadTableEnabled: true, loadTableRefresher: refresher.Object);

        await service.GetProducerData(2024, cutOffDate: null, materialCodes: []);

        refresher.Verify(r => r.RefreshAsync(2024, It.IsAny<CancellationToken>()), Times.Once);
    }

    [TestMethod]
    public async Task GetProducerData_WhenLoadTableDisabled_DoesNotRefreshLoadTables()
    {
        var refresher = new Mock<ILoadTableRefresher>();
        var service = CreateService(orgs: [], poms: [], loadTableEnabled: false, loadTableRefresher: refresher.Object);

        await service.GetProducerData(2024, cutOffDate: null, materialCodes: []);

        refresher.Verify(r => r.RefreshAsync(It.IsAny<int>(), It.IsAny<CancellationToken>()), Times.Never);
    }

    // "Missing Registration Data" when a producer has POM but no usable registration. These use the
    // real PomEligibilityFilter, AcceptedFileSelector and ProducerObligationDeterminer, so a POM is
    // only dropped before error detection for the reasons the real pipeline drops it.

    private const int RelativeYear = 2025;
    private const string SubmitterA = "00000000-0000-0000-0000-00000000000a";
    private const string SubmitterB = "00000000-0000-0000-0000-00000000000b";
    private const string MissingRegistration = "Missing Registration Data";

    private static FlaggedOrganisation Registration(
        int organisationId,
        string regulatorStatus,
        string submitterId = SubmitterA,
        string? subsidiaryId = null,
        string fileName = "reg-file",
        DateTime? created = null,
        bool isResubmission = false) => new()
    {
        Org = new PayCalOrganisation
        {
            OrganisationId = organisationId,
            SubsidiaryId = subsidiaryId,
            OrganisationName = $"Org {organisationId}",
            SubmitterId = submitterId,
            SubmissionPeriodYear = RelativeYear,
            RegulatorStatus = regulatorStatus,
            OrganisationSize = "L",
            FileName = fileName,
            CreatedDateTime = created ?? new DateTime(RelativeYear, 2, 1),
            IsResubmission = isResubmission
        },
        // Ignored by the real determiner; only HasH1/HasH2 are read (by the flags calculator mock).
        ObligationStatus = string.Empty,
        HasH1 = true,
        HasH2 = true
    };

    private static PayCalPom AcceptedPom(
        int organisationId,
        string half,
        string submitterId = SubmitterA,
        string? subsidiaryId = null,
        string size = "L",
        string packagingType = "HH") => new()
    {
        OrganisationId = organisationId,
        SubsidiaryId = subsidiaryId,
        SubmitterId = submitterId,
        SubmissionPeriod = half == "H1" ? "2024-P1" : "2024-P4",
        RegulatorStatus = "Accepted",
        OrganisationSize = size,
        PackagingType = packagingType,
        PackagingMaterial = "PL",
        PackagingMaterialWeight = 1000,
        FileName = $"pom-{organisationId}-{submitterId}-{half}",
        CreatedDateTime = new DateTime(2024, 8, 1)
    };

    private static PayCalPom[] AcceptedH1AndH2(int organisationId, string submitterId = SubmitterA, string? subsidiaryId = null) =>
        [AcceptedPom(organisationId, "H1", submitterId, subsidiaryId), AcceptedPom(organisationId, "H2", submitterId, subsidiaryId)];

    private static ProducerDataService CreateRealPipelineService(IReadOnlyList<FlaggedOrganisation> registrations, IReadOnlyList<PayCalPom> poms) =>
        CreateService(orgs: registrations, poms: poms, determiner: new ProducerObligationDeterminer(), eligibilityFilter: new PomEligibilityFilter());

    private static void ShouldBeMissingRegistrationOnly(ProducerRecord record)
    {
        record.Errors.ShouldHaveSingleItem().ErrorCode.ShouldBe(MissingRegistration);
        record.ReportedMaterials.ShouldBeEmpty();
    }

    [TestMethod]
    public async Task GetProducerData_NeverRegistered_RaisesMissingRegistrationForEachOrganisationAndSubsidiary()
    {
        var poms = AcceptedH1AndH2(99).Concat(AcceptedH1AndH2(99, subsidiaryId: "SUB-1")).ToList();
        var service = CreateRealPipelineService([], poms);

        var result = await service.GetProducerData(RelativeYear, null, ["PL"]);

        result.Select(r => (r.OrganisationId, r.SubsidiaryId)).ShouldBe([(99, (string?)null), (99, "SUB-1")], ignoreOrder: true);
        foreach (var record in result)
            ShouldBeMissingRegistrationOnly(record);
    }

    [TestMethod]
    public async Task GetProducerData_JoinedSchemeMidYearWithPendingSchemeResubmission_RaisesMissingRegistration()
    {
        // The scheme's Granted original covers org 1 only; its Pending resubmission adds org 2.
        // A Pending resubmission is never selected, so org 2 has no usable registration.
        var schemeGranted = Registration(1, "Granted", fileName: "scheme-v1", created: new DateTime(RelativeYear, 1, 10));
        var schemeResubmissionOrg1 = Registration(1, "Pending", fileName: "scheme-v2", created: new DateTime(RelativeYear, 6, 1), isResubmission: true);
        var schemeResubmissionOrg2 = Registration(2, "Pending", fileName: "scheme-v2", created: new DateTime(RelativeYear, 6, 1), isResubmission: true);

        var service = CreateRealPipelineService(
            [schemeGranted, schemeResubmissionOrg1, schemeResubmissionOrg2],
            [.. AcceptedH1AndH2(1), .. AcceptedH1AndH2(2)]);

        var result = await service.GetProducerData(RelativeYear, null, ["PL"]);

        ShouldBeMissingRegistrationOnly(result.Single(r => r.OrganisationId == 2));
        var billed = result.Single(r => r.OrganisationId == 1);
        billed.Errors.ShouldBeEmpty();
        billed.ReportedMaterials.Sum(m => m.TotalWeight).ShouldBe(2000);
    }

    [TestMethod]
    [DataRow("Queried", false)]
    [DataRow("Refused", false)]
    [DataRow("Pending", false)] // an on-time Pending original
    [DataRow("Rejected", true)]
    [DataRow("Pending", true)]
    public async Task GetProducerData_RegistrationNotApproved_RaisesMissingRegistration(string regulatorStatus, bool isResubmission)
    {
        var registration = Registration(1, regulatorStatus, created: new DateTime(RelativeYear, 6, 1), isResubmission: isResubmission);
        var service = CreateRealPipelineService([registration], AcceptedH1AndH2(1));

        var result = await service.GetProducerData(RelativeYear, null, ["PL"]);

        ShouldBeMissingRegistrationOnly(result.ShouldHaveSingleItem());
    }

    [TestMethod]
    public async Task GetProducerData_OnlyRegistrationCancelled_RaisesNotObligatedWithPom_NotMissingRegistration()
    {
        // HasPom is true, so ErrorReportService keeps "Not Obligated" whether or not the producer was
        // invoiced earlier in the financial year.
        var service = CreateRealPipelineService([Registration(1, "Cancelled")], AcceptedH1AndH2(1));

        var result = await service.GetProducerData(RelativeYear, null, ["PL"]);

        var record = result.ShouldHaveSingleItem();
        var error = record.Errors.ShouldHaveSingleItem();
        error.ErrorCode.ShouldBe("Not Obligated");
        error.HasPom.ShouldBeTrue();
        record.ReportedMaterials.ShouldBeEmpty();
    }

    [TestMethod]
    [DataRow("H1", null)]
    [DataRow("H2", null)]
    [DataRow("H1", "H2")] // H1 from submitter A, H2 from submitter B
    public async Task GetProducerData_IncompletePomYearWithNoRegistration_RaisesNothing(string halfFromA, string? halfFromB)
    {
        // The H1+H2 check drops these before error detection, so no registration error is raised.
        List<PayCalPom> poms = [AcceptedPom(1, halfFromA, SubmitterA)];
        if (halfFromB is not null)
            poms.Add(AcceptedPom(1, halfFromB, SubmitterB));

        var service = CreateRealPipelineService([], poms);

        var result = await service.GetProducerData(RelativeYear, null, ["PL"]);

        result.ShouldBeEmpty();
    }

    [TestMethod]
    [DataRow("S", "HH")] // Small
    [DataRow("L", "NDC")] // a packaging type the calculator doesn't charge
    public async Task GetProducerData_PomNotCalculatedWithNoRegistration_RaisesNothing(string size, string packagingType)
    {
        var poms = new[] { AcceptedPom(1, "H1", size: size, packagingType: packagingType), AcceptedPom(1, "H2", size: size, packagingType: packagingType) };
        var service = CreateRealPipelineService([], poms);

        var result = await service.GetProducerData(RelativeYear, null, ["PL"]);

        result.ShouldBeEmpty();
    }

    [TestMethod]
    public async Task GetProducerData_RegisteredThroughDifferentSubmitter_StillRaisesMissingRegistration()
    {
        // Registered by submitter A, POM from submitter B only: the match is on submitter as well as organisation.
        var service = CreateRealPipelineService([Registration(1, "Granted", SubmitterA)], AcceptedH1AndH2(1, SubmitterB));

        var result = await service.GetProducerData(RelativeYear, null, ["PL"]);

        var record = result.ShouldHaveSingleItem();
        record.Errors.Select(e => e.ErrorCode).ShouldContain(MissingRegistration);
        record.ReportedMaterials.ShouldBeEmpty();
    }

    [TestMethod]
    [DataRow("Granted", "2025-02-01")]
    [DataRow("Pending", "2026-01-02")] // a late Pending original: created on or after 1 Jan of Y+1
    public async Task GetProducerData_UsableRegistration_IsBilledWithNoErrors(string regulatorStatus, string createdDate)
    {
        var created = DateTime.Parse(createdDate, CultureInfo.InvariantCulture);
        var service = CreateRealPipelineService([Registration(1, regulatorStatus, created: created)], AcceptedH1AndH2(1));

        var result = await service.GetProducerData(RelativeYear, null, ["PL"]);

        var record = result.ShouldHaveSingleItem();
        record.Errors.ShouldBeEmpty();
        record.ReportedMaterials.Sum(m => m.TotalWeight).ShouldBe(2000);
    }

    private static ProducerDataService CreateService(
        IReadOnlyList<FlaggedOrganisation>? orgs = null,
        IReadOnlyList<PayCalPom>? poms = null,
        IAsyncEnumerable<PayCalOrganisation>? orgsStream = null,
        IAsyncEnumerable<PayCalPom>? pomsStream = null,
        IProducerObligationDeterminer? determiner = null,
        IPomEligibilityFilter? eligibilityFilter = null,
        bool loadTableEnabled = false,
        ILoadTableRefresher? loadTableRefresher = null)
    {
        var flaggedOrgs = orgs ?? [];

        var mockOrgHandler = new Mock<IStreamOrganisationsRequestHandler>();
        mockOrgHandler
            .Setup(h => h.Handle(It.IsAny<int>(), It.IsAny<CancellationToken>()))
            .Returns(() => orgsStream ?? ToAsyncEnumerable(flaggedOrgs.Select(o => o.Org).ToList()));

        // Handle() is invoked twice by StreamPoms (once to pick winning files, once to buffer their
        // rows), so hand out a fresh enumerable each time.
        var mockPomHandler = new Mock<IStreamPomsRequestHandler>();
        mockPomHandler
            .Setup(h => h.Handle(It.IsAny<int>(), It.IsAny<CancellationToken>()))
            .Returns(() => pomsStream ?? ToAsyncEnumerable(poms ?? []));

        // The real selector is a cheap pure component - the fixtures leave file names null, so every
        // group's sole candidate wins and nothing is filtered out, matching the previous pass-through.
        var selector = new AcceptedFileSelector(
            Microsoft.Extensions.Options.Options.Create(new CalculatorDataApiOptions { LateSubmissionsAfterMonth = 12, EnableFreeRiders = true }),
            Microsoft.Extensions.Logging.Abstractions.NullLogger<AcceptedFileSelector>.Instance);

        IPomEligibilityFilter eligibilityFilterToUse;
        if (eligibilityFilter is not null)
        {
            eligibilityFilterToUse = eligibilityFilter;
        }
        else
        {
            var mockEligibilityFilter = new Mock<IPomEligibilityFilter>();
            mockEligibilityFilter
                .Setup(f => f.Filter(It.IsAny<IReadOnlyList<PayCalPom>>()))
                .Returns((IReadOnlyList<PayCalPom> poms) => poms);
            eligibilityFilterToUse = mockEligibilityFilter.Object;
        }

        // Looks up HasH1/HasH2 from flaggedOrgs by (OrganisationId, SubsidiaryId, SubmitterId) rather
        // than just handing flaggedOrgs back directly, so it still works when a test supplies its own
        // determiner mock returning organisations that don't come from flaggedOrgs at all (falling back
        // to false/false, matching OrganisationPeriodFlagsCalculator's real behaviour for a no-match).
        var mockFlagsCalculator = new Mock<IOrganisationPeriodFlagsCalculator>();
        mockFlagsCalculator
            .Setup(c => c.ApplyPeriodFlags(It.IsAny<IReadOnlyList<DeterminedOrganisation>>(), It.IsAny<IReadOnlyList<PayCalPom>>()))
            .Returns((IReadOnlyList<DeterminedOrganisation> determined, IReadOnlyList<PayCalPom> _) =>
            {
                // GroupBy first: a fixture can supply several files (e.g. an original and its
                // resubmission) for the same org/subsidiary/submitter.
                var flagsByKey = flaggedOrgs
                    .GroupBy(o => (o.Org.OrganisationId, o.Org.SubsidiaryId, o.Org.SubmitterId))
                    .ToDictionary(files => files.Key, files => (files.First().HasH1, files.First().HasH2));

                return determined
                    .Select(d =>
                    {
                        var (hasH1, hasH2) = flagsByKey.GetValueOrDefault((d.Org.OrganisationId, d.Org.SubsidiaryId, d.Org.SubmitterId));
                        return new FlaggedOrganisation
                        {
                            Org = d.Org,
                            ObligationStatus = d.ObligationStatus,
                            NumDaysObligated = d.NumDaysObligated,
                            ErrorCode = d.ErrorCode,
                            HasH1 = hasH1,
                            HasH2 = hasH2
                        };
                    })
                    .ToImmutableList();
            });

        var mockDeterminer = determiner is null ? new Mock<IProducerObligationDeterminer>() : null;
        mockDeterminer?
            .Setup(d => d.Determine(It.IsAny<IReadOnlyList<PayCalOrganisation>>()))
            .Returns((IReadOnlyList<PayCalOrganisation> _) => flaggedOrgs
                .Select(o => new DeterminedOrganisation { Org = o.Org, ObligationStatus = o.ObligationStatus, NumDaysObligated = o.NumDaysObligated, ErrorCode = o.ErrorCode })
                .ToList());

        // The load-table stage's DB behaviour is exercised in the integration tests; here the source
        // reads straight from the mocked handlers and the refresher is a mock so these tests can
        // assert the routing (RefreshAsync runs only when the option is on).
        var dataSource = new CommonDataApiSource(mockOrgHandler.Object, mockPomHandler.Object);
        var loadOptions = Options.Create(new DataApiLoadOptions { Enabled = loadTableEnabled });

        var pipeline = new ProducerDataPipelineServices(
            selector,
            determiner ?? mockDeterminer!.Object,
            eligibilityFilterToUse,
            mockFlagsCalculator.Object,
            new ProducerErrorDetector(),
            new ProducerPomAligner());

        return new ProducerDataService(
            dataSource,
            pipeline,
            loadTableRefresher ?? Mock.Of<ILoadTableRefresher>(),
            loadOptions);
    }

    private static async IAsyncEnumerable<T> ToAsyncEnumerable<T>(
        IReadOnlyList<T> items,
        [EnumeratorCancellation] CancellationToken cancellationToken = default)
    {
        await Task.Yield();
        cancellationToken.ThrowIfCancellationRequested();

        foreach (var item in items)
        {
            yield return item;
            await Task.Yield();
        }
    }

    private static async IAsyncEnumerable<T> ThrowingAsyncEnumerable<T>(
        Exception exception,
        [EnumeratorCancellation] CancellationToken cancellationToken = default)
    {
        await Task.Yield();
        cancellationToken.ThrowIfCancellationRequested();
        throw exception;
#pragma warning disable CS0162
        yield break;
#pragma warning restore CS0162
    }
}
