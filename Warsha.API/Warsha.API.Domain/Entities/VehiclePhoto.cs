using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class VehiclePhoto : BaseEntity
{
    public Guid VehicleId { get; set; }
    public string Url { get; set; } = string.Empty;

    public Vehicle Vehicle { get; set; } = null!;
}
