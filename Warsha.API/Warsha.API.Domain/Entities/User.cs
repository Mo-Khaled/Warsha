using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class User : BaseEntity
{
    public string Email { get; set; } = string.Empty;
    public bool EmailVerified { get; set; }
    public string PasswordHash { get; set; } = string.Empty;
    public AuthProvider Provider { get; set; }
    public string? GoogleId { get; set; }
    public string? AppleId { get; set; }
    public string? Phone { get; set; }
    public bool? PhoneVerified { get; set; }
    public string FullName { get; set; } = string.Empty;
    public string? ProfileImage { get; set; }
    public Guid RoleId { get; set; }
    public bool IsActive { get; set; } = true;

    public Role Role { get; set; } = null!;
    public UserPreference? Preference { get; set; }
    public Workshop? Workshop { get; set; }
    public ICollection<UserSession> Sessions { get; set; } = new List<UserSession>();
    public ICollection<Vehicle> Vehicles { get; set; } = new List<Vehicle>();
    public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
    public ICollection<Notification> Notifications { get; set; } = new List<Notification>();
    public ICollection<AiConversation> AiConversations { get; set; } = new List<AiConversation>();
    public ICollection<Review> Reviews { get; set; } = new List<Review>();
    public ICollection<UserSubscription> Subscriptions { get; set; } = new List<UserSubscription>();
    public ICollection<PaymentMethod> PaymentMethods { get; set; } = new List<PaymentMethod>();
    public ICollection<MediaAsset> MediaAssets { get; set; } = new List<MediaAsset>();
    public ICollection<FavoriteWorkshop> FavoriteWorkshops { get; set; } = new List<FavoriteWorkshop>();
    public ICollection<SupportTicket> SupportTickets { get; set; } = new List<SupportTicket>();
}
