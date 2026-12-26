using System;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using NirmaanX.Web.BLL;
using NirmaanX.Web.Helpers;
namespace NirmaanX.Web.Pages.AdminSupport
{
    public abstract class VerificationModulePage : ProtectedPage
    {
        protected readonly VerificationSupportBLL Service=new VerificationSupportBLL();
        protected bool Authorized { get; private set; }
        protected bool SuppressPageRender { get; set; }
        protected int Actor { get { return SessionHelper.GetUserID(); } }
        protected override string[] AllowedRoles { get { return new[]{"Verifier"}; } }
        protected override void OnInit(EventArgs e)
        {
            if(SessionHelper.IsLoggedIn())ViewStateUserKey=Session.SessionID+":"+Actor;
            base.OnInit(e);
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            if(!SessionHelper.IsLoggedIn()||!SessionHelper.HasRole("Verifier")||Actor<=0)return;
            try
            {
                Authorized=Service.IsActiveVerifier(Actor);
                if(!Authorized)Deny(403);
            }
            catch(Exception ex){System.Diagnostics.Trace.TraceError("Verification authorization failed: {0}",ex.GetType().Name);Deny(500);}
        }
        protected bool Guard(){return Authorized&&!SuppressPageRender&&SessionHelper.IsLoggedIn()&&SessionHelper.HasRole("Verifier")&&Actor>0;}
        protected void Deny(int status){SuppressPageRender=true;Response.StatusCode=status;Response.TrySkipIisCustomErrors=true;}
        protected override void Render(HtmlTextWriter writer){if(Authorized&&!SuppressPageRender)base.Render(writer);}
        protected void Notice(Label label,string message,bool success)
        {label.Visible=true;label.Text=Server.HtmlEncode(message);label.CssClass=success?"nx-v-alert nx-v-success":"nx-v-alert nx-v-error";}
        protected void Failure(Label label,Exception ex)
        {
            if(ex is VerificationValidationException)Notice(label,ex.Message,false);
            else{System.Diagnostics.Trace.TraceError("Verification operation failed: {0}",ex.GetType().Name);Notice(label,"Unable to complete this operation. Please try again.",false);}
        }
    }
}