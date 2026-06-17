namespace Warsha.API.Application.DTOs.Workshop;

public class WorkshopDto
{
    public Guid Id { get; set; }
    public Guid OwnerId { get; set; }
    public string OwnerName { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? Phone { get; set; }
    public string? Address { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public double RatingAverage { get; set; }
    public int ReviewCount { get; set; }
    public string ApprovalStatus { get; set; } = string.Empty;
    public bool IsActive { get; set; }
    public List<string> Services { get; set; } = new();
    public List<string> Photos { get; set; } = new();
    public DateTime CreatedAt { get; set; }
}
