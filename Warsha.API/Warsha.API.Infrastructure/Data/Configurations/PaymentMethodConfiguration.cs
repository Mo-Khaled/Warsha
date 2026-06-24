using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class PaymentMethodConfiguration : IEntityTypeConfiguration<PaymentMethod>
{
    public void Configure(EntityTypeBuilder<PaymentMethod> builder)
    {
        builder.ToTable("payment_methods");
        builder.HasKey(m => m.Id);
        builder.Property(m => m.Gateway).IsRequired().HasConversion<string>().HasMaxLength(20);
        builder.Property(m => m.GatewayCustomerId).IsRequired().HasMaxLength(500);
        builder.Property(m => m.GatewayPaymentMethodId).HasMaxLength(500);
        builder.Property(m => m.CardLast4).HasMaxLength(4);
        builder.Property(m => m.CardBrand).HasMaxLength(50);

        builder.HasIndex(m => new { m.UserId, m.IsDefault });

        builder.HasOne(m => m.User)
            .WithMany(u => u.PaymentMethods)
            .HasForeignKey(m => m.UserId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
