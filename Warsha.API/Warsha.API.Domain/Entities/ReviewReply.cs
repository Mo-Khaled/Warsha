using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class ReviewReply : BaseEntity
{
    public Guid ReviewId { get; set; }
    public string Content { get; set; } = string.Empty;

    public Review Review { get; set; } = null!;
}
