using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopApprovalConfiguration : IEntityTypeConfiguration<WorkshopApproval>
{
    public void Configure(EntityTypeBuilder<WorkshopApproval> builder)
    {
        builder.ToTable("workshop_approvals");
        builder.HasKey(a => a.Id);
        builder.Property(a => a.Decision).IsRequired().HasConversion<string>().HasMaxLength(20);
        builder.Property(a => a.Notes).HasMaxLength(1000);

        builder.HasOne(a => a.Workshop)
            .WithMany(w => w.Approvals)
            .HasForeignKey(a => a.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(a => a.Admin)
            .WithMany()
            .HasForeignKey(a => a.AdminId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
