using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class AddCarsCatalogFromCarsTxt : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.InsertData(
                table: "vehicle_brands",
                columns: new[] { "Id", "CreatedAt", "LogoUrl", "Name", "UpdatedAt" },
                values: new object[,]
                {
                    { new Guid("72000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Changan", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Geely", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Land Rover", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Suzuki", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Porsche", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000006"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Citroën", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GAC", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000008"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Jetour", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Seat", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Volvo", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Baic", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000012"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Cadillac", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Dongfeng", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Exeed", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000015"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Haval", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000016"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Jac", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000017"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Maserati", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000018"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Soueast", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Alfa Romeo", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Arcfox", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Bestune", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000022"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Cupra", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000023"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Forthing", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000024"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Jaguar", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000025"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Lexus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000026"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Opel", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000027"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Xpeng", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000028"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Zeekr", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000029"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Genesis", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000030"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "IM", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000031"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Kaiyi", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000032"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Deepal", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000033"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "DFSK", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000034"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Hongqi", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000035"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Li Auto", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000036"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Lynkco", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000037"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Mini", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000038"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Rox", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000039"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Smart", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000040"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Vgv", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000041"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Avatr", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000042"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "DS", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000043"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "KGM", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000044"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Lotus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000045"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Subaru", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000046"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Voyah", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000047"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Aston Martin", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000048"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "MHERO", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("72000000-0000-0000-0000-000000000049"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Proton", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) }
                });

            migrationBuilder.InsertData(
                table: "vehicle_models",
                columns: new[] { "Id", "BrandId", "CreatedAt", "ImageUrl", "Name", "UpdatedAt" },
                values: new object[,]
                {
                    { new Guid("73000000-0000-0000-0000-000000000193"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLA", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000194"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "B 200", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000195"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "A 200", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000196"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "CLA 200", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000197"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLA 200", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000198"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C 180", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000199"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EQA", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000200"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EQB", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000201"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLC 200 AMG", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000202"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "E 300", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000203"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C 200", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000204"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "CLE 200", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000205"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EQE", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000206"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "E 200", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000207"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLC 200", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000208"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EQE 350", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000209"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C43", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000210"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EQS", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000211"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLC 43", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000212"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLS", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000213"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "G63", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000214"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Maybach EQS 680", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000215"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S 500", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000216"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "SL Class", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000217"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "AMG GT", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000218"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Maybach", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000219"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLE 63 AMG", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000220"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Viano", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000221"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C 200 AMG", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000222"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLC 300", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000223"), new Guid("70000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GLC 300 AMG", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000224"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Q2", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000225"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "A5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000226"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Q8 E-tron", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000227"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Q7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000228"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "RS e-Tron", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000229"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Q8", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000230"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "RS Q8", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000231"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "RS5 Coupe", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000232"), new Guid("70000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "A8", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000233"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "118", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000234"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "218 i", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000235"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X1", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000236"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "320", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000237"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X2", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000238"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "IX1", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000239"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "IX2", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000240"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "520", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000241"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "IX3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000242"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "420", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000243"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "I4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000244"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000245"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "I5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000246"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "IX", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000247"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000248"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000249"), new Guid("70000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "7 Series", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000250"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Arrizo 5 Facelift", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000251"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Tiggo 3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000252"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Arrizo 6 GT", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000253"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Tiggo 7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000254"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Tiggo 8", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000255"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Tiggo 7 pro max", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000256"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EQ7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000257"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Tiggo 8 Pro Max", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000258"), new Guid("70000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Tiggo 9", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000259"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000260"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GT", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000261"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "ZS Facelift", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000262"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000263"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000264"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "G 50 PLUS", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000265"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "One", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000266"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "RX5 Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000267"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "HS New Generation", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000268"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000269"), new Guid("70000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Cyberster", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000270"), new Guid("70000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EV 3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000271"), new Guid("70000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "K4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000272"), new Guid("70000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EV 5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000273"), new Guid("70000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EV 6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000274"), new Guid("70000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EV 9", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000275"), new Guid("70000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Carnival", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000276"), new Guid("70000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Accent RB", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000277"), new Guid("70000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Elantra AD", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000278"), new Guid("70000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "I30", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000279"), new Guid("70000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Elantra CN7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000280"), new Guid("70000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Ioniq 6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000281"), new Guid("70000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Ioniq 5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000282"), new Guid("70000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Ioniq 9", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000283"), new Guid("70000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Dolphin Surf", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000284"), new Guid("70000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Sealion 5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000285"), new Guid("70000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Sealion 6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000286"), new Guid("70000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "TI 7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000287"), new Guid("70000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Atto 8", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000288"), new Guid("70000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "M9", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000289"), new Guid("70000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Song Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000290"), new Guid("70000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Song L", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000291"), new Guid("70000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Urban Cruiser", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000292"), new Guid("70000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Bz4x", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000293"), new Guid("70000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Rav 4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000294"), new Guid("70000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Prado", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000295"), new Guid("70000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Land Cruiser", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000296"), new Guid("70000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Mirage", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000297"), new Guid("70000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Outlander Sport", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000298"), new Guid("70000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Destinator", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000299"), new Guid("70000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Juke", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000300"), new Guid("70000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Juke Facelift", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000301"), new Guid("70000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Qashqai Facelift", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000302"), new Guid("70000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "XTrail", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000303"), new Guid("70000000-0000-0000-0000-000000000017"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Octavia A8", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000304"), new Guid("70000000-0000-0000-0000-000000000017"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Karoq", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000305"), new Guid("70000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Taliant", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000306"), new Guid("70000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Austral", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000307"), new Guid("70000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Austral Facelift", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000308"), new Guid("70000000-0000-0000-0000-000000000012"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Golf Facelift", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000309"), new Guid("70000000-0000-0000-0000-000000000012"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Tayron", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000310"), new Guid("70000000-0000-0000-0000-000000000012"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Touareg", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000311"), new Guid("70000000-0000-0000-0000-000000000015"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "408", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000312"), new Guid("70000000-0000-0000-0000-000000000015"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "5008", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000313"), new Guid("70000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Spark EV", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000314"), new Guid("70000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Captiva EV", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000315"), new Guid("70000000-0000-0000-0000-000000000006"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "ZRV", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000316"), new Guid("70000000-0000-0000-0000-000000000006"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "CRV", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000317"), new Guid("70000000-0000-0000-0000-000000000016"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "500 X", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000318"), new Guid("70000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Cx 3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000319"), new Guid("70000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000320"), new Guid("70000000-0000-0000-0000-000000000018"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Grand Cherokee L", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000001"), new Guid("72000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Eado", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000002"), new Guid("72000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "CS 35 Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000003"), new Guid("72000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Eado plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000004"), new Guid("72000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "CS 55 Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000005"), new Guid("72000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "UNI-T", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000006"), new Guid("72000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "UNI-V", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000007"), new Guid("72000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "CS75 Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000008"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EX2", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000009"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GX3 Pro", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000010"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Emgrand", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000011"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Cool Ray", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000012"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Starray", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000013"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "City Ray", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000014"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EX5 EM-i", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000015"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EX5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000016"), new Guid("72000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Okavango", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000017"), new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Discovery sport", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000018"), new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Range Rover Evoque", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000019"), new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Defender", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000020"), new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Velar", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000021"), new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Discovery", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000022"), new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Range Rover Sport", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000023"), new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Range Rover", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000024"), new Guid("72000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Range Rover Vogue", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000025"), new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Alto", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000026"), new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S Presso", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000027"), new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Swift", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000028"), new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Swift Dzire", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000029"), new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Baleno", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000030"), new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Fronx", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000031"), new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Ertiga", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000032"), new Guid("72000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Jimny", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000033"), new Guid("72000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Macan", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000034"), new Guid("72000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Macan Electric", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000035"), new Guid("72000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "718", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000036"), new Guid("72000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Taycan", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000037"), new Guid("72000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Cayenne", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000038"), new Guid("72000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Panamera", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000039"), new Guid("72000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "911", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000040"), new Guid("72000000-0000-0000-0000-000000000006"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000041"), new Guid("72000000-0000-0000-0000-000000000006"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C3 Aircross", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000042"), new Guid("72000000-0000-0000-0000-000000000006"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C4X", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000043"), new Guid("72000000-0000-0000-0000-000000000006"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000044"), new Guid("72000000-0000-0000-0000-000000000006"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C5 Aircross", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000045"), new Guid("72000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GS3 Emzoom", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000046"), new Guid("72000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Empow", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000047"), new Guid("72000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GS4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000048"), new Guid("72000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Aion LX", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000049"), new Guid("72000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GS4 max", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000050"), new Guid("72000000-0000-0000-0000-000000000007"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Emkoo", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000051"), new Guid("72000000-0000-0000-0000-000000000008"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X70", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000052"), new Guid("72000000-0000-0000-0000-000000000008"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Dashing", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000053"), new Guid("72000000-0000-0000-0000-000000000008"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X70 Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000054"), new Guid("72000000-0000-0000-0000-000000000008"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X90 Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000055"), new Guid("72000000-0000-0000-0000-000000000008"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "T1", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000056"), new Guid("72000000-0000-0000-0000-000000000008"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "T2", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000057"), new Guid("72000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Ibiza", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000058"), new Guid("72000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Arona", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000059"), new Guid("72000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Leon", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000060"), new Guid("72000000-0000-0000-0000-000000000009"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Ateca", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000061"), new Guid("72000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "EX30", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000062"), new Guid("72000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "XC 40", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000063"), new Guid("72000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "C40", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000064"), new Guid("72000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "XC60", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000065"), new Guid("72000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "ES 90", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000066"), new Guid("72000000-0000-0000-0000-000000000010"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "XC90", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000067"), new Guid("72000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "U5 plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000068"), new Guid("72000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000069"), new Guid("72000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X55", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000070"), new Guid("72000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000071"), new Guid("72000000-0000-0000-0000-000000000011"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "BJ30", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000072"), new Guid("72000000-0000-0000-0000-000000000012"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Optiq", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000073"), new Guid("72000000-0000-0000-0000-000000000012"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Lyriq", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000074"), new Guid("72000000-0000-0000-0000-000000000012"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Vistiq", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000075"), new Guid("72000000-0000-0000-0000-000000000012"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Escalade", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000076"), new Guid("72000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Box", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000077"), new Guid("72000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Shine", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000078"), new Guid("72000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Mage", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000079"), new Guid("72000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "007", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000080"), new Guid("72000000-0000-0000-0000-000000000013"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "008", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000081"), new Guid("72000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "LX", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000082"), new Guid("72000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "ES", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000083"), new Guid("72000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "RX", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000084"), new Guid("72000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "ET", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000085"), new Guid("72000000-0000-0000-0000-000000000014"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "VX", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000086"), new Guid("72000000-0000-0000-0000-000000000015"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Jolion", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000087"), new Guid("72000000-0000-0000-0000-000000000015"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Jolion Pro", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000088"), new Guid("72000000-0000-0000-0000-000000000015"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "H6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000089"), new Guid("72000000-0000-0000-0000-000000000015"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "H6 HEV", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000090"), new Guid("72000000-0000-0000-0000-000000000015"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "H7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000091"), new Guid("72000000-0000-0000-0000-000000000016"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S2", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000092"), new Guid("72000000-0000-0000-0000-000000000016"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "J7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000093"), new Guid("72000000-0000-0000-0000-000000000016"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "JS4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000094"), new Guid("72000000-0000-0000-0000-000000000016"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "JS6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000095"), new Guid("72000000-0000-0000-0000-000000000016"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "JS8 PRO", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000096"), new Guid("72000000-0000-0000-0000-000000000017"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Ghibli", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000097"), new Guid("72000000-0000-0000-0000-000000000017"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Levante", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000098"), new Guid("72000000-0000-0000-0000-000000000017"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Quattroporte", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000099"), new Guid("72000000-0000-0000-0000-000000000017"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Grecale", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000100"), new Guid("72000000-0000-0000-0000-000000000017"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GranTurismo", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000101"), new Guid("72000000-0000-0000-0000-000000000018"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S 05", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000102"), new Guid("72000000-0000-0000-0000-000000000018"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S 06", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000103"), new Guid("72000000-0000-0000-0000-000000000018"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S 07", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000104"), new Guid("72000000-0000-0000-0000-000000000018"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S 09", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000105"), new Guid("72000000-0000-0000-0000-000000000018"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S 08", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000106"), new Guid("72000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Tonale", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000107"), new Guid("72000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Giulia", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000108"), new Guid("72000000-0000-0000-0000-000000000019"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Stelvio", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000109"), new Guid("72000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "T1", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000110"), new Guid("72000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Kaola s", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000111"), new Guid("72000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Alpha s5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000112"), new Guid("72000000-0000-0000-0000-000000000020"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Alpha T5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000113"), new Guid("72000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "T55", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000114"), new Guid("72000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "T77 Pro", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000115"), new Guid("72000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "B70S", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000116"), new Guid("72000000-0000-0000-0000-000000000021"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "B70", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000117"), new Guid("72000000-0000-0000-0000-000000000022"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Leon", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000118"), new Guid("72000000-0000-0000-0000-000000000022"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Formentor", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000119"), new Guid("72000000-0000-0000-0000-000000000022"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Terramar", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000120"), new Guid("72000000-0000-0000-0000-000000000023"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "T5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000121"), new Guid("72000000-0000-0000-0000-000000000023"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000122"), new Guid("72000000-0000-0000-0000-000000000023"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "U-Tour", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000123"), new Guid("72000000-0000-0000-0000-000000000023"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "V9", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000124"), new Guid("72000000-0000-0000-0000-000000000024"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "XE", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000125"), new Guid("72000000-0000-0000-0000-000000000024"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "F-Pace", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000126"), new Guid("72000000-0000-0000-0000-000000000024"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "XF", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000127"), new Guid("72000000-0000-0000-0000-000000000024"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "F-Type", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000128"), new Guid("72000000-0000-0000-0000-000000000025"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "ES 350", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000129"), new Guid("72000000-0000-0000-0000-000000000025"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Rx", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000130"), new Guid("72000000-0000-0000-0000-000000000025"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "LS 500", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000131"), new Guid("72000000-0000-0000-0000-000000000025"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "LX 570", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000132"), new Guid("72000000-0000-0000-0000-000000000026"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Corsa", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000133"), new Guid("72000000-0000-0000-0000-000000000026"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Crossland", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000134"), new Guid("72000000-0000-0000-0000-000000000026"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Mokka", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000135"), new Guid("72000000-0000-0000-0000-000000000026"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Grandland", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000136"), new Guid("72000000-0000-0000-0000-000000000027"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "M03", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000137"), new Guid("72000000-0000-0000-0000-000000000027"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "P7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000138"), new Guid("72000000-0000-0000-0000-000000000027"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "G6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000139"), new Guid("72000000-0000-0000-0000-000000000027"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "G9", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000140"), new Guid("72000000-0000-0000-0000-000000000028"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000141"), new Guid("72000000-0000-0000-0000-000000000028"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "7X", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000142"), new Guid("72000000-0000-0000-0000-000000000028"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "001", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000143"), new Guid("72000000-0000-0000-0000-000000000029"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GV 60", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000144"), new Guid("72000000-0000-0000-0000-000000000029"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "G80", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000145"), new Guid("72000000-0000-0000-0000-000000000029"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "GV 70", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000146"), new Guid("72000000-0000-0000-0000-000000000030"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "IM 5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000147"), new Guid("72000000-0000-0000-0000-000000000030"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "IM 6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000148"), new Guid("72000000-0000-0000-0000-000000000030"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "LS7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000149"), new Guid("72000000-0000-0000-0000-000000000031"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "E5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000150"), new Guid("72000000-0000-0000-0000-000000000031"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X3 Pro", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000151"), new Guid("72000000-0000-0000-0000-000000000031"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "X7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000152"), new Guid("72000000-0000-0000-0000-000000000032"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S 05", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000153"), new Guid("72000000-0000-0000-0000-000000000032"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "S 07", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000154"), new Guid("72000000-0000-0000-0000-000000000032"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "G318", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000155"), new Guid("72000000-0000-0000-0000-000000000033"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "E5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000156"), new Guid("72000000-0000-0000-0000-000000000033"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "600", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000157"), new Guid("72000000-0000-0000-0000-000000000033"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "E5 Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000158"), new Guid("72000000-0000-0000-0000-000000000034"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Ousado", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000159"), new Guid("72000000-0000-0000-0000-000000000034"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "HS3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000160"), new Guid("72000000-0000-0000-0000-000000000034"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "E-HS9", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000161"), new Guid("72000000-0000-0000-0000-000000000035"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "L6", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000162"), new Guid("72000000-0000-0000-0000-000000000035"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "L7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000163"), new Guid("72000000-0000-0000-0000-000000000035"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "L9", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000164"), new Guid("72000000-0000-0000-0000-000000000036"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "06", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000165"), new Guid("72000000-0000-0000-0000-000000000036"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "03", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000166"), new Guid("72000000-0000-0000-0000-000000000036"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "02", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000167"), new Guid("72000000-0000-0000-0000-000000000037"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Cooper Convertible", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000168"), new Guid("72000000-0000-0000-0000-000000000037"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Cooper", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000169"), new Guid("72000000-0000-0000-0000-000000000037"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Countryman New Generation", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000170"), new Guid("72000000-0000-0000-0000-000000000038"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "01", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000171"), new Guid("72000000-0000-0000-0000-000000000038"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "ADAMAS", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000172"), new Guid("72000000-0000-0000-0000-000000000039"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "1", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000173"), new Guid("72000000-0000-0000-0000-000000000039"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "3", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000174"), new Guid("72000000-0000-0000-0000-000000000039"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "5", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000175"), new Guid("72000000-0000-0000-0000-000000000040"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "U70P Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000176"), new Guid("72000000-0000-0000-0000-000000000040"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "U70 Pro", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000177"), new Guid("72000000-0000-0000-0000-000000000040"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "U70 Pro Plus", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000178"), new Guid("72000000-0000-0000-0000-000000000041"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "11", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000179"), new Guid("72000000-0000-0000-0000-000000000041"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "12", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000180"), new Guid("72000000-0000-0000-0000-000000000042"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "DS4", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000181"), new Guid("72000000-0000-0000-0000-000000000042"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "DS7", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000182"), new Guid("72000000-0000-0000-0000-000000000043"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Torres", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000183"), new Guid("72000000-0000-0000-0000-000000000043"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Actyon", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000184"), new Guid("72000000-0000-0000-0000-000000000044"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Eletre", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000185"), new Guid("72000000-0000-0000-0000-000000000044"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Emeya", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000186"), new Guid("72000000-0000-0000-0000-000000000045"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "XV Crosstrek", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000187"), new Guid("72000000-0000-0000-0000-000000000045"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Forester", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000188"), new Guid("72000000-0000-0000-0000-000000000046"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Free", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000189"), new Guid("72000000-0000-0000-0000-000000000046"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Dream", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000190"), new Guid("72000000-0000-0000-0000-000000000047"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Vantage Roadster", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000191"), new Guid("72000000-0000-0000-0000-000000000048"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "1", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("73000000-0000-0000-0000-000000000192"), new Guid("72000000-0000-0000-0000-000000000049"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, "Saga", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) }
                });
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000004"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000005"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000006"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000007"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000008"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000009"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000010"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000011"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000012"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000013"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000014"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000015"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000016"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000017"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000018"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000019"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000020"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000021"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000022"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000023"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000024"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000025"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000026"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000027"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000028"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000029"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000030"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000031"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000032"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000033"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000034"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000035"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000036"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000037"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000038"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000039"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000040"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000041"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000042"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000043"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000044"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000045"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000046"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000047"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000048"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000049"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000050"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000051"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000052"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000053"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000054"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000055"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000056"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000057"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000058"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000059"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000060"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000061"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000062"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000063"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000064"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000065"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000066"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000067"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000068"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000069"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000070"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000071"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000072"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000073"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000074"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000075"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000076"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000077"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000078"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000079"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000080"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000081"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000082"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000083"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000084"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000085"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000086"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000087"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000088"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000089"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000090"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000091"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000092"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000093"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000094"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000095"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000096"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000097"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000098"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000099"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000100"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000101"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000102"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000103"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000104"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000105"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000106"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000107"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000108"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000109"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000110"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000111"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000112"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000113"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000114"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000115"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000116"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000117"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000118"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000119"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000120"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000121"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000122"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000123"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000124"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000125"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000126"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000127"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000128"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000129"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000130"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000131"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000132"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000133"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000134"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000135"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000136"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000137"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000138"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000139"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000140"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000141"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000142"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000143"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000144"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000145"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000146"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000147"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000148"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000149"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000150"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000151"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000152"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000153"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000154"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000155"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000156"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000157"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000158"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000159"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000160"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000161"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000162"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000163"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000164"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000165"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000166"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000167"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000168"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000169"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000170"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000171"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000172"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000173"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000174"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000175"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000176"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000177"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000178"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000179"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000180"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000181"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000182"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000183"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000184"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000185"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000186"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000187"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000188"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000189"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000190"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000191"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000192"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000193"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000194"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000195"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000196"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000197"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000198"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000199"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000200"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000201"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000202"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000203"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000204"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000205"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000206"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000207"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000208"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000209"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000210"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000211"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000212"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000213"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000214"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000215"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000216"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000217"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000218"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000219"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000220"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000221"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000222"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000223"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000224"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000225"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000226"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000227"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000228"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000229"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000230"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000231"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000232"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000233"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000234"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000235"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000236"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000237"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000238"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000239"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000240"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000241"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000242"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000243"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000244"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000245"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000246"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000247"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000248"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000249"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000250"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000251"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000252"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000253"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000254"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000255"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000256"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000257"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000258"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000259"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000260"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000261"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000262"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000263"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000264"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000265"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000266"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000267"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000268"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000269"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000270"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000271"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000272"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000273"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000274"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000275"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000276"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000277"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000278"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000279"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000280"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000281"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000282"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000283"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000284"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000285"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000286"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000287"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000288"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000289"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000290"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000291"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000292"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000293"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000294"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000295"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000296"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000297"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000298"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000299"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000300"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000301"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000302"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000303"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000304"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000305"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000306"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000307"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000308"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000309"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000310"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000311"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000312"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000313"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000314"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000315"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000316"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000317"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000318"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000319"));

            migrationBuilder.DeleteData(
                table: "vehicle_models",
                keyColumn: "Id",
                keyValue: new Guid("73000000-0000-0000-0000-000000000320"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000004"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000005"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000006"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000007"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000008"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000009"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000010"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000011"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000012"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000013"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000014"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000015"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000016"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000017"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000018"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000019"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000020"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000021"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000022"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000023"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000024"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000025"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000026"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000027"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000028"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000029"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000030"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000031"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000032"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000033"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000034"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000035"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000036"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000037"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000038"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000039"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000040"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000041"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000042"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000043"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000044"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000045"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000046"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000047"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000048"));

            migrationBuilder.DeleteData(
                table: "vehicle_brands",
                keyColumn: "Id",
                keyValue: new Guid("72000000-0000-0000-0000-000000000049"));
        }
    }
}
