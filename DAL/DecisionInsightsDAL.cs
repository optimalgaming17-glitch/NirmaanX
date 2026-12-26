using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using NirmaanX.Web.Models;
namespace NirmaanX.Web.DAL
{
    // Read-only analytics: no persistent writes, schema changes or credentials.
    public sealed class DecisionInsightsDAL
    {
        private const string ActiveRole = @"EXISTS (SELECT 1 FROM dbo.Users u
            JOIN dbo.UserRoles ur ON ur.UserID=u.UserID JOIN dbo.Roles ro ON ro.RoleID=ur.RoleID
            WHERE u.UserID=@Actor AND u.IsActive=1 AND ro.IsActive=1 AND ro.RoleName=@Role)";
        private static string Scope(string role)
        {
            switch(role)
            {
                case "School Representative":
                    return @"EXISTS (SELECT 1 FROM dbo.SchoolMembers sm WHERE sm.SchoolID=r.SchoolID
                        AND sm.UserID=@Actor AND sm.IsActive=1)";
                case "Verifier":
                    return "r.RequirementStatus IN (N'Submitted',N'UnderReview',N'ClarificationRequested',N'Verified',N'Rejected',N'Prioritized')";
                case "Administrator":
                case "Supporter":
                    return "r.RequirementStatus IN (N'Verified',N'Prioritized',N'Assigned',N'InProgress',N'Completed',N'Closed')";
                case "Authority Representative":
                    return @"r.RequirementStatus IN (N'Prioritized',N'Assigned',N'InProgress',N'Completed',N'Closed')
                        AND EXISTS(SELECT 1 FROM dbo.RequirementAssignments a WHERE a.RequirementID=r.RequirementID
                        AND a.AssignedToUserID=@Actor AND a.AssignmentStatus<>N'Cancelled')";
                default: throw new UnauthorizedAccessException();
            }
        }
        public List<DecisionInsightRow> Read(int actor, string role)
        {
            if(actor<=0) throw new UnauthorizedAccessException();
            var rows=new List<DecisionInsightRow>();
            var scope=Scope(role);
            using(var c=DatabaseHelper.GetConnection())
            using(var cmd=new SqlCommand(@"IF NOT "+ActiveRole+@" THROW 50001, 'Analytics access denied.', 1;
                SELECT r.RequirementID,r.SchoolID,r.CategoryID,r.Title,s.SchoolName,s.District,cat.CategoryName,
                    r.RequirementStatus,r.Severity,r.Urgency,r.BeneficiaryCount,r.CreatedAt,r.SubmittedAt,
                    pa.TotalScore,pa.PriorityLevel,pr.AverageProgress,pr.ReportCount,pr.Overdue,
                    imp.Reached,sc.Commitments,sc.Fulfilled
                FROM dbo.Requirements r JOIN dbo.Schools s ON s.SchoolID=r.SchoolID
                JOIN dbo.RequirementCategories cat ON cat.CategoryID=r.CategoryID
                OUTER APPLY (SELECT TOP(1) p.TotalScore,p.PriorityLevel FROM dbo.PriorityAssessments p
                    WHERE p.RequirementID=r.RequirementID AND @Role IN (N'Administrator',N'Verifier')
                    ORDER BY p.PriorityAssessmentID DESC) pa
                OUTER APPLY (SELECT AVG(CONVERT(decimal(10,2),up.ProgressPercentage)) AS AverageProgress,
                    COUNT_BIG(up.ProgressPercentage) AS ReportCount,
                    COALESCE(SUM(CONVERT(bigint,CASE WHEN a.ExpectedEndDate<CONVERT(date,SYSUTCDATETIME())
                      AND a.ActivityStatus NOT IN(N'Completed',N'Cancelled') THEN 1 ELSE 0 END)),0) AS Overdue
                    FROM dbo.Activities a
                    OUTER APPLY (SELECT TOP(1) p.ProgressPercentage FROM dbo.ProgressUpdates p
                        WHERE p.ActivityID=a.ActivityID ORDER BY p.ProgressUpdateID DESC) up
                    WHERE a.RequirementID=r.RequirementID AND a.ActivityStatus<>N'Cancelled'
                    AND (@Role=N'Administrator' OR (@Role=N'Authority Representative' AND a.AssignedTo=@Actor))) pr
                OUTER APPLY (SELECT COALESCE(SUM(CONVERT(bigint,i.BeneficiariesReached)),0) AS Reached
                    FROM dbo.ImpactRecords i WHERE i.RequirementID=r.RequirementID
                    AND @Role IN(N'Administrator',N'Authority Representative')) imp
                OUTER APPLY (SELECT COUNT_BIG(*) AS Commitments,
                    COALESCE(SUM(CONVERT(bigint,CASE WHEN sc.CommitmentStatus=N'Fulfilled' THEN 1 ELSE 0 END)),0) AS Fulfilled
                    FROM dbo.SupportCommitments sc WHERE sc.RequirementID=r.RequirementID
                    AND (@Role=N'Administrator' OR (@Role=N'Supporter' AND sc.SupporterUserID=@Actor))) sc
                WHERE s.VerificationStatus=N'Approved' AND "+ActiveRole+" AND "+scope+" ORDER BY r.RequirementID;",c))
            {
                cmd.Parameters.Add("@Actor",SqlDbType.Int).Value=actor;
                cmd.Parameters.Add("@Role",SqlDbType.NVarChar,50).Value=role;
                c.Open();
                using(var d=cmd.ExecuteReader())while(d.Read())rows.Add(new DecisionInsightRow{
                    RequirementID=(int)d["RequirementID"],SchoolID=(int)d["SchoolID"],CategoryID=(int)d["CategoryID"],
                    Title=(string)d["Title"],School=(string)d["SchoolName"],District=(string)d["District"],Category=(string)d["CategoryName"],
                    Status=(string)d["RequirementStatus"],Severity=(string)d["Severity"],Urgency=(string)d["Urgency"],
                    EstimatedBeneficiaries=(int)d["BeneficiaryCount"],CreatedAt=(DateTime)d["CreatedAt"],
                    SubmittedAt=d["SubmittedAt"]==DBNull.Value?(DateTime?)null:(DateTime)d["SubmittedAt"],
                    PriorityScore=d["TotalScore"]==DBNull.Value?(int?)null:(int)d["TotalScore"],
                    PriorityLevel=d["PriorityLevel"]==DBNull.Value?null:(string)d["PriorityLevel"],
                    Progress=d["AverageProgress"]==DBNull.Value?(decimal?)null:Convert.ToDecimal(d["AverageProgress"]),
                    ProgressReports=Convert.ToInt64(d["ReportCount"]),OverdueActivities=Convert.ToInt64(d["Overdue"]),
                    Reached=Convert.ToInt64(d["Reached"]),Commitments=Convert.ToInt64(d["Commitments"]),Fulfilled=Convert.ToInt64(d["Fulfilled"])
                });
            }
            return rows;
        }
    }
}
