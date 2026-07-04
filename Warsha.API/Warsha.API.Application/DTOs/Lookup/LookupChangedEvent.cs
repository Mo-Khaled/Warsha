namespace Warsha.API.Application.DTOs.Lookup;

public class LookupChangedEvent
{
    public string Type { get; set; } = string.Empty;
    public string Action { get; set; } = string.Empty;
    public Guid EntityId { get; set; }
    public Guid? ParentId { get; set; }
    public DateTimeOffset OccurredAtUtc { get; set; } = DateTimeOffset.UtcNow;
}
