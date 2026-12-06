using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Job;

public class UpdateJobStatusRequest
{
    [Required, RegularExpression("WAITING|IN_PROGRESS|COMPLETED|CANCELLED",
        ErrorMessage = "Invalid job status.")]
    public string Status { get; set; } = string.Empty;

    /// <summary>Required when completing: the final amount in EGP, shown to the customer as the invoice.</summary>
    [Range(1, 1_000_000)]
    public decimal? FinalPriceEgp { get; set; }
}
