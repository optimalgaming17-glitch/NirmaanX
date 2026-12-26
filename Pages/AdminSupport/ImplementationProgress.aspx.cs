namespace NirmaanX.Web.Pages.AdminSupport
{
    public partial class ImplementationProgress : DownstreamWorkflowPage
    {
        protected override string Stage { get { return "Progress"; } }
        protected override string[] AllowedRoles { get { return new[]{"Administrator","Authority Representative"}; } }
    }
}