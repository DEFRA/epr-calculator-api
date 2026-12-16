using System.Text.Json;
using EPR.Calculator.API.BackgroundService.Exporter.JsonExporter;
using EPR.Calculator.API.BackgroundService.Services;
using EPR.Calculator.API.BackgroundService.UnitTests.TestHelpers.TestData;
using EPR.Calculator.API.Data.DataModels;
using Json.Schema;

namespace EPR.Calculator.API.BackgroundService.UnitTests.Exporter.JsonExporter
{
    [TestClass]
    public class BillingFileJsonWriterTests
    {
        public TestContext TestContext { get; set; } = null!;

        [TestMethod]
        public async Task WriteTo_2025_ConformsToSchema()
        {
            var schema = JsonSchema.FromText(await File.ReadAllTextAsync("Schemas/2025-billing.schema.json", TestContext.CancellationToken));

            var json = await WriteJson(TestDataHelper.BillingRun2025, TestDataHelper.GetCalcResult(applyModulation: false));

            var result = schema.Evaluate(
                JsonDocument.Parse(json).RootElement,
                new EvaluationOptions { OutputFormat = OutputFormat.List });

            result.IsValid.ShouldBeTrue(FormatErrors(result));
        }

        [TestMethod]
        public async Task WriteTo_2026_ConformsToSchema()
        {
            var schema = JsonSchema.FromText(await File.ReadAllTextAsync("Schemas/2026-billing.schema.json", TestContext.CancellationToken));

            var json = await WriteJson(TestDataHelper.BillingRun2026, TestDataHelper.GetCalcResult(applyModulation: true));

            var result = schema.Evaluate(
                JsonDocument.Parse(json).RootElement,
                new EvaluationOptions { OutputFormat = OutputFormat.List });

            result.IsValid.ShouldBeTrue(FormatErrors(result));
        }

        [TestMethod]
        public async Task WriteTo_OnlyCancellationsAccepted_ConformsToSchemaWithOnlyTheCancelledProducers()
        {
            var schema = JsonSchema.FromText(await File.ReadAllTextAsync("Schemas/2026-billing.schema.json", TestContext.CancellationToken));
            var calcResult = TestDataHelper.GetCalcResult(applyModulation: true);
            var cancellationsOnly = calcResult with
            {
                ProducerFees = new ProducerFees
                {
                    CalculatorRunId = calcResult.ProducerFees.CalculatorRunId,
                    Details         = [],
                    Total           = calcResult.ProducerFees.Total
                },
                CalcResultCancelledProducers = [CancelledProducer(101), CancelledProducer(102)]
            };

            var json = await WriteJson(TestDataHelper.BillingRun2026, cancellationsOnly);

            var root = JsonDocument.Parse(json).RootElement;
            var result = schema.Evaluate(root, new EvaluationOptions { OutputFormat = OutputFormat.List });
            result.IsValid.ShouldBeTrue(FormatErrors(result));
            root.GetProperty("calculationResults").GetProperty("producerCalculationResults").GetArrayLength().ShouldBe(0);
            root.GetProperty("cancelledProducers").GetProperty("cancelledProducerTonnageInvoice")
                .EnumerateArray()
                .Select(producer => producer.GetProperty("producerId").GetInt32())
                .ShouldBe([101, 102]);
        }

        private static CalcResultCancelledProducer CancelledProducer(int producerId) => new()
        {
            ProducerId = producerId,
            ProducerOrSubsidiaryName = $"Producer {producerId}",
            TradingName = $"Trading {producerId}",
            LastTonnage = new LastTonnage { Aluminium = 12.5m },
            LatestInvoice = new LatestInvoice
            {
                CurrentYearInvoicedTotalToDate = 99.99m,
                RunNumber = "7",
                RunName = "RunSeven",
                BillingInstructionId = "BI-1"
            }
        };

        private static async Task<byte[]> WriteJson(
            BackgroundService.Features.BillingRuns.Contexts.BillingRunContext runContext,
            BackgroundService.Models.CalcResult calcResult)
        {
            using var stream = new MemoryStream();
            await CreateWriter().WriteTo(stream, runContext, calcResult, CancellationToken.None);
            return stream.ToArray();
        }

        private static IBillingFileJsonWriter CreateWriter()
        {
            var materialService = new Mock<IMaterialService>();
            materialService
                .Setup(s => s.GetMaterials())
                .ReturnsAsync(TestDataHelper.GetMaterialDetails());
            return new BillingFileJsonWriter(materialService.Object);
        }

        private static string FormatErrors(EvaluationResults result)
        {
            var lines = new List<string>();
            Collect(result, lines);
            return string.Join("\n", lines);
        }

        private static void Collect(EvaluationResults result, List<string> lines)
        {
            if (result.IsValid) { return; }
            if (result.Errors != null)
            {
                foreach (var (keyword, message) in result.Errors)
                    lines.Add($"{result.InstanceLocation} [{keyword}]: {message}");
            }
            foreach (var detail in result.Details ?? [])
                Collect(detail, lines);
        }
    }
}
