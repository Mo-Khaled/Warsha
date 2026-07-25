using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations;

[DbContext(typeof(WarshaDbContext))]
[Migration("20260725190000_AddAiMessageSources")]
public partial class AddAiMessageSources : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.CreateTable(
            name: "ai_message_sources",
            columns: table => new
            {
                Id = table.Column<Guid>(type: "uuid", nullable: false),
                MessageId = table.Column<Guid>(type: "uuid", nullable: false),
                Title = table.Column<string>(
                    type: "character varying(300)",
                    maxLength: 300,
                    nullable: false),
                Url = table.Column<string>(
                    type: "character varying(2048)",
                    maxLength: 2048,
                    nullable: false),
                SortOrder = table.Column<int>(type: "integer", nullable: false),
                CreatedAt = table.Column<DateTime>(
                    type: "timestamp with time zone",
                    nullable: false),
                UpdatedAt = table.Column<DateTime>(
                    type: "timestamp with time zone",
                    nullable: false)
            },
            constraints: table =>
            {
                table.PrimaryKey("PK_ai_message_sources", x => x.Id);
                table.ForeignKey(
                    name: "FK_ai_message_sources_ai_messages_MessageId",
                    column: x => x.MessageId,
                    principalTable: "ai_messages",
                    principalColumn: "Id",
                    onDelete: ReferentialAction.Cascade);
            });

        migrationBuilder.CreateIndex(
            name: "IX_ai_message_sources_MessageId_SortOrder",
            table: "ai_message_sources",
            columns: new[] { "MessageId", "SortOrder" });
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropTable(name: "ai_message_sources");
    }
}
