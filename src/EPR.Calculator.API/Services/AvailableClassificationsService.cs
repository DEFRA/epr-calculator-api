using EPR.Calculator.API.Data;
using EPR.Calculator.API.Data.DataModels;
using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Data.Queries;
using EPR.Calculator.API.Data.Utils;
using EPR.Calculator.API.Mappers;

namespace EPR.Calculator.API.Services;

public interface IAvailableClassificationsService
{
    Task<ImmutableHashSet<RunClassification>> GetAvailableClassifications(
        CalculatorRun run,
        CancellationToken cancellationToken = default);
}

public class AvailableClassificationsService(
    ApplicationDBContext context
) : IAvailableClassificationsService
{
    public async Task<ImmutableHashSet<RunClassification>> GetAvailableClassifications(
        CalculatorRun run,
        CancellationToken cancellationToken = default)
    {
        var officialRuns = await context.CalculatorRuns
            .WhereOfficialForYear(run.RelativeYear)
            .Where(r => r.Id != run.Id)
            .Select(CalcRunMapper.ToDto)
            .ToImmutableListAsync(cancellationToken);

        if (officialRuns.Count == 0)
        {
            return
            [
                RunClassification.Initial,
                RunClassification.Test
            ];
        }

        var hasIncompleteOfficialRun = officialRuns.Exists(r => !(r.BillingFile?.IsShared ?? false));
        var hasNewerCompletedRun = officialRuns.Exists(r => r.BillingFile?.SharedAt >= run.CreatedAt);

        if (!hasIncompleteOfficialRun && !hasNewerCompletedRun)
        {
            return
            [
                RunClassification.Recalculation,
                RunClassification.Test
            ];
        }

        return
        [
            RunClassification.Test
        ];
    }
}
