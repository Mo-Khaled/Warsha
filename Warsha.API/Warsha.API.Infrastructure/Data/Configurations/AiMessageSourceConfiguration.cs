using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;
using Warsha.API.Domain.Entities;

namespace Warsha.API.Infrastructure.Data.Configurations;

public class AiMessageSourceConfiguration : IEntityTypeConfiguration<AiMessageSource>
{
    public void Configure(EntityTypeBuilder<AiMessageSource> builder)
    {
        builder.ToTable("ai_message_sources");
        builder.HasKey(source => source.Id);

        builder.Property(source => source.Title)
            .IsRequired()
            .HasMaxLength(300);
        builder.Property(source => source.Url)
            .IsRequired()
            .HasMaxLength(2048);
        builder.Property(source => source.SortOrder)
            .IsRequired();

        builder.HasIndex(source => new { source.MessageId, source.SortOrder });

        builder.HasOne(source => source.Message)
            .WithMany(message => message.Sources)
            .HasForeignKey(source => source.MessageId)
            .OnDelete(DeleteBehavior.Cascade);
    }
}
