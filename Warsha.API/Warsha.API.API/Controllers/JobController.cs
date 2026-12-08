using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.Application.Common;
using Warsha.API.Application.DTOs.Job;
using Warsha.API.Application.Exceptions;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.API.Controllers;

[ApiController]
[Route("api/[controller]")]
[Authorize]
public class JobController : ControllerBase
{
    private readonly WarshaDbContext _context;
    private readonly ICurrentUserService _currentUser;
    private readonly ICacheService _cache;

    public JobController(WarshaDbContext context, ICurrentUserService currentUser, ICacheService cache)
    {
        _context = context;
        _currentUser = currentUser;
        _cache = cache;
    }

    [HttpGet("workshop")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<ActionResult<List<JobDto>>> WorkshopJobs([FromQuery] string? status)
    {
        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

        var query = JobEntityQuery().Where(j => j.WorkshopId == workshop.Id);

        if (!string.IsNullOrEmpty(status) && Enum.TryParse<JobStatus>(status, true, out var jobStatus))
            query = query.Where(j => j.Status == jobStatus);

        return Ok(await ProjectJobs(query).ToListAsync());
    }

    [HttpGet("my")]
    [Authorize(Roles = "CUSTOMER")]
    public async Task<ActionResult<List<JobDto>>> MyJobs()
    {
        var jobs = await JobQuery()
            .Where(j => j.CustomerId == _currentUser.UserId)
            .ToListAsync();
        return Ok(jobs);
    }

    [HttpGet("{id}")]
    public async Task<ActionResult<JobDto>> GetJob(Guid id)
    {
        var job = await _context.Jobs.FindAsync(id)
            ?? throw new KeyNotFoundException("Job not found.");

        if (job.CustomerId != _currentUser.UserId)
        {
            var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId);
            if (workshop == null || job.WorkshopId != workshop.Id)
                throw new UnauthorizedAccessException("Access denied.");
        }

        return Ok(await JobQuery().FirstOrDefaultAsync(j => j.Id == id));
    }

    [HttpPatch("{id}/status")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> UpdateStatus(Guid id, [FromBody] UpdateJobStatusRequest request)
    {
        var job = await GetJobForWorkshopOwner(id);

        if (!Enum.TryParse<JobStatus>(request.Status, true, out var newStatus))
            throw new InvalidOperationException("Invalid status.");

        var validTransitions = new Dictionary<JobStatus, JobStatus[]>
        {
            [JobStatus.WAITING] = new[] { JobStatus.IN_PROGRESS, JobStatus.CANCELLED },
            [JobStatus.IN_PROGRESS] = new[] { JobStatus.COMPLETED }
        };

        if (!validTransitions.ContainsKey(job.Status) || !validTransitions[job.Status].Contains(newStatus))
            throw new InvalidOperationException($"Cannot transition from {job.Status} to {newStatus}.");

        // Completing a job records what the customer paid: their invoice and
        // service history, and the record of business done through Warsha.
        if (newStatus == JobStatus.COMPLETED && request.FinalPriceEgp is not > 0)
            throw new ApiException(400, ApiErrorCodes.JobPriceRequired, "Enter the final price to complete the job.");

        var booking = await _context.Bookings.FindAsync(job.BookingId)
            ?? throw new KeyNotFoundException("Booking not found.");
        var workshopName = await _context.Workshops.Where(w => w.Id == job.WorkshopId)
            .Select(w => w.Name).FirstAsync();

        job.Status = newStatus;
        switch (newStatus)
        {
            case JobStatus.IN_PROGRESS:
                job.StartedAt = DateTime.UtcNow;
                BookingNotifier.Notify(_context, job.CustomerId, BookingNotifier.JobStarted, booking.Id,
                    "عربيتك دخلت الشغل", $"{workshopName} بدأت تشتغل على عربيتك.");
                break;
            case JobStatus.COMPLETED:
                job.CompletedAt = DateTime.UtcNow;
                job.FinalPriceEgp = decimal.Round(request.FinalPriceEgp!.Value, 2);
                booking.Status = BookingStatus.COMPLETED;
                BookingNotifier.Notify(_context, job.CustomerId, BookingNotifier.JobCompleted, booking.Id,
                    "عربيتك جاهزة",
                    $"{workshopName} خلصت الشغل بـ {job.FinalPriceEgp:0.##} ج.م. قيّم تجربتك عشان تساعد غيرك.");
                break;
            case JobStatus.CANCELLED:
                // The customer didn't come, or the visit fell through: the
                // booking ends with the job, so it stops counting against the
                // workshop's active-booking limit.
                booking.Status = BookingStatus.CANCELLED;
                BookingNotifier.Notify(_context, job.CustomerId, BookingNotifier.JobCancelled, booking.Id,
                    "الحجز اتلغى", $"{workshopName} لغت حجز يوم {BookingNotifier.When(booking)}.");
                break;
        }

        await _context.SaveChangesAsync();
        if (newStatus == JobStatus.COMPLETED)
            await _cache.RemoveAsync($"workshop:detail:{job.WorkshopId}");
        return NoContent();
    }

    [HttpPost("{id}/notes")]
    [Authorize(Roles = "WORKSHOP_OWNER")]
    public async Task<IActionResult> AddNote(Guid id, [FromBody] AddJobNoteRequest request)
    {
        ContactInfoFilter.EnsureNone(request.Content);
        var job = await GetJobForWorkshopOwner(id);

        _context.JobNotes.Add(new JobNote { JobId = job.Id, Content = request.Content });
        await _context.SaveChangesAsync();
        return NoContent();
    }

    private async Task<Job> GetJobForWorkshopOwner(Guid jobId)
    {
        var workshop = await _context.Workshops.FirstOrDefaultAsync(w => w.OwnerId == _currentUser.UserId)
            ?? throw new KeyNotFoundException("Workshop not found.");

        var job = await _context.Jobs.FindAsync(jobId)
            ?? throw new KeyNotFoundException("Job not found.");

        if (job.WorkshopId != workshop.Id)
            throw new UnauthorizedAccessException("Access denied.");

        return job;
    }

    // Vehicle's global query filter scopes it to its owner, but a workshop
    // owner viewing their jobs is never the vehicle's owner — bypass it here
    // the same way BookingController does, or WorkshopJobs() silently comes
    // back empty.
    private IQueryable<Job> JobEntityQuery() => _context.Jobs
        .IgnoreQueryFilters()
        .Include(j => j.Vehicle).ThenInclude(v => v!.Brand)
        .Include(j => j.Vehicle).ThenInclude(v => v!.Model)
        .Include(j => j.Booking)
        .Include(j => j.Customer)
        .Include(j => j.Notes)
        .Include(j => j.Photos)
        .OrderByDescending(j => j.CreatedAt);

    private static IQueryable<JobDto> ProjectJobs(IQueryable<Job> query) => query
        .Select(j => new JobDto
        {
            Id = j.Id, BookingId = j.BookingId,
            VehicleId = j.VehicleId,
            VehicleInfo = j.Vehicle != null
                ? j.Vehicle.Brand.Name + " " + j.Vehicle.Model.Name + " " + j.Vehicle.Year
                : j.Booking.VehicleInfoSnapshot,
            CustomerId = j.CustomerId, CustomerName = j.Customer.FullName,
            WorkshopId = j.WorkshopId, Status = j.Status.ToString(),
            StartedAt = j.StartedAt, CompletedAt = j.CompletedAt,
            FinalPriceEgp = j.FinalPriceEgp,
            ServiceName = j.Booking.Service.Name,
            WorkshopName = j.Workshop.Name,
            Notes = j.Notes.Select(n => new JobNoteDto { Id = n.Id, Content = n.Content, CreatedAt = n.CreatedAt }).ToList(),
            Photos = j.Photos.Select(p => p.Url).ToList(),
            CreatedAt = j.CreatedAt
        });

    private IQueryable<JobDto> JobQuery() => ProjectJobs(JobEntityQuery());
}
