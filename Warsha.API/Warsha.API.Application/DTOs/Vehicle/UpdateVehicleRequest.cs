using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Vehicle;

public class UpdateVehicleRequest
{
    public Guid? ColorId { get; set; }
    public Guid? FuelTypeId { get; set; }
    public Guid? TransmissionTypeId { get; set; }

    [Range(0, 10_000_000)]
    public int? Mileage { get; set; }
}
