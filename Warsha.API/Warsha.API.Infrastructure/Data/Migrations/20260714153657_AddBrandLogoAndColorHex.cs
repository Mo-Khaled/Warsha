using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddBrandLogoAndColorHex : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "HexValue",
                table: "vehicle_colors",
                type: "character varying(9)",
                maxLength: 9,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "LogoUrl",
                table: "vehicle_brands",
                type: "character varying(500)",
                maxLength: 500,
                nullable: true);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000001"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000002"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000003"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000004"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000005"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000006"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000007"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000008"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000009"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000010"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000011"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000012"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000013"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000014"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000015"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000016"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000017"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000018"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000019"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000020"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000021"),
                column: "LogoUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("70000000-0000-0000-0000-000000000022"),
                column: "LogoUrl",
                value: null);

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

            migrationBuilder.UpdateData(
                table: "vehicle_colors",
                keyColumn: "Id",
                keyValue: new Guid("50000000-0000-0000-0000-000000000012"),
                column: "HexValue",
                value: null);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "HexValue",
                table: "vehicle_colors");

            migrationBuilder.DropColumn(
                name: "LogoUrl",
                table: "vehicle_brands");
        }
    }
}
