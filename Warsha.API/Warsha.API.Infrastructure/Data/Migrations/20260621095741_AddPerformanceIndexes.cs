using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddPerformanceIndexes : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.AddColumn<int>(
                name: "FailedAttempts",
                table: "email_otps",
                type: "integer",
                nullable: false,
                defaultValue: 0);

            migrationBuilder.Sql(@"
                CREATE INDEX CONCURRENTLY IF NOT EXISTS ""IX_Vehicles_OwnerId_CreatedAt"" ON ""Vehicles"" (""OwnerId"", ""CreatedAt"" DESC);
                CREATE INDEX CONCURRENTLY IF NOT EXISTS ""IX_Bookings_CustomerId_CreatedAt"" ON ""Bookings"" (""CustomerId"", ""CreatedAt"" DESC);
                CREATE INDEX CONCURRENTLY IF NOT EXISTS ""IX_Bookings_WorkshopId_CreatedAt"" ON ""Bookings"" (""WorkshopId"", ""CreatedAt"" DESC);
                CREATE INDEX CONCURRENTLY IF NOT EXISTS ""IX_Jobs_WorkshopId_CreatedAt"" ON ""Jobs"" (""WorkshopId"", ""CreatedAt"" DESC);
                CREATE INDEX CONCURRENTLY IF NOT EXISTS ""IX_Jobs_CustomerId_CreatedAt"" ON ""Jobs"" (""CustomerId"", ""CreatedAt"" DESC);
                CREATE INDEX CONCURRENTLY IF NOT EXISTS ""IX_Reviews_WorkshopId_CreatedAt"" ON ""Reviews"" (""WorkshopId"", ""CreatedAt"" DESC);
                CREATE INDEX CONCURRENTLY IF NOT EXISTS ""IX_Notifications_UserId_CreatedAt"" ON ""Notifications"" (""UserId"", ""CreatedAt"" DESC);
                CREATE INDEX CONCURRENTLY IF NOT EXISTS ""IX_AiConversations_UserId_CreatedAt"" ON ""AiConversations"" (""UserId"", ""CreatedAt"" DESC);
            ");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DropColumn(
                name: "FailedAttempts",
                table: "email_otps");
        }
    }
}
