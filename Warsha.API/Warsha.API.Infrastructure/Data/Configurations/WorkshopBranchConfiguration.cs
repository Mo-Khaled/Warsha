using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopBranchConfiguration : IEntityTypeConfiguration<WorkshopBranch>
{
    public void Configure(EntityTypeBuilder<WorkshopBranch> builder)
    {
        builder.ToTable("workshop_branches");
        builder.HasKey(b => b.Id);
        builder.Property(b => b.Name).IsRequired().HasMaxLength(200);
        builder.Property(b => b.City).HasMaxLength(100);
        builder.Property(b => b.Street).HasMaxLength(200);
        builder.Property(b => b.PostalCode).HasMaxLength(20);
        builder.Property(b => b.Landmark).HasMaxLength(200);
        builder.Property(b => b.MapsUrl).HasMaxLength(500);
        builder.Property(b => b.PhoneNumber).HasMaxLength(20);

        builder.HasOne(b => b.Workshop)
            .WithMany(w => w.Branches)
            .HasForeignKey(b => b.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
