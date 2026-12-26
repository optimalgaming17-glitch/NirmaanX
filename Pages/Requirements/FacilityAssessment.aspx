<%@ Page Title="Facility assessment" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="FacilityAssessment.aspx.cs" Inherits="NirmaanX.Web.Pages.Requirements.FacilityAssessment" %>
<asp:Content ID="RequirementsHead" ContentPlaceHolderID="HeadContent" runat="server">
<style>
    .nx-req {background:#FCFBF9; padding:32px 0 48px; min-height:60vh;}
    .nx-req .nx-wrap {max-width:1120px; margin:auto; padding:0 16px;}
    .nx-req .nx-head {background:#0D2942;color:#fff;padding:24px;border-radius:10px;border-bottom:5px solid #DF9000;margin-bottom:24px;}
    .nx-req .nx-card {background:#fff;border:1px solid #d9dee5;border-radius:10px;padding:22px;margin-bottom:20px;}
    .nx-req h2,.nx-req h3 {color:#0D2942;font-family:Georgia,serif;}
    .nx-req .nx-head h1 {font-family:Georgia,serif;font-size:30px;}
    .nx-req label {font-weight:600;color:#0D2942;margin-top:12px;}
    .nx-req .form-control,.nx-req .form-select {margin:5px 0 8px;}
    .nx-req .nx-btn {background:#0D2942;color:#fff;border:2px solid #0D2942;border-radius:5px;padding:10px 20px;font-weight:600;}
    .nx-req .nx-btn:focus,.nx-req a:focus {outline:3px solid #DF9000;outline-offset:2px;}
    .nx-req .nx-btn:disabled {opacity:.55;}
    .nx-req .nx-link {color:#0D2942;font-weight:600;text-decoration:underline;}
    .nx-req .table th {background:#0D2942;color:#fff;}
    .nx-req .nx-note {background:#fff8e7;color:#715000;padding:12px;border-left:4px solid #DF9000;}
    .nx-req .nx-actions {display:flex;gap:12px;flex-wrap:wrap;margin-top:16px;}
</style>
</asp:Content>
<asp:Content ID="RequirementsMain" ContentPlaceHolderID="MainContent" runat="server">
<section class="nx-req"><div class="nx-wrap">
<nav aria-label="Requirements navigation" class="mb-3">
<a class="nx-link me-3" href="MyRequirements.aspx">My requirements</a>
<a class="nx-link" href="FacilityAssessment.aspx">Facility assessments</a>
</nav>
<header class="nx-head"><h1>Facility assessment</h1><p class="mb-0">Record the condition of school facilities.</p></header>
<div aria-live="polite"><asp:Label ID="lblMessage" runat="server" Visible="false" /></div>
<div class="nx-card"><asp:Label runat="server" AssociatedControlID="ddlSchool" Text="School" /><asp:DropDownList runat="server" ID="ddlSchool" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="SchoolChanged" /></div><asp:Panel ID="pnlEdit" runat="server" CssClass="nx-card" Visible="false"><h2>Add assessment</h2><asp:Label runat="server" AssociatedControlID="txtFacility" Text="Facility name" /><asp:TextBox runat="server" ID="txtFacility" CssClass="form-control" MaxLength="150" /><asp:Label runat="server" AssociatedControlID="txtDescription" Text="Condition description" /><asp:TextBox runat="server" ID="txtDescription" CssClass="form-control" TextMode="MultiLine" Rows="4" MaxLength="1000" /><asp:Label runat="server" AssociatedControlID="ddlCondition" Text="Condition" /><asp:DropDownList runat="server" ID="ddlCondition" CssClass="form-select"  /><asp:Label runat="server" AssociatedControlID="txtRemarks" Text="Remarks (optional)" /><asp:TextBox runat="server" ID="txtRemarks" CssClass="form-control" TextMode="MultiLine" Rows="3" MaxLength="500" /><div class="nx-actions"><asp:Button runat="server" ID="btnSave" Text="Save assessment" OnClick="SaveAssessment" CssClass="nx-btn"  /></div></asp:Panel><div class="nx-card"><h2>Assessment history</h2><div class="table-responsive"><asp:GridView runat="server" ID="gridAssessments" AutoGenerateColumns="False" CssClass="table table-bordered table-hover mb-0" EmptyDataText="No records found."><Columns><asp:BoundField DataField="FacilityName" HeaderText="Facility" HtmlEncode="true" /><asp:BoundField DataField="ConditionStatus" HeaderText="Condition" HtmlEncode="true" /><asp:BoundField DataField="ConditionDescription" HeaderText="Description" HtmlEncode="true" /><asp:BoundField DataField="AssessmentDate" HeaderText="Date (UTC)" DataFormatString="{0:dd MMM yyyy HH:mm}" HtmlEncode="true" /><asp:BoundField DataField="Remarks" HeaderText="Remarks" HtmlEncode="true" /></Columns></asp:GridView></div></div>
</div></section>
</asp:Content>