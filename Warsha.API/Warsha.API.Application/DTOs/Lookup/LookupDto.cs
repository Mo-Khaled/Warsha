namespace Warsha.API.Application.DTOs.Lookup;

public class LookupDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;

    // Populated only for brands; null for every other lookup type.
    public string? NameAr { get; set; }

    // Populated only for brands (vehicle brand logo) and colors (swatch
    // hex); null for every other lookup type.
    public string? LogoUrl { get; set; }
    public string? HexValue { get; set; }
}

public class VehicleModelDto
{
    public Guid Id { get; set; }
    public Guid BrandId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? NameAr { get; set; }
    public string? ImageUrl { get; set; }
}

public class ServiceDto
{
    public Guid Id { get; set; }
    public Guid CategoryId { get; set; }
    public string CategoryName { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool RequiresMileage { get; set; }
}
