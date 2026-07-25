using Warsha.API.Domain.Common;
using Warsha.API.Domain.Enums;

namespace Warsha.API.Domain.Entities;

public class AiMessage : BaseEntity
{
    public Guid ConversationId { get; set; }
    public AiMessageRole Role { get; set; }
    public string Message { get; set; } = string.Empty;

    // Only ever set on ASSISTANT messages — the USER message that prompted
    // them has no provider cost of its own. Null for rows written before
    // this was tracked, and for providers that don't report usage.
    public int? TotalTokens { get; set; }
    public decimal? CostUsd { get; set; }

    // True when a canned local reply (greeting/thanks/goodbye) answered this
    // turn without calling the AI provider — excluded from the daily quota
    // count so chit-chat doesn't eat into a user's metered AI messages.
    public bool HandledLocally { get; set; }

    public AiConversation Conversation { get; set; } = null!;
    public ICollection<AiMessageSource> Sources { get; set; } = new List<AiMessageSource>();
}
