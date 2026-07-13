using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class SubscriptionPlanConfiguration : IEntityTypeConfiguration<SubscriptionPlan>
{
    public void Configure(EntityTypeBuilder<SubscriptionPlan> builder)
    {
        builder.ToTable("subscription_plans");
        builder.HasKey(p => p.Id);
        builder.Property(p => p.Name).IsRequired().HasMaxLength(200);
        builder.Property(p => p.Description).HasMaxLength(1000);
        builder.Property(p => p.Tier).IsRequired().HasConversion<string>().HasMaxLength(20);
        builder.Property(p => p.TargetRole).IsRequired().HasMaxLength(50);
        builder.Property(p => p.MonthlyPriceEgp).HasColumnType("decimal(18,2)");
        builder.Property(p => p.YearlyPriceEgp).HasColumnType("decimal(18,2)");
        builder.Property(p => p.MonthlyPriceUsd).HasColumnType("decimal(18,2)");
        builder.Property(p => p.YearlyPriceUsd).HasColumnType("decimal(18,2)");
        builder.Property(p => p.AppleMonthlyProductId).HasMaxLength(200);
        builder.Property(p => p.AppleYearlyProductId).HasMaxLength(200);
        builder.Property(p => p.GoogleMonthlyProductId).HasMaxLength(200);
        builder.Property(p => p.GoogleYearlyProductId).HasMaxLength(200);
    }
}
