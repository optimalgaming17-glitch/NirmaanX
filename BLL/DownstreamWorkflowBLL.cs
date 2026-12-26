using System;
using System.Collections.Generic;
using System.IO;
using System.Text.RegularExpressions;
using System.Web;
using NirmaanX.Web.DAL;
using NirmaanX.Web.Models;
namespace NirmaanX.Web.BLL
{
    public sealed class DownstreamWorkflowBLL
    {
        private readonly DownstreamWorkflowDAL dal=new DownstreamWorkflowDAL();
        private static void Check(bool condition,string message){if(!condition)throw new VerificationValidationException(message);}
        private static string Clean(string value,int max,bool required,string name)
        {value=(value??"").Trim();Check(value.Length<=max&&(!required||value.Length>0),name+" is invalid or missing (maximum "+max+" characters).");return value.Length==0?null:value;}
        private static bool In(string value,params string[] choices){return Array.IndexOf(choices,value)>=0;}
        public bool HasRole(int actor,string role){return actor>0&&dal.HasRole(actor,role);}
        public List<WorkflowSelection> GetRequirements(int actor,string role,string stage){return dal.GetRequirements(actor,role,stage);}
        public WorkflowSnapshot GetSnapshot(int actor,string role,string stage,int id){if(id<=0)return null;return dal.GetSnapshot(actor,role,stage,id);}
        public bool Execute(int actor,string role,string stage,string action,WorkflowInput x,HttpPostedFile upload,string root)
        {
            Check(actor>0&&x!=null&&x.RequirementID>0&&x.Version!=null&&x.Version.Length==8,"Choose a current requirement.");
            x.Remarks=Clean(x.Remarks,1000,false,"Remarks");
            bool uploadProgress=false;
            switch(stage)
            {
                case "Priority":
                    Check(role=="Verifier"&&action=="Assess","Action not permitted.");
                    foreach(int n in new[]{x.Severity,x.Urgency,x.Safety,x.Beneficiaries,x.Facility})Check(n>=0&&n<=20,"All five scores must be between 0 and 20.");break;
                case "Authority":
                    if(action=="Map"){
                        Check(role=="Administrator","Administrator required.");
                        x.Department=Clean(x.Department,200,true,"Department");
                        x.Authority=Clean(x.Authority,200,true,"Authority");
                        x.Contact=Clean(x.Contact,500,false,"Contact details");
                    }else if(action=="ToggleMap"){Check(role=="Administrator"&&x.MappingID>0,"Choose a mapping.");}
                    else if(action=="Assign"){Check(role=="Administrator"&&x.MappingID>0&&x.TargetID>0,"Choose an active mapping and authority user.");}
                    else if(action=="Cancel"){Check(role=="Administrator"&&x.RecordID>0&&x.Remarks!=null,"Select assignment and enter reason.");}
                    else Check(role=="Authority Representative"&&x.RecordID>0&&In(action,"Accept","Start","Finish"),"Select your assignment and valid action.");
                    break;
                case "Support":
                    if(action=="Propose"){
                        Check(role=="Supporter"&&In(x.Type,"Materials","Equipment","Furniture","Services","Financial","Other"),"Choose a valid support type.");
                        x.Description=Clean(x.Description,1000,true,"Support description");
                    }else{
                        Check(x.RecordID>0,"Choose a commitment.");
                        Check((role=="Administrator"&&In(action,"Accept","Reject","Cancel"))||(role=="Supporter"&&In(action,"Start","Fulfill","Cancel")),"Action not permitted.");
                        if(In(action,"Reject","Cancel"))Check(x.Remarks!=null,"Enter a reason.");
                    }break;
                case "Progress":
                    Check(role=="Administrator"||role=="Authority Representative","Action not permitted.");
                    if(action=="CreateActivity"){
                        x.Title=Clean(x.Title,200,true,"Activity title");x.Description=Clean(x.Description,1000,false,"Description");
                        Check(!x.Start.HasValue||!x.End.HasValue||x.End.Value.Date>=x.Start.Value.Date,"Expected end must not precede start.");
                    }else if(action=="Progress"){
                        Check(x.RecordID>0&&x.Percent>=0&&x.Percent<=100,"Select activity and enter 0–100 percent.");
                        x.Description=Clean(x.Description,1000,true,"Progress description");
                        uploadProgress=true;
                    }else{
                        Check(x.RecordID>0&&In(action,"Hold","Resume","Cancel"),"Choose activity and action.");
                        if(action=="Cancel")Check(role=="Administrator","Administrator required.");
                    }break;
                case "Impact":
                    Check(role=="Administrator"||role=="Authority Representative","Action not permitted.");
                    if(action=="RecordImpact"){
                        Check(x.Beneficiaries>0,"Beneficiaries reached must be positive.");
                        Check(x.Start.HasValue&&x.Start.Value.Date<=DateTime.UtcNow.Date,"Enter a valid completion date.");
                        x.Description=Clean(x.Description,1500,true,"Outcome");
                    }else Check(role=="Administrator"&&In(action,"Complete","Close"),"Administrator required.");
                    break;
                default:throw new VerificationValidationException("Invalid workflow.");
            }
            string path=null;x.EvidenceKey=null;
            if(uploadProgress&&upload!=null&&upload.ContentLength>0)
            {
                Check(upload.ContentLength<=2*1024*1024,"Evidence must be up to 2 MiB.");
                string ext=Path.GetExtension(upload.FileName??"").ToLowerInvariant();
                if(ext==".jpeg")ext=".jpg";
                Check(In(ext,".jpg",".png",".pdf"),"Use JPG, PNG or PDF.");
                byte[] bytes;
                using(var memory=new MemoryStream())
                {
                    byte[] buffer=new byte[8192];int n;while((n=upload.InputStream.Read(buffer,0,buffer.Length))>0){Check(memory.Length+n<=2*1024*1024,"Evidence too large.");memory.Write(buffer,0,n);}
                    bytes=memory.ToArray();
                }
                bool jpg=bytes.Length>=3&&bytes[0]==255&&bytes[1]==216&&bytes[2]==255;
                bool png=bytes.Length>=8&&bytes[0]==137&&bytes[1]==80&&bytes[2]==78&&bytes[3]==71&&bytes[4]==13&&bytes[5]==10&&bytes[6]==26&&bytes[7]==10;
                bool pdf=bytes.Length>=5&&bytes[0]==37&&bytes[1]==80&&bytes[2]==68&&bytes[3]==70&&bytes[4]==45;
                string mime=(upload.ContentType??"").ToLowerInvariant();
                Check((ext==".jpg"&&jpg&&mime=="image/jpeg")||(ext==".png"&&png&&mime=="image/png")||(ext==".pdf"&&pdf&&mime=="application/pdf"),"File signature or type is invalid.");
                Directory.CreateDirectory(root);x.EvidenceKey=Guid.NewGuid().ToString("N")+ext;path=Path.Combine(root,x.EvidenceKey);
                bool created=false;
                try{using(var fs=new FileStream(path,FileMode.CreateNew,FileAccess.Write,FileShare.None)){created=true;fs.Write(bytes,0,bytes.Length);}}
                catch{try{if(created)File.Delete(path);}catch(IOException){}catch(UnauthorizedAccessException){}throw;}
            }
            try
            {
                bool saved=dal.Execute(actor,role,stage,action,x);
                if(!saved&&path!=null)File.Delete(path);return saved;
            }
            catch
            {
                // Preserve possible committed evidence if outcome is uncertain. Reconcile orphan files at deployment.
                if(path!=null)System.Diagnostics.Trace.TraceWarning("Progress evidence requires reconciliation.");
                throw;
            }
        }
        public string EvidencePath(int actor,string role,int id,int update,string root)
        {
            if(id<=0||update<=0)return null;
            string key=dal.GetProgressEvidence(actor,role,id,update);
            if(!Regex.IsMatch(key??"",@"\A[0-9a-f]{32}\.(jpg|png|pdf)\z",RegexOptions.CultureInvariant))return null;
            string physical=Path.Combine(root,key);return File.Exists(physical)?physical:null;
        }
    }
}