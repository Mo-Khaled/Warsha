using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class Workshop : BaseEntity
{
    public Guid OwnerId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public string? City { get; set; }
    public string? Street { get; set; }
    public string? PostalCode { get; set; }
    public string? Landmark { get; set; }
    public string? MapsUrl { get; set; }
    public double? Latitude { get; set; }
    public double? Longitude { get; set; }
    public double RatingAverage { get; set; }
    public int ReviewCount { get; set; }
    public ApprovalStatus ApprovalStatus { get; set; } = ApprovalStatus.PENDING;
    public bool IsActive { get; set; } = true;
    public bool IsOpen { get; set; } = true;
    public bool IsAdminFeatured { get; set; }
    public bool ServesAllBrands { get; set; }

    public User Owner { get; set; } = null!;
    public ICollection<WorkshopPhoto> Photos { get; set; } = new List<WorkshopPhoto>();
    public ICollection<WorkshopService> WorkshopServices { get; set; } = new List<WorkshopService>();
    public ICollection<WorkshopBrand> WorkshopBrands { get; set; } = new List<WorkshopBrand>();
    public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
    public ICollection<Job> Jobs { get; set; } = new List<Job>();
    public ICollection<Review> Reviews { get; set; } = new List<Review>();
    public ICollection<WorkshopPendingUpdate> PendingUpdates { get; set; } = new List<WorkshopPendingUpdate>();
    public ICollection<WorkshopApproval> Approvals { get; set; } = new List<WorkshopApproval>();
    public ICollection<WorkshopWorkingHours> WorkingHours { get; set; } = new List<WorkshopWorkingHours>();
    public ICollection<FavoriteWorkshop> FavoritedBy { get; set; } = new List<FavoriteWorkshop>();
    public ICollection<WorkshopPhoneNumber> PhoneNumbers { get; set; } = new List<WorkshopPhoneNumber>();
    public ICollection<WorkshopBranch> Branches { get; set; } = new List<WorkshopBranch>();
}
