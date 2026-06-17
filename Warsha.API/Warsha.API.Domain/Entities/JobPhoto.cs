using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class JobPhoto : BaseEntity
{
    public Guid JobId { get; set; }
    public string Url { get; set; } = string.Empty;

    public Job Job { get; set; } = null!;
}
