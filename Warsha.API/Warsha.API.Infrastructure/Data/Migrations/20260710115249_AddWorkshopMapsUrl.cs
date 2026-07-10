using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddWorkshopMapsUrl : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<string>(
                name: "MapsUrl",
                table: "workshops",
                type: "character varying(500)",
                maxLength: 500,
                nullable: true);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "MapsUrl",
                table: "workshops");
        }
    }
}
