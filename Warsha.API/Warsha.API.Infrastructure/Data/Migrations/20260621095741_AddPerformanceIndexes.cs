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
                CREATE INDEX IF NOT EXISTS ix_vehicles_owner_created ON vehicles (""OwnerId"", ""CreatedAt"" DESC);
                CREATE INDEX IF NOT EXISTS ix_bookings_customer_created ON bookings (""CustomerId"", ""CreatedAt"" DESC);
                CREATE INDEX IF NOT EXISTS ix_bookings_workshop_created ON bookings (""WorkshopId"", ""CreatedAt"" DESC);
                CREATE INDEX IF NOT EXISTS ix_jobs_workshop_created ON jobs (""WorkshopId"", ""CreatedAt"" DESC);
                CREATE INDEX IF NOT EXISTS ix_jobs_customer_created ON jobs (""CustomerId"", ""CreatedAt"" DESC);
                CREATE INDEX IF NOT EXISTS ix_reviews_workshop_created ON reviews (""WorkshopId"", ""CreatedAt"" DESC);
                CREATE INDEX IF NOT EXISTS ix_notifications_user_created ON notifications (""UserId"", ""CreatedAt"" DESC);
                CREATE INDEX IF NOT EXISTS ix_ai_conversations_user_created ON ai_conversations (""UserId"", ""CreatedAt"" DESC);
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
