using System;
using System.Web;
using System.Web.UI;
using NirmaanX.Web.Helpers;
namespace NirmaanX.Web.Pages.Workspace
{
    public partial class WorkflowDashboard : ProtectedPage
    {
        private bool allowed;
        protected override string[] AllowedRoles { get { return new[]{"School Representative","Verifier","Administrator","Authority Representative","Supporter"}; } }
        protected override void OnInit(EventArgs e)
        {
            if(SessionHelper.IsLoggedIn())ViewStateUserKey=Session.SessionID+":"+SessionHelper.GetUserID();
            base.OnInit(e);
            Response.Cache.SetCacheability(HttpCacheability.NoCache);Response.Cache.SetNoStore();
            foreach(var role in AllowedRoles)if(SessionHelper.IsLoggedIn()&&SessionHelper.HasRole(role)){allowed=true;break;}
        }
        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);if(!allowed)return;
            lblName.Text=Server.HtmlEncode(SessionHelper.GetFullName());
            SchoolPanel.Visible=SessionHelper.HasRole("School Representative");
            VerifierPanel.Visible=SessionHelper.HasRole("Verifier");
            AdminPanel.Visible=SessionHelper.HasRole("Administrator");
            AuthorityPanel.Visible=SessionHelper.HasRole("Authority Representative");
            SupportPanel.Visible=SessionHelper.HasRole("Supporter");
        }
        protected override void Render(HtmlTextWriter writer){if(allowed)base.Render(writer);}
    }
}