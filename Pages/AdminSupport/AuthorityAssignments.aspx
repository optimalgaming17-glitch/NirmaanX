<%@ Page Title="Authority & assignments" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="AuthorityAssignments.aspx.cs" Inherits="NirmaanX.Web.Pages.AdminSupport.AuthorityAssignments" %>
<asp:Content ID="WorkflowHead" ContentPlaceHolderID="HeadContent" runat="server"><style>
.nx-v {background:#FCFBF9;padding:32px 0 55px;min-height:65vh;color:#0D2942}
.nx-v .nx-wrap {max-width:1180px;margin:auto;padding:0 22px}
.nx-v .nx-hero {position:relative;isolation:isolate;overflow:hidden;border-radius:16px;border-bottom:5px solid #DF9000;padding:36px;color:white;background:#0D2942;min-height:180px;display:flex;flex-direction:column;justify-content:center;box-shadow:0 14px 38px rgba(13,41,66,.15);margin-bottom:22px}
.nx-v .nx-hero img {position:absolute;z-index:-2;inset:0;width:100%;height:100%;object-fit:cover}
.nx-v .nx-hero:before {content:"";z-index:-1;position:absolute;inset:0;background:linear-gradient(90deg,#0d2942fa,#0d2942d9 60%,#0d294244)}
.nx-v .nx-hero h1 {font-size:clamp(1.8rem,4vw,2.7rem);font-weight:800;color:white;margin:7px 0}
.nx-v .nx-hero p {color:#f6f3e9;max-width:660px;margin:0}
.nx-v .nx-label {font-size:.78rem;letter-spacing:.12em;text-transform:uppercase;font-weight:800;color:#ffd58b}
.nx-v .nx-card {border:1px solid #dce3e9;background:white;border-radius:14px;padding:23px;margin-bottom:18px;box-shadow:0 5px 18px rgba(13,41,66,.06)}
.nx-v .nx-card h2 {margin:0 0 14px;font-size:1.3rem;font-weight:750;color:#0D2942}
.nx-v .nx-stats,.nx-v .nx-facts {display:grid;grid-template-columns:repeat(auto-fit,minmax(155px,1fr));gap:14px;margin-bottom:20px}
.nx-v .nx-stat {background:white;border:1px solid #dce3e9;border-left:4px solid #DF9000;border-radius:10px;padding:17px;color:#0D2942}
.nx-v .nx-stat strong {display:block;font-size:2rem;font-weight:800}
.nx-v .nx-fact {background:#f0f5f9;border-radius:8px;padding:12px}
.nx-v .nx-fact small {display:block;font-weight:bold;color:#526678}
.nx-v .nx-fact span {font-weight:bold}
.nx-v .nx-actions {display:flex;gap:10px;flex-wrap:wrap;margin:14px 0}
.nx-v .nx-btn {display:inline-flex;align-items:center;justify-content:center;min-height:44px;padding:10px 17px;border:1px solid #0D2942;border-radius:8px;text-decoration:none;font-weight:700;background:#0D2942;color:white;cursor:pointer}
.nx-v .nx-btn:hover {filter:brightness(1.1);color:white}
.nx-v .nx-btn:focus-visible,.nx-v input:focus-visible,.nx-v textarea:focus-visible {outline:3px solid #DF9000;outline-offset:2px}
.nx-v .nx-btn-alt {background:#DF9000;color:#0D2942;border-color:#DF9000}
.nx-v .nx-btn-danger {background:#9f2725;border-color:#9f2725}
.nx-v textarea {display:block;box-sizing:border-box;width:100%;padding:12px;border:1px solid #9fb1bf;border-radius:8px;min-height:100px}
.nx-v .nx-v-alert {display:block;padding:13px;border-radius:8px;margin:12px 0;font-weight:600}
.nx-v .nx-v-success {background:#e0f5e6;color:#125b29}
.nx-v .nx-v-error {background:#fce7e6;color:#8b2525}
.nx-v .nx-description {white-space:pre-wrap;overflow-wrap:anywhere}
.nx-v .table {width:100%;vertical-align:middle}
.nx-v .table th {background:#0D2942;color:white;white-space:nowrap}
.nx-v .nx-note {font-size:.91rem;color:#526678}
@media(max-width:620px){.nx-v .nx-hero{padding:24px}.nx-v .nx-card{padding:16px}.nx-v .nx-wrap{padding:0 13px}}

.nx-v .nx-nav {display:flex;gap:7px;flex-wrap:wrap;background:white;border:1px solid #dce3e9;border-radius:12px;padding:9px;margin-bottom:16px}
.nx-v .nx-nav a {flex:1 1 125px;display:flex;justify-content:center;align-items:center;min-height:44px;border-radius:7px;padding:8px;font-weight:700;background:#edf3f8;color:#0D2942;text-decoration:none;text-align:center}
.nx-v .nx-nav a[aria-current=page] {background:#0D2942;color:#fff}
.nx-v .nx-form {display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:15px;align-items:start}
.nx-v .nx-field label {display:block;font-weight:700;margin:0 0 6px}
.nx-v .nx-field input:not([type=submit]),.nx-v .nx-field select,.nx-v .nx-field textarea {width:100%;box-sizing:border-box;border-radius:8px;border:1px solid #9fb1bf;padding:10px 12px;min-height:44px;background:#fff;color:#0D2942}
.nx-v .nx-field {margin-bottom:12px}
.nx-v .nx-chip {display:inline-block;background:#e9f2f7;border-radius:18px;padding:7px 14px;font-weight:750}
</style></asp:Content>
<asp:Content ID="WorkflowMain" ContentPlaceHolderID="MainContent" runat="server"><section class="nx-v"><div class="nx-wrap">
<nav class="nx-nav" aria-label="Workflow modules"><a href="VerificationQueue.aspx">Verification</a><a href="PriorityAssessment.aspx">Priority</a><a href="AuthorityAssignments.aspx" aria-current="page">Authority</a><a href="SupportCommitments.aspx">Support</a><a href="ImplementationProgress.aspx">Progress</a><a href="ImpactRecords.aspx">Impact</a></nav><header class="nx-hero"><img src='<%= ResolveUrl("~/Assets/Images/Banners/banner-04.jpg") %>' alt="" /><span class="nx-label">NirmaanX · Delivery workflow</span><h1>Authority & assignments</h1><p>Map school needs to district authorities, assign responsible officers and monitor acceptance and completion.</p></header><asp:Label ID="lblMessage" runat="server" Visible="false" role="alert"/><div class="nx-card"><h2>Select requirement</h2><div class="nx-field"><asp:Label runat="server" AssociatedControlID="ddlRequirement" Text="Requirement"/><asp:DropDownList runat="server" ID="ddlRequirement" AutoPostBack="true" OnSelectedIndexChanged="RequirementChanged"/></div><asp:Button runat="server" ID="btnReload" Text="Refresh" OnClick="Reload" CssClass="nx-btn" CausesValidation="false"/><p class="nx-note">Only eligible requirements for your assigned role are shown.</p></div>
<asp:Panel ID="pnlWorkflow" runat="server" Visible="false"><div class="nx-card">Requirement status: <asp:Label ID="lblStatus" runat="server" CssClass="nx-chip"/></div>
<section class="nx-card"><h2>Authority mapping</h2><p class="nx-note">Administrator manages category/district mappings for the selected school requirement.</p><div class="nx-form"><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtDepartment" Text="Department name"/><asp:TextBox runat="server" ID="txtDepartment" MaxLength="200" TextMode="SingleLine" /></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtAuthority" Text="Authority name"/><asp:TextBox runat="server" ID="txtAuthority" MaxLength="200" TextMode="SingleLine" /></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtContact" Text="Contact details (optional)"/><asp:TextBox runat="server" ID="txtContact" MaxLength="500" TextMode="SingleLine" /></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="ddlMapping" Text="Matching mapping"/><asp:DropDownList runat="server" ID="ddlMapping"></asp:DropDownList></div></div><div class="nx-actions"><asp:Button runat="server" ID="btnMap" Text="Create mapping" CommandArgument="Map" OnClick="RunAction" CssClass="nx-btn " CausesValidation="false"/><asp:Button runat="server" ID="btnToggleMap" Text="Activate / deactivate selected mapping" CommandArgument="ToggleMap" OnClick="RunAction" CssClass="nx-btn nx-btn-alt" CausesValidation="false"/></div></section><section class="nx-card"><h2>Assignment workflow</h2><p class="nx-note">Administrator assigns prioritized requests; assigned authority representative accepts, starts, and finishes.</p><div class="nx-form"><div class="nx-field"><asp:Label runat="server" AssociatedControlID="ddlTarget" Text="Active authority representative"/><asp:DropDownList runat="server" ID="ddlTarget"></asp:DropDownList></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="ddlRecord" Text="Selected assignment"/><asp:DropDownList runat="server" ID="ddlRecord"></asp:DropDownList></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtRemarks" Text="Remarks (required for rejection/cancellation)"/><asp:TextBox runat="server" ID="txtRemarks" MaxLength="1000" TextMode="MultiLine" /></div></div><div class="nx-actions"><asp:Button runat="server" ID="btnAssign" Text="Assign to authority" CommandArgument="Assign" OnClick="RunAction" CssClass="nx-btn nx-btn-alt" CausesValidation="false"/><asp:Button runat="server" ID="btnAccept" Text="Accept assignment" CommandArgument="Accept" OnClick="RunAction" CssClass="nx-btn " CausesValidation="false"/><asp:Button runat="server" ID="btnStart" Text="Start implementation" CommandArgument="Start" OnClick="RunAction" CssClass="nx-btn " CausesValidation="false"/><asp:Button runat="server" ID="btnFinish" Text="Complete assignment" CommandArgument="Finish" OnClick="RunAction" CssClass="nx-btn " CausesValidation="false"/><asp:Button runat="server" ID="btnCancel" Text="Cancel assignment" CommandArgument="Cancel" OnClick="RunAction" CssClass="nx-btn nx-btn-danger" CausesValidation="false"/></div></section><section class="nx-card"><h2>Assignments</h2><div class="table-responsive"><asp:GridView runat="server" ID="gridRecords" AutoGenerateColumns="true" CssClass="table table-bordered table-hover" EmptyDataText="No records yet."/></div></section><section class="nx-card"><h2>Matching authority mappings</h2><div class="table-responsive"><asp:GridView runat="server" ID="gridSecondary" AutoGenerateColumns="true" CssClass="table table-bordered table-hover" EmptyDataText="No records yet."/></div></section>
</asp:Panel>
</div></section></asp:Content>