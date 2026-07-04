using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

#pragma warning disable CA1814 // Prefer jagged arrays over multidimensional

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class RemoveDemoSeedData : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.DeleteData(
                table: "ai_messages",
                keyColumn: "Id",
                keyValue: new Guid("f4000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "ai_messages",
                keyColumn: "Id",
                keyValue: new Guid("f4000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "ai_messages",
                keyColumn: "Id",
                keyValue: new Guid("f4000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "ai_messages",
                keyColumn: "Id",
                keyValue: new Guid("f4000000-0000-0000-0000-000000000004"));

            migrationBuilder.DeleteData(
                table: "bookings",
                keyColumn: "Id",
                keyValue: new Guid("d0000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "bookings",
                keyColumn: "Id",
                keyValue: new Guid("d0000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "bookings",
                keyColumn: "Id",
                keyValue: new Guid("d0000000-0000-0000-0000-000000000004"));

            migrationBuilder.DeleteData(
                table: "jobs",
                keyColumn: "Id",
                keyValue: new Guid("e0000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "jobs",
                keyColumn: "Id",
                keyValue: new Guid("e0000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "notifications",
                keyColumn: "Id",
                keyValue: new Guid("f2000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "notifications",
                keyColumn: "Id",
                keyValue: new Guid("f2000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "notifications",
                keyColumn: "Id",
                keyValue: new Guid("f2000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "notifications",
                keyColumn: "Id",
                keyValue: new Guid("f2000000-0000-0000-0000-000000000004"));

            migrationBuilder.DeleteData(
                table: "notifications",
                keyColumn: "Id",
                keyValue: new Guid("f2000000-0000-0000-0000-000000000005"));

            migrationBuilder.DeleteData(
                table: "review_replies",
                keyColumn: "Id",
                keyValue: new Guid("f1000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "workshop_services",
                keyColumn: "Id",
                keyValue: new Guid("b1000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "workshop_services",
                keyColumn: "Id",
                keyValue: new Guid("b1000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "workshop_services",
                keyColumn: "Id",
                keyValue: new Guid("b1000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "workshop_services",
                keyColumn: "Id",
                keyValue: new Guid("b1000000-0000-0000-0000-000000000004"));

            migrationBuilder.DeleteData(
                table: "workshop_services",
                keyColumn: "Id",
                keyValue: new Guid("b1000000-0000-0000-0000-000000000005"));

            migrationBuilder.DeleteData(
                table: "workshops",
                keyColumn: "Id",
                keyValue: new Guid("b0000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "workshops",
                keyColumn: "Id",
                keyValue: new Guid("b0000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "ai_conversations",
                keyColumn: "Id",
                keyValue: new Guid("f3000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "ai_conversations",
                keyColumn: "Id",
                keyValue: new Guid("f3000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "bookings",
                keyColumn: "Id",
                keyValue: new Guid("d0000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "reviews",
                keyColumn: "Id",
                keyValue: new Guid("f0000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000006"));

            migrationBuilder.DeleteData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000007"));

            migrationBuilder.DeleteData(
                table: "bookings",
                keyColumn: "Id",
                keyValue: new Guid("d0000000-0000-0000-0000-000000000005"));

            migrationBuilder.DeleteData(
                table: "vehicles",
                keyColumn: "Id",
                keyValue: new Guid("c0000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "vehicles",
                keyColumn: "Id",
                keyValue: new Guid("c0000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000002"));

            migrationBuilder.DeleteData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "vehicles",
                keyColumn: "Id",
                keyValue: new Guid("c0000000-0000-0000-0000-000000000003"));

            migrationBuilder.DeleteData(
                table: "workshops",
                keyColumn: "Id",
                keyValue: new Guid("b0000000-0000-0000-0000-000000000001"));

            migrationBuilder.DeleteData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000004"));

            migrationBuilder.DeleteData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000005"));
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.InsertData(
                table: "users",
                columns: new[] { "Id", "AppleId", "CreatedAt", "Email", "EmailVerified", "FullName", "GoogleId", "IsActive", "PasswordHash", "Phone", "PhoneVerified", "ProfileImage", "Provider", "RoleId", "UpdatedAt" },
                values: new object[,]
                {
                    { new Guid("a0000000-0000-0000-0000-000000000001"), null, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "admin@warsha.app", true, "System Admin", null, true, "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6", null, null, null, "EMAIL", new Guid("10000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("a0000000-0000-0000-0000-000000000002"), null, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "ahmed@demo.warsha.app", true, "Ahmed Hassan", null, true, "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6", null, null, null, "EMAIL", new Guid("10000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("a0000000-0000-0000-0000-000000000003"), null, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "mohamed@demo.warsha.app", true, "Mohamed Ali", null, true, "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6", null, null, null, "EMAIL", new Guid("10000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("a0000000-0000-0000-0000-000000000004"), null, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "omar@demo.warsha.app", true, "Omar Khaled", null, true, "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6", null, null, null, "EMAIL", new Guid("10000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("a0000000-0000-0000-0000-000000000005"), null, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "mahmoud@demo.warsha.app", true, "Mahmoud Ibrahim", null, true, "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6", null, null, null, "EMAIL", new Guid("10000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("a0000000-0000-0000-0000-000000000006"), null, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "youssef@demo.warsha.app", true, "Youssef Adel", null, true, "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6", null, null, null, "EMAIL", new Guid("10000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("a0000000-0000-0000-0000-000000000007"), null, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "karim@demo.warsha.app", true, "Karim Tarek", null, true, "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6", null, null, null, "EMAIL", new Guid("10000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) }
                });

            migrationBuilder.InsertData(
                table: "notifications",
                columns: new[] { "Id", "CreatedAt", "IsRead", "Message", "Title", "Type", "UpdatedAt", "UserId" },
                values: new object[,]
                {
                    { new Guid("f2000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, "Your booking has been confirmed.", "Booking Confirmed", "BOOKING", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000002") },
                    { new Guid("f2000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, "Your vehicle is due for an oil change.", "Oil Change Reminder", "REMINDER", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000002") },
                    { new Guid("f2000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, "Limited time offer on brake services.", "20% Discount On Brake Services", "PROMOTION", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000003") },
                    { new Guid("f2000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, "You received a new 5-star review.", "New Review Received", "REVIEW", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000005") },
                    { new Guid("f2000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), false, "Welcome to Warsha! Start by adding your vehicle.", "Welcome To Warsha", "SYSTEM", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000004") }
                });

            migrationBuilder.InsertData(
                table: "vehicles",
                columns: new[] { "Id", "BrandId", "ColorId", "CreatedAt", "ImageUrl", "Mileage", "ModelId", "OwnerId", "PlateNumber", "TransmissionTypeId", "UpdatedAt", "Year" },
                values: new object[,]
                {
                    { new Guid("c0000000-0000-0000-0000-000000000001"), new Guid("70000000-0000-0000-0000-000000000001"), new Guid("50000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 35000, new Guid("71000000-0000-0000-0000-000000000001"), new Guid("a0000000-0000-0000-0000-000000000002"), "ABC 1234", new Guid("40000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 2022 },
                    { new Guid("c0000000-0000-0000-0000-000000000002"), new Guid("70000000-0000-0000-0000-000000000002"), new Guid("50000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 48000, new Guid("71000000-0000-0000-0000-000000000007"), new Guid("a0000000-0000-0000-0000-000000000003"), "DEF 5678", new Guid("40000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 2021 },
                    { new Guid("c0000000-0000-0000-0000-000000000003"), new Guid("70000000-0000-0000-0000-000000000003"), new Guid("50000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), null, 18000, new Guid("71000000-0000-0000-0000-000000000013"), new Guid("a0000000-0000-0000-0000-000000000004"), "GHI 9012", new Guid("40000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), 2023 }
                });

            migrationBuilder.InsertData(
                table: "workshops",
                columns: new[] { "Id", "Address", "ApprovalStatus", "CreatedAt", "Description", "IsActive", "IsOpen", "Latitude", "Longitude", "Name", "OwnerId", "Phone", "RatingAverage", "ReviewCount", "UpdatedAt" },
                values: new object[,]
                {
                    { new Guid("b0000000-0000-0000-0000-000000000001"), "15 Al Manyal Street, Cairo", "APPROVED", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "Full service auto repair shop", true, true, 30.013100000000001, 31.235700000000001, "Al Manyal Auto Service", new Guid("a0000000-0000-0000-0000-000000000005"), "01012345678", 0.0, 0, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("b0000000-0000-0000-0000-000000000002"), "8 Nasr City, Cairo", "PENDING", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "Modern vehicle maintenance center", true, true, 30.051100000000002, 31.365600000000001, "Modern Garage", new Guid("a0000000-0000-0000-0000-000000000006"), "01098765432", 0.0, 0, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("b0000000-0000-0000-0000-000000000003"), "22 Heliopolis, Cairo", "REJECTED", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "Quick and reliable repairs", false, true, 30.086600000000001, 31.322500000000002, "Quick Fix Center", new Guid("a0000000-0000-0000-0000-000000000007"), "01055555555", 0.0, 0, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) }
                });

            migrationBuilder.InsertData(
                table: "ai_conversations",
                columns: new[] { "Id", "CreatedAt", "UpdatedAt", "UserId", "VehicleId" },
                values: new object[,]
                {
                    { new Guid("f3000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000002"), new Guid("c0000000-0000-0000-0000-000000000001") },
                    { new Guid("f3000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000003"), new Guid("c0000000-0000-0000-0000-000000000002") }
                });

            migrationBuilder.InsertData(
                table: "bookings",
                columns: new[] { "Id", "BookingDate", "BookingTime", "CreatedAt", "CustomerId", "Notes", "ServiceId", "Status", "UpdatedAt", "VehicleId", "WorkshopId" },
                values: new object[,]
                {
                    { new Guid("d0000000-0000-0000-0000-000000000001"), new DateOnly(2024, 3, 15), new TimeOnly(10, 0, 0), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000002"), null, new Guid("81000000-0000-0000-0000-000000000001"), "PENDING", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("c0000000-0000-0000-0000-000000000001"), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("d0000000-0000-0000-0000-000000000002"), new DateOnly(2024, 3, 16), new TimeOnly(11, 0, 0), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000002"), null, new Guid("81000000-0000-0000-0000-000000000001"), "CONFIRMED", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("c0000000-0000-0000-0000-000000000001"), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("d0000000-0000-0000-0000-000000000003"), new DateOnly(2024, 3, 17), new TimeOnly(9, 0, 0), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000003"), null, new Guid("81000000-0000-0000-0000-000000000001"), "CANCELLED", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("c0000000-0000-0000-0000-000000000002"), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("d0000000-0000-0000-0000-000000000004"), new DateOnly(2024, 3, 18), new TimeOnly(14, 0, 0), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000003"), null, new Guid("81000000-0000-0000-0000-000000000001"), "REJECTED", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("c0000000-0000-0000-0000-000000000002"), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("d0000000-0000-0000-0000-000000000005"), new DateOnly(2024, 2, 20), new TimeOnly(10, 0, 0), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000004"), null, new Guid("81000000-0000-0000-0000-000000000001"), "COMPLETED", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("c0000000-0000-0000-0000-000000000003"), new Guid("b0000000-0000-0000-0000-000000000001") }
                });

            migrationBuilder.InsertData(
                table: "workshop_services",
                columns: new[] { "Id", "CreatedAt", "ServiceId", "UpdatedAt", "WorkshopId" },
                values: new object[,]
                {
                    { new Guid("b1000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("81000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("b1000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("81000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("b1000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("81000000-0000-0000-0000-000000000003"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("b1000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("81000000-0000-0000-0000-000000000004"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("b1000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("81000000-0000-0000-0000-000000000005"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("b0000000-0000-0000-0000-000000000001") }
                });

            migrationBuilder.InsertData(
                table: "ai_messages",
                columns: new[] { "Id", "ConversationId", "CreatedAt", "Message", "Role", "UpdatedAt" },
                values: new object[,]
                {
                    { new Guid("f4000000-0000-0000-0000-000000000001"), new Guid("f3000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "My car vibrates while braking.", "USER", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("f4000000-0000-0000-0000-000000000002"), new Guid("f3000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "Vibrations during braking often indicate warped brake rotors or worn brake pads. I recommend having your brake system inspected at a workshop. This information is generated by AI and should not be considered a professional vehicle diagnosis.", "ASSISTANT", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("f4000000-0000-0000-0000-000000000003"), new Guid("f3000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "The engine light turned on.", "USER", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) },
                    { new Guid("f4000000-0000-0000-0000-000000000004"), new Guid("f3000000-0000-0000-0000-000000000002"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), "A check engine light can indicate many issues from a loose gas cap to more serious engine problems. I recommend getting an OBD-II diagnostic scan at a workshop to identify the specific error code. This information is generated by AI and should not be considered a professional vehicle diagnosis.", "ASSISTANT", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) }
                });

            migrationBuilder.InsertData(
                table: "jobs",
                columns: new[] { "Id", "BookingId", "CompletedAt", "CreatedAt", "CustomerId", "StartedAt", "Status", "UpdatedAt", "VehicleId", "WorkshopId" },
                values: new object[,]
                {
                    { new Guid("e0000000-0000-0000-0000-000000000001"), new Guid("d0000000-0000-0000-0000-000000000002"), null, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000002"), null, "WAITING", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("c0000000-0000-0000-0000-000000000001"), new Guid("b0000000-0000-0000-0000-000000000001") },
                    { new Guid("e0000000-0000-0000-0000-000000000002"), new Guid("d0000000-0000-0000-0000-000000000005"), new DateTime(2024, 2, 20, 12, 0, 0, 0, DateTimeKind.Utc), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000004"), new DateTime(2024, 2, 20, 10, 0, 0, 0, DateTimeKind.Utc), "COMPLETED", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("c0000000-0000-0000-0000-000000000003"), new Guid("b0000000-0000-0000-0000-000000000001") }
                });

            migrationBuilder.InsertData(
                table: "reviews",
                columns: new[] { "Id", "BookingId", "Comment", "CreatedAt", "CustomerId", "Rating", "UpdatedAt", "WorkshopId" },
                values: new object[] { new Guid("f0000000-0000-0000-0000-000000000001"), new Guid("d0000000-0000-0000-0000-000000000005"), "Excellent service and very professional staff.", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("a0000000-0000-0000-0000-000000000004"), 5, new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("b0000000-0000-0000-0000-000000000001") });

            migrationBuilder.InsertData(
                table: "review_replies",
                columns: new[] { "Id", "Content", "CreatedAt", "ReviewId", "UpdatedAt" },
                values: new object[] { new Guid("f1000000-0000-0000-0000-000000000001"), "Thank you for your feedback.", new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc), new Guid("f0000000-0000-0000-0000-000000000001"), new DateTime(2024, 1, 1, 0, 0, 0, 0, DateTimeKind.Utc) });
        }
    }
}
