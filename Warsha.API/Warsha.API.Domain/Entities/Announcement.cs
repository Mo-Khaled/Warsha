using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class Announcement : BaseEntity
{
    public AnnouncementType Type { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Body { get; set; } = string.Empty;
    public string? WorkshopName { get; set; }
    public Guid? WorkshopId { get; set; }
    public Workshop? Workshop { get; set; }
    public DateTime? ValidUntil { get; set; }
    public bool IsActive { get; set; } = true;
    public int DisplayOrder { get; set; }
}
