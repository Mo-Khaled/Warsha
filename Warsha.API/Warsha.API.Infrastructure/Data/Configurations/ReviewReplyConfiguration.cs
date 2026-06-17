using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class ReviewReplyConfiguration : IEntityTypeConfiguration<ReviewReply>
{
    public void Configure(EntityTypeBuilder<ReviewReply> builder)
    {
        builder.ToTable("review_replies");
        builder.HasKey(r => r.Id);
        builder.Property(r => r.Content).IsRequired().HasMaxLength(2000);

        builder.HasIndex(r => r.ReviewId).IsUnique();

        builder.HasOne(r => r.Review)
            .WithOne(rev => rev.Reply)
            .HasForeignKey<ReviewReply>(r => r.ReviewId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
