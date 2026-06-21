using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    public partial class AddRowLevelSecurity : Migration
    {
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(@"
                ALTER TABLE vehicles ENABLE ROW LEVEL SECURITY;
                CREATE POLICY vehicles_owner_policy ON vehicles
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""OwnerId""::text = current_setting('app.current_user_id', true)
                    );
            ");

            migrationBuilder.Sql(@"
                ALTER TABLE notifications ENABLE ROW LEVEL SECURITY;
                CREATE POLICY notifications_owner_policy ON notifications
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""UserId""::text = current_setting('app.current_user_id', true)
                    );
            ");

            migrationBuilder.Sql(@"
                ALTER TABLE ai_conversations ENABLE ROW LEVEL SECURITY;
                CREATE POLICY ai_conversations_owner_policy ON ai_conversations
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""UserId""::text = current_setting('app.current_user_id', true)
                    );
            ");

            migrationBuilder.Sql(@"
                ALTER TABLE user_sessions ENABLE ROW LEVEL SECURITY;
                CREATE POLICY sessions_owner_policy ON user_sessions
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""UserId""::text = current_setting('app.current_user_id', true)
                    );
            ");

            migrationBuilder.Sql(@"
                ALTER TABLE email_otps ENABLE ROW LEVEL SECURITY;
                CREATE POLICY otp_owner_policy ON email_otps
                    USING (
                        current_setting('app.current_user_id', true) = ''
                        OR ""UserId""::text = current_setting('app.current_user_id', true)
                    );
            ");
        }

        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS vehicles_owner_policy ON vehicles;
                ALTER TABLE vehicles DISABLE ROW LEVEL SECURITY;
            ");

            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS notifications_owner_policy ON notifications;
                ALTER TABLE notifications DISABLE ROW LEVEL SECURITY;
            ");

            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS ai_conversations_owner_policy ON ai_conversations;
                ALTER TABLE ai_conversations DISABLE ROW LEVEL SECURITY;
            ");

            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS sessions_owner_policy ON user_sessions;
                ALTER TABLE user_sessions DISABLE ROW LEVEL SECURITY;
            ");

            migrationBuilder.Sql(@"
                DROP POLICY IF EXISTS otp_owner_policy ON email_otps;
                ALTER TABLE email_otps DISABLE ROW LEVEL SECURITY;
            ");
        }
    }
}
