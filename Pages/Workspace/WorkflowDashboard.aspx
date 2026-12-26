<%@ Page Title="Workflow dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="WorkflowDashboard.aspx.cs" Inherits="NirmaanX.Web.Pages.Workspace.WorkflowDashboard" %>
<asp:Content ID="DashboardHead" ContentPlaceHolderID="HeadContent" runat="server">
<style>
.nx-ws{background:#FCFBF9;color:#0D2942;padding:32px 0 55px;min-height:65vh}.nx-ws .wrap{max-width:1180px;margin:auto;padding:0 22px}
.nx-ws .hero{position:relative;isolation:isolate;overflow:hidden;min-height:200px;border-radius:16px;border-bottom:5px solid #DF9000;background:#0D2942;color:white;padding:35px;display:flex;flex-direction:column;justify-content:center;box-shadow:0 10px 30px #0d294222}
.nx-ws .hero img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;z-index:-2}
.nx-ws .hero:before{content:"";position:absolute;inset:0;z-index:-1;background:linear-gradient(90deg,#0d2942fa 0%,#0d2942e0 50%,#0d29424d)}
.nx-ws .hero h1{color:white;font-size:clamp(1.8rem,4vw,2.7rem);margin:7px 0}.nx-ws .hero p{color:#fff;max-width:640px}.nx-ws .kicker{color:#ffd58b;text-transform:uppercase;font-size:.8rem;font-weight:800;letter-spacing:.12em}
.nx-ws .group{margin:25px 0}.nx-ws .group h2{font-size:1.4rem;margin:0 0 12px}.nx-ws .group small{display:block;color:#526678;font-weight:700;margin-bottom:5px}.nx-ws .grid{display:grid;grid-template-columns:repeat(auto-fit,minmax(230px,1fr));gap:14px}
.nx-ws .card{display:flex;flex-direction:column;background:white;color:#0D2942;text-decoration:none;padding:20px;border:1px solid #dce3e9;border-radius:12px;border-top:4px solid #DF9000;min-height:130px;box-shadow:0 4px 15px #0d29420d}
.nx-ws .card:hover,.nx-ws .card:focus-visible{outline:2px solid #DF9000;box-shadow:0 6px 20px #0d294221}.nx-ws .card strong{font-size:1.1rem}.nx-ws .card p{color:#526678;flex:1;margin:8px 0}.nx-ws .card span{font-weight:bold;color:#0D2942}
.nx-ws .note{color:#526678;margin-top:14px}.nx-ws .button{display:inline-block;border-radius:8px;background:#0D2942;color:white;padding:12px 20px;text-decoration:none;font-weight:700;margin-top:14px}
</style>
</asp:Content>
<asp:Content ID="DashboardMain" ContentPlaceHolderID="MainContent" runat="server">
<section class="nx-ws"><div class="wrap">
<header class="hero"><img src="~/Assets/Images/Banners/banner-02.jpg" runat="server" alt="" /><span class="kicker">NirmaanX · Unified workflow</span><h1>Your workflow dashboard</h1><p>Welcome, <asp:Label ID="lblName" runat="server"/>. Open the tasks available to your account without typing page addresses.</p></header>
<asp:Panel ID="SchoolPanel" runat="server" Visible="false"><section class="group"><small>School representative</small><h2>School infrastructure</h2><div class="grid"><a class="card" href="~/Pages/Requirements/MyRequirements.aspx" runat="server"><strong>My requirements</strong><p>Submit and track your school's infrastructure needs.</p><span>Open workspace &#8594;</span></a>
<a class="card" href="~/Pages/Requirements/FacilityAssessment.aspx" runat="server"><strong>Facility assessment</strong><p>Record school facility conditions.</p><span>Open workspace &#8594;</span></a></div></section></asp:Panel>
<asp:Panel ID="VerifierPanel" runat="server" Visible="false"><section class="group"><small>Verifier</small><h2>Verification desk</h2><div class="grid"><a class="card" href="~/Pages/AdminSupport/VerificationQueue.aspx" runat="server"><strong>Review queue</strong><p>Review submitted requirements and evidence.</p><span>Open workspace &#8594;</span></a>
<a class="card" href="~/Pages/AdminSupport/PriorityAssessment.aspx" runat="server"><strong>Priority assessment</strong><p>Score verified requests and see priority.</p><span>Open workspace &#8594;</span></a></div></section></asp:Panel>
<asp:Panel ID="AdminPanel" runat="server" Visible="false"><section class="group"><small>Administrator</small><h2>Coordination desk</h2><div class="grid"><a class="card" href="~/Pages/AdminSupport/AuthorityAssignments.aspx" runat="server"><strong>Authority mapping &amp; assignment</strong><p>Map, assign and monitor requests.</p><span>Open workspace &#8594;</span></a>
<a class="card" href="~/Pages/AdminSupport/SupportCommitments.aspx" runat="server"><strong>Support approvals</strong><p>Accept or reject proposed commitments.</p><span>Open workspace &#8594;</span></a>
<a class="card" href="~/Pages/AdminSupport/ImplementationProgress.aspx" runat="server"><strong>Implementation progress</strong><p>Track activities and evidence.</p><span>Open workspace &#8594;</span></a>
<a class="card" href="~/Pages/AdminSupport/ImpactRecords.aspx" runat="server"><strong>Impact &amp; closure</strong><p>Record outcomes and close completed requests.</p><span>Open workspace &#8594;</span></a></div></section></asp:Panel>
<asp:Panel ID="AuthorityPanel" runat="server" Visible="false"><section class="group"><small>Authority representative</small><h2>Authority desk</h2><div class="grid"><a class="card" href="~/Pages/AdminSupport/AuthorityAssignments.aspx" runat="server"><strong>My assignments</strong><p>Accept or start assigned requirements.</p><span>Open workspace &#8594;</span></a>
<a class="card" href="~/Pages/AdminSupport/ImplementationProgress.aspx" runat="server"><strong>Activities &amp; progress</strong><p>Plan work and report progress.</p><span>Open workspace &#8594;</span></a>
<a class="card" href="~/Pages/AdminSupport/ImpactRecords.aspx" runat="server"><strong>Record impact</strong><p>Report completed work and beneficiaries.</p><span>Open workspace &#8594;</span></a></div></section></asp:Panel>
<asp:Panel ID="SupportPanel" runat="server" Visible="false"><section class="group"><small>Supporter</small><h2>Supporter desk</h2><div class="grid"><a class="card" href="~/Pages/AdminSupport/SupportCommitments.aspx" runat="server"><strong>My support commitments</strong><p>Propose, track and fulfill your commitments.</p><span>Open workspace &#8594;</span></a></div></section></asp:Panel>
<p class="note">Available workflows depend on your signed-in role. Each page checks record-level permissions independently.</p>
<a class="button" href="~/Pages/Account/Login.aspx" runat="server">Switch account</a>
</div></section>
</asp:Content>