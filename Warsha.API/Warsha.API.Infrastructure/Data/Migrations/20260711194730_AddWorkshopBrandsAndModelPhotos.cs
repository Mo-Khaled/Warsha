using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddWorkshopBrandsAndModelPhotos : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<bool>(
                name: "ServesAllBrands",
                table: "workshops",
                type: "boolean",
                nullable: false,
                defaultValue: false);

            migrationBuilder.AddColumn<string>(
                name: "ImageUrl",
                table: "vehicle_models",
                type: "character varying(500)",
                maxLength: 500,
                nullable: true);

            migrationBuilder.CreateTable(
                name: "workshop_brands",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    WorkshopId = table.Column<Guid>(type: "uuid", nullable: false),
                    BrandId = table.Column<Guid>(type: "uuid", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_workshop_brands", x => x.Id);
                    table.ForeignKey(
                        name: "FK_workshop_brands_vehicle_brands_BrandId",
                        column: x => x.BrandId,
                        principalTable: "vehicle_brands",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_workshop_brands_workshops_WorkshopId",
                        column: x => x.WorkshopId,
                        principalTable: "workshops",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000001"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000002"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000003"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000004"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000005"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000006"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000007"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000008"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000009"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000010"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000011"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000012"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000013"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000014"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000015"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000016"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000017"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000018"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000019"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000020"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000021"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000022"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000023"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000024"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000025"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000026"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000027"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000028"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000029"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000030"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000031"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000032"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000033"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000034"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000035"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000036"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000037"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000038"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000039"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000040"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000041"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000042"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000043"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000044"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000045"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000046"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000047"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000048"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000049"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000050"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000051"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000052"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000053"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000054"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000055"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000056"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000057"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000058"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000059"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000060"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000061"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000062"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000063"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000064"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000065"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000066"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000067"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000068"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000069"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000070"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000071"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000072"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000073"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000074"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000075"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000076"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000077"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000078"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000079"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000080"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000081"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000082"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000083"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000084"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000085"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000086"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000087"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000088"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000089"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000090"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000091"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000092"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000093"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000094"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000095"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000096"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000097"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000098"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000099"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000100"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000101"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000102"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000103"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000104"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000105"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.UpdateData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("71000000-0000-0000-0000-000000000106"),
                column: "ImageUrl",
                value: null);

            migrationBuilder.CreateIndex(
                name: "IX_workshop_brands_BrandId",
                table: "workshop_brands",
                column: "BrandId");

            migrationBuilder.CreateIndex(
                name: "IX_workshop_brands_WorkshopId_BrandId",
                table: "workshop_brands",
                columns: new[] { "WorkshopId", "BrandId" },
                unique: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "workshop_brands");

            migrationBuilder.DropColumn(
                name: "ServesAllBrands",
                table: "workshops");

            migrationBuilder.DropColumn(
                name: "ImageUrl",
                table: "vehicle_models");
        }
    }
}
