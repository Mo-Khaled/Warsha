using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class RemovePaymentMethodsAddIapProductIds : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "payment_methods");

            migrationBuilder.AddColumn<string>(
                name: "AppleMonthlyProductId",
                table: "subscription_plans",
                type: "character varying(200)",
                maxLength: 200,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "AppleYearlyProductId",
                table: "subscription_plans",
                type: "character varying(200)",
                maxLength: 200,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "GoogleMonthlyProductId",
                table: "subscription_plans",
                type: "character varying(200)",
                maxLength: 200,
                nullable: true);

            migrationBuilder.AddColumn<string>(
                name: "GoogleYearlyProductId",
                table: "subscription_plans",
                type: "character varying(200)",
                maxLength: 200,
                nullable: true);

            migrationBuilder.UpdateData(
                table: "subscription_plans",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000001"),
                columns: new[] { "AppleMonthlyProductId", "AppleYearlyProductId", "GoogleMonthlyProductId", "GoogleYearlyProductId" },
                values: new object[] { null, null, null, null });

            migrationBuilder.UpdateData(
                table: "subscription_plans",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000002"),
                columns: new[] { "AppleMonthlyProductId", "AppleYearlyProductId", "GoogleMonthlyProductId", "GoogleYearlyProductId" },
                values: new object[] { null, null, null, null });

            migrationBuilder.UpdateData(
                table: "subscription_plans",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000003"),
                columns: new[] { "AppleMonthlyProductId", "AppleYearlyProductId", "GoogleMonthlyProductId", "GoogleYearlyProductId" },
                values: new object[] { null, null, null, null });

            migrationBuilder.UpdateData(
                table: "subscription_plans",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000004"),
                columns: new[] { "AppleMonthlyProductId", "AppleYearlyProductId", "GoogleMonthlyProductId", "GoogleYearlyProductId" },
                values: new object[] { null, null, null, null });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "AppleMonthlyProductId",
                table: "subscription_plans");

            migrationBuilder.DropColumn(
                name: "AppleYearlyProductId",
                table: "subscription_plans");

            migrationBuilder.DropColumn(
                name: "GoogleMonthlyProductId",
                table: "subscription_plans");

            migrationBuilder.DropColumn(
                name: "GoogleYearlyProductId",
                table: "subscription_plans");

            migrationBuilder.CreateTable(
                name: "payment_methods",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    UserId = table.Column<Guid>(type: "uuid", nullable: false),
                    CardBrand = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    CardLast4 = table.Column<string>(type: "character varying(4)", maxLength: 4, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    ExpiresAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    Gateway = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    GatewayCustomerId = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: false),
                    GatewayPaymentMethodId = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: true),
                    IsDefault = table.Column<bool>(type: "boolean", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_payment_methods", x => x.Id);
                    table.ForeignKey(
                        name: "FK_payment_methods_users_UserId",
                        column: x => x.UserId,
                        principalTable: "users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Cascade);
                });

            migrationBuilder.CreateIndex(
                name: "IX_payment_methods_UserId_IsDefault",
                table: "payment_methods",
                columns: new[] { "UserId", "IsDefault" });
        }
    }
}
