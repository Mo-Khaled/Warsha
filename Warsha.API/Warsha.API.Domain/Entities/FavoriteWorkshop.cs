using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class FavoriteWorkshop : BaseEntity
{
    public Guid CustomerId { get; set; }
    public Guid WorkshopId { get; set; }

    public User Customer { get; set; } = null!;
    public Workshop Workshop { get; set; } = null!;
}
