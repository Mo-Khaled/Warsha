namespace Warsha.API.Application.DTOs.Vehicle;

public class UpdateVehicleRequest
{
    public Guid? ColorId { get; set; }
    public Guid? FuelTypeId { get; set; }
    public Guid? TransmissionTypeId { get; set; }
    public int? Mileage { get; set; }
}
