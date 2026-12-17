using EPR.Calculator.API.Data.DataModels;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Metadata.Builders;

namespace EPR.Calculator.API.Data.TypeConfigurations;

public class CalculatorRunCsvFileMetadataConfiguration : IEntityTypeConfiguration<CalculatorRunCsvFileMetadata>
{
    public void Configure(EntityTypeBuilder<CalculatorRunCsvFileMetadata> builder)
    {
        builder.ToTable("calculator_run_csvfile_metadata");

        builder.Property(p => p.Id)
            .HasColumnName("id")
            .IsRequired();

        builder.Property(p => p.FileName)
            .HasColumnName("filename")
            .HasMaxLength(500)
            .IsRequired();

        builder.Property(p => p.FileType)
            .HasColumnName("file_type")
            .HasMaxLength(50)
            .IsUnicode(false)
            .IsRequired();

        builder.Property(p => p.BlobUri)
            .HasColumnName("blob_uri")
            .HasMaxLength(2000);

        builder.Property(p => p.CalculatorRunId)
            .HasColumnName("calculator_run_id")
            .IsRequired();

        builder.HasIndex(p => new { p.CalculatorRunId, p.FileName })
            .IsUnique();

        // A run has at most one results file (but one billing file per billing run)
        builder.HasIndex(p => p.CalculatorRunId, "IX_calculator_run_csvfile_metadata_calculator_run_id_results")
            .IsUnique()
            .HasFilter("[file_type] = 'Results'");
    }
}
