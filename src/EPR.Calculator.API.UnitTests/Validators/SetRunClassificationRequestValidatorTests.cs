using EPR.Calculator.API.Data.DataTypes;
using EPR.Calculator.API.Dtos;
using EPR.Calculator.API.Validators;

namespace EPR.Calculator.API.UnitTests.Validators;

[TestClass]
public class SetRunClassificationRequestValidatorTests
{
    private readonly SetRunClassificationRequestValidator validator = new();

    [TestMethod]
    [DataRow(RunClassification.None)]
    [DataRow(RunClassification.Test)]
    [DataRow(RunClassification.Initial)]
    [DataRow(RunClassification.Recalculation)]
    [DataRow(RunClassification.Deleted)]
    public void Validate_ReturnsValid_ForKnownClassification(RunClassification classification)
    {
        var result = validator.Validate(new SetRunClassificationRequest { RunId = 1, Classification = classification });

        result.IsValid.ShouldBeTrue();
    }

    [TestMethod]
    [DataRow(RunClassification.Unknown)]
    [DataRow((RunClassification)999)]
    public void Validate_ReturnsInvalid_ForUnknownClassification(RunClassification classification)
    {
        var result = validator.Validate(new SetRunClassificationRequest { RunId = 1, Classification = classification });

        result.IsValid.ShouldBeFalse();
    }
}
