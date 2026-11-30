namespace EPR.Calculator.API.Dtos;

public record CalculatorRunsPageDto
{
    public required List<CalculatorRunDto> Records { get; init; }
    public required int TotalRecords { get; init; }
    public required int PageNumber { get; init; }
    public required int PageSize { get; init; }
}
