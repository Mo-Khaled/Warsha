namespace Warsha.API.Application.DTOs.Vehicle;

public class VehicleDto
{
    public Guid Id { get; set; }
    public Guid OwnerId { get; set; }
    public Guid BrandId { get; set; }
    public string BrandName { get; set; } = string.Empty;
    public string? BrandNameAr { get; set; }
    public Guid ModelId { get; set; }
    public string ModelName { get; set; } = string.Empty;
    public string? ModelNameAr { get; set; }
    public int Year { get; set; }
    public string? PlateNumber { get; set; }
    public Guid? ColorId { get; set; }
    public string? ColorName { get; set; }
    public string? ColorNameAr { get; set; }
    public string? ColorHexValue { get; set; }
    public Guid TransmissionTypeId { get; set; }
    public string TransmissionTypeName { get; set; } = string.Empty;
    public int Mileage { get; set; }
    public string? ImageUrl { get; set; }
    public DateTime CreatedAt { get; set; }
}
