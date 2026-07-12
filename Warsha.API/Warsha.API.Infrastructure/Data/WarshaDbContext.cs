using Microsoft.EntityFrameworkCore;
using Warsha.API.Domain.Entities;
using Warsha.API.Infrastructure.Data.Seed;

namespace Warsha.API.Infrastructure.Data;

public class WarshaDbContext : DbContext
{
    private Guid _currentUserId;

    public WarshaDbContext(DbContextOptions<WarshaDbContext> options) : base(options) { }

    public void SetCurrentUser(Guid userId) => _currentUserId = userId;

    public DbSet<Role> Roles => Set<Role>();
    public DbSet<Language> Languages => Set<Language>();
    public DbSet<User> Users => Set<User>();
    public DbSet<UserPreference> UserPreferences => Set<UserPreference>();
    public DbSet<UserSession> UserSessions => Set<UserSession>();
    public DbSet<AuditLog> AuditLogs => Set<AuditLog>();

    public DbSet<VehicleBrand> VehicleBrands => Set<VehicleBrand>();
    public DbSet<VehicleModel> VehicleModels => Set<VehicleModel>();
    public DbSet<TransmissionType> TransmissionTypes => Set<TransmissionType>();
    public DbSet<VehicleColor> VehicleColors => Set<VehicleColor>();
    public DbSet<ServiceCategory> ServiceCategories => Set<ServiceCategory>();
    public DbSet<Service> Services => Set<Service>();
    public DbSet<ReminderType> ReminderTypes => Set<ReminderType>();

    public DbSet<Vehicle> Vehicles => Set<Vehicle>();
    public DbSet<VehiclePhoto> VehiclePhotos => Set<VehiclePhoto>();
    public DbSet<MediaAsset> MediaAssets => Set<MediaAsset>();
    public DbSet<FavoriteWorkshop> FavoriteWorkshops => Set<FavoriteWorkshop>();

    public DbSet<Workshop> Workshops => Set<Workshop>();
    public DbSet<WorkshopPhoto> WorkshopPhotos => Set<WorkshopPhoto>();
    public DbSet<WorkshopService> WorkshopServices => Set<WorkshopService>();
    public DbSet<WorkshopBrand> WorkshopBrands => Set<WorkshopBrand>();
    public DbSet<WorkshopPendingUpdate> WorkshopPendingUpdates => Set<WorkshopPendingUpdate>();
    public DbSet<WorkshopApproval> WorkshopApprovals => Set<WorkshopApproval>();
    public DbSet<WorkshopWorkingHours> WorkshopWorkingHours => Set<WorkshopWorkingHours>();
    public DbSet<WorkshopPhoneNumber> WorkshopPhoneNumbers => Set<WorkshopPhoneNumber>();
    public DbSet<WorkshopBranch> WorkshopBranches => Set<WorkshopBranch>();

    public DbSet<Booking> Bookings => Set<Booking>();

    public DbSet<Job> Jobs => Set<Job>();
    public DbSet<JobNote> JobNotes => Set<JobNote>();
    public DbSet<JobPhoto> JobPhotos => Set<JobPhoto>();

    public DbSet<Review> Reviews => Set<Review>();
    public DbSet<ReviewReply> ReviewReplies => Set<ReviewReply>();

    public DbSet<Notification> Notifications => Set<Notification>();
    public DbSet<Reminder> Reminders => Set<Reminder>();

    public DbSet<AiConversation> AiConversations => Set<AiConversation>();
    public DbSet<AiMessage> AiMessages => Set<AiMessage>();

    public DbSet<EmailOtp> EmailOtps => Set<EmailOtp>();

    public DbSet<SubscriptionPlan> SubscriptionPlans => Set<SubscriptionPlan>();
    public DbSet<UserSubscription> UserSubscriptions => Set<UserSubscription>();
    public DbSet<PaymentTransaction> PaymentTransactions => Set<PaymentTransaction>();
    public DbSet<PaymentMethod> PaymentMethods => Set<PaymentMethod>();

    public DbSet<SupportTicket> SupportTickets => Set<SupportTicket>();
    public DbSet<Announcement> Announcements => Set<Announcement>();
    public DbSet<PlatformSetting> PlatformSettings => Set<PlatformSetting>();

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        base.OnModelCreating(modelBuilder);
        modelBuilder.ApplyConfigurationsFromAssembly(typeof(WarshaDbContext).Assembly);
        SeedData.SeedReferenceData(modelBuilder);

        modelBuilder.Entity<Vehicle>()
            .HasQueryFilter(v => _currentUserId == Guid.Empty || v.OwnerId == _currentUserId);

        modelBuilder.Entity<FavoriteWorkshop>()
            .HasQueryFilter(f => _currentUserId == Guid.Empty || f.CustomerId == _currentUserId);

        modelBuilder.Entity<Notification>()
            .HasQueryFilter(n => _currentUserId == Guid.Empty || n.UserId == _currentUserId);

        modelBuilder.Entity<AiConversation>()
            .HasQueryFilter(c => _currentUserId == Guid.Empty || c.UserId == _currentUserId);

        modelBuilder.Entity<UserSession>()
            .HasQueryFilter(s => _currentUserId == Guid.Empty || s.UserId == _currentUserId);

        modelBuilder.Entity<EmailOtp>()
            .HasQueryFilter(o => _currentUserId == Guid.Empty || o.UserId == _currentUserId);

        modelBuilder.Entity<UserSubscription>()
            .HasQueryFilter(s => _currentUserId == Guid.Empty || s.UserId == _currentUserId);

        modelBuilder.Entity<PaymentMethod>()
            .HasQueryFilter(pm => _currentUserId == Guid.Empty || pm.UserId == _currentUserId);
    }

    public override Task<int> SaveChangesAsync(CancellationToken cancellationToken = default)
    {
        foreach (var entry in ChangeTracker.Entries<Domain.Common.BaseEntity>())
        {
            switch (entry.State)
            {
                case EntityState.Added:
                    entry.Entity.Id = entry.Entity.Id == Guid.Empty ? Guid.NewGuid() : entry.Entity.Id;
                    entry.Entity.CreatedAt = DateTime.UtcNow;
                    entry.Entity.UpdatedAt = DateTime.UtcNow;
                    break;
                case EntityState.Modified:
                    entry.Entity.UpdatedAt = DateTime.UtcNow;
                    break;
            }
        }

        return base.SaveChangesAsync(cancellationToken);
    }
}
