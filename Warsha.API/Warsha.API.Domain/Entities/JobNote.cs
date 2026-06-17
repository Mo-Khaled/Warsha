using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class JobNote : BaseEntity
{
    public Guid JobId { get; set; }
    public string Content { get; set; } = string.Empty;

    public Job Job { get; set; } = null!;
}
