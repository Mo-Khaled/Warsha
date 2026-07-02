using Warsha.API.Domain.Common;

namespace Warsha.API.Domain.Entities;

public class MediaAsset : BaseEntity
{
    public Guid OwnerId { get; set; }
    public Guid? VehicleId { get; set; }
    public string RelatedEntityType { get; set; } = string.Empty;
    public Guid RelatedEntityId { get; set; }
    public string Purpose { get; set; } = string.Empty;
    public string OriginalFileName { get; set; } = string.Empty;
    public string StorageKey { get; set; } = string.Empty;
    public string ContentType { get; set; } = string.Empty;
    public long ByteSize { get; set; }
    public string AccessToken { get; set; } = string.Empty;
    public bool IsPrimary { get; set; }

    public User Owner { get; set; } = null!;
    public Vehicle? Vehicle { get; set; }
}
