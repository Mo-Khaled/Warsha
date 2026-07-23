using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Admin;

public class LookupRequest
{
    [Required, StringLength(200, MinimumLength = 1)]
    public string Name { get; set; } = string.Empty;

    // Only used by brand/model create/update; ignored for every other lookup type.
    [StringLength(100)]
    public string? NameAr { get; set; }

    // Only used by color create/update; ignored for every other lookup type.
    [StringLength(9)]
    public string? HexValue { get; set; }
}

public class ServiceRequest
{
    [Required]
    public Guid CategoryId { get; set; }

    [Required, StringLength(200, MinimumLength = 1)]
    public string Name { get; set; } = string.Empty;

    [StringLength(1000)]
    public string? Description { get; set; }

    public bool RequiresMileage { get; set; }
}

public class RejectWorkshopRequest
{
    [StringLength(1000)]
    public string? Notes { get; set; }
}

public class RequestWorkshopChangesRequest
{
    [Required, StringLength(1000, MinimumLength = 1)]
    public string Notes { get; set; } = string.Empty;
}

public class BroadcastRequest
{
    [StringLength(50)]
    public string Type { get; set; } = "SYSTEM";

    [Required, StringLength(200, MinimumLength = 1)]
    public string Title { get; set; } = string.Empty;

    [Required, StringLength(2000, MinimumLength = 1)]
    public string Message { get; set; } = string.Empty;

    /// One of "all", "customers", "owners". Defaults to "all".
    [StringLength(20)]
    public string Audience { get; set; } = "all";
}
