using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class WorkshopPhoto : BaseEntity
{
    public Guid WorkshopId { get; set; }
    public string Url { get; set; } = string.Empty;

    public Workshop Workshop { get; set; } = null!;
}
