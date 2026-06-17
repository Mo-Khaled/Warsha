using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class Reminder : BaseEntity
{
    public Guid VehicleId { get; set; }
    public Guid ReminderTypeId { get; set; }
    public DateOnly DueDate { get; set; }
    public bool IsCompleted { get; set; }

    public Vehicle Vehicle { get; set; } = null!;
    public ReminderType ReminderType { get; set; } = null!;
}
