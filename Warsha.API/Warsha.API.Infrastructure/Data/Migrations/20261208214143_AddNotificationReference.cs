using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddNotificationReference : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Only the notification reference. The scaffold again re-applied
            // the outdated snapshot's drift (languages.NameAr,
            // vehicle_colors.NameAr); those operations were removed on purpose.
            migrationBuilder.AddColumn<string>(
                name: "EventKey",
                table: "notifications",
                type: "character varying(50)",
                maxLength: 50,
                nullable: true);

            migrationBuilder.AddColumn<Guid>(
                name: "ReferenceId",
                table: "notifications",
                type: "uuid",
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "EventKey",
                table: "notifications");

            migrationBuilder.DropColumn(
                name: "ReferenceId",
                table: "notifications");
        }
    }
}
