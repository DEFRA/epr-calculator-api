using EPR.Calculator.API.Dtos;
using EPR.Calculator.API.Enums;
using EPR.Calculator.API.Validators;

namespace EPR.Calculator.API.UnitTests.Validators
{
    [TestClass]
    public class ProduceBillingInstructionRequestDtoValidatorTests
    {
        private readonly ProduceBillingInstuctionRequestDtoValidator validator;

        public ProduceBillingInstructionRequestDtoValidatorTests()
        {
            validator = new ProduceBillingInstuctionRequestDtoValidator();
        }

        [TestMethod]
        public void Should_Have_Error_When_OrganisationIds_Is_Empty()
        {
            var model = new ProduceBillingInstuctionRequestDto { OrganisationIds = [], Status = "Accepted" };
            var result = validator.Validate(model);

            Assert.AreEqual("Organisation Id is required.", result.Errors[0].ErrorMessage);
        }

        [TestMethod]
        public void Should_Have_Error_When_Status_Is_Empty()
        {
            var model = new ProduceBillingInstuctionRequestDto { OrganisationIds = [1], Status = string.Empty };
            var result = validator.Validate(model);

            Assert.AreEqual("Status is required.", result.Errors[0].ErrorMessage);
        }

        [TestMethod]
        public void Should_Have_Error_When_Status_Is_Invalid()
        {
            var model = new ProduceBillingInstuctionRequestDto { OrganisationIds = [1], Status = "Test" };
            var result = validator.Validate(model);

            Assert.AreEqual("Invalid status value.", result.Errors[0].ErrorMessage);
        }

        [TestMethod]
        [DataRow("accepted")]
        [DataRow("ACCEPTED")]
        [DataRow("rejected")]
        [DataRow(" Accepted ")]
        [DataRow("Accepted ")]
        [DataRow("0")]
        [DataRow("1")]
        [DataRow("99")]
        [DataRow("Accepted, Rejected")]
        [DataRow("Pending")]
        public void Should_Have_Error_When_Status_Is_Not_An_Exact_Stored_Value(string status)
        {
            var model = new ProduceBillingInstuctionRequestDto { OrganisationIds = [1], Status = status, ReasonForRejection = "Reason" };
            var result = validator.Validate(model);

            Assert.IsFalse(result.IsValid);
            Assert.AreEqual(1, result.Errors.Count);
            Assert.AreEqual("Invalid status value.", result.Errors[0].ErrorMessage);
        }

        [TestMethod]
        public void Should_Be_Valid_When_Status_Is_Accepted()
        {
            var model = new ProduceBillingInstuctionRequestDto { OrganisationIds = [1], Status = "Accepted" };
            var result = validator.Validate(model);

            Assert.IsTrue(result.IsValid);
        }

        [TestMethod]
        public void Should_Be_Valid_When_Status_Is_Rejected_With_Reason()
        {
            var model = new ProduceBillingInstuctionRequestDto { OrganisationIds = [1], Status = "Rejected", ReasonForRejection = "Reason" };
            var result = validator.Validate(model);

            Assert.IsTrue(result.IsValid);
        }

        [TestMethod]
        public void Should_Have_Error_When_ReasonForRejection_Is_Missing_For_Rejected_Status()
        {
            var model = new ProduceBillingInstuctionRequestDto
            {
                OrganisationIds = [1],
                Status = BillingStatus.Rejected.ToString(),
                ReasonForRejection = string.Empty,
            };
            var result = validator.Validate(model);

            Assert.AreEqual("Reason for rejection is required.", result.Errors[0].ErrorMessage);
        }
    }
}
