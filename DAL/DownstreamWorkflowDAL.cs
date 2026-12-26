using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using NirmaanX.Web.Models;
namespace NirmaanX.Web.DAL
{
    public sealed class DownstreamWorkflowDAL
    {
        private const string ActiveRole=@"EXISTS(SELECT 1 FROM dbo.Users au INNER JOIN dbo.UserRoles ar ON ar.UserID=au.UserID
            INNER JOIN dbo.Roles rr ON rr.RoleID=ar.RoleID WHERE au.UserID=@Actor AND au.IsActive=1 AND rr.IsActive=1 AND rr.RoleName=@Role)";
        private const string ActiveAuthority=@"EXISTS(SELECT 1 FROM dbo.Users tu JOIN dbo.UserRoles tr ON tr.UserID=tu.UserID
            JOIN dbo.Roles tro ON tro.RoleID=tr.RoleID WHERE tu.UserID=@Target AND tu.IsActive=1 AND tro.IsActive=1 AND tro.RoleName=N'Authority Representative')";
        private const string Req=@" FROM dbo.Requirements r INNER JOIN dbo.Schools s ON s.SchoolID=r.SchoolID ";
        private const string OwnAssignment=@"EXISTS(SELECT 1 FROM dbo.RequirementAssignments oa WHERE oa.RequirementID=r.RequirementID AND oa.AssignedToUserID=@Actor AND oa.AssignmentStatus<>N'Cancelled')";
        private static string Scope(string stage,string role)
        {
            string status;
            switch(stage)
            {
                case "Priority":
                    if(role!="Verifier")throw new UnauthorizedAccessException();
                    status="r.RequirementStatus IN (N'Verified',N'Prioritized')";break;
                case "Authority":
                    if(role!="Administrator"&&role!="Authority Representative")throw new UnauthorizedAccessException();
                    status="r.RequirementStatus IN (N'Prioritized',N'Assigned',N'InProgress',N'Completed',N'Closed')";break;
                case "Support":
                    if(role!="Administrator"&&role!="Supporter")throw new UnauthorizedAccessException();
                    status="r.RequirementStatus IN (N'Verified',N'Prioritized',N'Assigned',N'InProgress',N'Completed',N'Closed')";break;
                case "Progress":
                case "Impact":
                    if(role!="Administrator"&&role!="Authority Representative")throw new UnauthorizedAccessException();
                    status="r.RequirementStatus IN (N'Assigned',N'InProgress',N'Completed',N'Closed')";break;
                default: throw new ArgumentException("Invalid workflow.");
            }
            return "s.VerificationStatus=N'Approved' AND "+status+" AND "+ActiveRole+(role=="Authority Representative"?" AND "+OwnAssignment:"");
        }
        private static SqlCommand Cmd(SqlConnection c,SqlTransaction tx,string sql,int actor,string role,int id)
        {
            var q=new SqlCommand(sql,c,tx);
            q.Parameters.Add("@Actor",SqlDbType.Int).Value=actor;
            q.Parameters.Add("@Role",SqlDbType.NVarChar,50).Value=role;
            q.Parameters.Add("@ID",SqlDbType.Int).Value=id;
            return q;
        }
        private static void I(SqlCommand q,string name,int value){q.Parameters.Add(name,SqlDbType.Int).Value=value;}
        private static void T(SqlCommand q,string name,int size,string value){q.Parameters.Add(name,SqlDbType.NVarChar,size).Value=(object)value??DBNull.Value;}
        private static void D(SqlCommand q,string name,DateTime? value){q.Parameters.Add(name,SqlDbType.Date).Value=value.HasValue?(object)value.Value.Date:DBNull.Value;}
        private static void V(SqlCommand q,byte[] value){q.Parameters.Add("@Version",SqlDbType.Binary,8).Value=value;}
        public bool HasRole(int actor,string role)
        {
            using(var c=DatabaseHelper.GetConnection())
            using(var q=Cmd(c,null,"SELECT CASE WHEN "+ActiveRole+" THEN 1 ELSE 0 END;",actor,role,0))
            {c.Open();return (int)q.ExecuteScalar()==1;}
        }
        public List<WorkflowSelection> GetRequirements(int actor,string role,string stage)
        {
            string scope=Scope(stage,role);var list=new List<WorkflowSelection>();
            using(var c=DatabaseHelper.GetConnection())
            using(var q=Cmd(c,null,"SELECT r.RequirementID,r.RowVersion,r.Title,s.SchoolName,r.RequirementStatus"+Req+" WHERE "+scope+" ORDER BY r.RequirementID DESC;",actor,role,0))
            {c.Open();using(var rd=q.ExecuteReader())while(rd.Read())list.Add(new WorkflowSelection{RequirementID=(int)rd["RequirementID"],RowVersion=(byte[])rd["RowVersion"],
                Caption="#"+rd["RequirementID"]+" — "+rd["Title"]+" | "+rd["SchoolName"]+" ("+rd["RequirementStatus"]+")"});}
            return list;
        }
        private static DataTable Table(SqlConnection c,SqlTransaction tx,string sql,int actor,string role,int id)
        {
            var table=new DataTable();
            using(var q=Cmd(c,tx,sql,actor,role,id))using(var rd=q.ExecuteReader())table.Load(rd);
            return table;
        }
        public WorkflowSnapshot GetSnapshot(int actor,string role,string stage,int id)
        {
            string scope=Scope(stage,role);
            string where=" WHERE r.RequirementID=@ID AND "+scope;
            var result=new WorkflowSnapshot{Records=new DataTable(),Secondary=new DataTable(),Targets=new DataTable()};
            using(var c=DatabaseHelper.GetConnection())
            {
                c.Open();
                using(var tx=c.BeginTransaction(IsolationLevel.Serializable))
                {
                    using(var q=Cmd(c,tx,"SELECT r.RequirementStatus,r.RowVersion"+Req+where+";",actor,role,id))
                    using(var rd=q.ExecuteReader())
                    {if(!rd.Read())return null;result.Status=(string)rd[0];result.Version=(byte[])rd[1];}
                    switch(stage)
                    {
                        case "Priority":
                            result.Records=Table(c,tx,"SELECT p.PriorityAssessmentID AS RecordID,p.SeverityScore,p.UrgencyScore,p.SafetyRiskScore,p.BeneficiaryScore,p.FacilityScore,p.TotalScore,p.PriorityLevel,p.Remarks,p.AssessedAt"+Req+" JOIN dbo.PriorityAssessments p ON p.RequirementID=r.RequirementID"+where+" ORDER BY p.PriorityAssessmentID DESC;",actor,role,id);break;
                        case "Authority":
                            result.Records=Table(c,tx,@"SELECT a.AssignmentID AS RecordID,COALESCE(u.FullName,N'Unassigned') AS AssignedTo,a.AssignmentStatus,m.DepartmentName,m.AuthorityName,a.Remarks,a.AssignedAt"+Req+@" JOIN dbo.RequirementAssignments a ON a.RequirementID=r.RequirementID
                                LEFT JOIN dbo.AuthorityMappings m ON m.MappingID=a.MappingID LEFT JOIN dbo.Users u ON u.UserID=a.AssignedToUserID"+where+(role=="Authority Representative"?" AND a.AssignedToUserID=@Actor":"")+" ORDER BY a.AssignmentID DESC;",actor,role,id);
                            if(role=="Administrator"){
                                result.Secondary=Table(c,tx,@"SELECT m.MappingID AS RecordID,m.DepartmentName,m.AuthorityName,m.ContactDetails,m.IsActive"+Req+" JOIN dbo.AuthorityMappings m ON m.CategoryID=r.CategoryID AND m.District=s.District"+where+" ORDER BY m.IsActive DESC,m.MappingID DESC;",actor,role,id);
                                result.Targets=Table(c,tx,@"SELECT u.UserID AS RecordID,u.FullName AS Caption FROM dbo.Users u WHERE u.IsActive=1 AND "+ActiveRole+@" AND EXISTS(SELECT 1 FROM dbo.UserRoles ur JOIN dbo.Roles rr ON rr.RoleID=ur.RoleID WHERE ur.UserID=u.UserID AND rr.IsActive=1 AND rr.RoleName=N'Authority Representative') ORDER BY u.FullName;",actor,role,id);
                            }break;
                        case "Support":
                            result.Records=Table(c,tx,@"SELECT sc.SupportID AS RecordID,u.FullName AS Supporter,sc.SupportType,sc.Description,sc.CommitmentStatus,sc.Remarks,sc.CommitmentDate"+Req+" JOIN dbo.SupportCommitments sc ON sc.RequirementID=r.RequirementID JOIN dbo.Users u ON u.UserID=sc.SupporterUserID"+where+(role=="Supporter"?" AND sc.SupporterUserID=@Actor":"")+" ORDER BY sc.SupportID DESC;",actor,role,id);break;
                        case "Progress":
                            result.Records=Table(c,tx,@"SELECT a.ActivityID AS RecordID,a.ActivityTitle,a.Description,a.ActivityStatus,a.StartDate,a.ExpectedEndDate,COALESCE(p.ProgressPercentage,0) AS ProgressPercentage"+Req+@" JOIN dbo.Activities a ON a.RequirementID=r.RequirementID
                                OUTER APPLY(SELECT TOP(1) ProgressPercentage FROM dbo.ProgressUpdates p WHERE p.ActivityID=a.ActivityID ORDER BY p.ProgressUpdateID DESC)p"+where+(role=="Authority Representative"?" AND a.AssignedTo=@Actor":"")+" ORDER BY a.ActivityID DESC;",actor,role,id);
                            result.Secondary=Table(c,tx,@"SELECT p.ProgressUpdateID AS RecordID,a.ActivityTitle,p.ProgressPercentage,p.UpdateDescription,p.UpdatedAt,CASE WHEN p.EvidencePath IS NULL THEN N'No' ELSE N'Yes' END AS Evidence"+Req+" JOIN dbo.Activities a ON a.RequirementID=r.RequirementID JOIN dbo.ProgressUpdates p ON p.ActivityID=a.ActivityID"+where+(role=="Authority Representative"?" AND a.AssignedTo=@Actor":"")+" ORDER BY p.ProgressUpdateID DESC;",actor,role,id);break;
                        case "Impact":
                            result.Records=Table(c,tx,@"SELECT i.ImpactID AS RecordID,i.BeneficiariesReached,i.OutcomeDescription,i.CompletionDate,i.ImpactRemarks,COALESCE(a.ActivityTitle,N'Whole requirement') AS Activity"+Req+" JOIN dbo.ImpactRecords i ON i.RequirementID=r.RequirementID LEFT JOIN dbo.Activities a ON a.ActivityID=i.ActivityID"+where+" ORDER BY i.ImpactID DESC;",actor,role,id);
                            result.Secondary=Table(c,tx,@"SELECT a.ActivityID AS RecordID,a.ActivityTitle AS Caption FROM dbo.Activities a JOIN dbo.Requirements r ON r.RequirementID=a.RequirementID JOIN dbo.Schools s ON s.SchoolID=r.SchoolID"+where+" AND a.ActivityStatus=N'Completed'"+(role=="Authority Representative"?" AND a.AssignedTo=@Actor":"")+";",actor,role,id);break;
                    }
                    tx.Commit();
                }
            }
            return result;
        }
        private static int Insert(SqlCommand q){object o=q.ExecuteScalar();return o==null?0:Convert.ToInt32(o);}
        private static void Must(bool condition){if(!condition)throw new InvalidOperationException("Workflow condition changed.");}
        private static void Audit(SqlConnection c,SqlTransaction tx,int actor,string role,int id,string entity,int entityID,string operation,string oldStatus=null,string newStatus=null)
        {
            using(var q=Cmd(c,tx,@"INSERT dbo.AuditLogs(UserID,ActionType,EntityName,EntityID,Description,OldValues,NewValues)
                VALUES(@Actor,@Action,@Entity,@EntityID,N'Developer 4 workflow',@Old,@New);",actor,role,id))
            {
                T(q,"@Action",50,operation);T(q,"@Entity",100,entity);I(q,"@EntityID",entityID);
                T(q,"@Old",-1,oldStatus==null?null:"{\"Status\":\""+oldStatus+"\"}");T(q,"@New",-1,newStatus==null?null:"{\"Status\":\""+newStatus+"\"}");
                Must(q.ExecuteNonQuery()==1);
            }
        }
        private static void MoveRequirement(SqlConnection c,SqlTransaction tx,int actor,string role,WorkflowInput x,string oldStatus,string next,string remarks)
        {
            using(var q=Cmd(c,tx,"UPDATE dbo.Requirements SET RequirementStatus=@Next,UpdatedAt=SYSUTCDATETIME() WHERE RequirementID=@ID AND RequirementStatus=@Old AND RowVersion=@Version;",actor,role,x.RequirementID))
            {T(q,"@Next",30,next);T(q,"@Old",30,oldStatus);V(q,x.Version);Must(q.ExecuteNonQuery()==1);}
            using(var q=Cmd(c,tx,"INSERT dbo.RequirementStatusHistory(RequirementID,OldStatus,NewStatus,ChangedBy,Remarks) VALUES(@ID,@Old,@Next,@Actor,@Remarks);",actor,role,x.RequirementID))
            {T(q,"@Old",30,oldStatus);T(q,"@Next",30,next);T(q,"@Remarks",1000,remarks);Must(q.ExecuteNonQuery()==1);}
            Audit(c,tx,actor,role,x.RequirementID,"Requirements",x.RequirementID,"RequirementStatusChange",oldStatus,next);
        }
        public bool Execute(int actor,string role,string stage,string action,WorkflowInput x)
        {
            string scope=Scope(stage,role);int id=x.RequirementID;
            using(var c=DatabaseHelper.GetConnection())
            {
                c.Open();
                using(var tx=c.BeginTransaction(IsolationLevel.Serializable))
                {
                    string status;
                    using(var q=Cmd(c,tx,@"SELECT r.RequirementStatus FROM dbo.Requirements r WITH(UPDLOCK,HOLDLOCK)
                        JOIN dbo.Schools s ON s.SchoolID=r.SchoolID WHERE r.RequirementID=@ID AND r.RowVersion=@Version AND "+scope+";",actor,role,id))
                    {V(q,x.Version);status=q.ExecuteScalar() as string;if(status==null){tx.Rollback();return false;}}
                    switch(stage)
                    {
                        case "Priority": DoPriority(c,tx,actor,role,action,x,status);break;
                        case "Authority": DoAuthority(c,tx,actor,role,action,x,status);break;
                        case "Support": DoSupport(c,tx,actor,role,action,x,status);break;
                        case "Progress": DoProgress(c,tx,actor,role,action,x,status);break;
                        case "Impact": DoImpact(c,tx,actor,role,action,x,status);break;
                        default: throw new ArgumentException();
                    }
                    tx.Commit();return true;
                }
            }
        }
        private static void DoPriority(SqlConnection c,SqlTransaction tx,int actor,string role,string action,WorkflowInput x,string status)
        {
            Must(role=="Verifier"&&action=="Assess"&&status=="Verified");
            int row;
            using(var q=Cmd(c,tx,@"INSERT dbo.PriorityAssessments(RequirementID,SeverityScore,UrgencyScore,SafetyRiskScore,BeneficiaryScore,FacilityScore,AssessedBy,Remarks)
                OUTPUT INSERTED.PriorityAssessmentID VALUES(@ID,@Severity,@Urgency,@Safety,@Beneficiaries,@Facility,@Actor,@Remarks);",actor,role,x.RequirementID))
            {I(q,"@Severity",x.Severity);I(q,"@Urgency",x.Urgency);I(q,"@Safety",x.Safety);I(q,"@Beneficiaries",x.Beneficiaries);I(q,"@Facility",x.Facility);T(q,"@Remarks",1000,x.Remarks);row=Insert(q);Must(row>0);}
            Audit(c,tx,actor,role,x.RequirementID,"PriorityAssessments",row,"PriorityAssessment");
            MoveRequirement(c,tx,actor,role,x,status,"Prioritized",x.Remarks);
        }
        private static void DoAuthority(SqlConnection c,SqlTransaction tx,int actor,string role,string action,WorkflowInput x,string status)
        {
            int id=x.RequirementID;
            if(action=="Map")
            {
                Must(role=="Administrator"&&(status=="Prioritized"||status=="Assigned"||status=="InProgress"));
                using(var q=Cmd(c,tx,@"INSERT dbo.AuthorityMappings(CategoryID,District,DepartmentName,AuthorityName,ContactDetails)
                    OUTPUT INSERTED.MappingID SELECT r.CategoryID,s.District,@Department,@Authority,@Contact FROM dbo.Requirements r JOIN dbo.Schools s ON s.SchoolID=r.SchoolID WHERE r.RequirementID=@ID;",actor,role,id))
                {T(q,"@Department",200,x.Department);T(q,"@Authority",200,x.Authority);T(q,"@Contact",500,x.Contact);int row=Insert(q);Must(row>0);Audit(c,tx,actor,role,id,"AuthorityMappings",row,"CreateAuthorityMapping");}return;
            }
            if(action=="ToggleMap")
            {
                Must(role=="Administrator"&&(status=="Prioritized"||status=="Assigned"||status=="InProgress"));
                using(var q=Cmd(c,tx,@"UPDATE m SET IsActive=CASE WHEN m.IsActive=1 THEN 0 ELSE 1 END,UpdatedAt=SYSUTCDATETIME()
                    FROM dbo.AuthorityMappings m JOIN dbo.Requirements r ON m.CategoryID=r.CategoryID JOIN dbo.Schools s ON r.SchoolID=s.SchoolID AND m.District=s.District
                    WHERE r.RequirementID=@ID AND m.MappingID=@Mapping;",actor,role,id))
                {I(q,"@Mapping",x.MappingID);Must(q.ExecuteNonQuery()==1);}
                Audit(c,tx,actor,role,id,"AuthorityMappings",x.MappingID,"ToggleAuthorityMapping");return;
            }
            if(action=="Assign")
            {
                Must(role=="Administrator"&&status=="Prioritized");
                using(var q=Cmd(c,tx,@"INSERT dbo.RequirementAssignments(RequirementID,MappingID,AssignedToUserID,AssignedBy,Remarks)
                    OUTPUT INSERTED.AssignmentID SELECT r.RequirementID,m.MappingID,@Target,@Actor,@Remarks
                    FROM dbo.Requirements r JOIN dbo.Schools s ON r.SchoolID=s.SchoolID
                    JOIN dbo.AuthorityMappings m ON m.CategoryID=r.CategoryID AND m.District=s.District
                    WHERE r.RequirementID=@ID AND m.MappingID=@Mapping AND m.IsActive=1 AND "+ActiveAuthority+@" AND NOT EXISTS(SELECT 1 FROM dbo.RequirementAssignments a WHERE a.RequirementID=@ID AND a.AssignmentStatus<>N'Cancelled');",actor,role,id))
                {I(q,"@Target",x.TargetID);I(q,"@Mapping",x.MappingID);T(q,"@Remarks",1000,x.Remarks);int row=Insert(q);Must(row>0);Audit(c,tx,actor,role,id,"RequirementAssignments",row,"CreateAssignment");}
                MoveRequirement(c,tx,actor,role,x,status,"Assigned",x.Remarks);return;
            }
            string old=null,next=null;
            if(action=="Accept"){Must(role=="Authority Representative"&&status=="Assigned");old="Assigned";next="Accepted";}
            else if(action=="Start"){Must(role=="Authority Representative"&&status=="Assigned");old="Accepted";next="InProgress";}
            else if(action=="Finish"){Must(role=="Authority Representative"&&status=="InProgress");old="InProgress";next="Completed";}
            else if(action=="Cancel"){Must(role=="Administrator"&&status=="Assigned");next="Cancelled";}
            else throw new ArgumentException();
            string predicate=action=="Cancel"?"a.AssignmentStatus IN (N'Assigned',N'Accepted')":"a.AssignmentStatus=@Old AND a.AssignedToUserID=@Actor";
            if(action=="Finish")predicate+=" AND EXISTS(SELECT 1 FROM dbo.Activities ac WHERE ac.RequirementID=@ID AND ac.ActivityStatus=N'Completed') AND NOT EXISTS(SELECT 1 FROM dbo.Activities ac WHERE ac.RequirementID=@ID AND ac.ActivityStatus NOT IN (N'Completed',N'Cancelled'))";
            using(var q=Cmd(c,tx,@"UPDATE a SET AssignmentStatus=@Next,Remarks=COALESCE(@Remarks,a.Remarks) FROM dbo.RequirementAssignments a WHERE a.RequirementID=@ID AND a.AssignmentID=@Record AND "+predicate+";",actor,role,id))
            {I(q,"@Record",x.RecordID);T(q,"@Old",30,old);T(q,"@Next",30,next);T(q,"@Remarks",1000,x.Remarks);Must(q.ExecuteNonQuery()==1);}
            Audit(c,tx,actor,role,id,"RequirementAssignments",x.RecordID,"AssignmentStatusChange",old,next);
            if(action=="Start")MoveRequirement(c,tx,actor,role,x,status,"InProgress",x.Remarks);
            if(action=="Cancel")MoveRequirement(c,tx,actor,role,x,status,"Prioritized",x.Remarks);
        }
        private static void DoSupport(SqlConnection c,SqlTransaction tx,int actor,string role,string action,WorkflowInput x,string status)
        {
            Must(status=="Verified"||status=="Prioritized"||status=="Assigned"||status=="InProgress");
            int id=x.RequirementID;
            if(action=="Propose")
            {
                Must(role=="Supporter");
                using(var q=Cmd(c,tx,@"INSERT dbo.SupportCommitments(RequirementID,SupporterUserID,SupportType,Description,Remarks)
                    OUTPUT INSERTED.SupportID VALUES(@ID,@Actor,@Type,@Description,@Remarks);",actor,role,id))
                {T(q,"@Type",30,x.Type);T(q,"@Description",1000,x.Description);T(q,"@Remarks",1000,x.Remarks);int row=Insert(q);Must(row>0);Audit(c,tx,actor,role,id,"SupportCommitments",row,"ProposeSupport");}return;
            }
            string old,next;
            switch(action)
            {
                case "Accept":Must(role=="Administrator");old="Proposed";next="Accepted";break;
                case "Reject":Must(role=="Administrator");old="Proposed";next="Rejected";break;
                case "Start":Must(role=="Supporter");old="Accepted";next="InProgress";break;
                case "Fulfill":Must(role=="Supporter");old="InProgress";next="Fulfilled";break;
                case "Cancel":Must(role=="Supporter"||role=="Administrator");old=null;next="Cancelled";break;
                default:throw new ArgumentException();
            }
            using(var q=Cmd(c,tx,@"UPDATE dbo.SupportCommitments SET CommitmentStatus=@Next,Remarks=COALESCE(@Remarks,Remarks) WHERE RequirementID=@ID AND SupportID=@Record AND "+
                (action=="Cancel"?"CommitmentStatus IN (N'Proposed',N'Accepted',N'InProgress')":"CommitmentStatus=@Old")+(role=="Supporter"?" AND SupporterUserID=@Actor":"")+";",actor,role,id))
            {I(q,"@Record",x.RecordID);T(q,"@Next",30,next);T(q,"@Old",30,old);T(q,"@Remarks",1000,x.Remarks);Must(q.ExecuteNonQuery()==1);}
            Audit(c,tx,actor,role,id,"SupportCommitments",x.RecordID,"SupportStatusChange",old,next);
        }
        private static void DoProgress(SqlConnection c,SqlTransaction tx,int actor,string role,string action,WorkflowInput x,string status)
        {
            Must(status=="InProgress");int id=x.RequirementID;
            if(action=="CreateActivity")
            {
                using(var q=Cmd(c,tx,@"INSERT dbo.Activities(RequirementID,ActivityTitle,Description,AssignedTo,StartDate,ExpectedEndDate)
                    OUTPUT INSERTED.ActivityID SELECT TOP(1) @ID,@Title,@Description,a.AssignedToUserID,@Start,@End FROM dbo.RequirementAssignments a
                    WHERE a.RequirementID=@ID AND a.AssignmentStatus=N'InProgress' AND a.AssignedToUserID IS NOT NULL"+(role=="Authority Representative"?" AND a.AssignedToUserID=@Actor":"")+" ORDER BY a.AssignmentID DESC;",actor,role,id))
                {T(q,"@Title",200,x.Title);T(q,"@Description",1000,x.Description);D(q,"@Start",x.Start);D(q,"@End",x.End);int row=Insert(q);Must(row>0);Audit(c,tx,actor,role,id,"Activities",row,"CreateActivity");}return;
            }
            string own=role=="Authority Representative"?" AND a.AssignedTo=@Actor":"";
            string active=@" AND EXISTS(SELECT 1 FROM dbo.RequirementAssignments ra WHERE ra.RequirementID=@ID AND ra.AssignedToUserID=a.AssignedTo AND ra.AssignmentStatus=N'InProgress')";
            if(action=="Progress")
            {
                int row;
                using(var q=Cmd(c,tx,@"INSERT dbo.ProgressUpdates(ActivityID,UpdatedBy,ProgressPercentage,UpdateDescription,EvidencePath)
                    OUTPUT INSERTED.ProgressUpdateID SELECT a.ActivityID,@Actor,@Percent,@Description,@Evidence FROM dbo.Activities a
                    WHERE a.RequirementID=@ID AND a.ActivityID=@Record AND a.ActivityStatus IN (N'Planned',N'InProgress')"+own+active+
                    @" AND @Percent>=COALESCE((SELECT TOP(1) p.ProgressPercentage FROM dbo.ProgressUpdates p WHERE p.ActivityID=a.ActivityID ORDER BY p.ProgressUpdateID DESC),0);",actor,role,id))
                {I(q,"@Record",x.RecordID);I(q,"@Percent",x.Percent);T(q,"@Description",1000,x.Description);T(q,"@Evidence",500,x.EvidenceKey);row=Insert(q);Must(row>0);}
                using(var q=Cmd(c,tx,"UPDATE dbo.Activities SET ActivityStatus=@Next WHERE RequirementID=@ID AND ActivityID=@Record;",actor,role,id))
                {I(q,"@Record",x.RecordID);T(q,"@Next",30,x.Percent==100?"Completed":"InProgress");Must(q.ExecuteNonQuery()==1);}
                Audit(c,tx,actor,role,id,"ProgressUpdates",row,"RecordProgress");
                Audit(c,tx,actor,role,id,"Activities",x.RecordID,"ActivityStatusChange",null,x.Percent==100?"Completed":"InProgress");return;
            }
            string predicate,next;
            if(action=="Hold"){predicate="a.ActivityStatus=N'InProgress'";next="OnHold";}
            else if(action=="Resume"){predicate="a.ActivityStatus=N'OnHold'";next="InProgress";}
            else if(action=="Cancel"){Must(role=="Administrator");predicate="a.ActivityStatus IN (N'Planned',N'OnHold',N'InProgress')";next="Cancelled";}
            else throw new ArgumentException();
            using(var q=Cmd(c,tx,"UPDATE a SET ActivityStatus=@Next FROM dbo.Activities a WHERE a.RequirementID=@ID AND a.ActivityID=@Record AND "+predicate+own+active+";",actor,role,id))
            {I(q,"@Record",x.RecordID);T(q,"@Next",30,next);Must(q.ExecuteNonQuery()==1);}
            Audit(c,tx,actor,role,id,"Activities",x.RecordID,"ActivityStatusChange",null,next);
        }
        private static void DoImpact(SqlConnection c,SqlTransaction tx,int actor,string role,string action,WorkflowInput x,string status)
        {
            int id=x.RequirementID;
            if(action=="Complete")
            {
                Must(role=="Administrator"&&status=="InProgress");
                using(var q=Cmd(c,tx,@"SELECT CASE WHEN EXISTS(SELECT 1 FROM dbo.RequirementAssignments WHERE RequirementID=@ID AND AssignmentStatus=N'Completed')
                    AND NOT EXISTS(SELECT 1 FROM dbo.RequirementAssignments WHERE RequirementID=@ID AND AssignmentStatus NOT IN (N'Completed',N'Cancelled'))
                    AND EXISTS(SELECT 1 FROM dbo.Activities WHERE RequirementID=@ID AND ActivityStatus=N'Completed')
                    AND NOT EXISTS(SELECT 1 FROM dbo.Activities WHERE RequirementID=@ID AND ActivityStatus NOT IN (N'Completed',N'Cancelled'))
                    AND NOT EXISTS(SELECT 1 FROM dbo.SupportCommitments WHERE RequirementID=@ID AND CommitmentStatus IN (N'Accepted',N'InProgress')) THEN 1 ELSE 0 END;",actor,role,id))
                {Must((int)q.ExecuteScalar()==1);}
                MoveRequirement(c,tx,actor,role,x,status,"Completed",x.Remarks);return;
            }
            if(action=="RecordImpact")
            {
                Must(status=="Completed");
                using(var q=Cmd(c,tx,@"INSERT dbo.ImpactRecords(RequirementID,ActivityID,BeneficiariesReached,OutcomeDescription,CompletionDate,ImpactRemarks,RecordedBy)
                    OUTPUT INSERTED.ImpactID SELECT @ID,NULLIF(@Record,0),@Beneficiaries,@Description,@Date,@Remarks,@Actor
                    WHERE @Record=0 OR EXISTS(SELECT 1 FROM dbo.Activities a WHERE a.ActivityID=@Record AND a.RequirementID=@ID AND a.ActivityStatus=N'Completed'"+(role=="Authority Representative"?" AND a.AssignedTo=@Actor":"")+");",actor,role,id))
                {I(q,"@Record",x.RecordID);I(q,"@Beneficiaries",x.Beneficiaries);T(q,"@Description",1500,x.Description);D(q,"@Date",x.Start);T(q,"@Remarks",1000,x.Remarks);int row=Insert(q);Must(row>0);Audit(c,tx,actor,role,id,"ImpactRecords",row,"RecordImpact");}return;
            }
            Must(action=="Close"&&role=="Administrator"&&status=="Completed");
            using(var q=Cmd(c,tx,"SELECT CASE WHEN EXISTS(SELECT 1 FROM dbo.ImpactRecords WHERE RequirementID=@ID) THEN 1 ELSE 0 END;",actor,role,id)){Must((int)q.ExecuteScalar()==1);}
            MoveRequirement(c,tx,actor,role,x,status,"Closed",x.Remarks);
        }
        public string GetProgressEvidence(int actor,string role,int requirement,int updateId)
        {
            string scope=Scope("Progress",role);
            using(var c=DatabaseHelper.GetConnection())
            using(var q=Cmd(c,null,@"SELECT p.EvidencePath"+Req+@" JOIN dbo.Activities a ON a.RequirementID=r.RequirementID JOIN dbo.ProgressUpdates p ON p.ActivityID=a.ActivityID
                WHERE r.RequirementID=@ID AND p.ProgressUpdateID=@Update AND "+scope+(role=="Authority Representative"?" AND a.AssignedTo=@Actor":"")+";",actor,role,requirement))
            {I(q,"@Update",updateId);c.Open();return q.ExecuteScalar() as string;}
        }
    }
}