using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class VehicleModel : BaseEntity
{
    public Guid BrandId { get; set; }
    public string Name { get; set; } = string.Empty;

    public VehicleBrand Brand { get; set; } = null!;
}
