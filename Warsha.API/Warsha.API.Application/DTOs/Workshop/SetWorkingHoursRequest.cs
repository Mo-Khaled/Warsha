using System.ComponentModel.DataAnnotations;

namespace Warsha.API.Application.DTOs.Workshop;

public class SetWorkingHoursRequest
{
    [Range(0, 6)]
    public int DayOfWeek { get; set; }

    public bool IsClosed { get; set; }

    [RegularExpression(@"^\d{2}:\d{2}$", ErrorMessage = "Time must be in HH:mm format.")]
    public string? OpenTime { get; set; }

    [RegularExpression(@"^\d{2}:\d{2}$", ErrorMessage = "Time must be in HH:mm format.")]
    public string? CloseTime { get; set; }
}
