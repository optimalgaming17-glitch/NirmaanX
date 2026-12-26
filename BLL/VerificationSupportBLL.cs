using System;
using System.Collections.Generic;
using System.IO;
using System.Text.RegularExpressions;
using NirmaanX.Web.DAL;
using NirmaanX.Web.Models;
namespace NirmaanX.Web.BLL
{
    public sealed class VerificationValidationException : Exception
    {
        public VerificationValidationException(string message):base(message){}
    }
    public sealed class VerificationSupportBLL
    {
        private readonly VerificationSupportDAL dal=new VerificationSupportDAL();
        private static void Positive(int id){if(id<=0)throw new VerificationValidationException("Choose a valid record.");}
        public bool IsActiveVerifier(int actor){return actor>0&&dal.IsActiveVerifier(actor);}
        public List<VerificationRequirementModel> GetQueue(int actor){Positive(actor);return dal.GetQueue(actor);}
        public VerificationRequirementModel GetRequirement(int actor,int id){Positive(actor);Positive(id);return dal.GetRequirement(actor,id);}
        public List<VerificationEvidenceModel> GetEvidence(int actor,int id){Positive(actor);Positive(id);return dal.GetEvidence(actor,id);}
        public List<VerificationDecisionModel> GetDecisions(int actor,int id){Positive(actor);Positive(id);return dal.GetDecisions(actor,id);}
        public bool Transition(int actor,int id,byte[] version,string next,string remarks)
        {
            Positive(actor);Positive(id);
            if(version==null||version.Length!=8)throw new VerificationValidationException("Reload the requirement before making changes.");
            if(next!="UnderReview"&&next!="Verified"&&next!="Rejected"&&next!="ClarificationRequested")throw new VerificationValidationException("Unsupported decision.");
            remarks=(remarks??"").Trim();
            if(remarks.Length>1000)throw new VerificationValidationException("Remarks cannot exceed 1000 characters.");
            if((next=="Rejected"||next=="ClarificationRequested")&&remarks.Length==0)throw new VerificationValidationException("Please enter a reason.");
            return dal.Transition(actor,id,version,next,remarks.Length==0?null:remarks);
        }
        public string AuthorizedEvidencePath(int actor,int requirement,int evidence,string root)
        {
            Positive(actor);Positive(requirement);Positive(evidence);
            var model=dal.GetEvidenceFile(actor,requirement,evidence);
            if(model==null||!Regex.IsMatch(model.FilePath??"",@"\A[0-9a-f]{32}\.(jpg|png|pdf)\z",RegexOptions.CultureInvariant))return null;
            string physical=Path.Combine(root,model.FilePath);
            return File.Exists(physical)&&new FileInfo(physical).Length==model.FileSizeBytes?physical:null;
        }
    }
}