using Microsoft.EntityFrameworkCore;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Infrastructure.Data.Seed;

public static class SeedData
{
    // Fixed GUIDs for referential integrity
    private static readonly Guid AdminRoleId = Guid.Parse("10000000-0000-0000-0000-000000000001");
    private static readonly Guid CustomerRoleId = Guid.Parse("10000000-0000-0000-0000-000000000002");
    private static readonly Guid WorkshopOwnerRoleId = Guid.Parse("10000000-0000-0000-0000-000000000003");

    private static readonly Guid ArabicLangId = Guid.Parse("20000000-0000-0000-0000-000000000001");
    private static readonly Guid EnglishLangId = Guid.Parse("20000000-0000-0000-0000-000000000002");

    private static readonly Guid FreeCustomerPlanId = Guid.Parse("A0000000-0000-0000-0000-000000000001");
    private static readonly Guid PremiumCustomerPlanId = Guid.Parse("A0000000-0000-0000-0000-000000000002");
    private static readonly Guid FreeWorkshopPlanId = Guid.Parse("A0000000-0000-0000-0000-000000000003");
    private static readonly Guid PremiumWorkshopPlanId = Guid.Parse("A0000000-0000-0000-0000-000000000004");

    public static void SeedAll(ModelBuilder modelBuilder)
    {
        SeedRoles(modelBuilder);
        SeedLanguages(modelBuilder);
        SeedFuelTypes(modelBuilder);
        SeedTransmissionTypes(modelBuilder);
        SeedVehicleColors(modelBuilder);
        SeedReminderTypes(modelBuilder);
        SeedBrandsAndModels(modelBuilder);
        SeedServiceCategoriesAndServices(modelBuilder);
        SeedUsers(modelBuilder);
        SeedWorkshops(modelBuilder);
        SeedVehicles(modelBuilder);
        SeedBookings(modelBuilder);
        SeedJobs(modelBuilder);
        SeedReviews(modelBuilder);
        SeedNotifications(modelBuilder);
        SeedAiConversations(modelBuilder);
        SeedSubscriptionPlans(modelBuilder);
    }

    private static void SeedRoles(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        modelBuilder.Entity<Role>().HasData(
            new Role { Id = AdminRoleId, Name = "ADMIN", CreatedAt = now, UpdatedAt = now },
            new Role { Id = CustomerRoleId, Name = "CUSTOMER", CreatedAt = now, UpdatedAt = now },
            new Role { Id = WorkshopOwnerRoleId, Name = "WORKSHOP_OWNER", CreatedAt = now, UpdatedAt = now }
        );
    }

    private static void SeedLanguages(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        modelBuilder.Entity<Language>().HasData(
            new Language { Id = ArabicLangId, Name = "Arabic", Code = "ar", CreatedAt = now, UpdatedAt = now },
            new Language { Id = EnglishLangId, Name = "English", Code = "en", CreatedAt = now, UpdatedAt = now }
        );
    }

    private static void SeedFuelTypes(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var fuelTypes = new[] { "Petrol 80", "Petrol 92", "Petrol 95", "Diesel", "Hybrid", "Electric" };
        var counter = 1;
        modelBuilder.Entity<FuelType>().HasData(
            fuelTypes.Select(f => new FuelType
            {
                Id = Guid.Parse($"30000000-0000-0000-0000-{counter++:D12}"),
                Name = f, CreatedAt = now, UpdatedAt = now
            }).ToArray()
        );
    }

    private static void SeedTransmissionTypes(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        modelBuilder.Entity<TransmissionType>().HasData(
            new TransmissionType { Id = Guid.Parse("40000000-0000-0000-0000-000000000001"), Name = "Automatic", CreatedAt = now, UpdatedAt = now },
            new TransmissionType { Id = Guid.Parse("40000000-0000-0000-0000-000000000002"), Name = "Manual", CreatedAt = now, UpdatedAt = now },
            new TransmissionType { Id = Guid.Parse("40000000-0000-0000-0000-000000000003"), Name = "CVT", CreatedAt = now, UpdatedAt = now }
        );
    }

    private static void SeedVehicleColors(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var colors = new[] { "White", "Black", "Silver", "Gray", "Blue", "Red", "Green", "Brown", "Gold", "Orange", "Yellow", "Other" };
        var counter = 1;
        modelBuilder.Entity<VehicleColor>().HasData(
            colors.Select(c => new VehicleColor
            {
                Id = Guid.Parse($"50000000-0000-0000-0000-{counter++:D12}"),
                Name = c, CreatedAt = now, UpdatedAt = now
            }).ToArray()
        );
    }

    private static void SeedReminderTypes(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var types = new[]
        {
            "Oil Change", "Oil Filter Replacement", "Air Filter Replacement",
            "Cabin Filter Replacement", "Brake Inspection", "Brake Fluid Replacement",
            "Battery Check", "Coolant Check", "Tire Rotation", "Wheel Alignment", "General Inspection"
        };
        var counter = 1;
        modelBuilder.Entity<ReminderType>().HasData(
            types.Select(t => new ReminderType
            {
                Id = Guid.Parse($"60000000-0000-0000-0000-{counter++:D12}"),
                Name = t, CreatedAt = now, UpdatedAt = now
            }).ToArray()
        );
    }

    private static void SeedBrandsAndModels(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var brandsData = new Dictionary<string, string[]>
        {
            ["Toyota"] = new[] { "Corolla", "Camry", "Yaris", "Corolla Cross", "Fortuner" },
            ["Hyundai"] = new[] { "Accent", "Elantra", "Tucson", "Creta", "Santa Fe" },
            ["Kia"] = new[] { "Picanto", "Cerato", "Sportage", "Seltos", "Sorento" },
            ["Nissan"] = new[] { "Sunny", "Sentra", "Qashqai", "X-Trail", "Patrol" },
            ["Chevrolet"] = new[] { "Optra", "Captiva", "Groove", "Malibu", "Tahoe" },
            ["Honda"] = new[] { "City", "Civic", "Accord", "HR-V", "CR-V" },
            ["Mazda"] = new[] { "Mazda2", "Mazda3", "Mazda6", "CX-3", "CX-5" },
            ["Ford"] = new[] { "Fiesta", "Focus", "Escape", "Territory", "Ranger" },
            ["BMW"] = new[] { "1 Series", "3 Series", "5 Series", "X3", "X5" },
            ["Mercedes-Benz"] = new[] { "A-Class", "C-Class", "E-Class", "GLC", "GLE" },
            ["Audi"] = new[] { "A3", "A4", "A6", "Q3", "Q5" },
            ["Volkswagen"] = new[] { "Polo", "Golf", "Jetta", "Tiguan", "T-Roc" },
            ["Mitsubishi"] = new[] { "Attrage", "Eclipse Cross", "Xpander", "Pajero Sport", "L200" },
            ["Renault"] = new[] { "Logan", "Sandero", "Duster", "Kardian", "Megane" },
            ["Peugeot"] = new[] { "208", "301", "2008", "3008", "508" },
            ["Fiat"] = new[] { "Tipo", "500", "500X", "Pulse", "Fastback" },
            ["Skoda"] = new[] { "Fabia", "Octavia", "Superb", "Kamiq", "Kodiaq" },
            ["Jeep"] = new[] { "Renegade", "Compass", "Cherokee", "Grand Cherokee", "Wrangler" },
            ["MG"] = new[] { "MG5", "MG6", "ZS", "HS", "RX5" },
            ["Chery"] = new[] { "Arrizo 5", "Arrizo 8", "Tiggo 4 Pro", "Tiggo 7 Pro", "Tiggo 8 Pro" },
            ["BYD"] = new[] { "F3", "Qin Plus", "Dolphin", "Atto 3", "Seal" },
            ["Other"] = new[] { "Other" }
        };

        var brands = new List<VehicleBrand>();
        var models = new List<VehicleModel>();
        var brandCounter = 1;
        var modelCounter = 1;

        foreach (var (brandName, modelNames) in brandsData)
        {
            var brandId = Guid.Parse($"70000000-0000-0000-0000-{brandCounter:D12}");
            brands.Add(new VehicleBrand { Id = brandId, Name = brandName, CreatedAt = now, UpdatedAt = now });

            foreach (var modelName in modelNames)
            {
                models.Add(new VehicleModel
                {
                    Id = Guid.Parse($"71000000-0000-0000-0000-{modelCounter:D12}"),
                    BrandId = brandId,
                    Name = modelName,
                    CreatedAt = now,
                    UpdatedAt = now
                });
                modelCounter++;
            }
            brandCounter++;
        }

        modelBuilder.Entity<VehicleBrand>().HasData(brands.ToArray());
        modelBuilder.Entity<VehicleModel>().HasData(models.ToArray());
    }

    private static void SeedServiceCategoriesAndServices(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var categoriesData = new Dictionary<string, string[]>
        {
            ["Maintenance"] = new[] { "Oil Change", "Oil Filter Replacement", "Air Filter Replacement", "Cabin Filter Replacement", "Coolant Replacement" },
            ["Tires"] = new[] { "Tire Replacement", "Wheel Alignment", "Wheel Balancing", "Tire Rotation" },
            ["Brakes"] = new[] { "Brake Inspection", "Brake Pad Replacement", "Brake Disc Replacement", "Brake Fluid Replacement" },
            ["Electrical"] = new[] { "Battery Replacement", "Alternator Inspection", "Starter Inspection" },
            ["Engine"] = new[] { "Engine Diagnostics", "Spark Plug Replacement", "Engine Repair" },
            ["AC"] = new[] { "AC Inspection", "AC Repair", "AC Gas Refill" },
            ["Suspension"] = new[] { "Suspension Inspection", "Shock Absorber Replacement" },
            ["Inspection"] = new[] { "General Inspection", "Pre-Purchase Inspection" },
            ["Other"] = new[] { "Other" }
        };

        var categories = new List<ServiceCategory>();
        var services = new List<Service>();
        var catCounter = 1;
        var svcCounter = 1;

        foreach (var (catName, serviceNames) in categoriesData)
        {
            var catId = Guid.Parse($"80000000-0000-0000-0000-{catCounter:D12}");
            categories.Add(new ServiceCategory { Id = catId, Name = catName, CreatedAt = now, UpdatedAt = now });

            foreach (var svcName in serviceNames)
            {
                services.Add(new Service
                {
                    Id = Guid.Parse($"81000000-0000-0000-0000-{svcCounter:D12}"),
                    CategoryId = catId,
                    Name = svcName,
                    IsActive = true,
                    CreatedAt = now,
                    UpdatedAt = now
                });
                svcCounter++;
            }
            catCounter++;
        }

        modelBuilder.Entity<ServiceCategory>().HasData(categories.ToArray());
        modelBuilder.Entity<Service>().HasData(services.ToArray());
    }

    // Demo user IDs
    private static readonly Guid AdminUserId = Guid.Parse("A0000000-0000-0000-0000-000000000001");
    private static readonly Guid Customer1Id = Guid.Parse("A0000000-0000-0000-0000-000000000002");
    private static readonly Guid Customer2Id = Guid.Parse("A0000000-0000-0000-0000-000000000003");
    private static readonly Guid Customer3Id = Guid.Parse("A0000000-0000-0000-0000-000000000004");
    private static readonly Guid WorkshopOwner1Id = Guid.Parse("A0000000-0000-0000-0000-000000000005");
    private static readonly Guid WorkshopOwner2Id = Guid.Parse("A0000000-0000-0000-0000-000000000006");
    private static readonly Guid WorkshopOwner3Id = Guid.Parse("A0000000-0000-0000-0000-000000000007");

    private static void SeedUsers(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        // BCrypt hash of "Password@123"
        var passwordHash = "$2a$11$502Rtj7ngXhA5KasCHYN3OwuIVmqFYqscypS.9UiRpf8xvN9Qu6w6";

        modelBuilder.Entity<User>().HasData(
            new User { Id = AdminUserId, Email = "admin@warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "System Admin", RoleId = AdminRoleId, IsActive = true, CreatedAt = now, UpdatedAt = now },
            new User { Id = Customer1Id, Email = "ahmed@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Ahmed Hassan", RoleId = CustomerRoleId, IsActive = true, CreatedAt = now, UpdatedAt = now },
            new User { Id = Customer2Id, Email = "mohamed@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Mohamed Ali", RoleId = CustomerRoleId, IsActive = true, CreatedAt = now, UpdatedAt = now },
            new User { Id = Customer3Id, Email = "omar@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Omar Khaled", RoleId = CustomerRoleId, IsActive = true, CreatedAt = now, UpdatedAt = now },
            new User { Id = WorkshopOwner1Id, Email = "mahmoud@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Mahmoud Ibrahim", RoleId = WorkshopOwnerRoleId, IsActive = true, CreatedAt = now, UpdatedAt = now },
            new User { Id = WorkshopOwner2Id, Email = "youssef@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Youssef Adel", RoleId = WorkshopOwnerRoleId, IsActive = true, CreatedAt = now, UpdatedAt = now },
            new User { Id = WorkshopOwner3Id, Email = "karim@demo.warsha.app", EmailVerified = true, PasswordHash = passwordHash, Provider = AuthProvider.EMAIL, FullName = "Karim Tarek", RoleId = WorkshopOwnerRoleId, IsActive = true, CreatedAt = now, UpdatedAt = now }
        );
    }

    // Workshop IDs
    private static readonly Guid Workshop1Id = Guid.Parse("B0000000-0000-0000-0000-000000000001");
    private static readonly Guid Workshop2Id = Guid.Parse("B0000000-0000-0000-0000-000000000002");
    private static readonly Guid Workshop3Id = Guid.Parse("B0000000-0000-0000-0000-000000000003");

    private static void SeedWorkshops(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        modelBuilder.Entity<Workshop>().HasData(
            new Workshop
            {
                Id = Workshop1Id, OwnerId = WorkshopOwner1Id, Name = "Al Manyal Auto Service",
                Description = "Full service auto repair shop", Phone = "01012345678",
                Address = "15 Al Manyal Street, Cairo", Latitude = 30.0131, Longitude = 31.2357,
                RatingAverage = 0, ReviewCount = 0, ApprovalStatus = ApprovalStatus.APPROVED,
                IsActive = true, CreatedAt = now, UpdatedAt = now
            },
            new Workshop
            {
                Id = Workshop2Id, OwnerId = WorkshopOwner2Id, Name = "Modern Garage",
                Description = "Modern vehicle maintenance center", Phone = "01098765432",
                Address = "8 Nasr City, Cairo", Latitude = 30.0511, Longitude = 31.3656,
                RatingAverage = 0, ReviewCount = 0, ApprovalStatus = ApprovalStatus.PENDING,
                IsActive = true, CreatedAt = now, UpdatedAt = now
            },
            new Workshop
            {
                Id = Workshop3Id, OwnerId = WorkshopOwner3Id, Name = "Quick Fix Center",
                Description = "Quick and reliable repairs", Phone = "01055555555",
                Address = "22 Heliopolis, Cairo", Latitude = 30.0866, Longitude = 31.3225,
                RatingAverage = 0, ReviewCount = 0, ApprovalStatus = ApprovalStatus.REJECTED,
                IsActive = false, CreatedAt = now, UpdatedAt = now
            }
        );

        // Workshop services for Workshop 1 (approved)
        var wsCounter = 1;
        var serviceIds = Enumerable.Range(1, 5).Select(i => Guid.Parse($"81000000-0000-0000-0000-{i:D12}")).ToArray();
        modelBuilder.Entity<WorkshopService>().HasData(
            serviceIds.Select(sId => new WorkshopService
            {
                Id = Guid.Parse($"B1000000-0000-0000-0000-{wsCounter++:D12}"),
                WorkshopId = Workshop1Id,
                ServiceId = sId,
                CreatedAt = now,
                UpdatedAt = now
            }).ToArray()
        );
    }

    // Vehicle IDs
    private static readonly Guid Vehicle1Id = Guid.Parse("C0000000-0000-0000-0000-000000000001");
    private static readonly Guid Vehicle2Id = Guid.Parse("C0000000-0000-0000-0000-000000000002");
    private static readonly Guid Vehicle3Id = Guid.Parse("C0000000-0000-0000-0000-000000000003");

    private static void SeedVehicles(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        // Toyota = brand 1, Corolla = model 1
        // Hyundai = brand 2, Elantra = model 7
        // Kia = brand 3, Sportage = model 13
        modelBuilder.Entity<Vehicle>().HasData(
            new Vehicle
            {
                Id = Vehicle1Id, OwnerId = Customer1Id,
                BrandId = Guid.Parse("70000000-0000-0000-0000-000000000001"), // Toyota
                ModelId = Guid.Parse("71000000-0000-0000-0000-000000000001"), // Corolla
                Year = 2022, PlateNumber = "ABC 1234",
                ColorId = Guid.Parse("50000000-0000-0000-0000-000000000001"), // White
                FuelTypeId = Guid.Parse("30000000-0000-0000-0000-000000000002"), // Petrol 92
                TransmissionTypeId = Guid.Parse("40000000-0000-0000-0000-000000000001"), // Automatic
                Mileage = 35000, CreatedAt = now, UpdatedAt = now
            },
            new Vehicle
            {
                Id = Vehicle2Id, OwnerId = Customer2Id,
                BrandId = Guid.Parse("70000000-0000-0000-0000-000000000002"), // Hyundai
                ModelId = Guid.Parse("71000000-0000-0000-0000-000000000007"), // Elantra
                Year = 2021, PlateNumber = "DEF 5678",
                ColorId = Guid.Parse("50000000-0000-0000-0000-000000000003"), // Silver
                FuelTypeId = Guid.Parse("30000000-0000-0000-0000-000000000002"), // Petrol 92
                TransmissionTypeId = Guid.Parse("40000000-0000-0000-0000-000000000001"), // Automatic
                Mileage = 48000, CreatedAt = now, UpdatedAt = now
            },
            new Vehicle
            {
                Id = Vehicle3Id, OwnerId = Customer3Id,
                BrandId = Guid.Parse("70000000-0000-0000-0000-000000000003"), // Kia
                ModelId = Guid.Parse("71000000-0000-0000-0000-000000000013"), // Sportage
                Year = 2023, PlateNumber = "GHI 9012",
                ColorId = Guid.Parse("50000000-0000-0000-0000-000000000002"), // Black
                FuelTypeId = Guid.Parse("30000000-0000-0000-0000-000000000003"), // Petrol 95
                TransmissionTypeId = Guid.Parse("40000000-0000-0000-0000-000000000001"), // Automatic
                Mileage = 18000, CreatedAt = now, UpdatedAt = now
            }
        );
    }

    // Booking IDs
    private static readonly Guid Booking1Id = Guid.Parse("D0000000-0000-0000-0000-000000000001"); // PENDING
    private static readonly Guid Booking2Id = Guid.Parse("D0000000-0000-0000-0000-000000000002"); // CONFIRMED
    private static readonly Guid Booking3Id = Guid.Parse("D0000000-0000-0000-0000-000000000003"); // CANCELLED
    private static readonly Guid Booking4Id = Guid.Parse("D0000000-0000-0000-0000-000000000004"); // REJECTED
    private static readonly Guid Booking5Id = Guid.Parse("D0000000-0000-0000-0000-000000000005"); // COMPLETED

    private static void SeedBookings(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var oilChangeServiceId = Guid.Parse("81000000-0000-0000-0000-000000000001");

        modelBuilder.Entity<Booking>().HasData(
            new Booking { Id = Booking1Id, CustomerId = Customer1Id, VehicleId = Vehicle1Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 3, 15), BookingTime = new TimeOnly(10, 0), Status = BookingStatus.PENDING, CreatedAt = now, UpdatedAt = now },
            new Booking { Id = Booking2Id, CustomerId = Customer1Id, VehicleId = Vehicle1Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 3, 16), BookingTime = new TimeOnly(11, 0), Status = BookingStatus.CONFIRMED, CreatedAt = now, UpdatedAt = now },
            new Booking { Id = Booking3Id, CustomerId = Customer2Id, VehicleId = Vehicle2Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 3, 17), BookingTime = new TimeOnly(9, 0), Status = BookingStatus.CANCELLED, CreatedAt = now, UpdatedAt = now },
            new Booking { Id = Booking4Id, CustomerId = Customer2Id, VehicleId = Vehicle2Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 3, 18), BookingTime = new TimeOnly(14, 0), Status = BookingStatus.REJECTED, CreatedAt = now, UpdatedAt = now },
            new Booking { Id = Booking5Id, CustomerId = Customer3Id, VehicleId = Vehicle3Id, WorkshopId = Workshop1Id, ServiceId = oilChangeServiceId, BookingDate = new DateOnly(2024, 2, 20), BookingTime = new TimeOnly(10, 0), Status = BookingStatus.COMPLETED, CreatedAt = now, UpdatedAt = now }
        );
    }

    private static void SeedJobs(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        modelBuilder.Entity<Job>().HasData(
            new Job { Id = Guid.Parse("E0000000-0000-0000-0000-000000000001"), BookingId = Booking2Id, VehicleId = Vehicle1Id, CustomerId = Customer1Id, WorkshopId = Workshop1Id, Status = JobStatus.WAITING, CreatedAt = now, UpdatedAt = now },
            new Job { Id = Guid.Parse("E0000000-0000-0000-0000-000000000002"), BookingId = Booking5Id, VehicleId = Vehicle3Id, CustomerId = Customer3Id, WorkshopId = Workshop1Id, Status = JobStatus.COMPLETED, StartedAt = new DateTime(2024, 2, 20, 10, 0, 0, DateTimeKind.Utc), CompletedAt = new DateTime(2024, 2, 20, 12, 0, 0, DateTimeKind.Utc), CreatedAt = now, UpdatedAt = now }
        );
    }

    private static void SeedReviews(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var review1Id = Guid.Parse("F0000000-0000-0000-0000-000000000001");

        modelBuilder.Entity<Review>().HasData(
            new Review { Id = review1Id, BookingId = Booking5Id, CustomerId = Customer3Id, WorkshopId = Workshop1Id, Rating = 5, Comment = "Excellent service and very professional staff.", CreatedAt = now, UpdatedAt = now }
        );

        modelBuilder.Entity<ReviewReply>().HasData(
            new ReviewReply { Id = Guid.Parse("F1000000-0000-0000-0000-000000000001"), ReviewId = review1Id, Content = "Thank you for your feedback.", CreatedAt = now, UpdatedAt = now }
        );
    }

    private static void SeedNotifications(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        modelBuilder.Entity<Notification>().HasData(
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000001"), UserId = Customer1Id, Type = NotificationType.BOOKING, Title = "Booking Confirmed", Message = "Your booking has been confirmed.", IsRead = false, CreatedAt = now, UpdatedAt = now },
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000002"), UserId = Customer1Id, Type = NotificationType.REMINDER, Title = "Oil Change Reminder", Message = "Your vehicle is due for an oil change.", IsRead = false, CreatedAt = now, UpdatedAt = now },
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000003"), UserId = Customer2Id, Type = NotificationType.PROMOTION, Title = "20% Discount On Brake Services", Message = "Limited time offer on brake services.", IsRead = false, CreatedAt = now, UpdatedAt = now },
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000004"), UserId = WorkshopOwner1Id, Type = NotificationType.REVIEW, Title = "New Review Received", Message = "You received a new 5-star review.", IsRead = false, CreatedAt = now, UpdatedAt = now },
            new Notification { Id = Guid.Parse("F2000000-0000-0000-0000-000000000005"), UserId = Customer3Id, Type = NotificationType.SYSTEM, Title = "Welcome To Warsha", Message = "Welcome to Warsha! Start by adding your vehicle.", IsRead = false, CreatedAt = now, UpdatedAt = now }
        );
    }

    private static void SeedAiConversations(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        var conv1Id = Guid.Parse("F3000000-0000-0000-0000-000000000001");
        var conv2Id = Guid.Parse("F3000000-0000-0000-0000-000000000002");

        modelBuilder.Entity<AiConversation>().HasData(
            new AiConversation { Id = conv1Id, UserId = Customer1Id, VehicleId = Vehicle1Id, CreatedAt = now, UpdatedAt = now },
            new AiConversation { Id = conv2Id, UserId = Customer2Id, VehicleId = Vehicle2Id, CreatedAt = now, UpdatedAt = now }
        );

        modelBuilder.Entity<AiMessage>().HasData(
            new AiMessage { Id = Guid.Parse("F4000000-0000-0000-0000-000000000001"), ConversationId = conv1Id, Role = AiMessageRole.USER, Message = "My car vibrates while braking.", CreatedAt = now, UpdatedAt = now },
            new AiMessage { Id = Guid.Parse("F4000000-0000-0000-0000-000000000002"), ConversationId = conv1Id, Role = AiMessageRole.ASSISTANT, Message = "Vibrations during braking often indicate warped brake rotors or worn brake pads. I recommend having your brake system inspected at a workshop. This information is generated by AI and should not be considered a professional vehicle diagnosis.", CreatedAt = now, UpdatedAt = now },
            new AiMessage { Id = Guid.Parse("F4000000-0000-0000-0000-000000000003"), ConversationId = conv2Id, Role = AiMessageRole.USER, Message = "The engine light turned on.", CreatedAt = now, UpdatedAt = now },
            new AiMessage { Id = Guid.Parse("F4000000-0000-0000-0000-000000000004"), ConversationId = conv2Id, Role = AiMessageRole.ASSISTANT, Message = "A check engine light can indicate many issues from a loose gas cap to more serious engine problems. I recommend getting an OBD-II diagnostic scan at a workshop to identify the specific error code. This information is generated by AI and should not be considered a professional vehicle diagnosis.", CreatedAt = now, UpdatedAt = now }
        );
    }

    private static void SeedSubscriptionPlans(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        modelBuilder.Entity<SubscriptionPlan>().HasData(
            new SubscriptionPlan
            {
                Id = FreeCustomerPlanId, Name = "Customer Free", Description = "Basic free plan for customers",
                Tier = SubscriptionTier.FREE, TargetRole = "CUSTOMER",
                MonthlyPriceEgp = 0, YearlyPriceEgp = 0, MonthlyPriceUsd = 0, YearlyPriceUsd = 0,
                MaxAiMessagesPerDay = 5, AllowPhotoUpload = false, AllowPriorityListing = false,
                AllowAdvancedAnalytics = false, MaxVehicles = 1, MaxActiveBookings = int.MaxValue,
                AllowDataExport = false, AllowFeaturedBadge = false, IsActive = true,
                CreatedAt = now, UpdatedAt = now
            },
            new SubscriptionPlan
            {
                Id = PremiumCustomerPlanId, Name = "Customer Premium", Description = "Unlock unlimited vehicles, AI chat, photo uploads, and data export",
                Tier = SubscriptionTier.PREMIUM, TargetRole = "CUSTOMER",
                MonthlyPriceEgp = 49.99m, YearlyPriceEgp = 479.99m, MonthlyPriceUsd = 4.99m, YearlyPriceUsd = 47.99m,
                MaxAiMessagesPerDay = int.MaxValue, AllowPhotoUpload = true, AllowPriorityListing = false,
                AllowAdvancedAnalytics = false, MaxVehicles = int.MaxValue, MaxActiveBookings = int.MaxValue,
                AllowDataExport = true, AllowFeaturedBadge = false, IsActive = true,
                CreatedAt = now, UpdatedAt = now
            },
            new SubscriptionPlan
            {
                Id = FreeWorkshopPlanId, Name = "Workshop Free", Description = "Basic free plan for workshop owners",
                Tier = SubscriptionTier.FREE, TargetRole = "WORKSHOP_OWNER",
                MonthlyPriceEgp = 0, YearlyPriceEgp = 0, MonthlyPriceUsd = 0, YearlyPriceUsd = 0,
                MaxAiMessagesPerDay = 5, AllowPhotoUpload = false, AllowPriorityListing = false,
                AllowAdvancedAnalytics = false, MaxVehicles = int.MaxValue, MaxActiveBookings = 10,
                AllowDataExport = false, AllowFeaturedBadge = false, IsActive = true,
                CreatedAt = now, UpdatedAt = now
            },
            new SubscriptionPlan
            {
                Id = PremiumWorkshopPlanId, Name = "Workshop Premium", Description = "Priority listing, advanced analytics, unlimited bookings, featured badge, and data export",
                Tier = SubscriptionTier.PREMIUM, TargetRole = "WORKSHOP_OWNER",
                MonthlyPriceEgp = 149.99m, YearlyPriceEgp = 1439.99m, MonthlyPriceUsd = 14.99m, YearlyPriceUsd = 143.99m,
                MaxAiMessagesPerDay = int.MaxValue, AllowPhotoUpload = true, AllowPriorityListing = true,
                AllowAdvancedAnalytics = true, MaxVehicles = int.MaxValue, MaxActiveBookings = int.MaxValue,
                AllowDataExport = true, AllowFeaturedBadge = true, IsActive = true,
                CreatedAt = now, UpdatedAt = now
            }
        );
    }
}
