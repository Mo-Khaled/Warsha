using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class PlatformSetting : BaseEntity
{
    public bool IsPlatformActive { get; set; } = true;
    public string? MaintenanceMessage { get; set; }
}
