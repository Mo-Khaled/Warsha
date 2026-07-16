using Microsoft.EntityFrameworkCore;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Infrastructure.Data.Seed;

// Development-only showcase data: demo accounts, a demo workshop, and sample
// bookings/reviews/notifications. Only invoked from Program.cs when
// IsDevelopment() is true - never applied to a real database.
public static class DemoDataSeeder
{
    private const string CustomerRoleName = "CUSTOMER";
    private const string WorkshopOwnerRoleName = "WORKSHOP_OWNER";
    private const string DemoUserMarkerEmail = "ahmed@demo.warsha.app";

    private static readonly Guid Customer1Id = Guid.Parse("A0000000-0000-0000-0000-000000000002");
    private static readonly Guid Customer2Id = Guid.Parse("A0000000-0000-0000-0000-000000000003");
    private static readonly Guid Customer3Id = Guid.Parse("A0000000-0000-0000-0000-000000000004");
    private static readonly Guid WorkshopOwner1Id = Guid.Parse("A0000000-0000-0000-0000-000000000005");
    private static readonly Guid WorkshopOwner2Id = Guid.Parse("A0000000-0000-0000-0000-000000000006");
    private static readonly Guid WorkshopOwner3Id = Guid.Parse("A0000000-0000-0000-0000-000000000007");

    private static readonly Guid Workshop1Id = Guid.Parse("B0000000-0000-0000-0000-000000000001");
    private static readonly Guid Workshop2Id = Guid.Parse("B0000000-0000-0000-0000-000000000002");
    private static readonly Guid Workshop3Id = Guid.Parse("B0000000-0000-0000-0000-000000000003");

    private static readonly Guid Vehicle1Id = Guid.Parse("C0000000-0000-0000-0000-000000000001");
    private static readonly Guid Vehicle2Id = Guid.Parse("C0000000-0000-0000-0000-000000000002");
    private static readonly Guid Vehicle3Id = Guid.Parse("C0000000-0000-0000-0000-000000000003");

    private static readonly Guid Booking1Id = Guid.Parse("D0000000-0000-0000-0000-000000000001"); // PENDING
    private static readonly Guid Booking2Id = Guid.Parse("D0000000-0000-0000-0000-000000000002"); // CONFIRMED
    private static readonly Guid Booking3Id = Guid.Parse("D0000000-0000-0000-0000-000000000003"); // CANCELLED
    private static readonly Guid Booking4Id = Guid.Parse("D0000000-0000-0000-0000-000000000004"); // REJECTED
    private static readonly Guid Booking5Id = Guid.Parse("D0000000-0000-0000-0000-000000000005"); // COMPLETED

    public static async Task SeedAsync(WarshaDbContext context)
    {
        await EnsureFeaturedWorkshopAsync(context);

        if (await context.Users.AnyAsync(u => u.Email == DemoUserMarkerEmail))
            return;

        var customerRoleId = await context.Roles.Where(r => r.Name == CustomerRoleName).Select(r => r.Id).FirstAsync();
        var workshopOwnerRoleId = await context.Roles.Where(r => r.Name == WorkshopOwnerRoleName).Select(r => r.Id).FirstAsync();

        // BCrypt hash of "Password@123" - demo accounts only, never used in production.
        const string passwordHash = "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6";

        context.Users.AddRange(
            new User { Id = Customer1Id, Email = "ahmed@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Ahmed Hassan", RoleId = customerRoleId, IsActive = true },
            new User { Id = Customer2Id, Email = "mohamed@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Mohamed Ali", RoleId = customerRoleId, IsActive = true },
            new User { Id = Customer3Id, Email = "omar@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Omar Khaled", RoleId = customerRoleId, IsActive = true },
            new User { Id = WorkshopOwner1Id, Email = "mahmoud@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Mahmoud Ibrahim", RoleId = workshopOwnerRoleId, IsActive = true },
            new User { Id = WorkshopOwner2Id, Email = "youssef@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Youssef Adel", RoleId = workshopOwnerRoleId, IsActive = true },
            new User { Id = WorkshopOwner3Id, Email = "karim@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Karim Tarek", RoleId = workshopOwnerRoleId, IsActive = true }
        );

        context.Workshops.AddRange(
            new Workshop
            {
                Id = Workshop1Id, OwnerId = WorkshopOwner1Id, Name = "Al Manyal Auto Service",
                Description = "Full service auto repair shop",
                Street = "15 Al Manyal Street", City = "Cairo", Latitude = 30.0131, Longitude = 31.2357,
                RatingAverage = 0, ReviewCount = 0, ApprovalStatus = ApprovalStatus.APPROVED, IsActive = true,
                IsAdminFeatured = true
            },
            new Workshop
            {
                Id = Workshop2Id, OwnerId = WorkshopOwner2Id, Name = "Modern Garage",
                Description = "Modern vehicle maintenance center",
                Street = "8 Nasr City", City = "Cairo", Latitude = 30.0511, Longitude = 31.3656,
                RatingAverage = 0, ReviewCount = 0, ApprovalStatus = ApprovalStatus.PENDING, IsActive = true
            },
            new Workshop
            {
                Id = Workshop3Id, OwnerId = WorkshopOwner3Id, Name = "Quick Fix Center",
                Description = "Quick and reliable repairs",
                Street = "22 Heliopolis", City = "Cairo", Latitude = 30.0866, Longitude = 31.3225,
                RatingAverage = 0, ReviewCount = 0, ApprovalStatus = ApprovalStatus.REJECTED, IsActive = false
            }
        );

        context.WorkshopPhoneNumbers.AddRange(
            new WorkshopPhoneNumber { WorkshopId = Workshop1Id, Number = "01012345678", Type = PhoneNumberType.MOBILE },
            new WorkshopPhoneNumber { WorkshopId = Workshop2Id, Number = "01098765432", Type = PhoneNumberType.MOBILE },
            new WorkshopPhoneNumber { WorkshopId = Workshop3Id, Number = "01055555555", Type = PhoneNumberType.MOBILE }
        );

        var wsCounter = 1;
        var serviceIds = Enumerable.Range(1, 5).Select(i => Guid.Parse($"81000000-0000-0000-0000-{i:D12}")).ToArray();
        context.WorkshopServices.AddRange(
            serviceIds.Select(sId => new WorkshopService
            {
                Id = Guid.Parse($"B1000000-0000-0000-0000-{wsCounter++:D12}"),
                WorkshopId = Workshop1Id,
                ServiceId = sId
            })
        );

        // Toyota = brand 1, Corolla = model 1; Hyundai = brand 2, Elantra = model 7; Kia = brand 3, Sportage = model 13
        context.Vehicles.AddRange(
            new Vehicle
            {
                Id = Vehicle1Id, OwnerId = Customer1Id,
                BrandId = Guid.Parse("70000000-0000-0000-0000-000000000001"),
                ModelId = Guid.Parse("71000000-0000-0000-0000-000000000001"),
                Year = 2022, PlateNumber = "ABC 1234",
                ColorId = Guid.Parse("50000000-0000-0000-0000-000000000001"),
                TransmissionTypeId = Guid.Parse("40000000-0000-0000-0000-000000000001"),
                Mileage = 35000
            },
            new Vehicle
            {
                Id = Vehicle2Id, OwnerId = Customer2Id,
                BrandId = Guid.Parse("70000000-0000-0000-0000-000000000002"),
                ModelId = Guid.Parse("71000000-0000-0000-0000-000000000007"),
                Year = 2021, PlateNumber = "DEF 5678",
                ColorId = Guid.Parse("50000000-0000-0000-0000-000000000003"),
                TransmissionTypeId = Guid.Parse("40000000-0000-0000-0000-000000000001"),
                Mileage = 48000
            },
            new Vehicle
            {
                Id = Vehicle3Id, OwnerId = Customer3Id,
                BrandId = Guid.Parse("70000000-0000-0000-0000-000000000003"),
                ModelId = Guid.Parse("71000000-0000-0000-0000-000000000013"),
                Year = 2023, PlateNumber = "GHI 9012",
                ColorId = Guid.Parse("50000000-0000-0000-0000-000000000002"),
                TransmissionTypeId = Guid.Parse("40000000-0000-0000-0000-000000000001"),
                Mileage = 18000
            }
        );

        var oilChangeServiceId = Guid.Parse("81000000-0000-0000-0000-000000000001");
        context.Bookings.AddRange(
            new Booking { Id = Booking1Id, CustomerId = Customer1Id, VehicleId = Vehicle1Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 3, 15), BookingTime = new TimeOnly(10, 0), Status = BookingStatus.PENDING },
            new Booking { Id = Booking2Id, CustomerId = Customer1Id, VehicleId = Vehicle1Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 3, 16), BookingTime = new TimeOnly(11, 0), Status = BookingStatus.CONFIRMED },
            new Booking { Id = Booking3Id, CustomerId = Customer2Id, VehicleId = Vehicle2Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 3, 17), BookingTime = new TimeOnly(9, 0), Status = BookingStatus.CANCELLED },
            new Booking { Id = Booking4Id, CustomerId = Customer2Id, VehicleId = Vehicle2Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 3, 18), BookingTime = new TimeOnly(14, 0), Status = BookingStatus.REJECTED },
            new Booking { Id = Booking5Id, CustomerId = Customer3Id, VehicleId = Vehicle3Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 2, 20), BookingTime = new TimeOnly(10, 0), Status = BookingStatus.COMPLETED }
        );

        context.Jobs.AddRange(
            new Job { Id = Guid.Parse("E0000000-0000-0000-0000-000000000001"), BookingId = Booking2Id, VehicleId = Vehicle1Id, CustomerId = Customer1Id, WorkshopId = Workshop1Id, Status = JobStatus.WAITING },
            new Job { Id = Guid.Parse("E0000000-0000-0000-0000-000000000002"), BookingId = Booking5Id, VehicleId = Vehicle3Id, CustomerId = Customer3Id, WorkshopId = Workshop1Id, Status = JobStatus.COMPLETED, StartedAt = new DateTime(2024, 2, 20, 10, 0, 0, DateTimeKind.Utc), CompletedAt = new DateTime(2024, 2, 20, 12, 0, 0, DateTimeKind.Utc) }
        );

        var review1Id = Guid.Parse("F0000000-0000-0000-0000-000000000001");
        context.Reviews.Add(
            new Review { Id = review1Id, BookingId = Booking5Id, CustomerId = Customer3Id, WorkshopId = Workshop1Id, Rating = 5, Comment = "Excellent service and very professional staff." }
        );
        context.ReviewReplies.Add(
            new ReviewReply { Id = Guid.Parse("F1000000-0000-0000-0000-000000000001"), ReviewId = review1Id, Content = "Thank you for your feedback." }
        );

        context.Notifications.AddRange(
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000001"), UserId = Customer1Id, Type = NotificationType.BOOKING, Title = "Booking Confirmed", Message = "Your booking has been confirmed.", IsRead = false },
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000002"), UserId = Customer1Id, Type = NotificationType.REMINDER, Title = "Oil Change Reminder", Message = "Your vehicle is due for an oil change.", IsRead = false },
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000003"), UserId = Customer2Id, Type = NotificationType.PROMOTION, Title = "20% Discount On Brake Services", Message = "Limited time offer on brake services.", IsRead = false },
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000004"), UserId = WorkshopOwner1Id, Type = NotificationType.REVIEW, Title = "New Review Received", Message = "You received a new 5-star review.", IsRead = false },
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000005"), UserId = Customer3Id, Type = NotificationType.SYSTEM, Title = "Welcome To Warsha", Message = "Welcome to Warsha! Start by adding your vehicle.", IsRead = false }
        );

        var conv1Id = Guid.Parse("F3000000-0000-0000-0000-000000000001");
        var conv2Id = Guid.Parse("F3000000-0000-0000-0000-000000000002");
        context.AiConversations.AddRange(
            new AiConversation { Id = conv1Id, UserId = Customer1Id, VehicleId = Vehicle1Id },
            new AiConversation { Id = conv2Id, UserId = Customer2Id, VehicleId = Vehicle2Id }
        );
        context.AiMessages.AddRange(
            new AiMessage { Id = Guid.Parse("F4000000-0000-0000-0000-000000000001"), ConversationId = conv1Id, Role = AiMessageRole.USER, Message = "My car vibrates while braking." },
            new AiMessage { Id = Guid.Parse("F4000000-0000-0000-0000-000000000002"), ConversationId = conv1Id, Role = AiMessageRole.ASSISTANT, Message = "Vibrations during braking often indicate warped brake rotors or worn brake pads. I recommend having your brake system inspected at a workshop. This information is generated by AI and should not be considered a professional vehicle diagnosis." },
            new AiMessage { Id = Guid.Parse("F4000000-0000-0000-0000-000000000003"), ConversationId = conv2Id, Role = AiMessageRole.USER, Message = "The engine light turned on." },
            new AiMessage { Id = Guid.Parse("F4000000-0000-0000-0000-000000000004"), ConversationId = conv2Id, Role = AiMessageRole.ASSISTANT, Message = "A check engine light can indicate many issues from a loose gas cap to more serious engine problems. I recommend getting an OBD-II diagnostic scan at a workshop to identify the specific error code. This information is generated by AI and should not be considered a professional vehicle diagnosis." }
        );

        await context.SaveChangesAsync();
    }

    // Runs on every startup, independent of the demo-user-already-seeded guard
    // above, so it also backfills databases that were seeded before this
    // workshop was marked featured.
    private static async Task EnsureFeaturedWorkshopAsync(WarshaDbContext context)
    {
        if (await context.Workshops.AnyAsync(w => w.IsAdminFeatured))
            return;

        var workshop = await context.Workshops
            .FirstOrDefaultAsync(w => w.ApprovalStatus == ApprovalStatus.APPROVED);
        if (workshop == null)
            return;

        workshop.IsAdminFeatured = true;
        await context.SaveChangesAsync();
    }
}
