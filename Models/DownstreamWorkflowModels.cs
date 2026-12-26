using System;
using System.Data;
namespace NirmaanX.Web.Models
{
    public sealed class WorkflowSelection
    {
        public int RequirementID {get;set;}
        public byte[] RowVersion {get;set;}
        public string Caption {get;set;}
    }
    public sealed class WorkflowSnapshot
    {
        public string Status {get;set;}
        public byte[] Version {get;set;}
        public DataTable Records {get;set;}
        public DataTable Secondary {get;set;}
        public DataTable Targets {get;set;}
    }
    public sealed class WorkflowInput
    {
        public int RequirementID {get;set;}
        public byte[] Version {get;set;}
        public int RecordID {get;set;}
        public int MappingID {get;set;}
        public int TargetID {get;set;}
        public int Severity {get;set;}
        public int Urgency {get;set;}
        public int Safety {get;set;}
        public int Beneficiaries {get;set;}
        public int Facility {get;set;}
        public int Percent {get;set;}
        public string Title {get;set;}
        public string Description {get;set;}
        public string Remarks {get;set;}
        public string Type {get;set;}
        public string Department {get;set;}
        public string Authority {get;set;}
        public string Contact {get;set;}
        public DateTime? Start {get;set;}
        public DateTime? End {get;set;}
        public string EvidenceKey {get;set;}
    }
}