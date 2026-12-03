using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EPR.Calculator.API.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddProducerFeeTotals : Migration
    {
        private const string FullPrecisionMoney = "decimal(38, 28)";
        private const int BatchSize = 5000;

        private static readonly (string Table, string Column)[] FeeTables = [("calc_result_producer_fees", "total"), ("calc_result_producer_fee_detail", "detail")];

        private static readonly string[] FeeSections = ["LADisposalCostsSection1", "CommsCostsSection2a", "CommsCostsSection2b", "CommsCostsSection2c", "SaOperatingCostsSection3", "LaDataPrepSection4", "SaSetupCostsSection5", "TotalBillBreakdown"];
        private static readonly string[] OnePlus2A2B2CSections = ["LADisposalCostsSection1", "CommsCostsSection2a", "CommsCostsSection2b", "CommsCostsSection2c"];
        private static readonly string[] Countries = ["England", "Wales", "Scotland", "NorthernIreland"];
        private static readonly string[] RamRatings = ["Red", "RedMedical", "Amber", "AmberMedical", "Green", "GreenMedical"];

        // The objects in each material's fees that hold totals, and the values each total sums.
        private static readonly (string Path, string[] Values, (string Name, string[] Parts)[] Totals)[] MaterialFeeTotals =
        [
            ("DisposalFee.FeeWithBadDebtByCountry", Countries, [("Total", Countries)]),
            ("CommFee.Costs.ByCountry", Countries, [("Total", Countries)]),
            ("DisposalFee.HhTonnage", RamRatings, [("TotalRamTonnage", RamRatings)]),
            ("DisposalFee.PbTonnage", RamRatings, [("TotalRamTonnage", RamRatings)]),
            ("DisposalFee.HdcTonnage", RamRatings, [("TotalRamTonnage", RamRatings)]),
            ("DisposalFee.TotalTonnage", RamRatings,
            [
                ("TotalRamTonnage", RamRatings),
                ("RedAndRedMedical", ["Red", "RedMedical"]),
                ("AmberAndAmberMedical", ["Amber", "AmberMedical"]),
                ("GreenAndGreenMedical", ["Green", "GreenMedical"]),
            ]),
        ];

        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            foreach (var (table, column) in FeeTables)
                UpdateInBatches(migrationBuilder, table, AddFeeTotals(table, column), $"JSON_VALUE([{column}], '$.TotalOnePlus2A2B2CWithBadDebt') IS NULL");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            foreach (var (table, column) in FeeTables)
                UpdateInBatches(migrationBuilder, table, RemoveFeeTotals(table, column), $"JSON_VALUE([{column}], '$.TotalOnePlus2A2B2CWithBadDebt') IS NOT NULL");
        }

        // Each batch commits, so if the migration is cut off, running it again carries on from there.
        private static void UpdateInBatches(MigrationBuilder migrationBuilder, string table, string update, string isPending) =>
            migrationBuilder.Sql(Exec($"""
                SET NOCOUNT ON;
                DECLARE @from int = 0, @to int;
                WHILE 1 = 1
                BEGIN
                    SET @to = (SELECT MAX(id) FROM (SELECT TOP ({BatchSize}) id FROM dbo.{table} WHERE id > @from ORDER BY id) batch);
                    IF @to IS NULL BREAK;

                    IF EXISTS (SELECT 1 FROM dbo.{table} WHERE id > @from AND id <= @to AND {isPending})
                        {update};

                    SET @from = @to;
                END
                """), suppressTransaction: true);

        // Reads each document once and inserts all its totals as text, as a JSON_MODIFY per total is much slower.
        private static string AddFeeTotals(string table, string column)
        {
            var materials = MaterialFeeTotals.Select((m, i) => (Json: $"m{i}", m.Path, m.Values, Totals: m.Totals.Select((t, j) => (t.Name, t.Parts, Sum: $"m{i}_total{j}")).ToArray())).ToArray();
            var sections = FeeSections.Select((name, i) => (Json: $"s{i}", Path: $"{name}.ByCountry", Sum: $"s{i}_total", IsOnePlus2A2B2C: OnePlus2A2B2CSections.Contains(name))).ToArray();

            var materialColumns = materials.Select(m => JsonColumns(m.Json, m.Path, m.Values));
            var materialSums = materials.SelectMany(m => m.Totals.Select(t => m.Values == Countries
                ? $"{Sum(t.Parts.Select(p => $"f.{m.Json}_{p}"))} AS {t.Sum}"
                : $"ISNULL({Sum(t.Parts.Select(p => $"f.{m.Json}_{p}"))}, 0) AS {t.Sum}"));
            var material = materials.Aggregate($"CAST(e.[value] AS nvarchar(max)) {Binary}", (doc, m) =>
                InsertTotals(doc, m.Path.Split('.')[^1], $"f.{m.Json}", m.Totals.Select(t => (t.Name, $"n.{t.Sum}"))));

            var sectionColumns = sections.Select(s => JsonColumns(s.Json, s.Path, Countries));
            var sectionSums = sections.Select(s => $"{Sum(Countries.Select(c => $"f.{s.Json}_{c}"))} AS {s.Sum}");
            var document = sections.Aggregate($"d.doc {Binary}", (doc, s) => InsertTotals(doc, "ByCountry", $"f.{s.Json}", [("Total", $"n.{s.Sum}")]));

            return $"""
                UPDATE x
                SET [{column}] = STUFF(t.doc, LEN(t.doc), 0, ',"TotalOnePlus2A2B2CWithBadDebt":' + {NumberText("ISNULL(o.total, 0)")})
                FROM dbo.{table} x
                CROSS APPLY (
                    SELECT '[' + STRING_AGG({material}, ',') WITHIN GROUP (ORDER BY CAST(e.[key] AS int)) + ']' AS materials_json
                    FROM OPENJSON(x.[{column}], '$.MaterialFees') e
                    CROSS APPLY OPENJSON(e.[value]) WITH ({string.Join(", ", materialColumns)}) f
                    CROSS APPLY (SELECT {string.Join(", ", materialSums)}) n
                ) m
                CROSS APPLY OPENJSON(x.[{column}]) WITH ({string.Join(", ", sectionColumns)}, invoice {FullPrecisionMoney} '$.BillingInstruction.SuggestedInvoiceAmount') f
                CROSS APPLY (SELECT {string.Join(", ", sectionSums)}) n
                CROSS APPLY (SELECT {Sum(sections.Where(s => s.IsOnePlus2A2B2C).Select(s => $"n.{s.Sum}"))} AS total) o
                CROSS APPLY (SELECT CASE WHEN f.invoice IS NULL THEN x.[{column}] ELSE JSON_MODIFY(x.[{column}], '$.BillingInstruction.SuggestedInvoiceAmount', CAST(f.invoice AS decimal(38, 2))) END AS doc) i
                CROSS APPLY (SELECT CASE WHEN m.materials_json IS NULL THEN i.doc ELSE JSON_MODIFY(i.doc, '$.MaterialFees', JSON_QUERY(m.materials_json)) END AS doc) d
                CROSS APPLY (SELECT {document} AS doc) t
                WHERE x.id > @from AND x.id <= @to AND JSON_VALUE(x.[{column}], '$.TotalOnePlus2A2B2CWithBadDebt') IS NULL
                """;
        }

        // The suggested invoice amounts stay rounded.
        private static string RemoveFeeTotals(string table, string column)
        {
            var material = MaterialFeeTotals.SelectMany(m => m.Totals.Select(t => $"$.{m.Path}.{t.Name}"))
                .Aggregate("e.[value]", (doc, path) => $"JSON_MODIFY({doc}, '{path}', NULL)");
            var document = FeeSections.Select(s => $"$.{s}.ByCountry.Total").Append("$.TotalOnePlus2A2B2CWithBadDebt")
                .Aggregate("d.doc", (doc, path) => $"JSON_MODIFY({doc}, '{path}', NULL)");

            return $"""
                UPDATE x
                SET [{column}] = {document}
                FROM dbo.{table} x
                CROSS APPLY (
                    SELECT '[' + STRING_AGG(CAST({material} AS nvarchar(max)), ',') WITHIN GROUP (ORDER BY CAST(e.[key] AS int)) + ']' AS materials_json
                    FROM OPENJSON(x.[{column}], '$.MaterialFees') e
                ) m
                CROSS APPLY (SELECT CASE WHEN m.materials_json IS NULL THEN x.[{column}] ELSE JSON_MODIFY(x.[{column}], '$.MaterialFees', JSON_QUERY(m.materials_json)) END AS doc) d
                WHERE x.id > @from AND x.id <= @to AND JSON_VALUE(x.[{column}], '$.TotalOnePlus2A2B2CWithBadDebt') IS NOT NULL
                """;
        }

        // REPLACE is over ten times slower with the database's collation.
        private const string Binary = "COLLATE Latin1_General_100_BIN2";

        private static string JsonColumns(string name, string path, string[] values) =>
            string.Join(", ", values.Select(v => $"{name}_{v} {FullPrecisionMoney} '$.{path}.{v}'").Prepend($"{name} nvarchar(max) '$.{path}' AS JSON"));

        private static string Sum(IEnumerable<string> values) => $"(SELECT SUM(v) FROM (VALUES {string.Join(", ", values.Select(v => $"({v})"))}) AS s(v))";

        private static string InsertTotals(string doc, string key, string json, IEnumerable<(string Name, string Value)> totals)
        {
            var found = $"""'"{key}":' + {json} {Binary}""";
            var added = string.Join(" + ", totals.Select(t => $"""',"{t.Name}":' + {NumberText(t.Value)}"""));
            return $"""REPLACE({doc}, ISNULL({found}, '?'), COALESCE('"{key}":' + STUFF({json}, LEN({json}), 0, {added}) {Binary}, {found}, '?'))""";
        }

        // The number without trailing zeros.
        private static string NumberText(string value) =>
            $"REPLACE(RTRIM(REPLACE(REPLACE(RTRIM(REPLACE(CONVERT(varchar(50), {value}) {Binary}, '0', ' ')), ' ', '0'), '.', ' ')), ' ', '.')";

        private static string Exec(string sql) => $"EXEC(N'{sql.Replace("'", "''")}');";
    }
}
