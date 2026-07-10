using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddAnnouncementWorkshopId : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<Guid>(
                name: "WorkshopId",
                table: "announcements",
                type: "uuid",
                nullable: true);

            migrationBuilder.CreateIndex(
                name: "IX_announcements_WorkshopId",
                table: "announcements",
                column: "WorkshopId");

            migrationBuilder.AddForeignKey(
                name: "FK_announcements_workshops_WorkshopId",
                table: "announcements",
                column: "WorkshopId",
                principalTable: "workshops",
                principalColumn: "Id",
                onDelete: ReferentialAction.Cascade);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropForeignKey(
                name: "FK_announcements_workshops_WorkshopId",
                table: "announcements");

            migrationBuilder.DropIndex(
                name: "IX_announcements_WorkshopId",
                table: "announcements");

            migrationBuilder.DropColumn(
                name: "WorkshopId",
                table: "announcements");
        }
    }
}
