using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using NirmaanX.Web.BLL;
using NirmaanX.Web.Helpers;
using NirmaanX.Web.Models;

namespace NirmaanX.Web.Pages.Workspace
{
    public partial class DecisionInsights : ProtectedPage
    {
        private static readonly string[] Roles={"Administrator","Verifier","School Representative","Authority Representative","Supporter"};
        private static readonly string[] Phases={"Draft","Review","Ready / assigned","In progress","Completed / closed","Rejected / withdrawn"};
        private static readonly string[] Colors={"#b8c5cc","#d58b22","#32688a","#14766c","#26833c","#8c6571"};
        private bool allowed, loaded, suppress;
        private string role;
        private List<DecisionInsightRow> filtered=new List<DecisionInsightRow>();
        protected override string[] AllowedRoles { get { return Roles; } }
        protected override void OnInit(EventArgs e)
        {
            if(SessionHelper.IsLoggedIn()) ViewStateUserKey=Session.SessionID+":"+SessionHelper.GetUserID();
            base.OnInit(e);
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            role=Roles.FirstOrDefault(x=>SessionHelper.HasRole(x));
            allowed=SessionHelper.IsLoggedIn() && role!=null;
        }
        protected override void OnLoad(EventArgs e)
        {
            base.OnLoad(e);
            if(!allowed)return;
            try
            {
                var rows=new DecisionInsightsBLL().Read(SessionHelper.GetUserID(),role);
                string district=ddlDistrict.SelectedValue, category=ddlCategory.SelectedValue;
                Fill(ddlDistrict,"All districts",rows.Select(x=>x.District),district);
                Fill(ddlCategory,"All categories",rows.Select(x=>x.Category),category);
                int days;
                DateTime? from=int.TryParse(ddlPeriod.SelectedValue,out days)&&(days==30||days==90)
                    ? (DateTime?)DateTime.UtcNow.Date.AddDays(1-days):null;
                filtered=rows.Where(x=>(ddlDistrict.SelectedValue==""||x.District==ddlDistrict.SelectedValue)
                    &&(ddlCategory.SelectedValue==""||x.Category==ddlCategory.SelectedValue)
                    &&(!from.HasValue||(x.SubmittedAt??x.CreatedAt)>=from.Value)).ToList();
                lblScope.Text=E("Scope: "+role+" | Refreshed "+DateTime.UtcNow.ToString("dd MMM yyyy HH:mm",CultureInfo.InvariantCulture)+" UTC | Approved schools only. Filters use submission date (creation date for drafts).");
                loaded=true;
                lblError.Visible=false;
                FilterPanel.Visible=true;
                litReport.Text=Report(filtered);
            }
            catch(Exception ex)
            {
                System.Diagnostics.Trace.TraceError("Decision Insights unavailable: {0}",ex.GetType().Name);
                litReport.Text="";
                FilterPanel.Visible=false;
                lblError.Visible=true;
                lblError.Text="Analytics is temporarily unavailable. Please confirm your role and database connection, then refresh.";
                loaded=false;
            }
        }
        protected void Filter_Click(object sender,EventArgs e) { /* postback loads the current scoped records */ }
        private static void Fill(DropDownList list,string label,IEnumerable<string> values,string chosen)
        {
            list.Items.Clear();
            list.Items.Add(new ListItem(label,""));
            foreach(string v in values.Where(x=>!string.IsNullOrWhiteSpace(x)).Distinct().OrderBy(x=>x))
                list.Items.Add(new ListItem(v,v));
            if(list.Items.FindByValue(chosen)!=null)list.SelectedValue=chosen;
        }
        protected override void Render(HtmlTextWriter writer)
        { if(allowed&&!suppress)base.Render(writer); }
        private static string E(object value){return HttpUtility.HtmlEncode(Convert.ToString(value,CultureInfo.InvariantCulture));}
        private static string N(long value){return value.ToString("N0",CultureInfo.InvariantCulture);}
        private static string I(double value){return value.ToString("0.##",CultureInfo.InvariantCulture);}
        private static string Kpi(string title,string value,string detail)
        {return "<div class=\"kpi\"><span>"+E(title)+"</span><b>"+E(value)+"</b><small>"+E(detail)+"</small></div>";}
        private static string Panel(string title,string subtitle,string body)
        {return "<section class=\"panel\"><h2>"+E(title)+"</h2><p class=\"subtitle\">"+E(subtitle)+"</p>"+body+"</section>";}
        private static int Complete(List<DecisionInsightRow> rows){return rows.Count(x=>x.Status=="Completed"||x.Status=="Closed");}
        private bool Delivery { get { return role=="Administrator"||role=="Authority Representative"; } }
        private bool Support { get { return role=="Administrator"||role=="Supporter"; } }
        private string Report(List<DecisionInsightRow> rows)
        {
            var b=new StringBuilder();
            int total=rows.Count, completed=Complete(rows), attention=rows.Count(DecisionInsightsBLL.Critical);
            int open=rows.Count(x=>x.Status!="Draft"&&!DecisionInsightsBLL.Resolved(x));
            b.Append("<div class=\"summary\">")
                .Append(Kpi("Requirements",N(total),"Visible records matching filters"))
                .Append(Kpi("Schools represented",N(rows.Select(x=>x.SchoolID).Distinct().Count()),"Distinct approved schools"))
                .Append(Kpi("Open requests",N(open),"Awaiting action or delivery"))
                .Append(Kpi("Critical signals",N(attention),"Open critical severity, priority or immediate urgency"))
                .Append(Kpi("Completed / closed",N(completed),"Recorded requirement status"))
                .Append(Kpi("Estimated beneficiaries",N(rows.Sum(x=>(long)x.EstimatedBeneficiaries)),"Sum of estimates; not unique people"));
            if(Delivery)
            {
                long reports=rows.Sum(x=>x.ProgressReports);
                string avg=reports==0?"Not reported":(rows.Sum(x=>(x.Progress??0m)*x.ProgressReports)/reports).ToString("0.#",CultureInfo.InvariantCulture)+"%";
                b.Append(Kpi("Reported activity progress",avg,"Average latest reported activity values"))
                    .Append(Kpi("Overdue activities",N(rows.Sum(x=>x.OverdueActivities)),"Past expected end date, still open"))
                    .Append(Kpi("Reported beneficiaries reached",N(rows.Sum(x=>x.Reached)),"Sum of impact records; not unique people"));
            }
            if(Support)
            {
                b.Append(Kpi("Support commitments",N(rows.Sum(x=>x.Commitments)),role=="Supporter"?"Your recorded commitments":"All recorded commitments"))
                    .Append(Kpi("Fulfilled commitments",N(rows.Sum(x=>x.Fulfilled)),"Recorded as fulfilled"));
            }
            b.Append("</div>");
            if(total==0)b.Append("<p class=\"empty\">No records match this account and filters yet. Add or submit requirements through the normal workspace, or broaden the filters.</p>");
            b.Append("<div class=\"grid\">");
            b.Append(Panel("Requirement lifecycle","Current share by workflow phase; a count accompanies each color.",Donut(rows)));
            b.Append(Panel("Infrastructure by category","Requirements per category, top eight in this selection.",Bars(rows.GroupBy(x=>x.Category).OrderByDescending(g=>g.Count()).ThenBy(g=>g.Key).Take(8).Select(g=>new KeyValuePair<string,int>(g.Key,g.Count())))));
            b.Append(Panel("Submission trend","Submitted requirements in each of the last six UTC calendar months. Drafts are excluded.",Trend(rows)));
            b.Append(Panel("District comparison","Requirements per district, top eight in this selection.",Bars(rows.GroupBy(x=>x.District).OrderByDescending(g=>g.Count()).ThenBy(g=>g.Key).Take(8).Select(g=>new KeyValuePair<string,int>(g.Key,g.Count())))));
            b.Append(Panel("School needs profile","Open requirements by school, top eight. Identifies workload, not a school-quality score.",Bars(rows.Where(x=>x.Status!="Draft"&&!DecisionInsightsBLL.Resolved(x)).GroupBy(x=>new {x.SchoolID,x.School,x.District}).OrderByDescending(g=>g.Count()).ThenBy(g=>g.Key.School).Take(8).Select(g=>new KeyValuePair<string,int>(g.Key.School+" / "+g.Key.District,g.Count())))));
            b.Append(Panel("Reported severity","Counts by the severity recorded on each requirement.",Bars(rows.GroupBy(x=>x.Severity).OrderByDescending(g=>g.Key=="Critical").ThenByDescending(g=>g.Key=="High").ThenByDescending(g=>g.Key=="Medium").Select(g=>new KeyValuePair<string,int>(g.Key,g.Count())))));
            b.Append("</div>");
            b.Append("<section class=\"panel decision\"><h2>Decision desk: what needs attention?</h2><p class=\"subtitle\">Open critical signals and overdue work, ordered by overdue activity, available assessed score, reported critical severity, immediate urgency and waiting time. This is guidance, not an automatic approval or assignment.</p>");
            var risk=DecisionInsightsBLL.Attention(rows).Take(10).ToList();
            if(risk.Count==0)b.Append("<p class=\"empty\">No critical or overdue signals found in this selection.</p>");
            else
            {
                b.Append("<div class=\"table-wrap\"><table><thead><tr><th>Requirement</th><th>School / district</th><th>Current status</th><th>Why it needs attention</th><th>Suggested next action</th></tr></thead><tbody>");
                foreach(var r in risk)
                    b.Append("<tr><td><strong>#").Append(r.RequirementID).Append(" ").Append(E(r.Title)).Append("</strong><br/>").Append(E(r.Category))
                     .Append("</td><td>").Append(E(r.School)).Append("<br/>").Append(E(r.District)).Append("</td><td>").Append(E(r.Status))
                     .Append("</td><td class=\"flag\">").Append(E(DecisionInsightsBLL.Reason(r))).Append("</td><td>").Append("<a href=\"").Append(E(ActionUrl(r))).Append("\">").Append(E(DecisionInsightsBLL.NextStep(r,role))).Append("</a></td></tr>");
                b.Append("</tbody></table></div><p class=\"subtitle\">Showing up to 10 attention items. Use your workflow dashboard to act.</p>");
            }
            b.Append("</section><p class=\"scope\">Decision support uses existing records only. No missing score or progress is filled with invented data. Counts are role-scoped; different accounts can legitimately see different totals. Estimates and recorded impact can overlap across requests.</p>");
            return b.ToString();
        }
        private string ActionUrl(DecisionInsightRow r)
        {
            string path;
            if(role=="School Representative")path="~/Pages/Requirements/RequirementDetails.aspx?id="+r.RequirementID;
            else if(role=="Verifier")path=(r.Status=="Submitted"||r.Status=="UnderReview"||r.Status=="ClarificationRequested")
                ? "~/Pages/AdminSupport/VerificationDetails.aspx?id="+r.RequirementID : "~/Pages/AdminSupport/PriorityAssessment.aspx";
            else if(role=="Supporter")path="~/Pages/AdminSupport/SupportCommitments.aspx";
            else if(r.Status=="InProgress"||r.OverdueActivities>0)path="~/Pages/AdminSupport/ImplementationProgress.aspx";
            else if(r.Status=="Verified")path="~/Pages/AdminSupport/SupportCommitments.aspx";
            else path="~/Pages/AdminSupport/AuthorityAssignments.aspx";
            return ResolveUrl(path);
        }
        private static string Donut(List<DecisionInsightRow> rows)
        {
            int total=rows.Count;
            var counts=Phases.Select(p=>rows.Count(r=>DecisionInsightsBLL.Phase(r)==p)).ToArray();
            var segments=new List<string>();double start=0;
            for(int j=0;j<counts.Length;j++)
            {
                double end=total==0?0:start+100.0*counts[j]/total;
                if(counts[j]>0)segments.Add(Colors[j]+" "+I(start)+"% "+I(Math.Min(100,end))+"%");
                start=end;
            }
            string gradient=total==0?"#edf1f2":"conic-gradient("+string.Join(",",segments.ToArray())+")";
            var b=new StringBuilder("<div class=\"donut-wrap\"><div class=\"donut\" aria-hidden=\"true\" style=\"background:").Append(gradient).Append("\"><div class=\"hole\"><b>").Append(N(total)).Append("</b>requirements</div></div><ul class=\"legend\">");
            for(int j=0;j<counts.Length;j++)b.Append("<li><span><i class=\"dot\" style=\"background:").Append(Colors[j]).Append("\"></i>")
                .Append(E(Phases[j])).Append("</span><strong>").Append(N(counts[j])).Append(" (").Append(total==0?"0":I(100.0*counts[j]/total)).Append("%)</strong></li>");
            return b.Append("</ul></div>").ToString();
        }
        private static string Bars(IEnumerable<KeyValuePair<string,int>> data)
        {
            var list=data.ToList();
            if(list.Count==0)return "<p class=\"empty\">No data in this selection.</p>";
            int max=Math.Max(1,list.Max(x=>x.Value));var b=new StringBuilder("<ul class=\"bar-list\">");
            foreach(var item in list)b.Append("<li><div class=\"bar-label\"><span>").Append(E(item.Key)).Append("</span><strong>").Append(N(item.Value))
                .Append("</strong></div><div class=\"track\" aria-hidden=\"true\"><div class=\"fill\" style=\"width:").Append(I(100.0*item.Value/max)).Append("%\"></div></div></li>");
            return b.Append("</ul>").ToString();
        }
        private static string Trend(List<DecisionInsightRow> rows)
        {
            DateTime current=new DateTime(DateTime.UtcNow.Year,DateTime.UtcNow.Month,1);
            var months=Enumerable.Range(0,6).Select(i=>current.AddMonths(i-5)).ToArray();
            var counts=months.Select(m=>rows.Count(r=>r.SubmittedAt.HasValue&&r.SubmittedAt.Value>=m&&r.SubmittedAt.Value<m.AddMonths(1))).ToArray();
            int max=Math.Max(1,counts.Max());
            var coords=Enumerable.Range(0,6).Select(i=>I(45+i*89)+","+I(125-95.0*counts[i]/max)).ToArray();
            var b=new StringBuilder("<svg class=\"trend\" viewBox=\"0 0 535 165\" role=\"img\" aria-label=\"Submission counts over six months\"><title>Monthly submitted requirements</title>");
            foreach(int y in new[]{30,61,93,125})b.Append("<line x1=\"34\" x2=\"500\" y1=\"").Append(y).Append("\" y2=\"").Append(y).Append("\" stroke=\"#dde5e9\" stroke-dasharray=\"4 4\"/>");
            b.Append("<polyline points=\"").Append(string.Join(" ",coords)).Append("\" fill=\"none\" stroke=\"#14766c\" stroke-width=\"3\" stroke-linejoin=\"round\"/>");
            for(int j=0;j<6;j++)
            {
                int x=45+j*89;double y=125-95.0*counts[j]/max;
                b.Append("<circle cx=\"").Append(x).Append("\" cy=\"").Append(I(y)).Append("\" r=\"4.5\" fill=\"#0D2942\"/><text class=\"value\" text-anchor=\"middle\" x=\"").Append(x).Append("\" y=\"").Append(I(y-9)).Append("\">").Append(counts[j])
                    .Append("</text><text text-anchor=\"middle\" x=\"").Append(x).Append("\" y=\"149\">").Append(E(months[j].ToString("MMM yy",CultureInfo.InvariantCulture))).Append("</text>");
            }
            return b.Append("</svg>").ToString();
        }
        private static string Csv(string value)
        {
            value=value??"";
            if(value.TrimStart().Length>0&&"=+-@\t\r\n".IndexOf(value.TrimStart()[0])>=0)value="'"+value;
            return "\""+value.Replace("\"","\"\"")+"\"";
        }
        private static void CsvRow(StringBuilder b,string group,string name,long count)
        {b.Append(Csv(group)).Append(',').Append(Csv(name)).Append(',').Append(count.ToString(CultureInfo.InvariantCulture)).Append("\r\n");}
        protected void Export_Click(object sender,EventArgs e)
        {
            if(!allowed||!loaded)return;
            var b=new StringBuilder("Group,Metric,Count\r\n");
            CsvRow(b,"Summary","Requirements",filtered.Count);
            CsvRow(b,"Summary","Schools represented",filtered.Select(x=>x.SchoolID).Distinct().Count());
            CsvRow(b,"Summary","Critical open signals",filtered.Count(DecisionInsightsBLL.Critical));
            CsvRow(b,"Summary","Completed / closed",Complete(filtered));
            CsvRow(b,"Summary","Estimated beneficiaries (sum)",filtered.Sum(x=>(long)x.EstimatedBeneficiaries));
            if(Delivery){CsvRow(b,"Delivery","Overdue activities",filtered.Sum(x=>x.OverdueActivities));CsvRow(b,"Delivery","Reported beneficiaries reached (sum)",filtered.Sum(x=>x.Reached));}
            if(Support){CsvRow(b,"Support","Commitments",filtered.Sum(x=>x.Commitments));CsvRow(b,"Support","Fulfilled",filtered.Sum(x=>x.Fulfilled));}
            foreach(var g in filtered.GroupBy(x=>x.Status))CsvRow(b,"Status",g.Key,g.Count());
            foreach(var g in filtered.GroupBy(x=>x.Category))CsvRow(b,"Category",g.Key,g.Count());
            foreach(var g in filtered.GroupBy(x=>x.District))CsvRow(b,"District",g.Key,g.Count());
            DateTime first=new DateTime(DateTime.UtcNow.Year,DateTime.UtcNow.Month,1).AddMonths(-5);
            for(int i=0;i<6;i++){var m=first.AddMonths(i);CsvRow(b,"Monthly submissions",m.ToString("yyyy-MM",CultureInfo.InvariantCulture),filtered.Count(x=>x.SubmittedAt.HasValue&&x.SubmittedAt.Value>=m&&x.SubmittedAt.Value<m.AddMonths(1)));}
            suppress=true;Response.Clear();Response.ContentType="text/csv";Response.ContentEncoding=Encoding.UTF8;
            Response.AddHeader("Content-Disposition","attachment; filename=NirmaanX-insights-"+DateTime.UtcNow.ToString("yyyyMMdd",CultureInfo.InvariantCulture)+".csv");
            Response.Write("\uFEFF"+b.ToString());Context.ApplicationInstance.CompleteRequest();
        }
    }
}
