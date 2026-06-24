using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddSubscriptionPaymentSystem : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.CreateTable(
                name: "payment_methods",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    UserId = table.Column<Guid>(type: "uuid", nullable: false),
                    Gateway = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    GatewayCustomerId = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: false),
                    GatewayPaymentMethodId = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: true),
                    CardLast4 = table.Column<string>(type: "character varying(4)", maxLength: 4, nullable: true),
                    CardBrand = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: true),
                    IsDefault = table.Column<bool>(type: "boolean", nullable: false),
                    ExpiresAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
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

            migrationBuilder.CreateTable(
                name: "subscription_plans",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    Name = table.Column<string>(type: "character varying(200)", maxLength: 200, nullable: false),
                    Description = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                    Tier = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    TargetRole = table.Column<string>(type: "character varying(50)", maxLength: 50, nullable: false),
                    MonthlyPriceEgp = table.Column<decimal>(type: "numeric(18,2)", nullable: false),
                    YearlyPriceEgp = table.Column<decimal>(type: "numeric(18,2)", nullable: false),
                    MonthlyPriceUsd = table.Column<decimal>(type: "numeric(18,2)", nullable: false),
                    YearlyPriceUsd = table.Column<decimal>(type: "numeric(18,2)", nullable: false),
                    MaxAiMessagesPerDay = table.Column<int>(type: "integer", nullable: false),
                    AllowPhotoUpload = table.Column<bool>(type: "boolean", nullable: false),
                    AllowPriorityListing = table.Column<bool>(type: "boolean", nullable: false),
                    AllowAdvancedAnalytics = table.Column<bool>(type: "boolean", nullable: false),
                    MaxVehicles = table.Column<int>(type: "integer", nullable: false),
                    MaxActiveBookings = table.Column<int>(type: "integer", nullable: false),
                    AllowDataExport = table.Column<bool>(type: "boolean", nullable: false),
                    AllowFeaturedBadge = table.Column<bool>(type: "boolean", nullable: false),
                    IsActive = table.Column<bool>(type: "boolean", nullable: false),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_subscription_plans", x => x.Id);
                });

            migrationBuilder.CreateTable(
                name: "user_subscriptions",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    UserId = table.Column<Guid>(type: "uuid", nullable: false),
                    PlanId = table.Column<Guid>(type: "uuid", nullable: false),
                    BillingCycle = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    Status = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    StartDate = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    EndDate = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    CancelledAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    AutoRenew = table.Column<bool>(type: "boolean", nullable: false),
                    GatewaySubscriptionId = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: true),
                    Gateway = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_user_subscriptions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_user_subscriptions_subscription_plans_PlanId",
                        column: x => x.PlanId,
                        principalTable: "subscription_plans",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_user_subscriptions_users_UserId",
                        column: x => x.UserId,
                        principalTable: "users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.CreateTable(
                name: "payment_transactions",
                columns: table => new
                {
                    Id = table.Column<Guid>(type: "uuid", nullable: false),
                    UserSubscriptionId = table.Column<Guid>(type: "uuid", nullable: false),
                    UserId = table.Column<Guid>(type: "uuid", nullable: false),
                    Gateway = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    GatewayTransactionId = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: false),
                    GatewayOrderId = table.Column<string>(type: "character varying(500)", maxLength: 500, nullable: true),
                    AmountEgp = table.Column<decimal>(type: "numeric(18,2)", nullable: false),
                    AmountUsd = table.Column<decimal>(type: "numeric(18,2)", nullable: true),
                    Currency = table.Column<string>(type: "character varying(10)", maxLength: 10, nullable: false),
                    Status = table.Column<string>(type: "character varying(20)", maxLength: 20, nullable: false),
                    PaidAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: true),
                    FailureReason = table.Column<string>(type: "character varying(1000)", maxLength: 1000, nullable: true),
                    WebhookPayload = table.Column<string>(type: "text", nullable: true),
                    CreatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false),
                    UpdatedAt = table.Column<DateTime>(type: "timestamp with time zone", nullable: false)
                },
                constraints: table =>
                {
                    table.PrimaryKey("PK_payment_transactions", x => x.Id);
                    table.ForeignKey(
                        name: "FK_payment_transactions_user_subscriptions_UserSubscriptionId",
                        column: x => x.UserSubscriptionId,
                        principalTable: "user_subscriptions",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                    table.ForeignKey(
                        name: "FK_payment_transactions_users_UserId",
                        column: x => x.UserId,
                        principalTable: "users",
                        principalColumn: "Id",
                        onDelete: ReferentialAction.Restrict);
                });

            migrationBuilder.InsertData(
                table: "subscription_plans",
                columns: new[] { "Id", "AllowAdvancedAnalytics", "AllowDataExport", "AllowFeaturedBadge", "AllowPhotoUpload", "AllowPriorityListing", "CreatedAt", "Description", "IsActive", "MaxActiveBookings", "MaxAiMessagesPerDay", "MaxVehicles", "MonthlyPriceEgp", "MonthlyPriceUsd", "Name", "TargetRole", "Tier", "UpdatedAt", "YearlyPriceEgp", "YearlyPriceUsd" },
                values: new object[,]
                {
                    { new Guid("a0000000-0000-0000-0000-000000000001"), false, false, false, false, false, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "Basic free plan for customers", true, 2147483647, 5, 1, 0m, 0m, "Customer Free", "CUSTOMER", "FREE", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 0m, 0m },
                    { new Guid("a0000000-0000-0000-0000-000000000002"), false, true, false, true, false, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "Unlock unlimited vehicles, AI chat, photo uploads, and data export", true, 2147483647, 2147483647, 2147483647, 49.99m, 4.99m, "Customer Premium", "CUSTOMER", "PREMIUM", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 479.99m, 47.99m },
                    { new Guid("a0000000-0000-0000-0000-000000000003"), false, false, false, false, false, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "Basic free plan for workshop owners", true, 10, 5, 2147483647, 0m, 0m, "Workshop Free", "WORKSHOP_OWNER", "FREE", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 0m, 0m },
                    { new Guid("a0000000-0000-0000-0000-000000000004"), true, true, true, true, true, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "Priority listing, advanced analytics, unlimited bookings, featured badge, and data export", true, 2147483647, 2147483647, 2147483647, 149.99m, 14.99m, "Workshop Premium", "WORKSHOP_OWNER", "PREMIUM", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 1439.99m, 143.99m }
                });

            migrationBuilder.CreateIndex(
                name: "IX_payment_methods_UserId_IsDefault",
                table: "payment_methods",
                columns: new[] { "UserId", "IsDefault" });

            migrationBuilder.CreateIndex(
                name: "IX_payment_transactions_Gateway_GatewayTransactionId",
                table: "payment_transactions",
                columns: new[] { "Gateway", "GatewayTransactionId" },
                unique: true);

            migrationBuilder.CreateIndex(
                name: "IX_payment_transactions_UserId_Status",
                table: "payment_transactions",
                columns: new[] { "UserId", "Status" });

            migrationBuilder.CreateIndex(
                name: "IX_payment_transactions_UserSubscriptionId",
                table: "payment_transactions",
                column: "UserSubscriptionId");

            migrationBuilder.CreateIndex(
                name: "IX_user_subscriptions_PlanId",
                table: "user_subscriptions",
                column: "PlanId");

            migrationBuilder.CreateIndex(
                name: "IX_user_subscriptions_UserId_Status",
                table: "user_subscriptions",
                columns: new[] { "UserId", "Status" });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropTable(
                name: "payment_methods");

            migrationBuilder.DropTable(
                name: "payment_transactions");

            migrationBuilder.DropTable(
                name: "user_subscriptions");

            migrationBuilder.DropTable(
                name: "subscription_plans");
        }
    }
}
