using System.Text;
using Azure;
using Azure.Storage.Blobs;
using Azure.Storage.Blobs.Models;
using EPR.Calculator.API.Options;
using EPR.Calculator.API.Services;
using Microsoft.Extensions.Logging;

namespace EPR.Calculator.API.UnitTests.Services;

[TestClass]
public class BlobStorageServiceTests
{
    private const string ResultCsvContainerName = "result-csv";
    private const string BillingCsvContainerName = "billing-csv";
    private const string BillingJsonContainerName = "billing-json";
    private const string FssContainerName = "fss";
    private const string TestFilename = "test-file.csv";
    private Mock<BlobContainerClient> billingCsvContainer = null!;
    private Mock<BlobContainerClient> billingJsonContainer = null!;

    private Mock<BlobServiceClient> blobServiceClient = null!;
    private Mock<BlobContainerClient> fssContainer = null!;
    private Mock<ILogger<BlobStorageService>> logger = null!;
    private Mock<BlobContainerClient> resultCsvContainer = null!;
    private BlobStorageService service = null!;

    [TestInitialize]
    public void TestInitialize()
    {
        resultCsvContainer = new Mock<BlobContainerClient>();
        billingCsvContainer = new Mock<BlobContainerClient>();
        billingJsonContainer = new Mock<BlobContainerClient>();
        fssContainer = new Mock<BlobContainerClient>();
        billingJsonContainer.SetupGet(x => x.Name).Returns(BillingJsonContainerName);
        fssContainer.SetupGet(x => x.Name).Returns(FssContainerName);

        blobServiceClient = new Mock<BlobServiceClient>();
        blobServiceClient.Setup(x => x.GetBlobContainerClient(ResultCsvContainerName)).Returns(resultCsvContainer.Object);
        blobServiceClient.Setup(x => x.GetBlobContainerClient(BillingCsvContainerName)).Returns(billingCsvContainer.Object);
        blobServiceClient.Setup(x => x.GetBlobContainerClient(BillingJsonContainerName)).Returns(billingJsonContainer.Object);
        blobServiceClient.Setup(x => x.GetBlobContainerClient(FssContainerName)).Returns(fssContainer.Object);

        logger = new Mock<ILogger<BlobStorageService>>();

        var options = Microsoft.Extensions.Options.Options.Create(new BlobStorageOptions
        {
            ConnectionString = "UseDevelopmentStorage=true",
            ResultFileCsvContainer = ResultCsvContainerName,
            BillingFileCsvContainer = BillingCsvContainerName,
            BillingFileJsonContainer = BillingJsonContainerName,
            FssContainer = FssContainerName
        });

        service = new BlobStorageService(blobServiceClient.Object, options, logger.Object);
    }

    [TestMethod]
    public async Task OpenResultCsvStream_ReturnsStreamPositionedAtStart()
    {
        // Arrange
        SetupBlobClientWithBytes(resultCsvContainer, TestFilename, "position check"u8.ToArray());

        // Act
        var result = await service.OpenResultCsvStream(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldNotBeNull();
        result.Position.ShouldBe(0L);
    }

    // ── Constructor ───────────────────────────────────────────────────────────

    [TestMethod]
    public void Constructor_CreatesContainerClientForEachConfiguredContainer()
    {
        blobServiceClient.Verify(x => x.GetBlobContainerClient(ResultCsvContainerName), Times.Once);
        blobServiceClient.Verify(x => x.GetBlobContainerClient(BillingCsvContainerName), Times.Once);
        blobServiceClient.Verify(x => x.GetBlobContainerClient(BillingJsonContainerName), Times.Once);
        blobServiceClient.Verify(x => x.GetBlobContainerClient(FssContainerName), Times.Once);
    }

    // ── OpenResultCsvStream ───────────────────────────────────────────────────

    [TestMethod]
    public async Task OpenResultCsvStream_ReturnsReEncodedContent_WhenBlobExists()
    {
        // Arrange
        const string content = "col1,col2\nval1,val2";
        SetupBlobClientWithContent(resultCsvContainer, TestFilename, content);

        // Act
        var result = await service.OpenResultCsvStream(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldNotBeNull();
        (await ReadContentAsync(result)).ShouldBe(content);
    }

    [TestMethod]
    public async Task OpenResultCsvStream_ReturnsNull_WhenBlobNotFound()
    {
        // Arrange
        SetupBlobClientWith404(resultCsvContainer, TestFilename);

        // Act
        var result = await service.OpenResultCsvStream(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldBeNull();
    }

    // ── OpenBillingCsvStream ──────────────────────────────────────────────────

    [TestMethod]
    public async Task OpenBillingCsvStream_ReturnsReEncodedContent_WhenBlobExists()
    {
        // Arrange
        const string content = "billing,data\n1,2";
        SetupBlobClientWithContent(billingCsvContainer, TestFilename, content);

        // Act
        var result = await service.OpenBillingCsvStream(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldNotBeNull();
        (await ReadContentAsync(result)).ShouldBe(content);
    }

    [TestMethod]
    public async Task OpenBillingCsvStream_ReturnsNull_WhenBlobNotFound()
    {
        // Arrange
        SetupBlobClientWith404(billingCsvContainer, TestFilename);

        // Act
        var result = await service.OpenBillingCsvStream(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldBeNull();
    }

    // ── MoveBillingJsonToFss ──────────────────────────────────────────────────

    [TestMethod]
    public async Task MoveBillingJsonToFss_ReturnsFalse_WhenSourceBlobDoesNotExist()
    {
        // Arrange
        var sourceBlobClient = new Mock<BlobClient>();
        sourceBlobClient.Setup(x => x.ExistsAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(Response.FromValue(value: false, Mock.Of<Response>()));
        billingJsonContainer.Setup(x => x.GetBlobClient(TestFilename)).Returns(sourceBlobClient.Object);

        // Act
        var result = await service.MoveBillingJsonToFss(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldBeFalse();
    }

    [TestMethod]
    public async Task MoveBillingJsonToFss_ReturnsTrue_WhenCopyAndDeleteSucceed()
    {
        // Arrange
        var sourceBlobClient = SetupCopyScenario(throwOnCopy: false);
        SetupDeleteReturns(sourceBlobClient, succeeds: true);

        // Act
        var result = await service.MoveBillingJsonToFss(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldBeTrue();
    }

    [TestMethod]
    public async Task MoveBillingJsonToFss_ReturnsFalse_WhenCopyThrowsRequestFailedException()
    {
        // Arrange
        SetupCopyScenario(throwOnCopy: true);

        // Act
        var result = await service.MoveBillingJsonToFss(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldBeFalse();
        VerifyLoggedOnce(LogLevel.Error);
    }

    [TestMethod]
    public async Task MoveBillingJsonToFss_ReturnsTrue_WhenCopySucceedsButDeleteFails()
    {
        // Arrange
        var sourceBlobClient = SetupCopyScenario(throwOnCopy: false);
        SetupDeleteReturns(sourceBlobClient, succeeds: false);

        // Act
        var result = await service.MoveBillingJsonToFss(TestFilename, CancellationToken.None);

        // Assert
        result.ShouldBeTrue();
        VerifyLoggedOnce(LogLevel.Warning);
    }

    [TestMethod]
    public async Task DeleteBillingFiles_DeletesEachFileOnce_FromItsContainer()
    {
        // Arrange
        var csv1 = SetupDeletableBlob(billingCsvContainer, "1.csv");
        var csv2 = SetupDeletableBlob(billingCsvContainer, "2.csv");
        var json = SetupDeletableBlob(billingJsonContainer, "1.json");

        // Act
        await service.DeleteBillingFiles(["1.csv", "2.csv"], ["1.json", "1.json"], CancellationToken.None);

        // Assert
        foreach (var blob in new[] { csv1, csv2, json })
            blob.Verify(x => x.DeleteIfExistsAsync(It.IsAny<DeleteSnapshotsOption>(), It.IsAny<BlobRequestConditions>(), It.IsAny<CancellationToken>()), Times.Once());
    }

    public static IEnumerable<object[]> DeleteFailures =>
    [
        [new RequestFailedException(403, "Forbidden")],
        [new InvalidOperationException("Credential unavailable")],
    ];

    [TestMethod]
    [DynamicData(nameof(DeleteFailures))]
    public async Task DeleteBillingFiles_LogsAWarning_AndCarriesOn_WhenADeleteFails(Exception failure)
    {
        // Arrange
        var csv = SetupDeletableBlob(billingCsvContainer, "1.csv");
        csv.Setup(x => x.DeleteIfExistsAsync(It.IsAny<DeleteSnapshotsOption>(), It.IsAny<BlobRequestConditions>(), It.IsAny<CancellationToken>()))
            .ThrowsAsync(failure);
        var json = SetupDeletableBlob(billingJsonContainer, "1.json");

        // Act
        await service.DeleteBillingFiles(["1.csv"], ["1.json"], CancellationToken.None);

        // Assert
        json.Verify(x => x.DeleteIfExistsAsync(It.IsAny<DeleteSnapshotsOption>(), It.IsAny<BlobRequestConditions>(), It.IsAny<CancellationToken>()), Times.Once());
        VerifyLoggedOnce(LogLevel.Warning);
    }

    // ── Helpers ───────────────────────────────────────────────────────────────

    private static Mock<BlobClient> SetupDeletableBlob(Mock<BlobContainerClient> container, string filename)
    {
        var blob = new Mock<BlobClient>();
        blob.Setup(x => x.DeleteIfExistsAsync(It.IsAny<DeleteSnapshotsOption>(), It.IsAny<BlobRequestConditions>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(Response.FromValue(true, Mock.Of<Response>()));
        container.Setup(x => x.GetBlobClient(filename)).Returns(blob.Object);
        return blob;
    }

    private static void SetupBlobClientWithContent(Mock<BlobContainerClient> container, string filename, string utf8Content)
        => SetupBlobClientWithBytes(container, filename, Encoding.UTF8.GetBytes(utf8Content));

    private static void SetupBlobClientWithBytes(Mock<BlobContainerClient> container, string filename, byte[] bytes)
    {
        var blobStream = new MemoryStream(bytes);
        var blobClient = new Mock<BlobClient>();
        blobClient.Setup(x => x.OpenReadAsync(It.IsAny<long>(), It.IsAny<int?>(), It.IsAny<BlobRequestConditions>(), It.IsAny<CancellationToken>()))
            .ReturnsAsync(blobStream);
        container.Setup(x => x.GetBlobClient(filename)).Returns(blobClient.Object);
    }

    private static void SetupBlobClientWith404(Mock<BlobContainerClient> container, string filename)
    {
        var blobClient = new Mock<BlobClient>();
        blobClient.Setup(x => x.OpenReadAsync(It.IsAny<long>(), It.IsAny<int?>(), It.IsAny<BlobRequestConditions>(), It.IsAny<CancellationToken>()))
            .ThrowsAsync(new RequestFailedException(status: 404, "BlobNotFound"));
        container.Setup(x => x.GetBlobClient(filename)).Returns(blobClient.Object);
    }

    private Mock<BlobClient> SetupCopyScenario(bool throwOnCopy)
    {
        var sourceBlobClient = new Mock<BlobClient>();
        sourceBlobClient.Setup(x => x.ExistsAsync(It.IsAny<CancellationToken>()))
            .ReturnsAsync(Response.FromValue(value: true, Mock.Of<Response>()));
        sourceBlobClient.SetupGet(x => x.Uri)
            .Returns(new Uri("https://test.blob.core.windows.net/billing-json/test-file.csv"));
        billingJsonContainer.Setup(x => x.GetBlobClient(TestFilename)).Returns(sourceBlobClient.Object);

        fssContainer.Setup(x => x.CreateIfNotExistsAsync(
                It.IsAny<PublicAccessType>(),
                It.IsAny<IDictionary<string, string>>(),
                It.IsAny<BlobContainerEncryptionScopeOptions>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync((Response<BlobContainerInfo>?)null);

        var destBlobClient = new Mock<BlobClient>();
        fssContainer.Setup(x => x.GetBlobClient(TestFilename)).Returns(destBlobClient.Object);

        if (throwOnCopy)
        {
            destBlobClient.Setup(x => x.StartCopyFromUriAsync(
                    It.IsAny<Uri>(),
                    It.IsAny<IDictionary<string, string>>(),
                    It.IsAny<AccessTier?>(),
                    It.IsAny<BlobRequestConditions>(),
                    It.IsAny<BlobRequestConditions>(),
                    It.IsAny<RehydratePriority?>(),
                    It.IsAny<CancellationToken>()))
                .ThrowsAsync(new RequestFailedException(status: 500, "InternalServerError"));
        }
        else
        {
            var copyOp = new Mock<CopyFromUriOperation>();
            copyOp.Setup(x => x.WaitForCompletionAsync(It.IsAny<CancellationToken>()))
                .Returns(ValueTask.FromResult(Response.FromValue(value: 0L, Mock.Of<Response>())));
            destBlobClient.Setup(x => x.StartCopyFromUriAsync(
                    It.IsAny<Uri>(),
                    It.IsAny<IDictionary<string, string>>(),
                    It.IsAny<AccessTier?>(),
                    It.IsAny<BlobRequestConditions>(),
                    It.IsAny<BlobRequestConditions>(),
                    It.IsAny<RehydratePriority?>(),
                    It.IsAny<CancellationToken>()))
                .ReturnsAsync(copyOp.Object);
        }

        return sourceBlobClient;
    }

    private static void SetupDeleteReturns(Mock<BlobClient> sourceBlobClient, bool succeeds)
    {
        sourceBlobClient.Setup(x => x.DeleteIfExistsAsync(
                It.IsAny<DeleteSnapshotsOption>(),
                It.IsAny<BlobRequestConditions?>(),
                It.IsAny<CancellationToken>()))
            .ReturnsAsync(Response.FromValue(succeeds, Mock.Of<Response>()));
    }

    private void VerifyLoggedOnce(LogLevel level) =>
        logger.Verify(
            x => x.Log(
                level,
                It.IsAny<EventId>(),
                It.IsAny<It.IsAnyType>(),
                It.IsAny<Exception?>(),
                It.IsAny<Func<It.IsAnyType, Exception?, string>>()),
            Times.Once);

    private static async Task<string> ReadContentAsync(Stream stream)
    {
        // detectEncodingFromByteOrderMarks reads the UTF-16 LE BOM written by ReEncodeAsUtf16Async
        // and decodes the stream correctly, returning the original string content.
        using var reader = new StreamReader(stream, detectEncodingFromByteOrderMarks: true);
        return await reader.ReadToEndAsync();
    }
}
