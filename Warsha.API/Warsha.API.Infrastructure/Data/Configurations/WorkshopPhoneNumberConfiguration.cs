using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopPhoneNumberConfiguration : IEntityTypeConfiguration<WorkshopPhoneNumber>
{
    public void Configure(EntityTypeBuilder<WorkshopPhoneNumber> builder)
    {
        builder.ToTable("workshop_phone_numbers");
        builder.HasKey(p => p.Id);
        builder.Property(p => p.Number).IsRequired().HasMaxLength(20);
        builder.Property(p => p.Type).IsRequired().HasConversion<string>().HasMaxLength(20);

        builder.HasOne(p => p.Workshop)
            .WithMany(w => w.PhoneNumbers)
            .HasForeignKey(p => p.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
