using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class ReminderType : BaseEntity
{
    public string Name { get; set; } = string.Empty;
}
