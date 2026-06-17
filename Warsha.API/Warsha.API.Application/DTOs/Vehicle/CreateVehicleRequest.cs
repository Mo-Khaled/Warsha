namespace Warsha.API.Application.DTOs.Vehicle;

public class CreateVehicleRequest
{
    public Guid BrandId { get; set; }
    public Guid ModelId { get; set; }
    public int Year { get; set; }
    public string PlateNumber { get; set; } = string.Empty;
    public Guid? ColorId { get; set; }
    public Guid? FuelTypeId { get; set; }
    public Guid? TransmissionTypeId { get; set; }
    public int Mileage { get; set; }
}
