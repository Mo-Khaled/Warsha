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

    // Real app configuration needed in every environment (roles, catalogs, plans).
    // Demo accounts/workshops/bookings live in DemoDataSeeder and only run in Development;
    // the real admin account is created at runtime by AdminBootstrapper from env vars.
    public static void SeedReferenceData(ModelBuilder modelBuilder)
    {
        SeedRoles(modelBuilder);
        SeedLanguages(modelBuilder);
        SeedTransmissionTypes(modelBuilder);
        SeedVehicleColors(modelBuilder);
        SeedReminderTypes(modelBuilder);
        SeedBrandsAndModels(modelBuilder);
        SeedServiceCategoriesAndServices(modelBuilder);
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

    private static void SeedTransmissionTypes(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);
        modelBuilder.Entity<TransmissionType>().HasData(
            new TransmissionType { Id = Guid.Parse("40000000-0000-0000-0000-000000000001"), Name = "Automatic", CreatedAt = now, UpdatedAt = now },
            new TransmissionType { Id = Guid.Parse("40000000-0000-0000-0000-000000000002"), Name = "Manual", CreatedAt = now, UpdatedAt = now }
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
