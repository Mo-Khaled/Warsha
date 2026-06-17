namespace Warsha.API.Application.DTOs.Workshop;

public class CreateWorkshopRequest
{
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? Phone { get; set; }
    public string? Address { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public List<Guid> ServiceIds { get; set; } = new();
}
