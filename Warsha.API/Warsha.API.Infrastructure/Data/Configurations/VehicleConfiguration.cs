using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class VehicleConfiguration : IEntityTypeConfiguration<Vehicle>
{
    public void Configure(EntityTypeBuilder<Vehicle> builder)
    {
        builder.ToTable("vehicles");
        builder.HasKey(v => v.Id);
        builder.Property(v => v.PlateNumber).HasMaxLength(20);
        builder.Property(v => v.ImageUrl).HasMaxLength(500);

        // Plate number is optional, so the unique constraint only applies to
        // vehicles that actually have one (Postgres treats every NULL as
        // distinct, but a filtered index makes that explicit and future-proof).
        builder.HasIndex(v => v.PlateNumber).IsUnique().HasFilter("\"PlateNumber\" IS NOT NULL");

        builder.HasOne(v => v.Owner)
            .WithMany(u => u.Vehicles)
            .HasForeignKey(v => v.OwnerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(v => v.Brand)
            .WithMany()
            .HasForeignKey(v => v.BrandId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(v => v.Model)
            .WithMany()
            .HasForeignKey(v => v.ModelId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(v => v.Color)
            .WithMany()
            .HasForeignKey(v => v.ColorId)
            .OnDelete(DeleteBehavior.SetNull);

        builder.HasOne(v => v.TransmissionType)
            .WithMany()
            .HasForeignKey(v => v.TransmissionTypeId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
