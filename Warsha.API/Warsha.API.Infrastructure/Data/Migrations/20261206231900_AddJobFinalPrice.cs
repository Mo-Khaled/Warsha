using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddJobFinalPrice : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Only the job price. The scaffold also tried to re-apply drift from
            // an outdated model snapshot (vehicle_colors.NameAr, already added by
            // AddVehicleColorArabicNames, and dropping languages.NameAr); those
            // operations were removed on purpose.
            migrationBuilder.AddColumn<decimal>(
                name: "FinalPriceEgp",
                table: "jobs",
                type: "numeric(18,2)",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "FinalPriceEgp",
                table: "jobs");
        }
    }
}
