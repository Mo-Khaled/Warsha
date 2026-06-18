using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopWorkingHoursConfiguration : IEntityTypeConfiguration<WorkshopWorkingHours>
{
    public void Configure(EntityTypeBuilder<WorkshopWorkingHours> builder)
    {
        builder.ToTable("workshop_working_hours");
        builder.HasKey(w => w.Id);
        builder.Property(w => w.DayOfWeek).IsRequired();

        builder.HasIndex(w => new { w.WorkshopId, w.DayOfWeek }).IsUnique();

        builder.HasOne(w => w.Workshop)
            .WithMany(ws => ws.WorkingHours)
            .HasForeignKey(w => w.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
