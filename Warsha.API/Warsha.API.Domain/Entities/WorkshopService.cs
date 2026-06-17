using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class WorkshopService : BaseEntity
{
    public Guid WorkshopId { get; set; }
    public Guid ServiceId { get; set; }

    public Workshop Workshop { get; set; } = null!;
    public Service Service { get; set; } = null!;
}
