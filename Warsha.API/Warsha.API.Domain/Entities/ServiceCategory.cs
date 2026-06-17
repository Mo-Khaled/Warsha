using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class ServiceCategory : BaseEntity
{
    public string Name { get; set; } = string.Empty;

    public ICollection<Service> Services { get; set; } = new List<Service>();
}
