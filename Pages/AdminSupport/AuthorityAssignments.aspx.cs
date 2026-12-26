namespace NirmaanX.Web.Pages.AdminSupport
{
    public partial class AuthorityAssignments : DownstreamWorkflowPage
    {
        protected override string Stage { get { return "Authority"; } }
        protected override string[] AllowedRoles { get { return new[]{"Administrator","Authority Representative"}; } }
    }
}