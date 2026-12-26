<%@ Page Title="Decision Insights" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="false" CodeBehind="DecisionInsights.aspx.cs" Inherits="NirmaanX.Web.Pages.Workspace.DecisionInsights" %>
<asp:Content ID="InsightsHead" ContentPlaceHolderID="HeadContent" runat="server">
<style>
.nx-insights{background:#f7f7f3;color:#0D2942;padding:28px 0 52px;min-height:70vh}
.nx-insights .wrap{max-width:1240px;margin:auto;padding:0 22px}
.nx-insights .hero{position:relative;isolation:isolate;overflow:hidden;border-radius:18px;background:#0D2942;color:#fff;padding:34px;border-bottom:5px solid #DF9000}
.nx-insights .hero img{position:absolute;inset:0;width:100%;height:100%;object-fit:cover;z-index:-2}
.nx-insights .hero:before{content:"";position:absolute;inset:0;z-index:-1;background:linear-gradient(90deg,#0d2942ff,#0d2942e8 55%,#0d29427a)}
.nx-insights .hero h1{color:white;font-size:clamp(1.8rem,4vw,3rem);margin:8px 0 12px;line-height:1.12}
.nx-insights .hero p{color:#fff;max-width:690px;margin:0 0 12px}
.nx-insights .eyebrow{color:#ffdb98;font-weight:800;text-transform:uppercase;letter-spacing:.15em;font-size:.75rem}
.nx-insights .hero a{display:inline-block;padding:9px 14px;border:1px solid #ffffff90;border-radius:8px;color:#fff;text-decoration:none;font-weight:700}
.nx-insights .filter{display:flex;align-items:end;gap:12px;flex-wrap:wrap;background:#fff;border:1px solid #dce4e9;border-radius:14px;padding:18px;margin:18px 0}
.nx-insights .filter label{display:block;font-weight:700;font-size:.81rem;margin:0 0 5px}
.nx-insights .filter select{max-width:100%;min-width:145px;padding:9px 12px;border:1px solid #b4c6d1;border-radius:7px;background:#fff;color:#0d2942}
.nx-insights .btnx{display:inline-block;padding:10px 14px;border:1px solid #0D2942;border-radius:8px;background:#0D2942;color:#fff;font-weight:700;text-decoration:none;cursor:pointer}
.nx-insights .secondary{background:white;color:#0D2942}.nx-insights .btnx:focus-visible,.nx-insights a:focus-visible{outline:3px solid #DF9000;outline-offset:3px}
.nx-insights .summary{display:grid;grid-template-columns:repeat(auto-fit,minmax(164px,1fr));gap:12px;margin-bottom:18px}
.nx-insights .kpi{background:white;border:1px solid #dce4e9;border-radius:13px;border-left:5px solid #DF9000;padding:16px;box-shadow:0 4px 12px #0d29420b}
.nx-insights .kpi b{display:block;font-size:clamp(1.5rem,3vw,2.1rem);line-height:1.2;margin:6px 0;color:#0D2942}
.nx-insights .kpi span{font-size:.8rem;font-weight:700}.nx-insights .kpi small,.nx-insights .subtitle{color:#506779;font-size:.83rem;line-height:1.45}
.nx-insights .grid{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:15px;margin-bottom:15px}
.nx-insights .panel{background:white;border:1px solid #dce4e9;border-radius:14px;padding:20px;min-width:0;box-shadow:0 5px 18px #0d29420b}
.nx-insights .panel h2{font-size:1.22rem;margin:0 0 5px;color:#0D2942}.nx-insights .panel h3{font-size:.95rem;margin:12px 0 5px}
.nx-insights .donut-wrap{display:flex;align-items:center;gap:22px;flex-wrap:wrap;margin:18px 0 0}
.nx-insights .donut{width:164px;height:164px;border-radius:100%;position:relative;display:grid;place-items:center;flex:none}
.nx-insights .donut .hole{width:105px;height:105px;border-radius:50%;background:#fff;display:flex;flex-direction:column;align-items:center;justify-content:center;font-size:.75rem}
.nx-insights .donut .hole b{font-size:1.8rem}.nx-insights .legend{flex:1;min-width:160px;list-style:none;padding:0;margin:0}
.nx-insights .legend li{display:flex;gap:8px;align-items:center;justify-content:space-between;padding:5px 0;font-size:.84rem}
.nx-insights .dot{width:12px;height:12px;display:inline-block;border-radius:3px;flex:none;margin-right:7px}
.nx-insights .bar-list{list-style:none;padding:0;margin:14px 0 0}
.nx-insights .bar-list li{margin:10px 0}.nx-insights .bar-label{display:flex;justify-content:space-between;gap:12px;font-size:.84rem}
.nx-insights .track{height:10px;border-radius:8px;background:#edf1f2;overflow:hidden;margin:5px 0}
.nx-insights .fill{height:100%;background:#14766c;border-radius:8px}.nx-insights .trend{width:100%;height:auto;min-height:170px;display:block;margin-top:12px}
.nx-insights .trend text{font-family:inherit;font-size:11px;fill:#526678}.nx-insights .trend .value{fill:#0D2942;font-weight:bold}
.nx-insights .decision{border-left:5px solid #c26039;background:#fffaf2;margin-bottom:15px}.nx-insights .decision h2{color:#0D2942}
.nx-insights .table-wrap{overflow-x:auto;margin-top:12px}.nx-insights table{width:100%;border-collapse:collapse;font-size:.86rem}
.nx-insights th,.nx-insights td{padding:10px;text-align:left;border-bottom:1px solid #dce4e9;vertical-align:top}.nx-insights th{background:#eaf1f4;color:#0D2942}.nx-insights .flag{font-weight:bold;color:#8a340e}
.nx-insights .empty{background:#f6f8f8;border:1px dashed #bac9ce;border-radius:8px;padding:14px;color:#526678}
.nx-insights .scope{margin:14px 0;color:#526678;font-size:.85rem;line-height:1.45}.nx-insights .error{color:#a1271c;background:#fff;padding:12px;border:1px solid #e8b0aa;border-radius:8px}
@media(max-width:760px){.nx-insights .grid{grid-template-columns:1fr}.nx-insights .hero{padding:24px}.nx-insights .wrap{padding:0 12px}.nx-insights .panel{padding:15px}}
@media print{.nx-insights .filter,.nx-insights .hero a,.nx-header,.nx-navbar,.nx-footer,.nx-topbar{display:none!important}.nx-insights{background:white;padding:0}.nx-insights .panel,.nx-insights .kpi{break-inside:avoid;box-shadow:none}.nx-insights .wrap{max-width:none;padding:0}.nx-insights .hero,.nx-insights .donut,.nx-insights .fill{print-color-adjust:exact;-webkit-print-color-adjust:exact}}
</style>
</asp:Content>
<asp:Content ID="InsightsMain" ContentPlaceHolderID="MainContent" runat="server">
<section class="nx-insights"><div class="wrap">
<header class="hero"><img src="~/Assets/Images/Banners/banner-02.jpg" runat="server" alt="" /><span class="eyebrow">NirmaanX &#183; Data visualization &amp; decision support</span><h1>Infrastructure intelligence</h1><p>See what needs attention, how work is moving and the outcomes recorded so far. Every figure comes from the live records available to your account.</p><a href="~/Pages/Workspace/WorkflowDashboard.aspx" runat="server">&#8592; Workflow dashboard</a></header>
<asp:Label ID="lblScope" CssClass="scope" runat="server" />
<asp:Panel ID="FilterPanel" runat="server" Visible="false" CssClass="filter">
<div><asp:Label runat="server" AssociatedControlID="ddlDistrict" Text="District" /><asp:DropDownList ID="ddlDistrict" runat="server"/></div>
<div><asp:Label runat="server" AssociatedControlID="ddlCategory" Text="Category" /><asp:DropDownList ID="ddlCategory" runat="server"/></div>
<div><asp:Label runat="server" AssociatedControlID="ddlPeriod" Text="Record period" /><asp:DropDownList ID="ddlPeriod" runat="server"><asp:ListItem Value="all" Text="All time"/><asp:ListItem Value="90" Text="Last 90 days"/><asp:ListItem Value="30" Text="Last 30 days"/></asp:DropDownList></div>
<asp:Button ID="btnFilter" CssClass="btnx" runat="server" Text="Apply filters" CausesValidation="false" OnClick="Filter_Click"/>
<asp:Button ID="btnExport" CssClass="btnx secondary" runat="server" Text="Export CSV" CausesValidation="false" OnClick="Export_Click"/>
<button class="btnx secondary" type="button" onclick="window.print()">Print report</button>
</asp:Panel>
<asp:Label ID="lblError" runat="server" CssClass="error" Visible="false" />
<asp:Literal ID="litReport" runat="server" />
</div></section>
</asp:Content>
