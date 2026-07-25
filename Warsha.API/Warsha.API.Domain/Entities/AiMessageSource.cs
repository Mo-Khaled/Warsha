using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class AiMessageSource : BaseEntity
{
    public Guid MessageId { get; set; }
    public string Title { get; set; } = string.Empty;
    public string Url { get; set; } = string.Empty;
    public int SortOrder { get; set; }

    public AiMessage Message { get; set; } = null!;
}
