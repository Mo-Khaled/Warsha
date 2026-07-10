using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class WorkshopPhoneNumber : BaseEntity
{
    public Guid WorkshopId { get; set; }
    public string Number { get; set; } = string.Empty;
    public PhoneNumberType Type { get; set; }

    public Workshop Workshop { get; set; } = null!;
}
