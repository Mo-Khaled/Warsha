using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopPendingUpdateConfiguration : IEntityTypeConfiguration<WorkshopPendingUpdate>
{
    public void Configure(EntityTypeBuilder<WorkshopPendingUpdate> builder)
    {
        builder.ToTable("workshop_pending_updates");
        builder.HasKey(p => p.Id);
        builder.Property(p => p.FieldName).IsRequired().HasMaxLength(100);
        builder.Property(p => p.OldValue).HasMaxLength(1000);
        builder.Property(p => p.NewValue).HasMaxLength(1000);
        builder.Property(p => p.Status).IsRequired().HasConversion<string>().HasMaxLength(20);

        builder.HasOne(p => p.Workshop)
            .WithMany(w => w.PendingUpdates)
            .HasForeignKey(p => p.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
