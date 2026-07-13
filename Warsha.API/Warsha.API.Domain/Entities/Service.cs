using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class Service : BaseEntity
{
    public Guid CategoryId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
    public bool IsActive { get; set; } = true;
    public bool RequiresMileage { get; set; }

    public ServiceCategory Category { get; set; } = null!;
    public ICollection<WorkshopService> WorkshopServices { get; set; } = new List<WorkshopService>();
}
