using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace EPR.Calculator.API.Data.Migrations
{
    /// <inheritdoc />
    public partial class IncludeDecisionsInSuggestedBillingInstructionRunIndex : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_producer_resultfile_suggested_billing_instruction_calculator_run_id",
                table: "producer_resultfile_suggested_billing_instruction");

            migrationBuilder.CreateIndex(
                name: "IX_producer_resultfile_suggested_billing_instruction_calculator_run_id",
                table: "producer_resultfile_suggested_billing_instruction",
                column: "calculator_run_id")
                .Annotation("SqlServer:Include", new[] { "suggested_billing_instruction", "billing_instruction_accept_reject", "last_modified_accept_reject" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_producer_resultfile_suggested_billing_instruction_calculator_run_id",
                table: "producer_resultfile_suggested_billing_instruction");

            migrationBuilder.CreateIndex(
                name: "IX_producer_resultfile_suggested_billing_instruction_calculator_run_id",
                table: "producer_resultfile_suggested_billing_instruction",
                column: "calculator_run_id");
        }
    }
}
