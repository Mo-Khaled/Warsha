using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopBrandConfiguration : IEntityTypeConfiguration<WorkshopBrand>
{
    public void Configure(EntityTypeBuilder<WorkshopBrand> builder)
    {
        builder.ToTable("workshop_brands");
        builder.HasKey(wb => wb.Id);
        builder.HasIndex(wb => new { wb.WorkshopId, wb.BrandId }).IsUnique();

        builder.HasOne(wb => wb.Workshop)
            .WithMany(w => w.WorkshopBrands)
            .HasForeignKey(wb => wb.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(wb => wb.Brand)
            .WithMany(b => b.WorkshopBrands)
            .HasForeignKey(wb => wb.BrandId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
