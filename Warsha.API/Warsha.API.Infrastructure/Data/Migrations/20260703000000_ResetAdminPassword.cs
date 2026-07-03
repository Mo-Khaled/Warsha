using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;
using Warsha.API.Infrastructure.Data;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    [DbContext(typeof(WarshaDbContext))]
    [Migration("20260703000000_ResetAdminPassword")]
    public partial class ResetAdminPassword : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Reset admin@warsha.app password to: Admin@123
            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new System.Guid("a0000000-0000-0000-0000-000000000001"),
                column: "PasswordHash",
                value: "$2b$11$qheIhNo3PGVPprvByrVc0eSQCa3oojgBDHgEaYHFdyaMMjbaaEPC2");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // Restore previous hash
            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new System.Guid("a0000000-0000-0000-0000-000000000001"),
                column: "PasswordHash",
                value: "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6");
        }
    }
}
