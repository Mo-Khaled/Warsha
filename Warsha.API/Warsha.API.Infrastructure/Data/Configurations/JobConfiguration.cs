using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class JobConfiguration : IEntityTypeConfiguration<Job>
{
    public void Configure(EntityTypeBuilder<Job> builder)
    {
        builder.ToTable("jobs");
        builder.HasKey(j => j.Id);
        builder.Property(j => j.Status).IsRequired().HasConversion<string>().HasMaxLength(20);
        builder.Property(j => j.FinalPriceEgp).HasColumnType("decimal(18,2)");

        builder.HasIndex(j => j.BookingId).IsUnique();

        builder.HasOne(j => j.Booking)
            .WithOne(b => b.Job)
            .HasForeignKey<Job>(j => j.BookingId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(j => j.Vehicle)
            .WithMany()
            .HasForeignKey(j => j.VehicleId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasOne(j => j.Customer)
            .WithMany()
            .HasForeignKey(j => j.CustomerId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(j => j.Workshop)
            .WithMany(w => w.Jobs)
            .HasForeignKey(j => j.WorkshopId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
