using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class WorkshopWorkingHours : BaseEntity
{
    public Guid WorkshopId { get; set; }
    public DayOfWeek DayOfWeek { get; set; }
    public bool IsClosed { get; set; }
    public TimeOnly? OpenTime { get; set; }
    public TimeOnly? CloseTime { get; set; }

    public Workshop Workshop { get; set; } = null!;
}
