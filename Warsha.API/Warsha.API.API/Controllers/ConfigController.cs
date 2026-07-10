using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Config;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[AllowAnonymous]
public class ConfigController : ControllerBase
{
    private readonly WarshaDbContext _context;

    public ConfigController(WarshaDbContext context)
    {
        _context = context;
    }

    [HttpGet]
    public async Task<ActionResult<PlatformConfigDto>> Get()
    {
        var setting = await _context.PlatformSettings.FirstOrDefaultAsync();
        return Ok(new PlatformConfigDto
        {
            IsPlatformActive = setting?.IsPlatformActive ?? true,
            MaintenanceMessage = setting?.MaintenanceMessage
        });
    }
}
