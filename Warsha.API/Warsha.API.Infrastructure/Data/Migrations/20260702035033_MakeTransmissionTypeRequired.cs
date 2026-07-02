using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class MakeTransmissionTypeRequired : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_vehicles_transmission_types_TransmissionTypeId",
                table: "vehicles");

            // Backfill existing vehicles before the column becomes NOT NULL and
            // the "CVT" row is deleted: anything left null or pointing at the
            // removed CVT row is reassigned to Automatic so the FK added below
            // doesn't reject pre-existing data.
            migrationBuilder.Sql(
                """
                UPDATE vehicles
                SET "TransmissionTypeId" = '40000000-0000-0000-0000-000000000001'
                WHERE "TransmissionTypeId" IS NULL
                   OR "TransmissionTypeId" = '40000000-0000-0000-0000-000000000003';
                """);

            migrationBuilder.DeleteData(
                table: "transmission_types",
                keyColumn: "Id",
                keyValue: new Guid("40000000-0000-0000-0000-000000000003"));

            migrationBuilder.AlterColumn<Guid>(
                name: "TransmissionTypeId",
                table: "vehicles",
                type: "uuid",
                nullable: false,
                oldClrType: typeof(Guid),
                oldType: "uuid",
                oldNullable: true);

            migrationBuilder.AddForeignKey(
                name: "FK_vehicles_transmission_types_TransmissionTypeId",
                table: "vehicles",
                column: "TransmissionTypeId",
                principalTable: "transmission_types",
                principalColumn: "Id",
                onDelete: ReferentialAction.Restrict);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_vehicles_transmission_types_TransmissionTypeId",
                table: "vehicles");

            migrationBuilder.AlterColumn<Guid>(
                name: "TransmissionTypeId",
                table: "vehicles",
                type: "uuid",
                nullable: true,
                oldClrType: typeof(Guid),
                oldType: "uuid");

            migrationBuilder.InsertData(
                table: "transmission_types",
                columns: new[] { "Id", "CreatedAt", "Name", "UpdatedAt" },
                values: new object[] { new Guid("40000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "CVT", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) });

            migrationBuilder.AddForeignKey(
                name: "FK_vehicles_transmission_types_TransmissionTypeId",
                table: "vehicles",
                column: "TransmissionTypeId",
                principalTable: "transmission_types",
                principalColumn: "Id",
                onDelete: ReferentialAction.SetNull);
        }
    }
}
