using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopPhotoConfiguration : IEntityTypeConfiguration<WorkshopPhoto>
{
    public void Configure(EntityTypeBuilder<WorkshopPhoto> builder)
    {
        builder.ToTable("workshop_photos");
        builder.HasKey(p => p.Id);
        builder.Property(p => p.Url).IsRequired().HasMaxLength(500);

        builder.HasOne(p => p.Workshop)
            .WithMany(w => w.Photos)
            .HasForeignKey(p => p.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
