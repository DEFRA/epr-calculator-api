using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EPR.Calculator.API.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddFileTypeToCsvFileMetadata : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "file_type",
                table: "calculator_run_csvfile_metadata",
                type: "varchar(50)",
                unicode: false,
                maxLength: 50,
                nullable: true);

            // Billing CSVs are the ones named "..._Billing File_..." or referenced by a billing file metadata row. The name
            // is needed as well because older data has billing CSVs with no metadata row pointing at them: a regenerated
            // billing file whose metadata only names the latest CSV, and test data whose metadata holds a placeholder
            // name. Every other CSV is a run's results file. Wrapped in EXEC so the idempotent script compiles before
            // the column exists.
            migrationBuilder.Sql(@"
                EXEC(N'
                    UPDATE csv
                    SET file_type = CASE
                        WHEN csv.filename LIKE ''%[_]Billing File[_]%''
                          OR EXISTS (
                            SELECT 1
                            FROM calculator_run_billing_file_metadata billing
                            WHERE billing.calculator_run_id = csv.calculator_run_id
                              AND billing.billing_csv_filename = csv.filename
                        ) THEN ''Billing''
                        ELSE ''Results''
                    END
                    FROM calculator_run_csvfile_metadata csv;
                ');");

            migrationBuilder.AlterColumn<string>(
                name: "file_type",
                table: "calculator_run_csvfile_metadata",
                type: "varchar(50)",
                unicode: false,
                maxLength: 50,
                nullable: false,
                oldClrType: typeof(string),
                oldType: "varchar(50)",
                oldUnicode: false,
                oldMaxLength: 50,
                oldNullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_calculator_run_csvfile_metadata_calculator_run_id_results",
                table: "calculator_run_csvfile_metadata",
                column: "calculator_run_id",
                unique: true,
                filter: "[file_type] = 'Results'");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_calculator_run_csvfile_metadata_calculator_run_id_results",
                table: "calculator_run_csvfile_metadata");

            migrationBuilder.DropColumn(
                name: "file_type",
                table: "calculator_run_csvfile_metadata");
        }
    }
}
