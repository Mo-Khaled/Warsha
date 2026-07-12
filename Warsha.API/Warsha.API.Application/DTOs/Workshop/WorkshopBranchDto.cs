namespace Warsha.API.Application.DTOs.Workshop;

public class WorkshopBranchDto
{
    public Guid Id { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? City { get; set; }
    public string? Street { get; set; }
    public string? PostalCode { get; set; }
    public string? Landmark { get; set; }
    public string? MapsUrl { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public string? PhoneNumber { get; set; }
    public bool IsActive { get; set; }
}
