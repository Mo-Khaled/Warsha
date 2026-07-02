using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class FavoriteWorkshopConfiguration : IEntityTypeConfiguration<FavoriteWorkshop>
{
    public void Configure(EntityTypeBuilder<FavoriteWorkshop> builder)
    {
        builder.ToTable("favorite_workshops");
        builder.HasKey(f => f.Id);

        builder.HasIndex(f => new { f.CustomerId, f.WorkshopId }).IsUnique();

        builder.HasOne(f => f.Customer)
            .WithMany(u => u.FavoriteWorkshops)
            .HasForeignKey(f => f.CustomerId)
            .OnDelete(DeleteBehavior.Cascade);

        builder.HasOne(f => f.Workshop)
            .WithMany(w => w.FavoritedBy)
            .HasForeignKey(f => f.WorkshopId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
