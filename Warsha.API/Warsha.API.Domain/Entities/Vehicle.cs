using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class Vehicle : BaseEntity
{
    public Guid OwnerId { get; set; }
    public Guid BrandId { get; set; }
    public Guid ModelId { get; set; }
    public int Year { get; set; }
    public string PlateNumber { get; set; } = string.Empty;
    public Guid? ColorId { get; set; }
    public Guid TransmissionTypeId { get; set; }
    public int Mileage { get; set; }
    public string? ImageUrl { get; set; }

    public User Owner { get; set; } = null!;
    public VehicleBrand Brand { get; set; } = null!;
    public VehicleModel Model { get; set; } = null!;
    public VehicleColor? Color { get; set; }
    public TransmissionType TransmissionType { get; set; } = null!;
    public ICollection<VehiclePhoto> Photos { get; set; } = new List<VehiclePhoto>();
    public ICollection<MediaAsset> MediaAssets { get; set; } = new List<MediaAsset>();
    public ICollection<Booking> Bookings { get; set; } = new List<Booking>();
    public ICollection<Reminder> Reminders { get; set; } = new List<Reminder>();
    public ICollection<AiConversation> AiConversations { get; set; } = new List<AiConversation>();
}
