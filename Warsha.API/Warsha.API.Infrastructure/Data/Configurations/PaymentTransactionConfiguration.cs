using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class PaymentTransactionConfiguration : IEntityTypeConfiguration<PaymentTransaction>
{
    public void Configure(EntityTypeBuilder<PaymentTransaction> builder)
    {
        builder.ToTable("payment_transactions");
        builder.HasKey(t => t.Id);
        builder.Property(t => t.Gateway).IsRequired().HasConversion<string>().HasMaxLength(20);
        builder.Property(t => t.GatewayTransactionId).IsRequired().HasMaxLength(500);
        builder.Property(t => t.GatewayOrderId).HasMaxLength(500);
        builder.Property(t => t.AmountEgp).HasColumnType("decimal(18,2)");
        builder.Property(t => t.AmountUsd).HasColumnType("decimal(18,2)");
        builder.Property(t => t.Currency).IsRequired().HasMaxLength(10);
        builder.Property(t => t.Status).IsRequired().HasConversion<string>().HasMaxLength(20);
        builder.Property(t => t.FailureReason).HasMaxLength(1000);

        builder.HasIndex(t => new { t.Gateway, t.GatewayTransactionId }).IsUnique();
        builder.HasIndex(t => new { t.UserId, t.Status });

        builder.HasOne(t => t.User)
            .WithMany()
            .HasForeignKey(t => t.UserId)
            .OnDelete(DeleteBehavior.Restrict);

        builder.HasOne(t => t.Subscription)
            .WithMany(s => s.Transactions)
            .HasForeignKey(t => t.UserSubscriptionId)
            .OnDelete(DeleteBehavior.Restrict);
    }
}
