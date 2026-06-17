using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class UserPreference : BaseEntity
{
    public Guid UserId { get; set; }
    public Guid LanguageId { get; set; }

    public User User { get; set; } = null!;
    public Language Language { get; set; } = null!;
}
