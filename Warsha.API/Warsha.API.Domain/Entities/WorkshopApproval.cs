using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class WorkshopApproval : BaseEntity
{
    public Guid WorkshopId { get; set; }
    public Guid AdminId { get; set; }
    public ApprovalStatus Decision { get; set; }
    public string? Notes { get; set; }

    public Workshop Workshop { get; set; } = null!;
    public User Admin { get; set; } = null!;
}
