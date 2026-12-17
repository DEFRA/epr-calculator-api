using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EPR.Calculator.API.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddCalculatorRunConcurrencyConstraints : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "is_active_run",
                table: "calculator_run",
                type: "bit",
                nullable: false,
                computedColumnSql: "CAST(CASE WHEN [calculation_run_status] IN ('None', 'Started') THEN 1 ELSE 0 END AS bit)",
                stored: true);

            migrationBuilder.CreateIndex(
                name: "UX_calculator_run_name",
                table: "calculator_run",
                column: "name",
                unique: true);

            migrationBuilder.CreateIndex(
                name: "UX_calculator_run_one_active",
                table: "calculator_run",
                column: "is_active_run",
                unique: true,
                filter: "[calculation_run_status] IN ('None', 'Started')");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "UX_calculator_run_name",
                table: "calculator_run");

            migrationBuilder.DropIndex(
                name: "UX_calculator_run_one_active",
                table: "calculator_run");

            migrationBuilder.DropColumn(
                name: "is_active_run",
                table: "calculator_run");
        }
    }
}
