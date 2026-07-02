using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Interfaces;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
public class MediaController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly IStorageService _storage;

    public MediaController(WarshaDbContext context, IStorageService storage)
    {
        _context = context;
        _storage = storage;
    }

    [HttpGet("{id}")]
    [AllowAnonymous]
    public async Task<IActionResult> Download(Guid id, [FromQuery] string token, CancellationToken cancellationToken)
    {
        if (string.IsNullOrWhiteSpace(token))
            return Unauthorized();

        var asset = await _context.MediaAssets
            .AsNoTracking()
            .FirstOrDefaultAsync(a => a.Id == id && a.AccessToken == token, cancellationToken);

        if (asset == null)
            return NotFound();

        var stream = await _storage.OpenReadAsync(asset.StorageKey, cancellationToken);
        Response.Headers.CacheControl = "private, max-age=86400";
        return File(stream, asset.ContentType);
    }
}
