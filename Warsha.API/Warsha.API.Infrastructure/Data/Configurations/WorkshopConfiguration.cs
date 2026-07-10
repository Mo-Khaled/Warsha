using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopConfiguration : IEntityTypeConfiguration<Workshop>
{
    public void Configure(EntityTypeBuilder<Workshop> builder)
    {
        builder.ToTable("workshops");
        builder.HasKey(w => w.Id);
        builder.Property(w => w.Name).IsRequired().HasMaxLength(200);
        builder.Property(w => w.Description).HasMaxLength(1000);
        builder.Property(w => w.City).HasMaxLength(100);
        builder.Property(w => w.Street).HasMaxLength(200);
        builder.Property(w => w.PostalCode).HasMaxLength(20);
        builder.Property(w => w.Landmark).HasMaxLength(200);
        builder.Property(w => w.MapsUrl).HasMaxLength(500);
        builder.Property(w => w.ApprovalStatus).IsRequired().HasConversion<string>().HasMaxLength(20);

        builder.HasIndex(w => w.OwnerId).IsUnique();

        builder.HasOne(w => w.Owner)
            .WithOne(u => u.Workshop)
            .HasForeignKey<Workshop>(w => w.OwnerId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
