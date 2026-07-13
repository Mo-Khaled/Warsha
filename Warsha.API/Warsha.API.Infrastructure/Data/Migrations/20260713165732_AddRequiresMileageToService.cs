using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddRequiresMileageToService : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "RequiresMileage",
                table: "services",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000001"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000002"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000003"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000004"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000005"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000006"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000007"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000008"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000009"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000010"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000011"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000012"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000013"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000014"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000015"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000016"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000017"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000018"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000019"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000020"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000021"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000022"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000023"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000024"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000025"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000026"),
                column: "RequiresMileage",
                value: false);

            migrationBuilder.UpdateData(
                table: "services",
                keyColumn: "Id",
                keyValue: new Guid("81000000-0000-0000-0000-000000000027"),
                column: "RequiresMileage",
                value: false);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "RequiresMileage",
                table: "services");
        }
    }
}
