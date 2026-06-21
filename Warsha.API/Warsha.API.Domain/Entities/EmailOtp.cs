using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class EmailOtp : BaseEntity
{
    public Guid UserId { get; set; }
    public string CodeHash { get; set; } = string.Empty;
    public DateTime ExpiresAt { get; set; }
    public bool IsUsed { get; set; }
    public int FailedAttempts { get; set; }

    public User User { get; set; } = null!;
}
