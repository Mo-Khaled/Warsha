namespace Warsha.API.Application.DTOs.Admin;

public class LookupRequest
{
    public string Name { get; set; } = string.Empty;
}

public class ServiceRequest
{
    public Guid CategoryId { get; set; }
    public string Name { get; set; } = string.Empty;
    public string? Description { get; set; }
}

public class BroadcastRequest
{
    public string Type { get; set; } = "SYSTEM";
    public string Title { get; set; } = string.Empty;
    public string Message { get; set; } = string.Empty;
}
