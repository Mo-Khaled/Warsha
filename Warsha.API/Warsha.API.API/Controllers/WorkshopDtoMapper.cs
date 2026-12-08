using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.DTOs.Workshop;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

/// <summary>
/// Builds the full <see cref="WorkshopDto"/> for a single workshop. Shared by
/// <see cref="WorkshopController"/> (public/customer-facing reads) and
/// <see cref="AdminWorkshopController"/> (the admin-only single-workshop
/// review endpoint) so both surfaces return the exact same shape from one
/// source of truth instead of drifting apart.
/// </summary>
internal static class WorkshopDtoMapper
{
    // The client-facing day order starts on Monday, but the stored
    // WorkshopWorkingHours.DayOfWeek is a raw cast of that same index into
    // System.DayOfWeek (which is Sunday-first) — the two conventions cancel
    // out for round-tripping the index itself, so this name list (not
    // DayOfWeek.ToString()) is the source of truth for a human-readable label.
    internal static readonly string[] ClientDayNames =
        { "Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday" };

    internal static async Task<WorkshopDto> MapAsync(WarshaDbContext context, Guid id)
    {
        var w = await context.Workshops
            .Include(w => w.Owner)
            .Include(w => w.WorkshopServices).ThenInclude(ws => ws.Service)
            .Include(w => w.WorkshopBrands).ThenInclude(wb => wb.Brand)
            .Include(w => w.Photos)
            .Include(w => w.WorkingHours)
            .Include(w => w.PhoneNumbers)
            .Include(w => w.Branches)
            .FirstOrDefaultAsync(w => w.Id == id)
            ?? throw new KeyNotFoundException("Workshop not found.");

        string? latestApprovalNotes = null;
        if (w.ApprovalStatus is ApprovalStatus.REJECTED or ApprovalStatus.SUSPENDED or ApprovalStatus.NEEDS_CHANGES)
        {
            latestApprovalNotes = await context.WorkshopApprovals
                .Where(a => a.WorkshopId == id)
                .OrderByDescending(a => a.CreatedAt)
                .Select(a => a.Notes)
                .FirstOrDefaultAsync();
        }

        // Distinct customers served, not jobs: repeat jobs from one (possibly
        // the owner's own) account shouldn't inflate the workshop's ranking.
        var completedJobs = await context.Jobs.Where(j => j.WorkshopId == id && j.Status == JobStatus.COMPLETED)
            .Select(j => j.CustomerId).Distinct().CountAsync();

        return new WorkshopDto
        {
            CompletedJobsCount = completedJobs,
            Id = w.Id, OwnerId = w.OwnerId, OwnerName = w.Owner.FullName,
            Name = w.Name, Description = w.Description,
            City = w.City, Street = w.Street, PostalCode = w.PostalCode, Landmark = w.Landmark, MapsUrl = w.MapsUrl,
            PhoneNumbers = w.PhoneNumbers.Select(p => new WorkshopPhoneNumberDto
            {
                Number = p.Number, Type = p.Type.ToString()
            }).ToList(),
            Latitude = w.Latitude, Longitude = w.Longitude,
            RatingAverage = w.RatingAverage, ReviewCount = w.ReviewCount,
            ApprovalStatus = w.ApprovalStatus.ToString(), LatestApprovalNotes = latestApprovalNotes,
            IsActive = w.IsActive,
            IsOpen = w.IsOpen,
            Services = w.WorkshopServices.Select(ws => ws.Service.Name).ToList(),
            ServiceIds = w.WorkshopServices.Select(ws => ws.ServiceId).ToList(),
            Brands = w.WorkshopBrands.Select(wb => wb.Brand.Name).ToList(),
            BrandIds = w.WorkshopBrands.Select(wb => wb.BrandId).ToList(),
            ServesAllBrands = w.ServesAllBrands,
            Photos = w.Photos.Select(p => p.Url).ToList(),
            WorkingHours = w.WorkingHours.OrderBy(wh => wh.DayOfWeek).Select(wh => new WorkingHoursDto
            {
                DayOfWeek = (int)wh.DayOfWeek,
                DayName = ClientDayNames[(int)wh.DayOfWeek],
                IsClosed = wh.IsClosed,
                OpenTime = wh.OpenTime.HasValue ? wh.OpenTime.Value.ToString("HH:mm") : null,
                CloseTime = wh.CloseTime.HasValue ? wh.CloseTime.Value.ToString("HH:mm") : null
            }).ToList(),
            Branches = w.Branches.Select(b => new WorkshopBranchDto
            {
                Id = b.Id, Name = b.Name,
                City = b.City, Street = b.Street, PostalCode = b.PostalCode, Landmark = b.Landmark, MapsUrl = b.MapsUrl,
                Latitude = b.Latitude, Longitude = b.Longitude,
                PhoneNumber = b.PhoneNumber, IsActive = b.IsActive
            }).ToList(),
            CreatedAt = w.CreatedAt, IsAdminFeatured = w.IsAdminFeatured
        };
    }

    /// <summary>A copy without phone numbers, marked ContactLocked; the cached original is left alone.</summary>
    internal static WorkshopDto WithoutContact(WorkshopDto dto)
    {
        var copy = System.Text.Json.JsonSerializer.Deserialize<WorkshopDto>(System.Text.Json.JsonSerializer.Serialize(dto))!;
        copy.PhoneNumbers = new List<WorkshopPhoneNumberDto>();
        foreach (var branch in copy.Branches) branch.PhoneNumber = null;
        copy.ContactLocked = true;
        return copy;
    }
}
