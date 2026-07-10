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

            // The old index only enforced uniqueness per-owner, so different
            // accounts could (and did) end up with the same PlateNumber text.
            // Disambiguate every duplicate but the earliest-created row before
            // the unique index below can be created, or this migration fails
            // with a unique-violation on existing data.
            migrationBuilder.Sql(
                """
                UPDATE vehicles v
                SET "PlateNumber" = LEFT(v."PlateNumber", 12) || '-' || LEFT(v."Id"::text, 6)
                WHERE v."Id" NOT IN (
                    SELECT DISTINCT ON ("PlateNumber") "Id"
                    FROM vehicles
                    ORDER BY "PlateNumber", "CreatedAt", "Id"
                );
                """);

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
