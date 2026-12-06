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
        var controller = new JobController(db, new CurrentUser(ownerId));

        var ex = await Assert.ThrowsAsync<ApiException>(
            () => controller.UpdateStatus(job.Id, new UpdateJobStatusRequest { Status = "COMPLETED" }));
        Assert.Equal(ApiErrorCodes.JobPriceRequired, ex.Code);

        await controller.UpdateStatus(job.Id, new UpdateJobStatusRequest { Status = "COMPLETED", FinalPriceEgp = 1250.456m });
        var saved = await db.Jobs.SingleAsync();
        Assert.Equal(JobStatus.COMPLETED, saved.Status);
        Assert.Equal(1250.46m, saved.FinalPriceEgp);
        Assert.NotNull(saved.CompletedAt);
    }

    private static WarshaDbContext CreateContext() =>
        new(new DbContextOptionsBuilder<WarshaDbContext>()
            .UseInMemoryDatabase($"anti-bypass-{Guid.NewGuid():N}")
            .Options);

    private static (Guid OwnerId, Job Job) Seed(WarshaDbContext db)
    {
        var ownerId = Guid.NewGuid();
        var workshop = new Workshop { OwnerId = ownerId, Name = "Shop" };
        db.Workshops.Add(workshop);
        var job = new Job { BookingId = Guid.NewGuid(), CustomerId = Guid.NewGuid(), WorkshopId = workshop.Id, Status = JobStatus.IN_PROGRESS };
        db.Jobs.Add(job);
        db.SaveChanges();
        return (ownerId, job);
    }

    private sealed record CurrentUser(Guid UserId) : ICurrentUserService
    {
        public string Role => "WORKSHOP_OWNER";
        public string Email => "owner@example.com";
    }
}
