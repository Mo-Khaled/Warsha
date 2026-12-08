using Microsoft.EntityFrameworkCore;
using Warsha.API.API.Controllers;
using Warsha.API.Application.Common;
using Warsha.API.Application.DTOs.Job;
using Warsha.API.Application.Exceptions;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Tests;

/// <summary>Rules that keep customers and workshops dealing through Warsha.</summary>
public class AntiBypassTests
{
    [Theory]
    [InlineData("كلمني على 01012345678")]
    [InlineData("call 010 1234 5678")]
    [InlineData("٠١٠ ١٢٣ ٤٥٦٧٨")]
    [InlineData("+20 100-123-4567")]
    [InlineData("واتساب wa.me/201001234567")]
    [InlineData("https://api.whatsapp.com/send?phone=20100")]
    [InlineData("t.me/warsha_shop")]
    public void BlocksPhoneNumbersAndMessagingLinks(string text)
    {
        Assert.True(ContactInfoFilter.ContainsContactInfo(text));
        var ex = Assert.Throws<ApiException>(() => ContactInfoFilter.EnsureNone("ok", text));
        Assert.Equal(ApiErrorCodes.ContactInfoNotAllowed, ex.Code);
    }

    [Theory]
    [InlineData("التكلفة 1500 جنيه")]
    [InlineData("العربية مشيت 120,000 km")]
    [InlineData("موديل 2024")]
    [InlineData("Open 9-17, closed Friday")]
    [InlineData(null)]
    [InlineData("")]
    public void AllowsOrdinaryNumbers(string? text)
    {
        Assert.False(ContactInfoFilter.ContainsContactInfo(text));
        ContactInfoFilter.EnsureNone(text);
    }

    [Fact]
    public async Task CompletingAJobRequiresTheFinalPrice()
    {
        await using var db = CreateContext();
        var (ownerId, job) = Seed(db);
        var controller = new JobController(db, new CurrentUser(ownerId), new NoCache());

        var ex = await Assert.ThrowsAsync<ApiException>(
            () => controller.UpdateStatus(job.Id, new UpdateJobStatusRequest { Status = "COMPLETED" }));
        Assert.Equal(ApiErrorCodes.JobPriceRequired, ex.Code);

        await controller.UpdateStatus(job.Id, new UpdateJobStatusRequest { Status = "COMPLETED", FinalPriceEgp = 1250.456m });
        var saved = await db.Jobs.SingleAsync();
        Assert.Equal(JobStatus.COMPLETED, saved.Status);
        Assert.Equal(1250.46m, saved.FinalPriceEgp);
        Assert.NotNull(saved.CompletedAt);
        Assert.Equal(BookingStatus.COMPLETED, (await db.Bookings.SingleAsync()).Status);
        var note = await db.Notifications.SingleAsync();
        Assert.Equal(BookingNotifier.JobCompleted, note.EventKey);
        Assert.Equal(job.BookingId, note.ReferenceId);
    }

    [Fact]
    public async Task CancellingAWaitingJobEndsTheBooking()
    {
        await using var db = CreateContext();
        var (ownerId, job) = Seed(db, JobStatus.WAITING);
        var controller = new JobController(db, new CurrentUser(ownerId), new NoCache());

        await controller.UpdateStatus(job.Id, new UpdateJobStatusRequest { Status = "CANCELLED" });

        Assert.Equal(BookingStatus.CANCELLED, (await db.Bookings.SingleAsync()).Status);
        Assert.Equal(BookingNotifier.JobCancelled, (await db.Notifications.SingleAsync()).EventKey);
    }

    [Theory]
    [InlineData("https://maps.app.goo.gl/AbC123")]
    [InlineData("https://www.google.com/maps/place/Cairo")]
    [InlineData("https://maps.google.com/?q=30.04,31.23")]
    [InlineData("https://www.google.com.eg/maps/@30.0,31.2,15z")]
    [InlineData("https://maps.apple.com/?ll=30.0,31.2")]
    [InlineData("https://waze.com/ul?ll=30.0,31.2")]
    [InlineData(null)]
    [InlineData("")]
    public void AcceptsMapLinks(string? url) => MapsLinkRule.Ensure(url);

    [Theory]
    [InlineData("https://wa.me/201001234567")]
    [InlineData("https://www.google.com/search?q=01001234567")]
    [InlineData("https://maps.google.com.evil.io/x")]
    [InlineData("https://evil.io/maps")]
    [InlineData("tel:01001234567")]
    [InlineData("javascript:alert(1)")]
    [InlineData("maps.google.com")]
    public void RejectsOtherLinks(string url)
    {
        var ex = Assert.Throws<ApiException>(() => MapsLinkRule.Ensure(url));
        Assert.Equal(ApiErrorCodes.MapsLinkInvalid, ex.Code);
    }

    private static WarshaDbContext CreateContext() =>
        new(new DbContextOptionsBuilder<WarshaDbContext>()
            .UseInMemoryDatabase($"anti-bypass-{Guid.NewGuid():N}")
            .Options);

    private static (Guid OwnerId, Job Job) Seed(WarshaDbContext db, JobStatus status = JobStatus.IN_PROGRESS)
    {
        var ownerId = Guid.NewGuid();
        var customerId = Guid.NewGuid();
        var workshop = new Workshop { OwnerId = ownerId, Name = "Shop" };
        db.Workshops.Add(workshop);
        var booking = new Booking
        {
            CustomerId = customerId, WorkshopId = workshop.Id, ServiceId = Guid.NewGuid(),
            BookingDate = new DateOnly(2026, 12, 10), BookingTime = new TimeOnly(10, 0),
            Status = BookingStatus.CONFIRMED,
        };
        db.Bookings.Add(booking);
        var job = new Job { BookingId = booking.Id, CustomerId = customerId, WorkshopId = workshop.Id, Status = status };
        db.Jobs.Add(job);
        db.SaveChanges();
        return (ownerId, job);
    }

    private sealed class NoCache : ICacheService
    {
        public Task<T?> GetAsync<T>(string key, CancellationToken ct = default) => Task.FromResult<T?>(default);
        public Task SetAsync<T>(string key, T value, TimeSpan? expiration = null, CancellationToken ct = default) => Task.CompletedTask;
        public Task RemoveAsync(string key, CancellationToken ct = default) => Task.CompletedTask;
        public Task RemoveByPrefixAsync(string prefix, CancellationToken ct = default) => Task.CompletedTask;
        public async Task<T?> GetOrSetAsync<T>(string key, Func<Task<T>> factory, TimeSpan? expiration = null, CancellationToken ct = default) => await factory();
        public Task TrackKeyAsync(string setKey, string key, TimeSpan? expiration = null, CancellationToken ct = default) => Task.CompletedTask;
        public Task RemoveTrackedAsync(string setKey, CancellationToken ct = default) => Task.CompletedTask;
        public Task<bool> LockAsync(string key, TimeSpan expiry) => Task.FromResult(true);
        public Task UnlockAsync(string key) => Task.CompletedTask;
    }

    private sealed record CurrentUser(Guid UserId) : ICurrentUserService
    {
        public string Role => "WORKSHOP_OWNER";
        public string Email => "owner@example.com";
    }
}
