using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class TransmissionType : BaseEntity
{
    public string Name { get; set; } = string.Empty;
}
