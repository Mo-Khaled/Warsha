using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class WorkshopBrand : BaseEntity
{
    public Guid WorkshopId { get; set; }
    public Guid BrandId { get; set; }

    public Workshop Workshop { get; set; } = null!;
    public VehicleBrand Brand { get; set; } = null!;
}
