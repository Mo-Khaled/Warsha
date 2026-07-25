using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;
using Warsha.API.API.Controllers;
using Warsha.API.Application.DTOs.AI;
using Warsha.API.Application.DTOs.Subscription;
using Warsha.API.Application.Interfaces;
using Warsha.API.Domain.Entities;
using Warsha.API.Domain.Enums;
using Warsha.API.Infrastructure.Data;

namespace Warsha.API.Tests;

public class AiControllerTests
{
    [Fact]
    public void AiSourceMigrationIsDiscoverable()
    {
        var options = new DbContextOptionsBuilder<WarshaDbContext>()
            .UseNpgsql("Host=localhost;Database=warsha;Username=test;Password=test")
            .Options;
        using var db = new WarshaDbContext(options);

        Assert.Contains(
            "20260725190000_AddAiMessageSources",
            db.Database.GetMigrations());
    }

    [Fact]
    public async Task ConversationReturnsLocalizedVehicleLabelAndPersistedSources()
    {
        await using var db = CreateContext();
        var ownerId = Guid.NewGuid();
        var conversation = SeedConversation(db, ownerId);
        var controller = CreateController(db, ownerId);

        var result = await controller.GetConversation(conversation.Id);

        var dto = Assert.IsType<AiConversationDto>(
            Assert.IsType<OkObjectResult>(result.Result).Value);
        Assert.Equal("BYD Leopard 7 2026", dto.VehicleInfo);
        Assert.Equal("بي واي دي ليوبارد ٧ 2026", dto.VehicleInfoAr);
        var source = Assert.Single(dto.Messages.Single().Sources);
        Assert.Equal("BYD official", source.Title);
        Assert.Equal("https://www.byd.com/example", source.Url);
    }

    [Fact]
    public async Task ConversationCannotBeReadByAnotherCustomer()
    {
        await using var db = CreateContext();
        var conversation = SeedConversation(db, Guid.NewGuid());
        var controller = CreateController(db, Guid.NewGuid());

        await Assert.ThrowsAsync<KeyNotFoundException>(
            () => controller.GetConversation(conversation.Id));
    }

    [Fact]
    public async Task AskPersistsGroundedSourcesWithAssistantMessage()
    {
        await using var db = CreateContext();
        var ownerId = Guid.NewGuid();
        var conversation = SeedConversation(db, ownerId);
        var controller = CreateController(db, ownerId, new GroundedAiService());

        var result = await controller.Ask(new AskAiRequest
        {
            ConversationId = conversation.Id,
            Question = "What do you know about my car?",
            UiLanguage = "en"
        });

        var response = Assert.IsType<AiResponseDto>(
            Assert.IsType<OkObjectResult>(result.Result).Value);
        Assert.Single(response.Sources);
        var persisted = await db.AiMessages
            .Include(message => message.Sources)
            .Where(message =>
                message.ConversationId == conversation.Id
                && message.Role == AiMessageRole.ASSISTANT)
            .OrderByDescending(message => message.CreatedAt)
            .FirstAsync();
        Assert.Equal("https://www.byd.com/specs", persisted.Sources.Single().Url);
    }

    private static WarshaDbContext CreateContext()
    {
        var options = new DbContextOptionsBuilder<WarshaDbContext>()
            .UseInMemoryDatabase($"ai-controller-{Guid.NewGuid():N}")
            .Options;
        return new WarshaDbContext(options);
    }

    private static AiConversation SeedConversation(
        WarshaDbContext db,
        Guid ownerId)
    {
        var brand = new VehicleBrand
        {
            Id = Guid.NewGuid(),
            Name = "BYD",
            NameAr = "بي واي دي"
        };
        var model = new VehicleModel
        {
            Id = Guid.NewGuid(),
            BrandId = brand.Id,
            Brand = brand,
            Name = "Leopard 7",
            NameAr = "ليوبارد ٧"
        };
        var vehicle = new Vehicle
        {
            Id = Guid.NewGuid(),
            OwnerId = ownerId,
            BrandId = brand.Id,
            Brand = brand,
            ModelId = model.Id,
            Model = model,
            Year = 2026,
            Mileage = 100,
            TransmissionTypeId = Guid.NewGuid()
        };
        var conversation = new AiConversation
        {
            Id = Guid.NewGuid(),
            UserId = ownerId,
            VehicleId = vehicle.Id,
            Vehicle = vehicle
        };
        conversation.Messages.Add(new AiMessage
        {
            Id = Guid.NewGuid(),
            ConversationId = conversation.Id,
            Conversation = conversation,
            Role = AiMessageRole.ASSISTANT,
            Message = "Verified answer",
            Sources =
            [
                new AiMessageSource
                {
                    Id = Guid.NewGuid(),
                    Title = "BYD official",
                    Url = "https://www.byd.com/example",
                    SortOrder = 0
                }
            ]
        });

        db.AddRange(brand, model, vehicle, conversation);
        db.SaveChanges();
        db.ChangeTracker.Clear();
        return conversation;
    }

    private static AiController CreateController(
        WarshaDbContext db,
        Guid userId,
        IAiService? aiService = null) =>
        new(
            db,
            new CurrentUser(userId),
            new FeatureGate(),
            aiService ?? new AiService(),
            new Cache(),
            new LocalIntent());

    private sealed record CurrentUser(Guid UserId) : ICurrentUserService
    {
        public string Role => "CUSTOMER";
        public string Email => "customer@example.com";
    }

    private sealed class FeatureGate : IFeatureGateService
    {
        public Task<bool> CanUseAiChatAsync(Guid userId) =>
            Task.FromResult(true);
        public Task<int> GetRemainingAiMessagesAsync(Guid userId) =>
            Task.FromResult(5);
        public Task<bool> CanUploadPhotosAsync(Guid userId) =>
            Task.FromResult(false);
        public Task<bool> HasPriorityListingAsync(Guid userId) =>
            Task.FromResult(false);
        public Task<bool> HasAdvancedAnalyticsAsync(Guid userId) =>
            Task.FromResult(false);
        public Task<bool> CanAddVehicleAsync(Guid userId) =>
            Task.FromResult(true);
        public Task<bool> CanAcceptBookingAsync(Guid userId) =>
            Task.FromResult(true);
        public Task<bool> CanExportDataAsync(Guid userId) =>
            Task.FromResult(false);
        public Task<bool> HasFeaturedBadgeAsync(Guid userId) =>
            Task.FromResult(false);
        public Task<FeatureAccessDto> GetAllFeaturesAsync(Guid userId) =>
            Task.FromResult(new FeatureAccessDto());
    }

    private sealed class AiService : IAiService
    {
        public Task<AiAskResult> AskAsync(
            AiAskContext context,
            CancellationToken ct = default) =>
            Task.FromResult<AiAskResult>(
                new("Answer", null, null, []));
    }

    private sealed class GroundedAiService : IAiService
    {
        public Task<AiAskResult> AskAsync(
            AiAskContext context,
            CancellationToken ct = default) =>
            Task.FromResult(
                new AiAskResult(
                    "Grounded answer",
                    100,
                    0.01m,
                    [new AiSource("BYD specs", "https://www.byd.com/specs")]));
    }

    private sealed class LocalIntent : ILocalIntentService
    {
        public string? DetectCannedReply(string question) => null;
    }

    private sealed class Cache : ICacheService
    {
        public Task<T?> GetAsync<T>(
            string key,
            CancellationToken ct = default) =>
            Task.FromResult<T?>(default);
        public Task SetAsync<T>(
            string key,
            T value,
            TimeSpan? expiration = null,
            CancellationToken ct = default) => Task.CompletedTask;
        public Task RemoveAsync(
            string key,
            CancellationToken ct = default) => Task.CompletedTask;
        public Task RemoveByPrefixAsync(
            string prefix,
            CancellationToken ct = default) => Task.CompletedTask;
        public async Task<T?> GetOrSetAsync<T>(
            string key,
            Func<Task<T>> factory,
            TimeSpan? expiration = null,
            CancellationToken ct = default) => await factory();
        public Task TrackKeyAsync(
            string setKey,
            string key,
            TimeSpan? expiration = null,
            CancellationToken ct = default) => Task.CompletedTask;
        public Task RemoveTrackedAsync(
            string setKey,
            CancellationToken ct = default) => Task.CompletedTask;
        public Task<bool> LockAsync(string key, TimeSpan expiry) =>
            Task.FromResult(true);
        public Task UnlockAsync(string key) => Task.CompletedTask;
    }
}
