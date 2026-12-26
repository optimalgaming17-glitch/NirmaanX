
using System;
using System.Diagnostics;
using NirmaanX.Web.BLL;
using NirmaanX.Web.Models;

namespace NirmaanX.Web.Pages.Account
{
    public partial class Login : System.Web.UI.Page
    {
        private readonly AuthBLL authBLL = new AuthBLL();

        protected void Page_Load(object sender, EventArgs e)
        {
            Response.Cache.SetCacheability(
                System.Web.HttpCacheability.NoCache);

            Response.Cache.SetNoStore();

            if (!IsPostBack)
            {
                lblMessage.Visible = false;
            }
        }

        protected void btnLogin_Click(object sender, EventArgs e)
        {
            lblMessage.Visible = false;

            string email = txtEmail.Text.Trim();
            string password = txtPassword.Text;

            // Required field validation
            if (string.IsNullOrWhiteSpace(email) ||
                string.IsNullOrEmpty(password))
            {
                ShowMessage(
                    "Please enter your email and password.",
                    false);

                return;
            }

            try
            {
                string message;

                // Verify credentials using business logic
                UserModel user = authBLL.Authenticate(
                    email,
                    password,
                    out message);

                if (user == null)
                {
                    ShowMessage(message, false);
                    return;
                }

                // Integration-only login handoff: retain AuthBLL credential checks and
                // use the existing session contract. Core team owns release session rotation.
                Session.Clear();
                NirmaanX.Web.Helpers.SessionHelper.SetUserSession(user);
                Response.Redirect(ResolveUrl("~/Pages/Workspace/WorkflowDashboard.aspx"), false);
                Context.ApplicationInstance.CompleteRequest();
                return;
            }
            catch (Exception ex)
            {
                System.Diagnostics.Trace.TraceError(
    "Login verification failed: {0}",
    ex.GetType().Name);

                ShowMessage(
                    "Unable to sign in. Please try again later.",
                    false);
            }
            finally
            {
                txtPassword.Text = string.Empty;
            }
        }

        private void ShowMessage(
            string message,
            bool success)
        {
            lblMessage.Text = Server.HtmlEncode(message);
            lblMessage.Visible = true;

            lblMessage.CssClass = success
                ? "nx-login-message nx-login-success"
                : "nx-login-message";
        }
    }
}
