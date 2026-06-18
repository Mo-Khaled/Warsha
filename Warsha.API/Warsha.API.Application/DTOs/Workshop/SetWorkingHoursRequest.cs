namespace Warsha.API.Application.DTOs.Workshop;

public class SetWorkingHoursRequest
{
    public int DayOfWeek { get; set; }
    public bool IsClosed { get; set; }
    public string? OpenTime { get; set; }
    public string? CloseTime { get; set; }
}
