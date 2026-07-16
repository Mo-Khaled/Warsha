using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class SeedVehicleColorHexValues : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000001"),
                column: "HexValue",
                value: "#FFFFFF");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000002"),
                column: "HexValue",
                value: "#000000");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000003"),
                column: "HexValue",
                value: "#C0C0C0");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000004"),
                column: "HexValue",
                value: "#808080");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000005"),
                column: "HexValue",
                value: "#1E3A8A");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000006"),
                column: "HexValue",
                value: "#DC2626");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000007"),
                column: "HexValue",
                value: "#16A34A");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000008"),
                column: "HexValue",
                value: "#78350F");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000009"),
                column: "HexValue",
                value: "#D4AF37");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000010"),
                column: "HexValue",
                value: "#F97316");

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000011"),
                column: "HexValue",
                value: "#EAB308");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000001"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000002"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000003"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000004"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000005"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000006"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000007"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000008"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000009"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000010"),
                column: "HexValue",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000011"),
                column: "HexValue",
                value: null);
        }
    }
}
