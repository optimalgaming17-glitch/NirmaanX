using System;
using System.Linq;
namespace NirmaanX.Web.Pages.AdminSupport
{
    public partial class VerificationQueue : VerificationModulePage
    {
        protected void Page_Load(object sender,EventArgs e)
        {
            if(!Guard())return;
            if(!IsPostBack)Refresh();
        }
        protected void ReloadQueue(object sender,EventArgs e){if(Guard())Refresh();}
        private void Refresh()
        {
            try
            {
                var rows=Service.GetQueue(Actor);
                lblSubmitted.Text=rows.Count(x=>x.RequirementStatus=="Submitted").ToString();
                lblReview.Text=rows.Count(x=>x.RequirementStatus=="UnderReview").ToString();
                lblCritical.Text=rows.Count(x=>x.Severity=="Critical").ToString();
                gridQueue.DataSource=rows;gridQueue.DataBind();
            }
            catch(Exception ex){Failure(lblMessage,ex);}
        }
    }
}