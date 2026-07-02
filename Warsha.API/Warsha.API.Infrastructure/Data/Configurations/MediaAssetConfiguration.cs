using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class MediaAssetConfiguration : IEntityTypeConfiguration<MediaAsset>
{
    public void Configure(EntityTypeBuilder<MediaAsset> builder)
    {
        builder.ToTable("media_assets");
        builder.HasKey(a => a.Id);

        builder.Property(a => a.RelatedEntityType).IsRequired().HasMaxLength(64);
        builder.Property(a => a.Purpose).IsRequired().HasMaxLength(64);
        builder.Property(a => a.OriginalFileName).IsRequired().HasMaxLength(255);
        builder.Property(a => a.StorageKey).IsRequired().HasMaxLength(700);
        builder.Property(a => a.ContentType).IsRequired().HasMaxLength(100);
        builder.Property(a => a.AccessToken).IsRequired().HasMaxLength(128);

        builder.HasIndex(a => a.StorageKey).IsUnique();
        builder.HasIndex(a => a.AccessToken).IsUnique();
        builder.HasIndex(a => new { a.OwnerId, a.RelatedEntityType, a.RelatedEntityId });
        builder.HasIndex(a => new { a.VehicleId, a.Purpose, a.IsPrimary });

        builder.HasOne(a => a.Owner)
            .WithMany(u => u.MediaAssets)
            .HasForeignKey(a => a.OwnerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(a => a.Vehicle)
            .WithMany(v => v.MediaAssets)
            .HasForeignKey(a => a.VehicleId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
