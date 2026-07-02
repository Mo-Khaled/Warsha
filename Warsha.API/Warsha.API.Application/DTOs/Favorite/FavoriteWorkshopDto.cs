namespace Warsha.API.Application.DTOs.Favorite;

public class FavoriteWorkshopDto
{
    public Guid Id { get; set; }
    public Guid WorkshopId { get; set; }
    public string WorkshopName { get; set; } = string.Empty;
    public string? Address { get; set; }
    public double RatingAverage { get; set; }
    public int ReviewCount { get; set; }
    public bool IsOpen { get; set; }
    public DateTime CreatedAt { get; set; }
}
