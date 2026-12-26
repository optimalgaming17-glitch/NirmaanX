using System;
using System.Collections.Generic;
using System.Linq;
using NirmaanX.Web.DAL;
using NirmaanX.Web.Models;
namespace NirmaanX.Web.BLL
{
    public sealed class DecisionInsightsBLL
    {
        public List<DecisionInsightRow> Read(int actor,string role)
        {
            return new DecisionInsightsDAL().Read(actor,role);
        }
        public static bool Resolved(DecisionInsightRow r)
        {
            return r.Status=="Completed"||r.Status=="Closed"||r.Status=="Rejected"||r.Status=="Withdrawn";
        }
        public static bool Critical(DecisionInsightRow r)
        {
            return !Resolved(r) && r.Status!="Draft" &&
                (r.PriorityLevel=="Critical"||r.Severity=="Critical"||r.Urgency=="Immediate");
        }
        public static string Phase(DecisionInsightRow r)
        {
            switch(r.Status)
            {
                case "Draft": return "Draft";
                case "Submitted": case "UnderReview": case "ClarificationRequested": return "Review";
                case "Verified": case "Prioritized": case "Assigned": return "Ready / assigned";
                case "InProgress": return "In progress";
                case "Completed": case "Closed": return "Completed / closed";
                default: return "Rejected / withdrawn";
            }
        }
        public static string Reason(DecisionInsightRow r)
        {
            var reasons=new List<string>();
            if(r.PriorityLevel=="Critical")reasons.Add("Assessed critical ("+r.PriorityScore+"/100)");
            if(r.Severity=="Critical")reasons.Add("Reported critical severity");
            if(r.Urgency=="Immediate")reasons.Add("Immediate urgency");
            if(r.OverdueActivities>0)reasons.Add(r.OverdueActivities+" overdue activities");
            return reasons.Count==0?"Open requirement":string.Join("; ",reasons);
        }
        public static string NextStep(DecisionInsightRow r,string role)
        {
            if(role=="School Representative")return r.Status=="ClarificationRequested"?"Review requested clarification":"Track status in My Requirements";
            if(role=="Verifier"){
                if(r.Status=="Submitted"||r.Status=="UnderReview")return "Review evidence";
                if(r.Status=="Verified")return "Assess priority";
                if(r.Status=="ClarificationRequested")return "Await clarification";
                return "Monitor priority";
            }
            if(role=="Supporter")return "Review eligible support commitments";
            if(r.OverdueActivities>0)return "Review overdue activity progress";
            if(r.Status=="Verified")return "Review support eligibility";
            if(r.Status=="Prioritized")return "Review mapping and assignment";
            if(r.Status=="Assigned")return "Confirm authority acceptance";
            if(r.Status=="InProgress")return "Review activity progress";
            return "Review status";
        }
        public static IEnumerable<DecisionInsightRow> Attention(IEnumerable<DecisionInsightRow> rows)
        {
            return rows.Where(r=>Critical(r)||r.OverdueActivities>0)
                .OrderByDescending(r=>r.OverdueActivities>0).ThenByDescending(r=>r.PriorityScore??0)
                .ThenByDescending(r=>r.Severity=="Critical").ThenByDescending(r=>r.Urgency=="Immediate")
                .ThenBy(r=>r.SubmittedAt??r.CreatedAt).ThenBy(r=>r.RequirementID);
        }
    }
}
