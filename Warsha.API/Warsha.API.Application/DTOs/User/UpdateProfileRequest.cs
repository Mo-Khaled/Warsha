using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.User;

public class UpdateProfileRequest
{
    [StringLength(100, MinimumLength = 2)]
    public string? FullName { get; set; }

    [StringLength(100, MinimumLength = 2)]
    public string? NameAr { get; set; }

    [StringLength(500)]
    [Url]
    public string? ProfileImage { get; set; }
}
