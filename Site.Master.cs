
using System;
using System.Web.UI;
using NirmaanX.Web.Helpers;

namespace NirmaanX.Web
{
    public partial class SiteMaster : MasterPage
    {
        protected override void OnPreRender(EventArgs e)
        {
            bool loggedIn = SessionHelper.IsLoggedIn();
            WorkspaceMenu.Visible = loggedIn;
            AccountActionLabel.Text = loggedIn ? "Switch account" : "Login";
            SchoolWorkspace.Visible = loggedIn && SessionHelper.HasRole("School Representative");
            VerifierWorkspace.Visible = loggedIn && SessionHelper.HasRole("Verifier");
            AdminWorkspace.Visible = loggedIn && SessionHelper.HasRole("Administrator");
            AuthorityWorkspace.Visible = loggedIn && SessionHelper.HasRole("Authority Representative");
            SupportWorkspace.Visible = loggedIn && SessionHelper.HasRole("Supporter");
            base.OnPreRender(e);
        }

        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                // Future session and navigation logic.
            }
        }
    }
}
