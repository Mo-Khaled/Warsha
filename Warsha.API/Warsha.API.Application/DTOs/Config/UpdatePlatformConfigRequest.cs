using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Config;

public class UpdatePlatformConfigRequest
{
    [Required]
    public bool IsPlatformActive { get; set; }

    [StringLength(500)]
    public string? MaintenanceMessage { get; set; }
}
