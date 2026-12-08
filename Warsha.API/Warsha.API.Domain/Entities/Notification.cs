using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class Notification : BaseEntity
{
    public Guid UserId { get; set; }
    public NotificationType Type { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
    public bool IsRead { get; set; }

    // What the notification is about, so the app can open it on tap:
    // EventKey names the event (e.g. "booking_confirmed") and ReferenceId
    // holds the booking it refers to. Both are empty for broadcast/system
    // notifications.
    public string? EventKey { get; set; }
    public Guid? ReferenceId { get; set; }

    public User User { get; set; } = null!;
}
