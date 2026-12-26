using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using NirmaanX.Web.Models;

namespace NirmaanX.Web.DAL
{
    public sealed class VerificationSupportDAL
    {
        // Approved verifier policy: active Verifiers may review submitted requests of approved schools.
        private const string VerifierAccess = @"EXISTS (SELECT 1 FROM dbo.Users actorUser
            INNER JOIN dbo.UserRoles actorRole ON actorRole.UserID=actorUser.UserID
            INNER JOIN dbo.Roles roleDef ON roleDef.RoleID=actorRole.RoleID
            WHERE actorUser.UserID=@Actor AND actorUser.IsActive=1 AND roleDef.IsActive=1 AND roleDef.RoleName=N'Verifier')";
        private const string ReviewStates = "r.RequirementStatus IN (N'Submitted',N'UnderReview')";
        private const string ReadStates = "r.RequirementStatus IN (N'Submitted',N'UnderReview',N'Verified',N'Rejected',N'ClarificationRequested')";
        private const string SelectRequirement = @"SELECT r.RequirementID,s.SchoolName,s.District,c.CategoryName,r.Title,r.Description,
            r.Severity,r.Urgency,r.BeneficiaryCount,r.RequirementStatus,r.SubmittedAt,r.RowVersion
            FROM dbo.Requirements r INNER JOIN dbo.Schools s ON s.SchoolID=r.SchoolID
            INNER JOIN dbo.RequirementCategories c ON c.CategoryID=r.CategoryID
            WHERE s.VerificationStatus=N'Approved' AND ";
        private static SqlCommand Command(SqlConnection con,string sql,int actor,SqlTransaction tx=null)
        {
            var cmd=new SqlCommand(sql,con,tx);
            cmd.Parameters.Add("@Actor",SqlDbType.Int).Value=actor;
            return cmd;
        }
        private static void Int(SqlCommand c,string key,int value){c.Parameters.Add(key,SqlDbType.Int).Value=value;}
        private static void Text(SqlCommand c,string key,int size,string value){c.Parameters.Add(key,SqlDbType.NVarChar,size).Value=(object)value??DBNull.Value;}
        private static string Optional(SqlDataReader r,string name){return r[name]==DBNull.Value?null:(string)r[name];}
        private static VerificationRequirementModel Map(SqlDataReader r)
        {
            return new VerificationRequirementModel{RequirementID=(int)r["RequirementID"],SchoolName=(string)r["SchoolName"],District=(string)r["District"],
                CategoryName=(string)r["CategoryName"],Title=(string)r["Title"],Description=(string)r["Description"],Severity=(string)r["Severity"],
                Urgency=(string)r["Urgency"],BeneficiaryCount=(int)r["BeneficiaryCount"],RequirementStatus=(string)r["RequirementStatus"],
                SubmittedAt=(DateTime)r["SubmittedAt"],RowVersion=(byte[])r["RowVersion"]};
        }
        public bool IsActiveVerifier(int actor)
        {
            using(var con=DatabaseHelper.GetConnection())
            using(var cmd=Command(con,"SELECT CASE WHEN "+VerifierAccess+" THEN 1 ELSE 0 END;",actor))
            { con.Open();return (int)cmd.ExecuteScalar()==1; }
        }
        public List<VerificationRequirementModel> GetQueue(int actor)
        {
            var list=new List<VerificationRequirementModel>();
            using(var con=DatabaseHelper.GetConnection())
            using(var cmd=Command(con,SelectRequirement+ReviewStates+" AND "+VerifierAccess+" ORDER BY r.SubmittedAt,r.RequirementID;",actor))
            {con.Open();using(var r=cmd.ExecuteReader())while(r.Read())list.Add(Map(r));}
            return list;
        }
        public VerificationRequirementModel GetRequirement(int actor,int id)
        {
            using(var con=DatabaseHelper.GetConnection())
            using(var cmd=Command(con,SelectRequirement+ReadStates+" AND r.RequirementID=@ID AND "+VerifierAccess+";",actor))
            {Int(cmd,"@ID",id);con.Open();using(var r=cmd.ExecuteReader())return r.Read()?Map(r):null;}
        }
        private const string EvidenceSelect=@"SELECT e.EvidenceID,e.RequirementID,e.FileName,e.FilePath,e.FileSizeBytes,e.Description
            FROM dbo.RequirementEvidence e INNER JOIN dbo.Requirements r ON r.RequirementID=e.RequirementID
            INNER JOIN dbo.Schools s ON s.SchoolID=r.SchoolID WHERE s.VerificationStatus=N'Approved'
            AND e.IsActive=1 AND ";
        private static VerificationEvidenceModel MapEvidence(SqlDataReader r)
        {
            return new VerificationEvidenceModel{EvidenceID=(int)r["EvidenceID"],RequirementID=(int)r["RequirementID"],FileName=(string)r["FileName"],
                FilePath=(string)r["FilePath"],FileSizeBytes=(long)r["FileSizeBytes"],Description=Optional(r,"Description")};
        }
        public List<VerificationEvidenceModel> GetEvidence(int actor,int requirement)
        {
            var list=new List<VerificationEvidenceModel>();
            using(var con=DatabaseHelper.GetConnection())
            using(var cmd=Command(con,EvidenceSelect+ReadStates+" AND e.RequirementID=@ID AND "+VerifierAccess+" ORDER BY e.UploadedAt DESC,e.EvidenceID DESC;",actor))
            {Int(cmd,"@ID",requirement);con.Open();using(var r=cmd.ExecuteReader())while(r.Read())list.Add(MapEvidence(r));}
            return list;
        }
        public VerificationEvidenceModel GetEvidenceFile(int actor,int requirement,int evidence)
        {
            using(var con=DatabaseHelper.GetConnection())
            using(var cmd=Command(con,EvidenceSelect+ReadStates+" AND e.RequirementID=@ID AND e.EvidenceID=@Evidence AND "+VerifierAccess+";",actor))
            {Int(cmd,"@ID",requirement);Int(cmd,"@Evidence",evidence);con.Open();using(var r=cmd.ExecuteReader())return r.Read()?MapEvidence(r):null;}
        }
        public List<VerificationDecisionModel> GetDecisions(int actor,int id)
        {
            var list=new List<VerificationDecisionModel>();
            using(var con=DatabaseHelper.GetConnection())
            using(var cmd=Command(con,@"SELECT v.VerificationStatus,u.FullName,v.Remarks,v.VerificationDate
                FROM dbo.Verifications v INNER JOIN dbo.Users u ON u.UserID=v.VerifiedBy
                INNER JOIN dbo.Requirements r ON r.RequirementID=v.RequirementID INNER JOIN dbo.Schools s ON s.SchoolID=r.SchoolID
                WHERE s.VerificationStatus=N'Approved' AND v.RequirementID=@ID AND "+ReadStates+" AND "+VerifierAccess+
                " ORDER BY v.VerificationDate DESC,v.VerificationID DESC;",actor))
            {Int(cmd,"@ID",id);con.Open();using(var r=cmd.ExecuteReader())while(r.Read())list.Add(new VerificationDecisionModel{
                VerificationStatus=(string)r["VerificationStatus"],VerifierName=(string)r["FullName"],Remarks=Optional(r,"Remarks"),VerificationDate=(DateTime)r["VerificationDate"]});}
            return list;
        }
        // All lifecycle writes (including audit) share one transaction and verify expected status/version.
        public bool Transition(int actor,int id,byte[] version,string next,string remarks)
        {
            bool start=next=="UnderReview";
            if(!start && next!="Verified" && next!="Rejected" && next!="ClarificationRequested")throw new ArgumentException("Invalid transition.");
            if(version==null||version.Length!=8)throw new ArgumentException("Invalid version.");
            string old=start?"Submitted":"UnderReview";
            using(var con=DatabaseHelper.GetConnection())
            {
                con.Open();
                using(var tx=con.BeginTransaction(IsolationLevel.Serializable))
                {
                    using(var cmd=Command(con,@"UPDATE r SET RequirementStatus=@Next,UpdatedAt=SYSUTCDATETIME()
                        FROM dbo.Requirements r INNER JOIN dbo.Schools s ON s.SchoolID=r.SchoolID
                        WHERE r.RequirementID=@ID AND r.RequirementStatus=@Old AND r.RowVersion=@Version
                        AND s.VerificationStatus=N'Approved' AND "+VerifierAccess+";",actor,tx))
                    {
                        Int(cmd,"@ID",id);Text(cmd,"@Next",30,next);Text(cmd,"@Old",30,old);
                        cmd.Parameters.Add("@Version",SqlDbType.Binary,8).Value=version;
                        if(cmd.ExecuteNonQuery()!=1){tx.Rollback();return false;}
                    }
                    if(!start)using(var cmd=Command(con,@"INSERT dbo.Verifications(RequirementID,VerifiedBy,VerificationStatus,Remarks)
                        VALUES(@ID,@Actor,@Next,@Remarks);",actor,tx))
                    {
                        Int(cmd,"@ID",id);Text(cmd,"@Next",30,next);Text(cmd,"@Remarks",1000,remarks);
                        if(cmd.ExecuteNonQuery()!=1)throw new InvalidOperationException("Verification not recorded.");
                    }
                    using(var cmd=Command(con,@"INSERT dbo.RequirementStatusHistory(RequirementID,OldStatus,NewStatus,ChangedBy,Remarks)
                        VALUES(@ID,@Old,@Next,@Actor,@Remarks);",actor,tx))
                    {
                        Int(cmd,"@ID",id);Text(cmd,"@Old",30,old);Text(cmd,"@Next",30,next);Text(cmd,"@Remarks",1000,remarks);
                        if(cmd.ExecuteNonQuery()!=1)throw new InvalidOperationException("History not recorded.");
                    }
                    using(var cmd=Command(con,@"INSERT dbo.AuditLogs(UserID,ActionType,EntityName,EntityID,Description,OldValues,NewValues)
                        VALUES(@Actor,N'RequirementStatusChange',N'Requirements',@ID,N'Verification workflow transition',@OldJson,@NewJson);",actor,tx))
                    {
                        Int(cmd,"@ID",id);Text(cmd,"@OldJson",-1,"{\"RequirementStatus\":\""+old+"\"}");Text(cmd,"@NewJson",-1,"{\"RequirementStatus\":\""+next+"\"}");
                        if(cmd.ExecuteNonQuery()!=1)throw new InvalidOperationException("Audit not recorded.");
                    }
                    tx.Commit();return true;
                }
            }
        }
    }
}