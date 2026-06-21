using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Job;

public class UpdateJobStatusRequest
{
    [Required, RegularExpression("WAITING|IN_PROGRESS|COMPLETED|CANCELLED",
        ErrorMessage = "Invalid job status.")]
    public string Status { get; set; } = string.Empty;
}
