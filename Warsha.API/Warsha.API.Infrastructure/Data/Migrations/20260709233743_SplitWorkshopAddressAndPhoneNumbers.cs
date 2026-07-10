using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class SplitWorkshopAddressAndPhoneNumbers : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "City",
                table: "workshops",
                type: "character varying(100)",
                maxLength: 100,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "Street",
                table: "workshops",
                type: "character varying(200)",
                maxLength: 200,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "PostalCode",
                table: "workshops",
                type: "character varying(20)",
                maxLength: 20,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "Landmark",
                table: "workshops",
                type: "character varying(200)",
                maxLength: 200,
                nullable: true);

            migrationBuilder.CreateTable(
                name: "workshop_phone_numbers",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    WorkshopId = table.Column<Guid>(type: "uuid", nullable: false),
                    Number = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    Type = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_workshop_phone_numbers", x => x.Id);
                    table.ForeignKey(
                        name: "FK_workshop_phone_numbers_workshops_WorkshopId",
                        column: x => x.WorkshopId,
                        principalTable: "workshops",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_workshop_phone_numbers_WorkshopId",
                table: "workshop_phone_numbers",
                column: "WorkshopId");

            // Preserve existing data: fold the old free-text Address into Street,
            // and migrate the single Phone value into a MOBILE-type phone number row.
            migrationBuilder.Sql(@"UPDATE workshops SET ""Street"" = ""Address"" WHERE ""Address"" IS NOT NULL;");
            migrationBuilder.Sql(@"
                INSERT INTO workshop_phone_numbers (""Id"", ""WorkshopId"", ""Number"", ""Type"", ""CreatedAt"", ""UpdatedAt"")
                SELECT gen_random_uuid(), ""Id"", ""Phone"", 'MOBILE', now(), now()
                FROM workshops
                WHERE ""Phone"" IS NOT NULL AND ""Phone"" <> '';
            ");

            migrationBuilder.DropColumn(
                name: "Address",
                table: "workshops");

            migrationBuilder.DropColumn(
                name: "Phone",
                table: "workshops");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "Address",
                table: "workshops",
                type: "character varying(500)",
                maxLength: 500,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "Phone",
                table: "workshops",
                type: "character varying(20)",
                maxLength: 20,
                nullable: true);

            migrationBuilder.Sql(@"UPDATE workshops SET ""Address"" = ""Street"" WHERE ""Street"" IS NOT NULL;");
            migrationBuilder.Sql(@"
                UPDATE workshops w SET ""Phone"" = p.""Number""
                FROM workshop_phone_numbers p
                WHERE p.""WorkshopId"" = w.""Id"" AND p.""Type"" = 'MOBILE';
            ");

            migrationBuilder.DropTable(
                name: "workshop_phone_numbers");

            migrationBuilder.DropColumn(
                name: "City",
                table: "workshops");

            migrationBuilder.DropColumn(
                name: "Street",
                table: "workshops");

            migrationBuilder.DropColumn(
                name: "PostalCode",
                table: "workshops");

            migrationBuilder.DropColumn(
                name: "Landmark",
                table: "workshops");
        }
    }
}
