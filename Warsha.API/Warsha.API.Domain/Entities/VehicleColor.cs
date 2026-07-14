using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class VehicleColor : BaseEntity
{
    public string Name { get; set; } = string.Empty;
    public string? HexValue { get; set; }
}
