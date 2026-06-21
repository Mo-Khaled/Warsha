using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    public partial class AddRowLevelSecurity : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Vehicles — owned by OwnerId
            migrationBuilder.Sql(@"
                ALTER TABLE ""Vehicles"" ENABLE ROW LEVEL SECURITY;
                CREATE POLICY vehicles_owner_policy ON ""Vehicles""
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""OwnerId""::text = current_setting('app.current_user_id', true)
                    );
            ");

            // Notifications — owned by UserId
            migrationBuilder.Sql(@"
                ALTER TABLE ""Notifications"" ENABLE ROW LEVEL SECURITY;
                CREATE POLICY notifications_owner_policy ON ""Notifications""
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""UserId""::text = current_setting('app.current_user_id', true)
                    );
            ");

            // AiConversations — owned by UserId
            migrationBuilder.Sql(@"
                ALTER TABLE ""AiConversations"" ENABLE ROW LEVEL SECURITY;
                CREATE POLICY ai_conversations_owner_policy ON ""AiConversations""
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""UserId""::text = current_setting('app.current_user_id', true)
                    );
            ");

            // UserSessions — owned by UserId
            migrationBuilder.Sql(@"
                ALTER TABLE ""UserSessions"" ENABLE ROW LEVEL SECURITY;
                CREATE POLICY sessions_owner_policy ON ""UserSessions""
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""UserId""::text = current_setting('app.current_user_id', true)
                    );
            ");

            // EmailOtps — owned by UserId
            migrationBuilder.Sql(@"
                ALTER TABLE ""EmailOtps"" ENABLE ROW LEVEL SECURITY;
                CREATE POLICY otp_owner_policy ON ""EmailOtps""
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""UserId""::text = current_setting('app.current_user_id', true)
                    );
            ");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS vehicles_owner_policy ON ""Vehicles"";
                ALTER TABLE ""Vehicles"" DISABLE ROW LEVEL SECURITY;
            ");

            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS notifications_owner_policy ON ""Notifications"";
                ALTER TABLE ""Notifications"" DISABLE ROW LEVEL SECURITY;
            ");

            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS ai_conversations_owner_policy ON ""AiConversations"";
                ALTER TABLE ""AiConversations"" DISABLE ROW LEVEL SECURITY;
            ");

            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS sessions_owner_policy ON ""UserSessions"";
                ALTER TABLE ""UserSessions"" DISABLE ROW LEVEL SECURITY;
            ");

            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS otp_owner_policy ON ""EmailOtps"";
                ALTER TABLE ""EmailOtps"" DISABLE ROW LEVEL SECURITY;
            ");
        }
    }
}
