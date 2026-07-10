using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Config;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data;
using Warsha.API.Infrastructure.Services;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/Admin/config")]
[Authorize(Roles = "ADMIN")]
public class AdminConfigController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly IAuditService _audit;

    public AdminConfigController(WarshaDbContext context, IAuditService audit)
    {
        _context = context;
        _audit = audit;
    }

    [HttpPut]
    public async Task<ActionResult<PlatformConfigDto>> Update([FromBody] UpdatePlatformConfigRequest request)
    {
        var setting = await _context.PlatformSettings.FirstOrDefaultAsync();
        if (setting == null)
        {
            setting = new PlatformSetting();
            _context.PlatformSettings.Add(setting);
        }

        setting.IsPlatformActive = request.IsPlatformActive;
        setting.MaintenanceMessage = request.MaintenanceMessage;

        await _context.SaveChangesAsync();
        await _audit.LogAsync("UpdatePlatformConfig", "PlatformSetting", setting.Id);

        return Ok(new PlatformConfigDto
        {
            IsPlatformActive = setting.IsPlatformActive,
            MaintenanceMessage = setting.MaintenanceMessage
        });
    }
}
