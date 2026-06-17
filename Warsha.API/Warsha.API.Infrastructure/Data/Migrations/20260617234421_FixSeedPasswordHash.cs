using System;
using Microsoft.EntityFrameworkCore.Migrations;

#nullable disable

namespace Warsha.API.Infrastructure.Data.Migrations
{
    /// <inheritdoc />
    public partial class FixSeedPasswordHash : Migration
    {
        /// <inheritdoc />
        protected override void Up(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000001"),
                column: "PasswordHash",
                value: "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000002"),
                column: "PasswordHash",
                value: "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000003"),
                column: "PasswordHash",
                value: "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000004"),
                column: "PasswordHash",
                value: "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000005"),
                column: "PasswordHash",
                value: "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000006"),
                column: "PasswordHash",
                value: "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000007"),
                column: "PasswordHash",
                value: "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6");
        }

        /// <inheritdoc />
        protected override void Down(MigrationBuilder migrationBuilder)
        {
            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000001"),
                column: "PasswordHash",
                value: "$2a$11$K7rXyQKZ9p5Qj5Q8Z5Q5Qu5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000002"),
                column: "PasswordHash",
                value: "$2a$11$K7rXyQKZ9p5Qj5Q8Z5Q5Qu5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000003"),
                column: "PasswordHash",
                value: "$2a$11$K7rXyQKZ9p5Qj5Q8Z5Q5Qu5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000004"),
                column: "PasswordHash",
                value: "$2a$11$K7rXyQKZ9p5Qj5Q8Z5Q5Qu5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000005"),
                column: "PasswordHash",
                value: "$2a$11$K7rXyQKZ9p5Qj5Q8Z5Q5Qu5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000006"),
                column: "PasswordHash",
                value: "$2a$11$K7rXyQKZ9p5Qj5Q8Z5Q5Qu5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5");

            migrationBuilder.UpdateData(
                table: "users",
                keyColumn: "Id",
                keyValue: new Guid("a0000000-0000-0000-0000-000000000007"),
                column: "PasswordHash",
                value: "$2a$11$K7rXyQKZ9p5Qj5Q8Z5Q5Qu5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5Q5");
        }
    }
}
