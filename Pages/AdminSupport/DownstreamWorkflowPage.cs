using System;
using System.Data;
using System.Globalization;
using System.IO;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using NirmaanX.Web.BLL;
using NirmaanX.Web.Helpers;
using NirmaanX.Web.Models;
namespace NirmaanX.Web.Pages.AdminSupport
{
    public abstract class DownstreamWorkflowPage : ProtectedPage
    {
        private readonly DownstreamWorkflowBLL service=new DownstreamWorkflowBLL();
        protected abstract string Stage {get;}
        private string role;
        private bool authorized;
        private bool suppress;
        private int Actor{get{return SessionHelper.GetUserID();}}
        private int BoundID{get{return ViewState["BoundID"] is int?(int)ViewState["BoundID"]:0;}}
        private byte[] Version{get{return ViewState["Version"] as byte[];}}
        protected override void OnInit(EventArgs e)
        {
            if(SessionHelper.IsLoggedIn())ViewStateUserKey=Session.SessionID+":"+Actor;
            base.OnInit(e);
            Response.Cache.SetCacheability(HttpCacheability.NoCache);Response.Cache.SetNoStore();
            if(!SessionHelper.IsLoggedIn()||Actor<=0)return;
            try
            {
                foreach(string r in AllowedRoles)if(SessionHelper.HasRole(r)&&service.HasRole(Actor,r)){role=r;authorized=true;break;}
                if(!authorized){Response.StatusCode=403;Response.TrySkipIisCustomErrors=true;}
            }
            catch(Exception ex){Response.StatusCode=500;Response.TrySkipIisCustomErrors=true;System.Diagnostics.Trace.TraceError("Workflow access failed: {0}",ex.GetType().Name);}
        }
        private bool Guard(){return authorized&&!suppress&&SessionHelper.IsLoggedIn()&&SessionHelper.HasRole(role)&&Actor>0;}
        protected override void Render(HtmlTextWriter writer){if(authorized&&!suppress)base.Render(writer);}
        private static T Find<T>(Control root,string id) where T:Control
        {
            if(root.ID==id&&root is T)return (T)root;
            foreach(Control child in root.Controls){T found=Find<T>(child,id);if(found!=null)return found;}return null;
        }
        private T Get<T>(string id) where T:Control{return Find<T>(this,id);}
        private string Text(string id){var t=Get<TextBox>(id);return t==null?null:t.Text;}
        private int Number(string id){int n;return int.TryParse(Text(id),NumberStyles.Integer,CultureInfo.InvariantCulture,out n)?n:-1;}
        private DateTime? Date(string id)
        {
            string s=Text(id);if(string.IsNullOrWhiteSpace(s))return null;DateTime date;
            if(!DateTime.TryParseExact(s,"yyyy-MM-dd",CultureInfo.InvariantCulture,DateTimeStyles.None,out date))throw new VerificationValidationException("Enter a valid date.");
            return date;
        }
        private int SelectID(string id){var list=Get<DropDownList>(id);int n;return list!=null&&int.TryParse(list.SelectedValue,out n)?n:0;}
        private string SelectText(string id){var list=Get<DropDownList>(id);return list==null?null:list.SelectedValue;}
        private void Notice(string message,bool ok){var label=Get<Label>("lblMessage");label.Text=Server.HtmlEncode(message);label.Visible=true;label.CssClass=ok?"nx-v-alert nx-v-success":"nx-v-alert nx-v-error";}
        private void Fail(Exception ex)
        {
            if(ex is VerificationValidationException)Notice(ex.Message,false);
            else if(ex is InvalidOperationException)Notice("Action is not allowed for the current record or its status. Refresh and check the workflow.",false);
            else{System.Diagnostics.Trace.TraceError("Workflow action failed: {0}",ex.GetType().Name);Notice("Unable to complete action. Please check inputs and try again.",false);}
        }
        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);if(!Guard())return;
            if(!IsPostBack)try{BindRequirements(0);Refresh();}catch(Exception ex){Fail(ex);}
        }
        private void BindRequirements(int selected)
        {
            var list=Get<DropDownList>("ddlRequirement");list.Items.Clear();list.Items.Add(new ListItem("Select a requirement",""));
            foreach(var x in service.GetRequirements(Actor,role,Stage))list.Items.Add(new ListItem(x.Caption,x.RequirementID.ToString()));
            if(list.Items.FindByValue(selected.ToString())!=null)list.SelectedValue=selected.ToString();
        }
        private void BindGrid(string id,DataTable rows){var grid=Get<GridView>(id);if(grid!=null){grid.DataSource=rows;grid.DataBind();}}
        private void BindOptions(string id,DataTable rows,string label)
        {
            var list=Get<DropDownList>(id);if(list==null)return;list.Items.Clear();list.Items.Add(new ListItem("Select record","0"));
            if(!rows.Columns.Contains("RecordID"))return;
            foreach(DataRow row in rows.Rows)
            {
                string key=Convert.ToString(row["RecordID"],CultureInfo.InvariantCulture);
                string caption=rows.Columns.Contains(label)?Convert.ToString(row[label],CultureInfo.CurrentCulture):"";
                string state=rows.Columns.Contains("IsActive")?((bool)row["IsActive"]?" — Active":" — Inactive"):"";
                list.Items.Add(new ListItem("#"+key+" "+caption+state,key));
            }
        }
        private void Visible(string id,bool show){var b=Get<Button>(id);if(b!=null)b.Visible=show;}
        private void SetActions(string status)
        {
            bool admin=role=="Administrator",authority=role=="Authority Representative",supporter=role=="Supporter";
            bool open= status=="Verified"||status=="Prioritized"||status=="Assigned"||status=="InProgress";
            Visible("btnAssess",role=="Verifier"&&status=="Verified");
            Visible("btnMap",admin&&(status=="Prioritized"||status=="Assigned"||status=="InProgress"));
            Visible("btnToggleMap",admin&&(status=="Prioritized"||status=="Assigned"||status=="InProgress"));
            Visible("btnAssign",admin&&status=="Prioritized");
            Visible("btnAccept",Stage=="Authority"?authority&&status=="Assigned":admin&&open);
            Visible("btnReject",admin&&open);
            Visible("btnStart",Stage=="Authority"?authority&&status=="Assigned":supporter&&open);
            Visible("btnFinish",authority&&status=="InProgress");
            Visible("btnCancel",Stage=="Authority"?admin&&status=="Assigned":Stage=="Support"?open&&(admin||supporter):admin&&status=="InProgress");
            Visible("btnPropose",supporter&&open);Visible("btnFulfill",supporter&&open);
            Visible("btnCreateActivity",(admin||authority)&&status=="InProgress");
            Visible("btnProgress",(admin||authority)&&status=="InProgress");Visible("btnHold",(admin||authority)&&status=="InProgress");Visible("btnResume",(admin||authority)&&status=="InProgress");
            Visible("btnComplete",admin&&status=="InProgress");Visible("btnRecordImpact",(admin||authority)&&status=="Completed");Visible("btnClose",admin&&status=="Completed");
        }
        private void Refresh()
        {
            int id=SelectID("ddlRequirement");var panel=Get<Panel>("pnlWorkflow");var snap=service.GetSnapshot(Actor,role,Stage,id);
            panel.Visible=snap!=null;
            if(snap==null){ViewState["BoundID"]=0;ViewState["Version"]=null;return;}
            ViewState["BoundID"]=id;ViewState["Version"]=snap.Version;
            Get<Label>("lblStatus").Text=Server.HtmlEncode(snap.Status);
            BindGrid("gridRecords",snap.Records);BindGrid("gridSecondary",snap.Secondary);
            if(Stage=="Authority"){BindOptions("ddlRecord",snap.Records,"AssignmentStatus");BindOptions("ddlMapping",snap.Secondary,"AuthorityName");BindOptions("ddlTarget",snap.Targets,"Caption");}
            if(Stage=="Support")BindOptions("ddlRecord",snap.Records,"SupportType");
            if(Stage=="Progress"){BindOptions("ddlRecord",snap.Records,"ActivityTitle");BindOptions("ddlUpdate",snap.Secondary,"ActivityTitle");}
            if(Stage=="Impact")BindOptions("ddlRecord",snap.Secondary,"Caption");
            SetActions(snap.Status);
        }
        protected void RequirementChanged(object sender,EventArgs e){if(!Guard())return;try{Refresh();}catch(Exception ex){Get<Panel>("pnlWorkflow").Visible=false;Fail(ex);}}
        protected void Reload(object sender,EventArgs e){if(!Guard())return;try{BindRequirements(SelectID("ddlRequirement"));Refresh();}catch(Exception ex){Fail(ex);}}
        protected void RunAction(object sender,EventArgs e)
        {
            if(!Guard()||BoundID<=0||BoundID!=SelectID("ddlRequirement"))return;
            try
            {
                var b=sender as Button;if(b==null)return;
                var x=new WorkflowInput{RequirementID=BoundID,Version=Version,RecordID=SelectID("ddlRecord"),MappingID=SelectID("ddlMapping"),
                    TargetID=SelectID("ddlTarget"),Severity=Number("txtSeverity"),Urgency=Number("txtUrgency"),Safety=Number("txtSafety"),
                    Beneficiaries=Number("txtBeneficiaries"),Facility=Number("txtFacility"),Percent=Number("txtPercent"),Title=Text("txtTitle"),
                    Description=Text("txtDescription"),Remarks=Text("txtRemarks"),Type=SelectText("ddlType"),Department=Text("txtDepartment"),
                    Authority=Text("txtAuthority"),Contact=Text("txtContact"),Start=Date("txtStart"),End=Date("txtEnd")};
                var upload=Get<FileUpload>("fileEvidence");
                if(!service.Execute(Actor,role,Stage,b.CommandArgument,x,upload==null?null:upload.PostedFile,Server.MapPath("~/App_Data/ProgressEvidence")))
                {Notice("Record changed or access no longer permitted. Refresh.",false);return;}
                BindRequirements(x.RequirementID);Refresh();Notice("Workflow action saved successfully.",true);
            }
            catch(Exception ex){Fail(ex);}
        }
        protected void DownloadProgress(object sender,EventArgs e)
        {
            if(!Guard()||Stage!="Progress"||BoundID<=0||BoundID!=SelectID("ddlRequirement"))return;
            try
            {
                string path=service.EvidencePath(Actor,role,BoundID,SelectID("ddlUpdate"),Server.MapPath("~/App_Data/ProgressEvidence"));
                if(path==null){Notice("No authorized evidence available.",false);return;}
                Response.Clear();Response.ContentType="application/octet-stream";Response.AddHeader("X-Content-Type-Options","nosniff");
                Response.AddHeader("Content-Disposition","attachment; filename=\""+Path.GetFileName(path)+"\"");Response.TransmitFile(path);
                suppress=true;Context.ApplicationInstance.CompleteRequest();
            }
            catch(Exception ex){Fail(ex);}
        }
    }
}