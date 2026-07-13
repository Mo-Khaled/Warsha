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

    [StringLength(20)]
    public string? PlateNumber { get; set; }

    public Guid? ColorId { get; set; }

    [Required]
    public Guid TransmissionTypeId { get; set; }

    [Range(0, 10_000_000)]
    public int Mileage { get; set; }
}
