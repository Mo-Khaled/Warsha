using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class ReminderTypeConfiguration : IEntityTypeConfiguration<ReminderType>
{
    public void Configure(EntityTypeBuilder<ReminderType> builder)
    {
        builder.ToTable("reminder_types");
        builder.HasKey(r => r.Id);
        builder.Property(r => r.Name).IsRequired().HasMaxLength(100);
        builder.HasIndex(r => r.Name).IsUnique();
    }
}
