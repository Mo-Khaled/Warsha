using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class WorkshopServiceConfiguration : IEntityTypeConfiguration<WorkshopService>
{
    public void Configure(EntityTypeBuilder<WorkshopService> builder)
    {
        builder.ToTable("workshop_services");
        builder.HasKey(ws => ws.Id);
        builder.HasIndex(ws => new { ws.WorkshopId, ws.ServiceId }).IsUnique();

        builder.HasOne(ws => ws.Workshop)
            .WithMany(w => w.WorkshopServices)
            .HasForeignKey(ws => ws.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(ws => ws.Service)
            .WithMany(s => s.WorkshopServices)
            .HasForeignKey(ws => ws.ServiceId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
