using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Services;
using Microsoft.Data.Sqlite;
using Microsoft.EntityFrameworkCore;

namespace EPR.Calculator.API.UnitTests.Services;

/// <summary>
///     Uses SQLite rather than the in-memory provider, as resetting uses ExecuteUpdate and ExecuteDelete.
/// </summary>
[TestClass]
public class BillingFileServiceResetBillingTests
{
    private const int RunId = 1;
    private const int OtherRunId = 2;

    private SqliteConnection connection = null!;
    private ApplicationDBContext dbContext = null!;
    private BillingFileService service = null!;

    [TestInitialize]
    public void TestInitialize()
    {
        connection = new SqliteConnection("Data Source=:memory:");
        connection.Open();

        dbContext = new ApplicationDBContext(new DbContextOptionsBuilder<ApplicationDBContext>().UseSqlite(connection).Options);
        dbContext.Database.EnsureCreated();

        service = new BillingFileService(dbContext, new Mock<IBlobStorageService>().Object);

        dbContext.CalculatorRunRelativeYears.Add(new CalculatorRunRelativeYear { Value = new RelativeYear(2024) });
        foreach (var runId in new[] { RunId, OtherRunId })
        {
            dbContext.CalculatorRuns.Add(new CalculatorRun
            {
                Id = runId,
                Name = $"Run {runId}",
                Classification = RunClassification.Initial,
                RelativeYear = new RelativeYear(2024),
                BillingRunStatus = BillingRunStatus.Completed,
                BillingRunStartedAt = DateTime.UtcNow,
            });
            dbContext.ProducerResultFileSuggestedBillingInstruction.Add(new ProducerResultFileSuggestedBillingInstruction
            {
                CalculatorRunId = runId,
                ProducerId = 100,
                SuggestedBillingInstruction = "INITIAL",
                BillingInstructionAcceptReject = "Rejected",
                ReasonForRejection = "Wrong amount",
                LastModifiedAcceptReject = DateTime.UtcNow,
                LastModifiedAcceptRejectBy = "Test user",
            });
            dbContext.CalculatorRunCsvFileMetadata.AddRange(
                new CalculatorRunCsvFileMetadata { CalculatorRunId = runId, FileName = $"{runId}-results.csv", BlobUri = "results" },
                new CalculatorRunCsvFileMetadata { CalculatorRunId = runId, FileName = $"{runId}-billing.csv", BlobUri = "billing" });
            dbContext.CalculatorRunBillingFileMetadata.Add(new CalculatorRunBillingFileMetadata
            {
                CalculatorRunId = runId,
                BillingCsvFileName = $"{runId}-billing.csv",
                BillingJsonFileName = $"{runId}-billing.json",
                BillingFileCreatedDate = DateTime.UtcNow,
                BillingFileCreatedBy = "Test user",
            });
        }

        dbContext.SaveChanges();
    }

    [TestCleanup]
    public void TestCleanup()
    {
        dbContext.Dispose();
        connection.Dispose();
    }

    [TestMethod]
    public async Task ResetBillingAsync_ClearsTheRunsDecisions()
    {
        // Act
        await service.ResetBillingAsync(dbContext.CalculatorRuns.Single(r => r.Id == RunId), CancellationToken.None);

        // Assert
        var instruction = await dbContext.ProducerResultFileSuggestedBillingInstruction.AsNoTracking().SingleAsync(x => x.CalculatorRunId == RunId);
        instruction.BillingInstructionAcceptReject.ShouldBeNull();
        instruction.ReasonForRejection.ShouldBeNull();
        instruction.LastModifiedAcceptReject.ShouldBeNull();
        instruction.LastModifiedAcceptRejectBy.ShouldBeNull();
        instruction.SuggestedBillingInstruction.ShouldBe("INITIAL");
    }

    [TestMethod]
    public async Task ResetBillingAsync_RemovesTheDraftBillingFile_AndKeepsTheResultsFile()
    {
        // Act
        await service.ResetBillingAsync(dbContext.CalculatorRuns.Single(r => r.Id == RunId), CancellationToken.None);

        // Assert
        (await dbContext.CalculatorRunBillingFileMetadata.AnyAsync(m => m.CalculatorRunId == RunId)).ShouldBeFalse();
        (await dbContext.CalculatorRunCsvFileMetadata.Where(m => m.CalculatorRunId == RunId).Select(m => m.FileName).ToListAsync())
            .ShouldBe(["1-results.csv"]);
    }

    [TestMethod]
    public async Task ResetBillingAsync_ReturnsTheRemovedBillingFiles()
    {
        // Act
        var removed = await service.ResetBillingAsync(dbContext.CalculatorRuns.Single(r => r.Id == RunId), CancellationToken.None);

        // Assert
        removed.ShouldHaveSingleItem().BillingCsvFileName.ShouldBe("1-billing.csv");
    }

    [TestMethod]
    public async Task ResetBillingAsync_ResetsTheRunsBillingStatus()
    {
        // Arrange
        var run = dbContext.CalculatorRuns.Single(r => r.Id == RunId);

        // Act
        await service.ResetBillingAsync(run, CancellationToken.None);

        // Assert
        run.BillingRunStatus.ShouldBe(BillingRunStatus.None);
        run.BillingRunStartedAt.ShouldBeNull();
    }

    [TestMethod]
    public async Task ResetBillingAsync_LeavesOtherRunsAlone()
    {
        // Act
        await service.ResetBillingAsync(dbContext.CalculatorRuns.Single(r => r.Id == RunId), CancellationToken.None);

        // Assert
        (await dbContext.ProducerResultFileSuggestedBillingInstruction.AsNoTracking().SingleAsync(x => x.CalculatorRunId == OtherRunId))
            .BillingInstructionAcceptReject.ShouldBe("Rejected");
        (await dbContext.CalculatorRunBillingFileMetadata.CountAsync(m => m.CalculatorRunId == OtherRunId)).ShouldBe(1);
        (await dbContext.CalculatorRunCsvFileMetadata.CountAsync(m => m.CalculatorRunId == OtherRunId)).ShouldBe(2);
    }
}
