using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddFavoriteWorkshops : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "favorite_workshops",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    CustomerId = table.Column<Guid>(type: "uuid", nullable: false),
                    WorkshopId = table.Column<Guid>(type: "uuid", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_favorite_workshops", x => x.Id);
                    table.ForeignKey(
                        name: "FK_favorite_workshops_users_CustomerId",
                        column: x => x.CustomerId,
                        principalTable: "users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                    table.ForeignKey(
                        name: "FK_favorite_workshops_workshops_WorkshopId",
                        column: x => x.WorkshopId,
                        principalTable: "workshops",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_favorite_workshops_CustomerId_WorkshopId",
                table: "favorite_workshops",
                columns: new[] { "CustomerId", "WorkshopId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_favorite_workshops_WorkshopId",
                table: "favorite_workshops",
                column: "WorkshopId");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "favorite_workshops");
        }
    }
}
