using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class AiConversation : BaseEntity
{
    public Guid UserId { get; set; }
    public Guid? VehicleId { get; set; }

    public User User { get; set; } = null!;
    public Vehicle? Vehicle { get; set; }
    public ICollection<AiMessage> Messages { get; set; } = new List<AiMessage>();
}
