namespace NirmaanX.Web.Pages.AdminSupport
{
    public partial class PriorityAssessment : DownstreamWorkflowPage
    {
        protected override string Stage { get { return "Priority"; } }
        protected override string[] AllowedRoles { get { return new[]{"Verifier"}; } }
    }
}