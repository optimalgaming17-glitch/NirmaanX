using System;
using System.IO;
using System.Web.UI.WebControls;
namespace NirmaanX.Web.Pages.AdminSupport
{
    public partial class VerificationDetails : VerificationModulePage
    {
        private int IDFromUrl { get { int id;return int.TryParse(Request.QueryString["id"],out id)?id:0; } }
        private int BoundID { get { return ViewState["BoundID"] is int?(int)ViewState["BoundID"]:0; } }
        private byte[] Version { get { return ViewState["Version"] as byte[]; } }
        protected void Page_Load(object sender,EventArgs e)
        {
            if(!Guard())return;
            if(IsPostBack)
            {
                if(BoundID<=0||BoundID!=IDFromUrl){Deny(403);return;}
                try{if(Service.GetRequirement(Actor,BoundID)==null)Deny(403);}
                catch(Exception ex){System.Diagnostics.Trace.TraceError("Review access check failed: {0}",ex.GetType().Name);Deny(500);}
                return;
            }
            try{LoadRecord();}catch(Exception ex){panelRecord.Visible=false;Failure(lblMessage,ex);}
        }
        private void LoadRecord()
        {
            int id=IDFromUrl;
            var m=id>0?Service.GetRequirement(Actor,id):null;
            if(m==null){panelRecord.Visible=false;Notice(lblMessage,"Requirement is not eligible or available.",false);return;}
            panelRecord.Visible=true;ViewState["BoundID"]=m.RequirementID;ViewState["Version"]=m.RowVersion;
            lblTitle.Text=Server.HtmlEncode(m.Title);
            lblSchool.Text=Server.HtmlEncode(m.SchoolName+" | "+m.District);
            lblCategory.Text=Server.HtmlEncode(m.CategoryName);
            lblStatus.Text=Server.HtmlEncode(m.RequirementStatus);
            lblSeverity.Text=Server.HtmlEncode(m.Severity);
            lblUrgency.Text=Server.HtmlEncode(m.Urgency);
            lblBeneficiaries.Text=m.BeneficiaryCount.ToString();
            lblDescription.Text=Server.HtmlEncode(m.Description);
            lblSubmitted.Text=m.SubmittedAt.ToString("dd MMM yyyy HH:mm")+" UTC";
            btnStart.Visible=m.RequirementStatus=="Submitted";
            panelDecision.Visible=m.RequirementStatus=="UnderReview";
            gridEvidence.DataSource=Service.GetEvidence(Actor,id);gridEvidence.DataBind();
            gridDecisions.DataSource=Service.GetDecisions(Actor,id);gridDecisions.DataBind();
        }
        protected void ChangeStatus(object sender,EventArgs e)
        {
            if(!Guard()||BoundID!=IDFromUrl)return;
            try
            {
                var button=sender as Button;if(button==null)return;
                string next=button.CommandArgument;
                if(!Service.Transition(Actor,BoundID,Version,next,next=="UnderReview"?null:txtRemarks.Text))
                {Notice(lblMessage,"This requirement has changed or is no longer eligible. Reload before retrying.",false);return;}
                txtRemarks.Text="";LoadRecord();Notice(lblMessage,"Review status saved.",true);
            }
            catch(Exception ex){Failure(lblMessage,ex);}
        }
        protected void DownloadEvidence(object sender,GridViewCommandEventArgs e)
        {
            if(!Guard()||BoundID!=IDFromUrl||e.CommandName!="DownloadEvidence")return;
            try
            {
                int evidence;if(!int.TryParse(Convert.ToString(e.CommandArgument),out evidence))return;
                string path=Service.AuthorizedEvidencePath(Actor,BoundID,evidence,Server.MapPath("~/App_Data/RequirementEvidence"));
                if(path==null){Notice(lblMessage,"Evidence is not available.",false);return;}
                Response.Clear();Response.ContentType="application/octet-stream";Response.AddHeader("X-Content-Type-Options","nosniff");
                Response.AddHeader("Content-Disposition","attachment; filename=\""+Path.GetFileName(path)+"\"");
                Response.TransmitFile(path);SuppressPageRender=true;Context.ApplicationInstance.CompleteRequest();
            }
            catch(Exception ex){Failure(lblMessage,ex);}
        }
    }
}