
using System;
using System.Web.UI;
using System.Web;
using System.Web.Configuration;
using NirmaanX.Web.Helpers;

namespace NirmaanX.Web
{
    public partial class SiteMaster : MasterPage
    {
        protected override void OnPreRender(EventArgs e)
        {
            bool loggedIn = SessionHelper.IsLoggedIn();
            WorkspaceMenu.Visible = loggedIn;
            LogoutButton.Visible = loggedIn;
            AccountActionLabel.Text = loggedIn ? "Switch account" : "Login";
            SchoolWorkspace.Visible = loggedIn && SessionHelper.HasRole("School Representative");
            VerifierWorkspace.Visible = loggedIn && SessionHelper.HasRole("Verifier");
            AdminWorkspace.Visible = loggedIn && SessionHelper.HasRole("Administrator");
            AuthorityWorkspace.Visible = loggedIn && SessionHelper.HasRole("Authority Representative");
            SupportWorkspace.Visible = loggedIn && SessionHelper.HasRole("Supporter");
            base.OnPreRender(e);
        }

        protected void Logout_Click(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            SessionHelper.ClearSession();
            var config = WebConfigurationManager.GetSection("system.web/sessionState") as SessionStateSection;
            string cookieName = config == null ? "ASP.NET_SessionId" : config.CookieName;
            Response.Cookies.Set(new HttpCookie(cookieName, "") { Expires = DateTime.UtcNow.AddDays(-1), Path = "/", HttpOnly = true, Secure = Request.IsSecureConnection });
            Response.Redirect(ResolveUrl("~/Pages/Account/Login.aspx"), false);
            Context.ApplicationInstance.CompleteRequest();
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
