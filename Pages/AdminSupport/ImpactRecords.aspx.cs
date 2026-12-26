namespace NirmaanX.Web.Pages.AdminSupport
{
    public partial class ImpactRecords : DownstreamWorkflowPage
    {
        protected override string Stage { get { return "Impact"; } }
        protected override string[] AllowedRoles { get { return new[]{"Administrator","Authority Representative"}; } }
    }
}