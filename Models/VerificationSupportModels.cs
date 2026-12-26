using System;
namespace NirmaanX.Web.Models
{
    public sealed class VerificationRequirementModel
    {
        public int RequirementID { get; set; }
        public string SchoolName { get; set; }
        public string District { get; set; }
        public string CategoryName { get; set; }
        public string Title { get; set; }
        public string Description { get; set; }
        public string Severity { get; set; }
        public string Urgency { get; set; }
        public int BeneficiaryCount { get; set; }
        public string RequirementStatus { get; set; }
        public DateTime SubmittedAt { get; set; }
        public byte[] RowVersion { get; set; }
    }
    public sealed class VerificationEvidenceModel
    {
        public int EvidenceID { get; set; }
        public int RequirementID { get; set; }
        public string FileName { get; set; }
        public string FilePath { get; set; }
        public long FileSizeBytes { get; set; }
        public string Description { get; set; }
    }
    public sealed class VerificationDecisionModel
    {
        public string VerificationStatus { get; set; }
        public string VerifierName { get; set; }
        public string Remarks { get; set; }
        public DateTime VerificationDate { get; set; }
    }
}