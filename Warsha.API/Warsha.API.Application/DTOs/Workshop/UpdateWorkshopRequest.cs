namespace Warsha.API.Application.DTOs.Workshop;

public class UpdateWorkshopRequest
{
    public string? Name { get; set; }
    public string? Description { get; set; }
    public string? Phone { get; set; }
    public string? Address { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
}
