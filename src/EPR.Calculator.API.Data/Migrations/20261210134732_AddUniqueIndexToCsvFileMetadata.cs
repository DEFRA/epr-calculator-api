using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EPR.Calculator.API.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddUniqueIndexToCsvFileMetadata : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_calculator_run_csvfile_metadata_calculator_run_id",
                table: "calculator_run_csvfile_metadata");

            // Existing duplicates come from a billing run being processed more than once within the same minute. Each
            // was overwritten in blob storage by the next, so only the latest row matches the blob: older rows are
            // removed. The billing file metadata rows that reference them are removed the same way, keeping the latest.
            migrationBuilder.Sql(@"
                EXEC(N'
                    WITH ranked AS (
                        SELECT ROW_NUMBER() OVER (PARTITION BY calculator_run_id, filename ORDER BY id DESC) AS newest_first
                        FROM calculator_run_csvfile_metadata
                    )
                    DELETE FROM ranked
                    WHERE newest_first > 1;
                ');");

            migrationBuilder.Sql(@"
                EXEC(N'
                    WITH ranked AS (
                        SELECT ROW_NUMBER() OVER (PARTITION BY calculator_run_id, billing_csv_filename ORDER BY id DESC) AS newest_first
                        FROM calculator_run_billing_file_metadata
                    )
                    DELETE FROM ranked
                    WHERE newest_first > 1;
                ');");

            migrationBuilder.CreateIndex(
                name: "IX_calculator_run_csvfile_metadata_calculator_run_id_filename",
                table: "calculator_run_csvfile_metadata",
                columns: new[] { "calculator_run_id", "filename" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_calculator_run_csvfile_metadata_calculator_run_id_filename",
                table: "calculator_run_csvfile_metadata");

            migrationBuilder.CreateIndex(
                name: "IX_calculator_run_csvfile_metadata_calculator_run_id",
                table: "calculator_run_csvfile_metadata",
                column: "calculator_run_id");
        }
    }
}
