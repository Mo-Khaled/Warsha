using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class ReminderConfiguration : IEntityTypeConfiguration<Reminder>
{
    public void Configure(EntityTypeBuilder<Reminder> builder)
    {
        builder.ToTable("reminders");
        builder.HasKey(r => r.Id);

        builder.HasOne(r => r.Vehicle)
            .WithMany(v => v.Reminders)
            .HasForeignKey(r => r.VehicleId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(r => r.ReminderType)
            .WithMany()
            .HasForeignKey(r => r.ReminderTypeId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
