namespace NirmaanX.Web.Pages.AdminSupport
{
    public partial class SupportCommitments : DownstreamWorkflowPage
    {
        protected override string Stage { get { return "Support"; } }
        protected override string[] AllowedRoles { get { return new[]{"Administrator","Supporter"}; } }
    }
}