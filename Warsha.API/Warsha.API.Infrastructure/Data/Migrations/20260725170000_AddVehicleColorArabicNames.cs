using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations;

[DbContext(typeof(WarshaDbContext))]
[Migration("20260725170000_AddVehicleColorArabicNames")]
public partial class AddVehicleColorArabicNames : Migration
{
    protected override void Up(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.AddColumn<string>(
            name: "NameAr",
            table: "vehicle_colors",
            type: "character varying(100)",
            maxLength: 100,
            nullable: true);

        migrationBuilder.Sql(@"
            UPDATE vehicle_colors
            SET ""NameAr"" = CASE lower(btrim(""Name""))
                WHEN 'beige' THEN 'بيج'
                WHEN 'black' THEN 'أسود'
                WHEN 'blue' THEN 'أزرق'
                WHEN 'bronze' THEN 'برونزي'
                WHEN 'brown' THEN 'بني'
                WHEN 'champagne' THEN 'شامبانيا'
                WHEN 'cyan' THEN 'سماوي'
                WHEN 'dark blue' THEN 'أزرق داكن'
                WHEN 'dark green' THEN 'أخضر داكن'
                WHEN 'dark grey' THEN 'رمادي داكن'
                WHEN 'dark red' THEN 'أحمر داكن'
                WHEN 'eggplant' THEN 'باذنجاني'
                WHEN 'gold' THEN 'ذهبي'
                WHEN 'gray' THEN 'رمادي'
                WHEN 'green' THEN 'أخضر'
                WHEN 'mocha' THEN 'موكا'
                WHEN 'olive' THEN 'زيتوني'
                WHEN 'orange' THEN 'برتقالي'
                WHEN 'petroleum' THEN 'بترولي'
                WHEN 'purple' THEN 'بنفسجي'
                WHEN 'red' THEN 'أحمر'
                WHEN 'silver' THEN 'فضي'
                WHEN 'white' THEN 'أبيض'
                WHEN 'yellow' THEN 'أصفر'
                WHEN 'other' THEN 'أخرى'
                ELSE ""NameAr""
            END
            WHERE ""NameAr"" IS NULL OR btrim(""NameAr"") = '';");
    }

    protected override void Down(MigrationBuilder migrationBuilder)
    {
        migrationBuilder.DropColumn(name: "NameAr", table: "vehicle_colors");
    }
}
