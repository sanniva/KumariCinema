<%@ Page Title="Theater Movie Schedule" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="TheaterCityHallMovie.aspx.cs" Inherits="KumariCinema.ComplexForms.TheaterCityHallMovie" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

<link rel="preconnect" href="https://fonts.googleapis.com">
<link href="https://fonts.googleapis.com/css2?family=Inter:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
<asp:ScriptManager ID="ScriptManager1" runat="server" />

<style>
/* ══════════════════════════════════════════════════
   EXACT Movie Occupancy Styles
   ══════════════════════════════════════════════════ */
:root {
    --g: #D4AF37;
    --p: #6B4F8F;
    --dark: #0A0A0F;
    --surf: #14141C;
    --txt: #F0F0F0;
    --dim: #A0A0B0;
    --bdr: rgba(212,175,55,0.15);
    --bdr2: rgba(255,255,255,0.05);
}
*, *::before, *::after { box-sizing: border-box; }
body {
    background: var(--dark);
    color: var(--txt);
    font-family: 'Inter', sans-serif;
    font-size: 14px;
    -webkit-font-smoothing: antialiased;
}
.kc-wrap { max-width: 1380px; margin: 0 auto; padding: 1.75rem 1.5rem 3rem; }

/* Movie Occupancy exact classes */
.cg { color: var(--g) !important; }
.cd { color: var(--dim) !important; }

/* CARDS - exactly like Movie Occupancy */
.cc { 
    background: var(--surf); 
    border: 1px solid var(--bdr); 
    border-radius: 6px; 
    overflow: hidden; 
    margin-bottom: 1.25rem; 
}
.cc-header { 
    padding: .75rem 1.25rem; 
    border-bottom: 1px solid var(--bdr); 
    background: rgba(0,0,0,.2); 
    display: flex;
    align-items: center;
    justify-content: space-between;
}
.cc-header h4 { 
    color: var(--txt); 
    font-family: 'Inter', sans-serif;
    font-size: .8rem; 
    font-weight: 500; 
    text-transform: uppercase; 
    letter-spacing: .5px; 
    display: flex; 
    align-items: center; 
    margin: 0; 
}
.cc-header h4 i { 
    color: var(--g); 
    margin-right: .5rem; 
}
.cc-body { 
    padding: 1.3rem; 
}

/* FORM - exactly like Movie Occupancy */
.cfl { 
    display: block; 
    color: var(--dim); 
    font-family: 'Inter', sans-serif;
    font-size: .7rem; 
    margin-bottom: .2rem; 
    text-transform: uppercase; 
    letter-spacing: .5px; 
}
.cfc { 
    width: 100%; 
    padding: .5rem .8rem; 
    background: rgba(0,0,0,.3); 
    border: 1px solid var(--bdr2); 
    border-radius: 4px; 
    color: var(--txt); 
    font-family: 'Inter', sans-serif;
    font-size: .85rem; 
}
.cfc:focus { 
    outline: none; 
    border-color: var(--g); 
}
.cfc option { 
    background: var(--surf); 
    color: var(--txt); 
    font-family: 'Inter', sans-serif;
}

/* BUTTONS - exactly like Movie Occupancy */
.cbg { 
    background: var(--g); 
    color: #0A0A0F; 
    border: 1px solid var(--g); 
    padding: .5rem 1.5rem; 
    border-radius: 4px; 
    font-family: 'Inter', sans-serif;
    font-size: .8rem; 
    font-weight: 600; 
    cursor: pointer; 
    transition: all .2s; 
    width: 100%;
}
.cbg:hover { 
    background: transparent; 
    color: var(--g); 
}

/* ALERT - exactly like Movie Occupancy */
.alert-err { 
    background: rgba(255,0,0,.12); 
    border-left: 4px solid #FF0000; 
    color: #FF5555; 
    padding: .75rem 1.25rem; 
    border-radius: 4px; 
    font-family: 'Inter', sans-serif;
    font-size: .85rem; 
    margin-bottom: 1.25rem; 
}

/* INFO BLOCKS - exactly like Movie Occupancy */
.info-block { 
    display: flex; 
    flex-direction: column; 
    padding: .6rem .8rem; 
    background: rgba(0,0,0,.2); 
    border: 1px solid var(--bdr2); 
    border-radius: 4px; 
}
.info-label { 
    font-family: 'Inter', sans-serif;
    font-size: .65rem; 
    color: var(--dim); 
    text-transform: uppercase; 
    letter-spacing: .5px; 
    margin-bottom: .25rem; 
}
.info-val { 
    font-family: 'Inter', sans-serif;
    font-size: .9rem; 
    color: var(--txt); 
}
.info-val.cg { 
    color: var(--g); 
}

/* TABLE - exactly like Movie Occupancy */
.table-responsive { 
    overflow-x: auto; 
}
.ct { 
    width: 100%; 
    border-collapse: collapse; 
    font-size: .78rem; 
}
.ct thead th { 
    background: rgba(0,0,0,.3); 
    color: var(--dim); 
    font-family: 'Inter', sans-serif;
    font-size: .63rem; 
    font-weight: 500; 
    text-transform: uppercase; 
    letter-spacing: .5px; 
    border-bottom: 1px solid var(--bdr); 
    padding: .75rem .5rem; 
    white-space: nowrap; 
}
.ct thead th:first-child { 
    padding-left: 1.3rem; 
}
.ct thead th:last-child { 
    padding-right: 1.3rem; 
}
.ct tbody td { 
    padding: .75rem .5rem; 
    border-bottom: 1px solid var(--bdr2); 
    vertical-align: middle; 
    white-space: nowrap; 
    color: var(--txt); 
    font-family: 'Inter', sans-serif;
    font-size: .78rem; 
}
.ct tbody td:first-child { 
    padding-left: 1.3rem; 
}
.ct tbody td:last-child { 
    padding-right: 1.3rem; 
}
.ct tbody tr:last-child td { 
    border-bottom: none; 
}
.ct-row:hover td { 
    background: rgba(255,255,255,.02); 
}

/* BADGES - exactly like Movie Occupancy */
.kb { 
    display: inline-block; 
    padding: .2rem .7rem; 
    border-radius: 20px; 
    font-family: 'Inter', sans-serif;
    font-size: .62rem; 
    font-weight: 600; 
    border: 1px solid transparent; 
    text-transform: uppercase; 
    white-space: nowrap; 
}
.b-rating { 
    background: rgba(107,79,143,.2); 
    color: #8A6EAA; 
    border-color: #6B4F8F; 
}
.b-imax { 
    background: rgba(76,201,240,.12); 
    color: #4cc9f0; 
    border-color: #4cc9f0; 
}
.b-3d { 
    background: rgba(212,175,55,.12); 
    color: var(--g); 
    border-color: var(--g); 
}
.b-standard { 
    background: rgba(160,160,176,.1); 
    color: var(--dim); 
    border-color: var(--dim); 
}
.b-vip { 
    background: rgba(107,79,143,.2); 
    color: #8A6EAA; 
    border-color: #6B4F8F; 
}
.b-scheduled { 
    background: rgba(76,201,240,.12); 
    color: #4cc9f0; 
    border-color: #4cc9f0; 
}
.b-completed { 
    background: rgba(212,175,55,.12); 
    color: var(--g); 
    border-color: var(--g); 
}
.b-cancelled { 
    background: rgba(239,35,60,.12); 
    color: #ef233c; 
    border-color: #ef233c; 
}

/* SEAT CLASSES - exactly like Movie Occupancy */
.seats-ok { 
    color: #4cc9f0; 
    font-weight: 600; 
    font-family: 'Inter', sans-serif;
}
.seats-low { 
    color: #ffc107; 
    font-weight: 600; 
    font-family: 'Inter', sans-serif;
}
.seats-none { 
    color: #ef233c; 
    font-weight: 600; 
    font-family: 'Inter', sans-serif;
}

/* TITLE STYLES - exactly like Movie Occupancy */
.tc-title { 
    color: var(--g); 
    font-weight: 500; 
    font-family: 'Inter', sans-serif;
    font-size: .78rem; 
    max-width: 160px; 
    overflow: hidden; 
    text-overflow: ellipsis; 
    display: block; 
}
.tc-time { 
    color: var(--g); 
    font-weight: 500; 
    font-family: 'Inter', sans-serif;
}
.tc-price { 
    color: #4cc9f0; 
    font-weight: 500; 
    font-family: 'Inter', sans-serif;
}

/* MISC */
.kc-pill { 
    background: rgba(212,175,55,.12); 
    border: 1px solid var(--bdr); 
    color: var(--g); 
    border-radius: 20px; 
    padding: .2rem .8rem; 
    font-family: 'Inter', sans-serif;
    font-size: .62rem; 
    font-weight: 600; 
    letter-spacing: .5px; 
}
.kc-empty { 
    text-align: center; 
    padding: 3.5rem 1.5rem; 
    color: var(--dim); 
    font-family: 'Inter', sans-serif;
}
.kc-empty i { 
    font-size: 2.8rem; 
    display: block; 
    margin-bottom: .6rem; 
    opacity: .3; 
    color: var(--g); 
}
.kc-empty p { 
    font-size: .82rem; 
    margin: 0; 
    font-family: 'Inter', sans-serif;
}

/* ── FIX: Force navbar dropdown above UpdatePanel stacking context ── */
.custom-navbar {
    z-index: 99999 !important;
}
.custom-navbar .dropdown-menu {
    position: fixed !important;
    top: 64px !important;
    z-index: 99999 !important;
    display: none;
}
.custom-navbar .dropdown:hover .dropdown-menu {
    display: block !important;
}

/* Responsive adjustments */
@media (max-width: 768px) {
    .cbg { margin-top: 0.5rem; }
    .custom-navbar .dropdown-menu {
        position: absolute !important;
        top: 100% !important;
    }
}
</style>

<div class="kc-wrap">

    <!-- PAGE HEADER - Exactly like Movie Occupancy -->
    <div class="d-flex justify-content-between align-items-center mb-3">
        <div>
            <h1 style="font-family: 'Inter', sans-serif; font-size:1.8rem; font-weight:400; margin:0 0 0.25rem 0;">
                <span class="cg">THEATER</span> MOVIE SCHEDULE
            </h1>
            <p class="cd small mb-0" style="font-family: 'Inter', sans-serif; font-size:.75rem; font-weight:300; letter-spacing:1.5px; text-transform:uppercase;">
                VIEW MOVIES & SHOWTIMES BY THEATER / CITY / HALL
            </p>
        </div>
    </div>

    <%-- Single outer UpdatePanel wraps everything so Search + dropdowns all update together --%>
    <asp:UpdatePanel ID="upMain" runat="server" UpdateMode="Always">
    <ContentTemplate>

        <!-- ERROR -->
        <asp:Panel ID="pnlError" runat="server" Visible="false">
            <div class="alert-err">
                <i class="bi bi-exclamation-triangle-fill me-2"></i>
                <asp:Label ID="lblError" runat="server" style="font-family: 'Inter', sans-serif;" />
            </div>
        </asp:Panel>

        <!-- SEARCH CARD -->
        <div class="cc">
            <div class="cc-header">
                <h4><i class="bi bi-building"></i> SELECT THEATER</h4>
            </div>
            <div class="cc-body">
                <div class="row g-2 align-items-end">
                    <div class="col-12 col-md-3">
                        <label class="cfl">CITY</label>
                        <asp:DropDownList ID="ddlCity" runat="server" CssClass="cfc"
                            AutoPostBack="true" OnSelectedIndexChanged="ddlCity_Changed" />
                    </div>
                    <div class="col-12 col-md-4">
                        <label class="cfl">THEATER</label>
                        <asp:DropDownList ID="ddlTheater" runat="server" CssClass="cfc"
                            AutoPostBack="true" OnSelectedIndexChanged="ddlTheater_Changed" />
                    </div>
                    <div class="col-12 col-md-3">
                        <label class="cfl">HALL</label>
                        <asp:DropDownList ID="ddlHall" runat="server" CssClass="cfc" />
                    </div>
                    <div class="col-12 col-md-2">
                        <label class="cfl">&nbsp;</label>
                        <asp:Button ID="btnSearch" runat="server" Text="SEARCH" CssClass="cbg" OnClick="btnSearch_Click" />
                    </div>
                </div>
            </div>
        </div>

        <!-- RESULTS -->
        <asp:Panel ID="pnlResults" runat="server" Visible="false">

            <!-- Theater Info -->
            <div class="cc">
                <div class="cc-header">
                    <h4><i class="bi bi-building-fill"></i> THEATER INFO</h4>
                    <span class="kc-pill"><asp:Label ID="lblResultCount" runat="server" /> SHOWTIMES</span>
                </div>
                <div class="cc-body">
                    <div class="row g-2">
                        <div class="col-6 col-md-3">
                            <div class="info-block">
                                <span class="info-label">THEATER</span>
                                <span class="info-val cg"><asp:Label ID="lblTheaterName" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-6 col-md-3">
                            <div class="info-block">
                                <span class="info-label">CITY</span>
                                <span class="info-val"><asp:Label ID="lblCity" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-6 col-md-3">
                            <div class="info-block">
                                <span class="info-label">PHONE</span>
                                <span class="info-val"><asp:Label ID="lblPhone" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-6 col-md-3">
                            <div class="info-block">
                                <span class="info-label">HALL FILTER</span>
                                <span class="info-val"><asp:Label ID="lblHallFilter" runat="server" /></span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Movies & Showtimes table -->
            <div class="cc">
                <div class="cc-header">
                    <h4><i class="bi bi-film"></i> MOVIES & SHOWTIMES</h4>
                </div>
                <div class="table-responsive">
                    <table class="ct">
                        <thead>
                            <tr>
                                <th class="ps-3">MOVIE</th>
                                <th>LANGUAGE</th>
                                <th>RATING</th>
                                <th>DURATION</th>
                                <th>HALL</th>
                                <th>TYPE</th>
                                <th>CAPACITY</th>
                                <th>SHOW DATE</th>
                                <th>SHOW TIME</th>
                                <th>BASE PRICE</th>
                                <th>AVAIL. SEATS</th>
                                <th class="pe-3">STATUS</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptSchedule" runat="server">
                                <ItemTemplate>
                                    <tr class="ct-row">
                                        <td class="ps-3"><span class="tc-title" title='<%# Eval("TITLE") %>'><%# Eval("TITLE") %></span></td>
                                        <td style="font-family: 'Inter', sans-serif;"><%# Eval("LANGUAGE") %></td>
                                        <td><span class="kb b-rating"><%# Eval("RATING") %></span></td>
                                        <td style="font-family: 'Inter', sans-serif;"><%# Eval("DURATION") %> MIN</td>
                                        <td style="font-family: 'Inter', sans-serif;"><%# Eval("HALL_NAME") %></td>
                                        <td>
                                            <span class='kb b-<%# Eval("HALL_TYPE").ToString().ToLower().Replace("-","").Replace(" ","") %>'>
                                                <%# Eval("HALL_TYPE") %>
                                            </span>
                                        </td>
                                        <td style="font-family: 'Inter', sans-serif;"><%# Eval("HALL_CAPACITY") %></td>
                                        <td style="font-family: 'Inter', sans-serif;"><%# Convert.ToDateTime(Eval("SHOW_DATE")).ToString("yyyy-MM-dd") %></td>
                                        <td><span class="tc-time"><%# Eval("SHOW_TIME") %></span></td>
                                        <td><span class="tc-price">रू <%# Eval("BASE_PRICE", "{0:N0}") %></span></td>
                                        <td><span class='<%# GetSeatCssClass(Eval("AVAILABLE_SEATS")) %>'><%# Eval("AVAILABLE_SEATS") %></span></td>
                                        <td class="pe-3"><span class='kb b-<%# Eval("SHOW_STATUS").ToString().ToLower() %>'><%# Eval("SHOW_STATUS") %></span></td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                        </tbody>
                    </table>
                    <asp:Panel ID="pnlNoData" runat="server" Visible="false">
                        <div class="kc-empty">
                            <i class="bi bi-calendar-x"></i>
                            <p>NO MOVIES FOUND FOR THIS SELECTION.</p>
                        </div>
                    </asp:Panel>
                </div>
            </div>

        </asp:Panel>

    </ContentTemplate>
    </asp:UpdatePanel>

</div>

<script type="text/javascript">
    function fixDropdowns() {
        document.querySelectorAll('.custom-navbar .dropdown').forEach(function (dd) {
            var menu = dd.querySelector('.dropdown-menu');
            if (menu) menu.style.left = dd.getBoundingClientRect().left + 'px';
        });
    }
    fixDropdowns();
    window.addEventListener('resize', fixDropdowns);
    // Re-run after every UpdatePanel partial postback
    if (typeof Sys !== 'undefined') {
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(fixDropdowns);
    }
</script>

</asp:Content>
