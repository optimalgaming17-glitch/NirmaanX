<%@ Page Title="My requirements" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MyRequirements.aspx.cs" Inherits="NirmaanX.Web.Pages.Requirements.MyRequirements" %>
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
<header class="nx-head"><h1>My requirements</h1><p class="mb-0">Track drafts and submitted infrastructure needs.</p></header>
<div aria-live="polite"><asp:Label ID="lblMessage" runat="server" Visible="false" /></div>
<div class="nx-card"><asp:Label runat="server" AssociatedControlID="ddlSchool" Text="School" /><asp:DropDownList runat="server" ID="ddlSchool" CssClass="form-select" AutoPostBack="true" OnSelectedIndexChanged="SchoolChanged" /><div class="nx-actions"><asp:Button runat="server" ID="btnNew" Text="New requirement" OnClick="NewDraft" CssClass="nx-btn" Enabled="false" /></div></div><div class="nx-card"><h2>Requirements</h2><div class="table-responsive"><asp:GridView runat="server" ID="gridRequirements" AutoGenerateColumns="False" CssClass="table table-bordered table-hover mb-0" EmptyDataText="No records found." OnRowCommand="OpenRequirement"><Columns><asp:BoundField DataField="Title" HeaderText="Title" HtmlEncode="true" /><asp:BoundField DataField="CategoryName" HeaderText="Category" HtmlEncode="true" /><asp:BoundField DataField="Severity" HeaderText="Severity" HtmlEncode="true" /><asp:BoundField DataField="Urgency" HeaderText="Urgency" HtmlEncode="true" /><asp:BoundField DataField="RequirementStatus" HeaderText="Status" HtmlEncode="true" /><asp:BoundField DataField="CreatedAt" HeaderText="Created (UTC)" DataFormatString="{0:dd MMM yyyy HH:mm}" HtmlEncode="true" /><asp:TemplateField HeaderText="Action"><ItemTemplate><asp:LinkButton runat="server" Text="Open" CommandName="OpenRequirement" CommandArgument='<%# Eval("RequirementID") %>' CssClass="nx-link" CausesValidation="false" /></ItemTemplate></asp:TemplateField></Columns></asp:GridView></div></div>
</div></section>
</asp:Content>