using System;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations;

[DbContext(typeof(WarshaDbContext))]
[Migration("20260725150000_AddAccountClosureAndTicketFeedback")]
public partial class AddAccountClosureAndTicketFeedback : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<DateTime>(
            name: "AccountClosedAt",
            table: "users",
            type: "timestamp with time zone",
            nullable: true);

        migrationBuilder.AddColumn<bool>(
            name: "CustomerConfirmedSolved",
            table: "support_tickets",
            type: "boolean",
            nullable: true);

        migrationBuilder.AddColumn<string>(
            name: "CustomerFeedback",
            table: "support_tickets",
            type: "character varying(1000)",
            maxLength: 1000,
            nullable: true);

        migrationBuilder.AddColumn<DateTime>(
            name: "CustomerFeedbackAt",
            table: "support_tickets",
            type: "timestamp with time zone",
            nullable: true);

        migrationBuilder.AddColumn<DateTime>(
            name: "ReopenedAt",
            table: "support_tickets",
            type: "timestamp with time zone",
            nullable: true);

        migrationBuilder.AddColumn<int>(
            name: "SatisfactionRating",
            table: "support_tickets",
            type: "integer",
            nullable: true);
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(name: "AccountClosedAt", table: "users");
        migrationBuilder.DropColumn(name: "CustomerConfirmedSolved", table: "support_tickets");
        migrationBuilder.DropColumn(name: "CustomerFeedback", table: "support_tickets");
        migrationBuilder.DropColumn(name: "CustomerFeedbackAt", table: "support_tickets");
        migrationBuilder.DropColumn(name: "ReopenedAt", table: "support_tickets");
        migrationBuilder.DropColumn(name: "SatisfactionRating", table: "support_tickets");
    }
}
