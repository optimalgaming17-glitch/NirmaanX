<%@ Page Title="Requirement review" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="VerificationDetails.aspx.cs" Inherits="NirmaanX.Web.Pages.AdminSupport.VerificationDetails" %>
<asp:Content ID="VerificationHead" ContentPlaceHolderID="HeadContent" runat="server"><style>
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
</style></asp:Content>
<asp:Content ID="VerificationMain" ContentPlaceHolderID="MainContent" runat="server">
<section class="nx-v"><div class="nx-wrap"><header class="nx-hero"><img src='<%= ResolveUrl("~/Assets/Images/Banners/banner-03.jpg") %>' alt="" /><span class="nx-label">Verification &amp; Support &#183; NirmaanX</span><h1>Requirement review</h1><p>Inspect the submitted information and evidence before making a decision.</p></header><div class="nx-actions"><a href="../Workspace/WorkflowDashboard.aspx" class="nx-btn">Dashboard</a><a href="VerificationQueue.aspx" class="nx-btn">Verification queue</a></div>
<asp:Label ID="lblMessage" runat="server" Visible="false" role="alert"/>
<asp:Panel ID="panelRecord" runat="server" Visible="false">
<div class="nx-card" style="margin-top:18px"><h2><asp:Label ID="lblTitle" runat="server" /></h2><p><asp:Label ID="lblSchool" runat="server" /></p>
<div class="nx-facts"><div class="nx-fact"><small>Category</small><asp:Label ID="lblCategory" runat="server" /></div><div class="nx-fact"><small>Status</small><asp:Label ID="lblStatus" runat="server" /></div><div class="nx-fact"><small>Severity</small><asp:Label ID="lblSeverity" runat="server" /></div><div class="nx-fact"><small>Urgency</small><asp:Label ID="lblUrgency" runat="server" /></div><div class="nx-fact"><small>Beneficiaries</small><asp:Label ID="lblBeneficiaries" runat="server" /></div><div class="nx-fact"><small>Submitted</small><asp:Label ID="lblSubmitted" runat="server" /></div></div>
<h3>Reported need</h3><p class="nx-description"><asp:Label ID="lblDescription" runat="server" /></p></div>
<div class="nx-card"><h2>Supporting evidence</h2><p class="nx-note">Download authorized evidence for review.</p><div class="table-responsive"><asp:GridView ID="gridEvidence" runat="server" AutoGenerateColumns="false" OnRowCommand="DownloadEvidence" CssClass="table table-bordered" EmptyDataText="No evidence attached."><Columns>
<asp:BoundField DataField="FileName" HeaderText="File" HtmlEncode="true"/><asp:BoundField DataField="Description" HeaderText="Description" HtmlEncode="true"/><asp:BoundField DataField="FileSizeBytes" HeaderText="Bytes" HtmlEncode="true"/>
<asp:TemplateField HeaderText="Action"><ItemTemplate><asp:LinkButton runat="server" Text="Download" CommandName="DownloadEvidence" CommandArgument='<%# Eval("EvidenceID") %>' CausesValidation="false"/></ItemTemplate></asp:TemplateField>
</Columns></asp:GridView></div></div>
<div class="nx-card"><h2>Review decision</h2><asp:Button ID="btnStart" runat="server" Text="Start review" CommandArgument="UnderReview" OnClick="ChangeStatus" CssClass="nx-btn"/>
<asp:Panel ID="panelDecision" runat="server" Visible="false"><asp:Label runat="server" AssociatedControlID="txtRemarks" Text="Decision remarks (required for rejection or clarification)"/><asp:TextBox ID="txtRemarks" runat="server" TextMode="MultiLine" MaxLength="1000" Rows="4"/>
<div class="nx-actions"><asp:Button ID="btnVerify" runat="server" Text="Verify requirement" CommandArgument="Verified" OnClick="ChangeStatus" CssClass="nx-btn"/><asp:Button ID="btnClarify" runat="server" Text="Request clarification" CommandArgument="ClarificationRequested" OnClick="ChangeStatus" CssClass="nx-btn nx-btn-alt"/><asp:Button ID="btnReject" runat="server" Text="Reject" CommandArgument="Rejected" OnClick="ChangeStatus" CssClass="nx-btn nx-btn-danger"/></div></asp:Panel></div>
<div class="nx-card"><h2>Decision history</h2><div class="table-responsive"><asp:GridView ID="gridDecisions" runat="server" AutoGenerateColumns="false" CssClass="table table-bordered" EmptyDataText="No verification decision recorded."><Columns><asp:BoundField DataField="VerificationStatus" HeaderText="Decision" HtmlEncode="true"/><asp:BoundField DataField="VerifierName" HeaderText="Verifier" HtmlEncode="true"/><asp:BoundField DataField="Remarks" HeaderText="Remarks" HtmlEncode="true"/><asp:BoundField DataField="VerificationDate" HeaderText="Date (UTC)" DataFormatString="{0:dd MMM yyyy HH:mm}" HtmlEncode="true"/></Columns></asp:GridView></div></div>
</asp:Panel></div></section>
</asp:Content>