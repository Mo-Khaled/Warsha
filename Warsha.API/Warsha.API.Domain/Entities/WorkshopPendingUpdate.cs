using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class WorkshopPendingUpdate : BaseEntity
{
    public Guid WorkshopId { get; set; }
    public string FieldName { get; set; } = string.Empty;
    public string? OldValue { get; set; }
    public string? NewValue { get; set; }
    public ApprovalStatus Status { get; set; } = ApprovalStatus.PENDING;

    public Workshop Workshop { get; set; } = null!;
}
