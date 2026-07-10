using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class AnnouncementConfiguration : IEntityTypeConfiguration<Announcement>
{
    public void Configure(EntityTypeBuilder<Announcement> builder)
    {
        builder.ToTable("announcements");
        builder.HasKey(a => a.Id);
        builder.Property(a => a.Type).IsRequired().HasConversion<string>().HasMaxLength(20);
        builder.Property(a => a.Title).IsRequired().HasMaxLength(200);
        builder.Property(a => a.Body).IsRequired().HasMaxLength(1000);
        builder.Property(a => a.WorkshopName).HasMaxLength(200);

        builder.HasOne(a => a.Workshop)
            .WithMany()
            .HasForeignKey(a => a.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasIndex(a => new { a.Type, a.IsActive, a.DisplayOrder });
        builder.HasIndex(a => a.WorkshopId);
    }
}
