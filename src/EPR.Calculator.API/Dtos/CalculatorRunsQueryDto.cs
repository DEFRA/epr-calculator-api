using System.ComponentModel.DataAnnotations;
using EPR.Calculator.API.Data.DataTypes;

namespace EPR.Calculator.API.Dtos;

public record CalculatorRunsQueryDto
{
    public const int MaxPageSize = 100;

    public RelativeYear? RelativeYear { get; init; }

    public string? RunName { get; init; }

    public bool IncludeDeleted { get; init; }

    [Range(1, int.MaxValue / MaxPageSize)]
    public int PageNumber { get; init; } = 1;

    [Range(1, MaxPageSize)]
    public int PageSize { get; init; } = 10;

    public CalculatorRunsSort Sort { get; init; } = CalculatorRunsSort.Newest;
}

public enum CalculatorRunsSort
{
    Newest,
    Oldest
}
