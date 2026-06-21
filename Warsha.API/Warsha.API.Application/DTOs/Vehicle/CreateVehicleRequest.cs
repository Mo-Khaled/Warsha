using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Vehicle;

public class CreateVehicleRequest
{
    [Required]
    public Guid BrandId { get; set; }

    [Required]
    public Guid ModelId { get; set; }

    [Required, Range(1900, 2100)]
    public int Year { get; set; }

    [Required, StringLength(20, MinimumLength = 1)]
    public string PlateNumber { get; set; } = string.Empty;

    public Guid? ColorId { get; set; }
    public Guid? FuelTypeId { get; set; }
    public Guid? TransmissionTypeId { get; set; }

    [Range(0, 10_000_000)]
    public int Mileage { get; set; }
}
