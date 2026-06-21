using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Job;

public class AddJobNoteRequest
{
    [Required, StringLength(5000, MinimumLength = 1)]
    public string Content { get; set; } = string.Empty;
}
