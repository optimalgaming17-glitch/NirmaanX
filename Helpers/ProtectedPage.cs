
using System;
using System.Web;
using System.Web.UI;

namespace NirmaanX.Web.Helpers
{
    public abstract class ProtectedPage : Page
    {
        // Each dashboard must define its permitted roles.
        protected abstract string[] AllowedRoles { get; }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            // Check login session
            if (!SessionHelper.IsLoggedIn())
            {
                Response.Redirect(
                    ResolveUrl("~/Pages/Account/Login.aspx"),
                    false);

                Context.ApplicationInstance.CompleteRequest();
                return;
            }

            // Check permitted roles
            string[] roles = AllowedRoles;

            bool authorized = false;

            if (roles != null)
            {
                foreach (string role in roles)
                {
                    if (SessionHelper.HasRole(role))
                    {
                        authorized = true;
                        break;
                    }
                }
            }

            // Reject unauthorized users
            if (!authorized)
            {
                Response.Clear();
                Response.StatusCode = 403;
                Response.TrySkipIisCustomErrors = true;
                Response.ContentType = "text/html";

                Response.Write(
                    "<h2>403 - Access Denied</h2>" +
                    "<p>You are not authorized to access this page.</p>");

                Context.ApplicationInstance.CompleteRequest();
            }
        }
    }
}
