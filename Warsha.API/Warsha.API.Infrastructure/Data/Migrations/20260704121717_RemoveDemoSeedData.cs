using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class RemoveDemoSeedData : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            // Best-effort cleanup: some of these seeded rows may have picked up real
            // foreign-key references in a live database (e.g. the seeded admin account
            // was used to approve/reject a real workshop). Each delete is attempted on
            // its own and skipped if something still references it, rather than failing
            // the whole migration. The seeded admin account is the one exception: if it
            // can't be deleted, its password is rotated and it's deactivated instead, so
            // the known hardcoded credential stops working either way.
            migrationBuilder.Sql("""
                DO $$ BEGIN DELETE FROM ai_messages WHERE "Id" = 'f4000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM ai_messages WHERE "Id" = 'f4000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM ai_messages WHERE "Id" = 'f4000000-0000-0000-0000-000000000003'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM ai_messages WHERE "Id" = 'f4000000-0000-0000-0000-000000000004'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM bookings WHERE "Id" = 'd0000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM bookings WHERE "Id" = 'd0000000-0000-0000-0000-000000000003'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM bookings WHERE "Id" = 'd0000000-0000-0000-0000-000000000004'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM jobs WHERE "Id" = 'e0000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM jobs WHERE "Id" = 'e0000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM notifications WHERE "Id" = 'f2000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM notifications WHERE "Id" = 'f2000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM notifications WHERE "Id" = 'f2000000-0000-0000-0000-000000000003'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM notifications WHERE "Id" = 'f2000000-0000-0000-0000-000000000004'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM notifications WHERE "Id" = 'f2000000-0000-0000-0000-000000000005'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM review_replies WHERE "Id" = 'f1000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$
                BEGIN
                    DELETE FROM users WHERE "Id" = 'a0000000-0000-0000-0000-000000000001';
                EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN
                    UPDATE users
                    SET "PasswordHash" = md5(random()::text || clock_timestamp()::text),
                        "IsActive" = false
                    WHERE "Id" = 'a0000000-0000-0000-0000-000000000001';
                END $$;

                DO $$ BEGIN DELETE FROM workshop_services WHERE "Id" = 'b1000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM workshop_services WHERE "Id" = 'b1000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM workshop_services WHERE "Id" = 'b1000000-0000-0000-0000-000000000003'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM workshop_services WHERE "Id" = 'b1000000-0000-0000-0000-000000000004'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM workshop_services WHERE "Id" = 'b1000000-0000-0000-0000-000000000005'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM workshops WHERE "Id" = 'b0000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM workshops WHERE "Id" = 'b0000000-0000-0000-0000-000000000003'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM ai_conversations WHERE "Id" = 'f3000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM ai_conversations WHERE "Id" = 'f3000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM bookings WHERE "Id" = 'd0000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM reviews WHERE "Id" = 'f0000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM users WHERE "Id" = 'a0000000-0000-0000-0000-000000000006'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM users WHERE "Id" = 'a0000000-0000-0000-0000-000000000007'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM bookings WHERE "Id" = 'd0000000-0000-0000-0000-000000000005'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM vehicles WHERE "Id" = 'c0000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM vehicles WHERE "Id" = 'c0000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM users WHERE "Id" = 'a0000000-0000-0000-0000-000000000002'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM users WHERE "Id" = 'a0000000-0000-0000-0000-000000000003'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM vehicles WHERE "Id" = 'c0000000-0000-0000-0000-000000000003'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM workshops WHERE "Id" = 'b0000000-0000-0000-0000-000000000001'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;

                DO $$ BEGIN DELETE FROM users WHERE "Id" = 'a0000000-0000-0000-0000-000000000004'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                DO $$ BEGIN DELETE FROM users WHERE "Id" = 'a0000000-0000-0000-0000-000000000005'; EXCEPTION WHEN foreign_key_violation OR restrict_violation THEN NULL; END $$;
                """);
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            // Intentionally irreversible: this migration disables/rotates a compromised
            // credential and best-effort removes demo data. Re-inserting the old seed
            // rows (including the known password hash) on rollback would reintroduce
            // the vulnerability this migration exists to fix.
        }
    }
}
