<%@ Page Title="Priority assessment" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="PriorityAssessment.aspx.cs" Inherits="NirmaanX.Web.Pages.AdminSupport.PriorityAssessment" %>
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
.nx-v .nx-next {padding:16px 19px;margin:0 0 18px;border-radius:10px;border-left:5px solid #DF9000;background:#fff3d9;color:#0D2942;font-weight:650;line-height:1.55}
.nx-v .nx-card {overflow:hidden}.nx-v .table-responsive {overflow-x:auto}.nx-v .table td {min-width:92px;max-width:330px;overflow-wrap:anywhere;padding:12px}.nx-v .table th {font-size:.88rem;padding:12px;white-space:normal}.nx-v .nx-field label {font-size:.9rem}.nx-v .nx-actions {align-items:center}
.nx-v .nx-btn[disabled] {opacity:.55;cursor:not-allowed}.nx-v .nx-nav a {border:1px solid #ccd9e4}.nx-v .nx-nav a:hover {background:#dfe9f1}.nx-v .nx-nav a[aria-current=page]:hover {background:#0D2942}
</style></asp:Content>
<asp:Content ID="WorkflowMain" ContentPlaceHolderID="MainContent" runat="server"><section class="nx-v"><div class="nx-wrap">
<nav class="nx-nav" aria-label="Workflow modules"><a href="../Workspace/WorkflowDashboard.aspx">Dashboard</a><a href="VerificationQueue.aspx">Verification</a><a href="PriorityAssessment.aspx" aria-current="page">Priority</a></nav><header class="nx-hero"><img src='<%= ResolveUrl("~/Assets/Images/Banners/banner-04.jpg") %>' alt="" /><span class="nx-label">NirmaanX &#183; Delivery workflow</span><h1>Priority assessment</h1><p>Assess five measurable factors and produce a transparent priority score from 0 to 100.</p></header><asp:Label ID="lblMessage" runat="server" Visible="false" role="alert"/><div class="nx-card"><h2>Select requirement</h2><div class="nx-field"><asp:Label runat="server" AssociatedControlID="ddlRequirement" Text="Requirement"/><asp:DropDownList runat="server" ID="ddlRequirement" AutoPostBack="true" OnSelectedIndexChanged="RequirementChanged"/></div><asp:Button runat="server" ID="btnReload" Text="Refresh" OnClick="Reload" CssClass="nx-btn" CausesValidation="false"/><p class="nx-note">Only eligible requirements for your assigned role are shown.</p></div>
<asp:Panel ID="pnlWorkflow" runat="server" Visible="false"><div class="nx-card">Requirement status: <asp:Label ID="lblStatus" runat="server" CssClass="nx-chip"/></div><asp:Label ID="lblNext" runat="server" CssClass="nx-next" role="status" style="display:block"/>
<asp:Panel runat="server" ID="pnlPriorityInput"><section class="nx-card"><h2>Five-factor score</h2><p class="nx-note">Database calculates the total and priority automatically: 0-25 Low, 26-50 Medium, 51-75 High, 76-100 Critical. Only Verified requirements can be scored.</p><div class="nx-form"><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtSeverity" Text="Severity score (0-20)"/><asp:TextBox runat="server" ID="txtSeverity" MaxLength="2" TextMode="Number" min="0" max="20" step="1"/></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtUrgency" Text="Urgency score (0-20)"/><asp:TextBox runat="server" ID="txtUrgency" MaxLength="2" TextMode="Number" min="0" max="20" step="1"/></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtSafety" Text="Safety risk score (0-20)"/><asp:TextBox runat="server" ID="txtSafety" MaxLength="2" TextMode="Number" min="0" max="20" step="1"/></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtBeneficiaries" Text="Beneficiary score (0-20)"/><asp:TextBox runat="server" ID="txtBeneficiaries" MaxLength="2" TextMode="Number" min="0" max="20" step="1"/></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtFacility" Text="Facility score (0-20)"/><asp:TextBox runat="server" ID="txtFacility" MaxLength="2" TextMode="Number" min="0" max="20" step="1"/></div><div class="nx-field"><asp:Label runat="server" AssociatedControlID="txtRemarks" Text="Assessment remarks (optional)"/><asp:TextBox runat="server" ID="txtRemarks" MaxLength="1000" TextMode="MultiLine" /></div></div><div class="nx-actions"><asp:Button runat="server" ID="btnAssess" Text="Save priority assessment" CommandArgument="Assess" OnClick="RunAction" CssClass="nx-btn nx-btn-alt" CausesValidation="false"/></div></section></asp:Panel><section class="nx-card"><h2>Priority assessment history</h2><div class="table-responsive"><asp:GridView runat="server" ID="gridRecords" AutoGenerateColumns="true" CssClass="table table-bordered table-hover" EmptyDataText="No records yet."/></div></section>
</asp:Panel>
</div></section></asp:Content>