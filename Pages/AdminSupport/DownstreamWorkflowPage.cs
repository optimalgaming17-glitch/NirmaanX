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
            else if(ex is System.Data.SqlClient.SqlException && (((System.Data.SqlClient.SqlException)ex).Number==2601 || ((System.Data.SqlClient.SqlException)ex).Number==2627))Notice("This record already exists. Refresh and choose the existing record.",false);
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
            else if(list.Items.Count==2)list.SelectedIndex=1;
        }
        private void BindGrid(string id,DataTable rows){var grid=Get<GridView>(id);if(grid!=null){grid.DataSource=rows;grid.DataBind();}}
        private void BindOptions(string id,DataTable rows,string label)
        {
            var list=Get<DropDownList>(id);if(list==null)return;string selected=list.SelectedValue;list.Items.Clear();list.Items.Add(new ListItem(id=="ddlRecord"&&Stage=="Impact"?"Whole requirement (optional)":"Select record","0"));
            if(!rows.Columns.Contains("RecordID"))return;
            foreach(DataRow row in rows.Rows)
            {
                string key=Convert.ToString(row["RecordID"],CultureInfo.InvariantCulture);
                string caption=rows.Columns.Contains(label)?Convert.ToString(row[label],CultureInfo.CurrentCulture):"";
                string state=rows.Columns.Contains("IsActive")?((bool)row["IsActive"]?" — Active":" — Inactive"):"";
                list.Items.Add(new ListItem("#"+key+" "+caption+state,key));
            }
            if(!string.IsNullOrEmpty(selected)&&selected!="0"&&list.Items.FindByValue(selected)!=null)list.SelectedValue=selected;
            else if(list.Items.Count==2&&!(Stage=="Impact"&&id=="ddlRecord"))list.SelectedIndex=1;
        }
        private void Visible(string id,bool show){var b=Get<Button>(id);if(b!=null)b.Visible=show;}
        private void PanelVisible(string id,bool show){var panel=Get<Panel>(id);if(panel!=null)panel.Visible=show;}
        private static DataRow SelectedRow(DataTable table,int id)
        {
            if(id<=0||!table.Columns.Contains("RecordID"))return null;
            foreach(DataRow row in table.Rows)if(Convert.ToInt32(row["RecordID"])==id)return row;
            return null;
        }
        private static string State(DataRow row,string name){return row==null||!row.Table.Columns.Contains(name)?"":Convert.ToString(row[name]);}
        private void SetActions(WorkflowSnapshot snap)
        {
            string status=snap.Status;bool admin=role=="Administrator",authority=role=="Authority Representative",supporter=role=="Supporter";
            bool open=status=="Verified"||status=="Prioritized"||status=="Assigned"||status=="InProgress";
            bool working=status=="InProgress",prioritized=status=="Prioritized",assigned=status=="Assigned",completed=status=="Completed";
            var selected=SelectedRow(snap.Records,SelectID("ddlRecord"));
            var mapping=SelectedRow(snap.Secondary,SelectID("ddlMapping"));
            string assignment=State(selected,"AssignmentStatus"),support=State(selected,"CommitmentStatus"),activity=State(selected,"ActivityStatus");
            bool mappingActive=mapping!=null&&mapping.Table.Columns.Contains("IsActive")&&(bool)mapping["IsActive"];
            PanelVisible("pnlPriorityInput",status=="Verified");
            PanelVisible("pnlAdminMapping",admin&&open);PanelVisible("pnlMappingsGrid",admin);
            PanelVisible("pnlAuthorityTarget",admin&&prioritized);PanelVisible("pnlSelectAssignment",!admin||!prioritized);
            PanelVisible("pnlSupportType",supporter&&open);PanelVisible("pnlSupportDescription",supporter&&open);
            PanelVisible("pnlActivityInput",working);PanelVisible("pnlProgressInput",working&&snap.Records.Rows.Count>0);
            PanelVisible("pnlImpactActivity",completed);PanelVisible("pnlImpactBeneficiaries",completed);PanelVisible("pnlImpactDescription",completed);PanelVisible("pnlImpactDate",completed);
            Visible("btnAssess",role=="Verifier"&&status=="Verified");
            Visible("btnMap",admin&&open);Visible("btnToggleMap",admin&&open&&mapping!=null);
            var toggle=Get<Button>("btnToggleMap");if(toggle!=null)toggle.Text=mappingActive?"Deactivate mapping":"Activate mapping";
            Visible("btnAssign",admin&&prioritized&&mappingActive&&SelectID("ddlTarget")>0);
            Visible("btnAccept",Stage=="Authority"?authority&&assigned&&assignment=="Assigned":admin&&open&&support=="Proposed");
            Visible("btnReject",admin&&open&&support=="Proposed");
            Visible("btnStart",Stage=="Authority"?authority&&assigned&&assignment=="Accepted":supporter&&open&&support=="Accepted");
            Visible("btnFinish",authority&&working&&assignment=="InProgress");
            Visible("btnCancel",Stage=="Authority"?admin&&assigned&&(assignment=="Assigned"||assignment=="Accepted"):Stage=="Support"?open&&(admin||supporter)&&(support=="Proposed"||support=="Accepted"||support=="InProgress"):admin&&working&&(activity=="Planned"||activity=="InProgress"||activity=="OnHold"));
            Visible("btnPropose",supporter&&open);Visible("btnFulfill",supporter&&open&&support=="InProgress");
            Visible("btnCreateActivity",(admin||authority)&&working);
            Visible("btnProgress",(admin||authority)&&working&&(activity=="Planned"||activity=="InProgress"));
            Visible("btnHold",(admin||authority)&&working&&activity=="InProgress");Visible("btnResume",(admin||authority)&&working&&activity=="OnHold");
            Visible("btnComplete",admin&&working);Visible("btnRecordImpact",(admin||authority)&&completed);
            Visible("btnClose",admin&&completed&&snap.Records.Rows.Count>0);
            string next;
            switch(Stage)
            {
                case "Priority":next=status=="Verified"?"Enter five scores and save the priority assessment.":"Priority saved. An administrator can assign this requirement from the Authority desk.";break;
                case "Authority":
                    if(admin&&prioritized)next="Choose an active mapping and an authority representative; assign. Create a mapping first if none exists.";
                    else if(admin&&assigned)next="Assigned. Switch to the assigned authority representative to accept it.";
                    else if(authority&&assigned)next=assignment=="Accepted"?"Assignment accepted. Start implementation to unlock Progress.":"Select your assignment and accept it.";
                    else if(authority&&working)next="Implementation started. Open Progress, complete all activities, then return to complete this assignment.";
                    else next="Review assignment records below.";break;
                case "Support":
                    if(admin)next="Select an existing proposal to accept or reject.";
                    else next=support=="Accepted"?"Start accepted support.":support=="InProgress"?"Mark support fulfilled when delivered.":"Propose new support or choose your existing commitment.";break;
                case "Progress":next=assigned?"Start the assignment on the Authority page first.":working?"Create an activity, select it, and record progress from 0 to 100%.":"Review the completed activities and evidence.";break;
                default:next=working?"Complete assignments and activities before marking the requirement completed.":completed?"Record the impact and then an administrator can close the requirement.":"Review the final impact records.";break;
            }
            Get<Label>("lblNext").Text=Server.HtmlEncode(next);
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
            SetActions(snap);
        }
        protected void RequirementChanged(object sender,EventArgs e){if(!Guard())return;try{Refresh();}catch(Exception ex){Get<Panel>("pnlWorkflow").Visible=false;Fail(ex);}}
        protected void RecordChanged(object sender,EventArgs e){if(!Guard())return;try{Refresh();}catch(Exception ex){Fail(ex);}}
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
                    Description=b.CommandArgument=="CreateActivity"?Text("txtActivityDescription"):Text("txtDescription"),Remarks=Text("txtRemarks"),Type=SelectText("ddlType"),Department=Text("txtDepartment"),
                    Authority=Text("txtAuthority"),Contact=Text("txtContact"),Start=Date("txtStart"),End=Date("txtEnd")};
                var upload=Get<FileUpload>("fileEvidence");
                if(!service.Execute(Actor,role,Stage,b.CommandArgument,x,upload==null?null:upload.PostedFile,Server.MapPath("~/App_Data/ProgressEvidence")))
                {Notice("Record changed or access no longer permitted. Refresh.",false);return;}
                try
                {
                    BindRequirements(x.RequirementID);Refresh();
                    Notice("Workflow action saved successfully.",true);
                }
                catch(Exception refreshError)
                {
                    System.Diagnostics.Trace.TraceError("Workflow saved; display refresh failed: {0}",refreshError.GetType().Name);
                    Notice("Action saved. Click Refresh to load the latest record.",true);
                }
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