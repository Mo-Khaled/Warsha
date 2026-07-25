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
        SeedAdditionalBrandsAndModels(modelBuilder);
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
        var colors = new (string Name, string NameAr, string? HexValue)[]
        {
            ("White", "أبيض", "#FFFFFF"),
            ("Black", "أسود", "#000000"),
            ("Silver", "فضي", "#C0C0C0"),
            ("Gray", "رمادي", "#808080"),
            ("Blue", "أزرق", "#1E3A8A"),
            ("Red", "أحمر", "#DC2626"),
            ("Green", "أخضر", "#16A34A"),
            ("Brown", "بني", "#78350F"),
            ("Gold", "ذهبي", "#D4AF37"),
            ("Orange", "برتقالي", "#F97316"),
            ("Yellow", "أصفر", "#EAB308"),
            ("Other", "أخرى", null),
        };
        var counter = 1;
        modelBuilder.Entity<VehicleColor>().HasData(
            colors.Select(c => new VehicleColor
            {
                Id = Guid.Parse($"50000000-0000-0000-0000-{counter++:D12}"),
                Name = c.Name, NameAr = c.NameAr, HexValue = c.HexValue, CreatedAt = now, UpdatedAt = now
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

    // Real-world brand/model catalog sourced from a market survey (Cars.txt), layered on
    // top of SeedBrandsAndModels without touching its data: that method's Ids are already
    // referenced by FK from live Vehicle/WorkshopBrand rows, so its dictionary and counters
    // must stay untouched — new brands get a separate "72000000..." Id range, and new
    // models (for both new and already-existing brands) get a separate "73000000..." range.
    private static void SeedAdditionalBrandsAndModels(ModelBuilder modelBuilder)
    {
        var now = new DateTime(2024, 1, 1, 0, 0, 0, DateTimeKind.Utc);

        // Brands already seeded by SeedBrandsAndModels, keyed by their fixed Ids, that
        // Cars.txt supplies additional real-world models for.
        var existingBrandIds = new Dictionary<string, Guid>
        {
            ["Toyota"] = Guid.Parse("70000000-0000-0000-0000-000000000001"),
            ["Hyundai"] = Guid.Parse("70000000-0000-0000-0000-000000000002"),
            ["Kia"] = Guid.Parse("70000000-0000-0000-0000-000000000003"),
            ["Nissan"] = Guid.Parse("70000000-0000-0000-0000-000000000004"),
            ["Chevrolet"] = Guid.Parse("70000000-0000-0000-0000-000000000005"),
            ["Honda"] = Guid.Parse("70000000-0000-0000-0000-000000000006"),
            ["Mazda"] = Guid.Parse("70000000-0000-0000-0000-000000000007"),
            ["Ford"] = Guid.Parse("70000000-0000-0000-0000-000000000008"),
            ["BMW"] = Guid.Parse("70000000-0000-0000-0000-000000000009"),
            ["Mercedes-Benz"] = Guid.Parse("70000000-0000-0000-0000-000000000010"),
            ["Audi"] = Guid.Parse("70000000-0000-0000-0000-000000000011"),
            ["Volkswagen"] = Guid.Parse("70000000-0000-0000-0000-000000000012"),
            ["Mitsubishi"] = Guid.Parse("70000000-0000-0000-0000-000000000013"),
            ["Renault"] = Guid.Parse("70000000-0000-0000-0000-000000000014"),
            ["Peugeot"] = Guid.Parse("70000000-0000-0000-0000-000000000015"),
            ["Fiat"] = Guid.Parse("70000000-0000-0000-0000-000000000016"),
            ["Skoda"] = Guid.Parse("70000000-0000-0000-0000-000000000017"),
            ["Jeep"] = Guid.Parse("70000000-0000-0000-0000-000000000018"),
            ["MG"] = Guid.Parse("70000000-0000-0000-0000-000000000019"),
            ["Chery"] = Guid.Parse("70000000-0000-0000-0000-000000000020"),
            ["BYD"] = Guid.Parse("70000000-0000-0000-0000-000000000021"),
            ["Other"] = Guid.Parse("70000000-0000-0000-0000-000000000022"),
        };

        // New brands introduced by Cars.txt (not present in SeedBrandsAndModels).
        var newBrandsData = new Dictionary<string, string[]>
        {
            ["Changan"] = new[] { "Eado", "CS 35 Plus", "Eado plus", "CS 55 Plus", "UNI-T", "UNI-V", "CS75 Plus" },
            ["Geely"] = new[] { "EX2", "GX3 Pro", "Emgrand", "Cool Ray", "Starray", "City Ray", "EX5 EM-i", "EX5", "Okavango" },
            ["Land Rover"] = new[] { "Discovery sport", "Range Rover Evoque", "Defender", "Velar", "Discovery", "Range Rover Sport", "Range Rover", "Range Rover Vogue" },
            ["Suzuki"] = new[] { "Alto", "S Presso", "Swift", "Swift Dzire", "Baleno", "Fronx", "Ertiga", "Jimny" },
            ["Porsche"] = new[] { "Macan", "Macan Electric", "718", "Taycan", "Cayenne", "Panamera", "911" },
            ["Citroën"] = new[] { "C3", "C3 Aircross", "C4X", "C4", "C5 Aircross" },
            ["GAC"] = new[] { "GS3 Emzoom", "Empow", "GS4", "Aion LX", "GS4 max", "Emkoo" },
            ["Jetour"] = new[] { "X70", "Dashing", "X70 Plus", "X90 Plus", "T1", "T2" },
            ["Seat"] = new[] { "Ibiza", "Arona", "Leon", "Ateca" },
            ["Volvo"] = new[] { "EX30", "XC 40", "C40", "XC60", "ES 90", "XC90" },
            ["Baic"] = new[] { "U5 plus", "X3", "X55", "X7", "BJ30" },
            ["Cadillac"] = new[] { "Optiq", "Lyriq", "Vistiq", "Escalade" },
            ["Dongfeng"] = new[] { "Box", "Shine", "Mage", "007", "008" },
            ["Exeed"] = new[] { "LX", "ES", "RX", "ET", "VX" },
            ["Haval"] = new[] { "Jolion", "Jolion Pro", "H6", "H6 HEV", "H7" },
            ["Jac"] = new[] { "S2", "J7", "JS4", "JS6", "JS8 PRO" },
            ["Maserati"] = new[] { "Ghibli", "Levante", "Quattroporte", "Grecale", "GranTurismo" },
            ["Soueast"] = new[] { "S 05", "S 06", "S 07", "S 09", "S 08" },
            ["Alfa Romeo"] = new[] { "Tonale", "Giulia", "Stelvio" },
            ["Arcfox"] = new[] { "T1", "Kaola s", "Alpha s5", "Alpha T5" },
            ["Bestune"] = new[] { "T55", "T77 Pro", "B70S", "B70" },
            ["Cupra"] = new[] { "Leon", "Formentor", "Terramar" },
            ["Forthing"] = new[] { "T5", "S7", "U-Tour", "V9" },
            ["Jaguar"] = new[] { "XE", "F-Pace", "XF", "F-Type" },
            ["Lexus"] = new[] { "ES 350", "Rx", "LS 500", "LX 570" },
            ["Opel"] = new[] { "Corsa", "Crossland", "Mokka", "Grandland" },
            ["Xpeng"] = new[] { "M03", "P7", "G6", "G9" },
            ["Zeekr"] = new[] { "X", "7X", "001" },
            ["Genesis"] = new[] { "GV 60", "G80", "GV 70" },
            ["IM"] = new[] { "IM 5", "IM 6", "LS7" },
            ["Kaiyi"] = new[] { "E5", "X3 Pro", "X7" },
            ["Deepal"] = new[] { "S 05", "S 07", "G318" },
            ["DFSK"] = new[] { "E5", "600", "E5 Plus" },
            ["Hongqi"] = new[] { "Ousado", "HS3", "E-HS9" },
            ["Li Auto"] = new[] { "L6", "L7", "L9" },
            ["Lynkco"] = new[] { "06", "03", "02" },
            ["Mini"] = new[] { "Cooper Convertible", "Cooper", "Countryman New Generation" },
            ["Rox"] = new[] { "01", "ADAMAS" },
            ["Smart"] = new[] { "1", "3", "5" },
            ["Vgv"] = new[] { "U70P Plus", "U70 Pro", "U70 Pro Plus" },
            ["Avatr"] = new[] { "11", "12" },
            ["DS"] = new[] { "DS4", "DS7" },
            ["KGM"] = new[] { "Torres", "Actyon" },
            ["Lotus"] = new[] { "Eletre", "Emeya" },
            ["Subaru"] = new[] { "XV Crosstrek", "Forester" },
            ["Voyah"] = new[] { "Free", "Dream" },
            ["Aston Martin"] = new[] { "Vantage Roadster" },
            ["MHERO"] = new[] { "1" },
            ["Proton"] = new[] { "Saga" },
        };

        // Additional models for brands that already exist, keyed by the existing brand name.
        var additionalModelsForExistingBrands = new Dictionary<string, string[]>
        {
            ["Mercedes-Benz"] = new[] { "GLA", "B 200", "A 200", "CLA 200", "GLA 200", "C 180", "EQA", "EQB", "GLC 200 AMG", "E 300", "C 200", "CLE 200", "EQE", "E 200", "GLC 200", "EQE 350", "C43", "EQS", "GLC 43", "GLS", "G63", "Maybach EQS 680", "S 500", "SL Class", "AMG GT", "Maybach", "GLE 63 AMG", "Viano", "C 200 AMG", "GLC 300", "GLC 300 AMG" },
            ["Audi"] = new[] { "Q2", "A5", "Q8 E-tron", "Q7", "RS e-Tron", "Q8", "RS Q8", "RS5 Coupe", "A8" },
            ["BMW"] = new[] { "118", "218 i", "X1", "320", "X2", "IX1", "IX2", "520", "IX3", "420", "I4", "X4", "I5", "IX", "X6", "X7", "7 Series" },
            ["Chery"] = new[] { "Arrizo 5 Facelift", "Tiggo 3", "Arrizo 6 GT", "Tiggo 7", "Tiggo 8", "Tiggo 7 pro max", "EQ7", "Tiggo 8 Pro Max", "Tiggo 9" },
            ["MG"] = new[] { "5", "GT", "ZS Facelift", "4", "6", "G 50 PLUS", "One", "RX5 Plus", "HS New Generation", "7", "Cyberster" },
            ["Kia"] = new[] { "EV 3", "K4", "EV 5", "EV 6", "EV 9", "Carnival" },
            ["Hyundai"] = new[] { "Accent RB", "Elantra AD", "I30", "Elantra CN7", "Ioniq 6", "Ioniq 5", "Ioniq 9" },
            ["BYD"] = new[] { "Dolphin Surf", "Sealion 5", "Sealion 6", "TI 7", "Atto 8", "M9", "Song Plus", "Song L" },
            ["Toyota"] = new[] { "Urban Cruiser", "Bz4x", "Rav 4", "Prado", "Land Cruiser" },
            ["Mitsubishi"] = new[] { "Mirage", "Outlander Sport", "Destinator" },
            ["Nissan"] = new[] { "Juke", "Juke Facelift", "Qashqai Facelift", "XTrail" },
            ["Skoda"] = new[] { "Octavia A8", "Karoq" },
            ["Renault"] = new[] { "Taliant", "Austral", "Austral Facelift" },
            ["Volkswagen"] = new[] { "Golf Facelift", "Tayron", "Touareg" },
            ["Peugeot"] = new[] { "408", "5008" },
            ["Chevrolet"] = new[] { "Spark EV", "Captiva EV" },
            ["Honda"] = new[] { "ZRV", "CRV" },
            ["Fiat"] = new[] { "500 X" },
            ["Mazda"] = new[] { "Cx 3", "3" },
            ["Jeep"] = new[] { "Grand Cherokee L" },
        };

        var brands = new List<VehicleBrand>();
        var models = new List<VehicleModel>();
        var brandCounter = 1;
        var modelCounter = 1;

        foreach (var (brandName, modelNames) in newBrandsData)
        {
            var brandId = Guid.Parse($"72000000-0000-0000-0000-{brandCounter:D12}");
            brands.Add(new VehicleBrand { Id = brandId, Name = brandName, CreatedAt = now, UpdatedAt = now });

            foreach (var modelName in modelNames)
            {
                models.Add(new VehicleModel
                {
                    Id = Guid.Parse($"73000000-0000-0000-0000-{modelCounter:D12}"),
                    BrandId = brandId,
                    Name = modelName,
                    CreatedAt = now,
                    UpdatedAt = now
                });
                modelCounter++;
            }
            brandCounter++;
        }

        foreach (var (brandName, modelNames) in additionalModelsForExistingBrands)
        {
            var brandId = existingBrandIds[brandName];
            foreach (var modelName in modelNames)
            {
                models.Add(new VehicleModel
                {
                    Id = Guid.Parse($"73000000-0000-0000-0000-{modelCounter:D12}"),
                    BrandId = brandId,
                    Name = modelName,
                    CreatedAt = now,
                    UpdatedAt = now
                });
                modelCounter++;
            }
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
