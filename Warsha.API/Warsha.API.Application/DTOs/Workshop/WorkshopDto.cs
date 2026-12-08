namespace Warsha.API.Application.DTOs.Workshop;

public class WorkshopDto
{
    public Guid Id { get; set; }
    public Guid OwnerId { get; set; }
    public string OwnerName { get; set; } = string.Empty;
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? City { get; set; }
    public string? Street { get; set; }
    public string? PostalCode { get; set; }
    public string? Landmark { get; set; }
    public string? MapsUrl { get; set; }
    public List<WorkshopPhoneNumberDto> PhoneNumbers { get; set; } = new();
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public double RatingAverage { get; set; }
    public int ReviewCount { get; set; }
    public string ApprovalStatus { get; set; } = string.Empty;
    public string? LatestApprovalNotes { get; set; }
    public bool IsActive { get; set; }
    public bool IsOpen { get; set; }
    public List<string> Services { get; set; } = new();
    public List<Guid> ServiceIds { get; set; } = new();
    public List<string> Brands { get; set; } = new();
    public List<Guid> BrandIds { get; set; } = new();
    public bool ServesAllBrands { get; set; }
    public List<string> Photos { get; set; } = new();
    public List<WorkingHoursDto> WorkingHours { get; set; } = new();
    public DateTime CreatedAt { get; set; }
    public bool IsPremium { get; set; }
    public bool IsFeatured { get; set; }
    public bool IsAdminFeatured { get; set; }
    public List<WorkshopBranchDto> Branches { get; set; } = new();
    /// <summary>
    /// True when the phone numbers were withheld: customers see them once they
    /// have a confirmed booking with this workshop, so first contact goes
    /// through a Warsha booking.
    /// </summary>
    public bool ContactLocked { get; set; }
    /// <summary>Distinct customers whose job this workshop completed through Warsha.</summary>
    public int CompletedJobsCount { get; set; }

    // Populated only by the "nearby" endpoint, to identify which location
    // (main address or a specific branch) actually matched the search.
    public double? DistanceKm { get; set; }
    public Guid? MatchedBranchId { get; set; }
    public string? MatchedBranchName { get; set; }
}

public class WorkingHoursDto
{
    public int DayOfWeek { get; set; }
    public string DayName { get; set; } = string.Empty;
    public bool IsClosed { get; set; }
    public string? OpenTime { get; set; }
    public string? CloseTime { get; set; }
}
