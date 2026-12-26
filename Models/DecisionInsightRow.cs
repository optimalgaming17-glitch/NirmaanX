using System;
namespace NirmaanX.Web.Models
{
    public sealed class DecisionInsightRow
    {
        public int RequirementID { get; set; }
        public int CategoryID { get; set; }
        public string Title { get; set; }
        public string School { get; set; }
        public string District { get; set; }
        public string Category { get; set; }
        public string Status { get; set; }
        public string Severity { get; set; }
        public string Urgency { get; set; }
        public int EstimatedBeneficiaries { get; set; }
        public DateTime CreatedAt { get; set; }
        public DateTime? SubmittedAt { get; set; }
        public int? PriorityScore { get; set; }
        public string PriorityLevel { get; set; }
        public decimal? Progress { get; set; }
        public long ProgressReports { get; set; }
        public long OverdueActivities { get; set; }
        public long Reached { get; set; }
        public long Commitments { get; set; }
        public long Fulfilled { get; set; }
        public int SchoolID { get; set; }
    }
}
