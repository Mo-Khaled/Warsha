using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class MakeVehiclePlateGloballyUnique : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_vehicles_OwnerId_PlateNumber",
                table: "vehicles");

            migrationBuilder.CreateIndex(
                name: "IX_vehicles_OwnerId",
                table: "vehicles",
                column: "OwnerId");

            migrationBuilder.CreateIndex(
                name: "IX_vehicles_PlateNumber",
                table: "vehicles",
                column: "PlateNumber",
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropIndex(
                name: "IX_vehicles_OwnerId",
                table: "vehicles");

            migrationBuilder.DropIndex(
                name: "IX_vehicles_PlateNumber",
                table: "vehicles");

            migrationBuilder.CreateIndex(
                name: "IX_vehicles_OwnerId_PlateNumber",
                table: "vehicles",
                columns: new[] { "OwnerId", "PlateNumber" },
                unique: true);
        }
    }
}
