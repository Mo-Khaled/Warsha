using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class VehicleBrand : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string? LogoUrl { get; set; }

    public ICollection<VehicleModel> Models { get; set; } = new List<VehicleModel>();
    public ICollection<WorkshopBrand> WorkshopBrands { get; set; } = new List<WorkshopBrand>();
}
