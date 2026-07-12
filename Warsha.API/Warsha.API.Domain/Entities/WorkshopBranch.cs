using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

// Working hours are shared with the parent workshop, not per-branch — a
// dimension nobody has asked for; adding it would require a new
// entity/endpoints/UI across all three clients for no requested benefit.
public class WorkshopBranch : BaseEntity
{
    public Guid WorkshopId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? City { get; set; }
    public string? Street { get; set; }
    public string? PostalCode { get; set; }
    public string? Landmark { get; set; }
    public string? MapsUrl { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public string? PhoneNumber { get; set; }
    public bool IsActive { get; set; } = true;

    public Workshop Workshop { get; set; } = null!;
}
