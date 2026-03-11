<%@ Page Title="Movie Occupancy Performer" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="MovieOccupancy.aspx.cs" Inherits="KumariCinema.ComplexForms.MovieOccupancy" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <div style="display:flex;flex-direction:column;width:100%;">

        <!-- Header -->
        <div class="d-flex justify-content-between align-items-center mb-3">
            <div>
                <h1 style="font-size:1.8rem;font-weight:400;margin:0 0 0.25rem 0;">
                    <span class="cg">OCCUPANCY</span> PERFORMER
                </h1>
                <p class="cd small mb-0" style="font-size:.75rem;font-weight:300;letter-spacing:1.5px;text-transform:uppercase;">
                    TOP 3 THEATERS BY SEAT OCCUPANCY FOR ANY MOVIE — PAID TICKETS ONLY
                </p>
            </div>
        </div>

        <!-- Search -->
        <div class="cc mb-4">
            <div class="cc-header">
                <h4 class="mb-0"><i class="bi bi-film me-2 cg"></i> SELECT MOVIE</h4>
            </div>
            <div class="p-3">
                <div class="row g-3 align-items-end">
                    <div class="col-md-8">
                        <label class="cfl">MOVIE TITLE</label>
                        <asp:DropDownList ID="ddlMovie" runat="server" CssClass="cfc">
                            <asp:ListItem Value="">-- Select a Movie --</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-2">
                        <asp:Button ID="btnSearch" runat="server" Text="ANALYSE" CssClass="cbg w-100" OnClick="btnSearch_Click" />
                    </div>
                </div>
            </div>
        </div>

        <!-- Error -->
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-err mb-3">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>
            <asp:Label ID="lblError" runat="server" />
        </asp:Panel>

        <!-- Results -->
        <asp:Panel ID="pnlResults" runat="server" Visible="false">

            <!-- Movie Info -->
            <div class="cc mb-4">
                <div class="cc-header">
                    <h4 class="mb-0"><i class="bi bi-camera-reels me-2 cg"></i> MOVIE DETAILS</h4>
                </div>
                <div class="p-3">
                    <div class="row g-3">
                        <div class="col-md-4">
                            <div class="info-block">
                                <span class="info-label">TITLE</span>
                                <span class="info-val cg" style="font-size:1.05rem;"><asp:Label ID="lblTitle" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-2">
                            <div class="info-block">
                                <span class="info-label">LANGUAGE</span>
                                <span class="info-val"><asp:Label ID="lblLanguage" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-2">
                            <div class="info-block">
                                <span class="info-label">RATING</span>
                                <span class="info-val"><asp:Label ID="lblRating" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-2">
                            <div class="info-block">
                                <span class="info-label">DURATION</span>
                                <span class="info-val"><asp:Label ID="lblDuration" runat="server" /> min</span>
                            </div>
                        </div>
                        <div class="col-md-2">
                            <div class="info-block">
                                <span class="info-label">RELEASE DATE</span>
                                <span class="info-val"><asp:Label ID="lblRelease" runat="server" /></span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Top 3 Podium -->
            <div class="cc mb-4">
                <div class="cc-header">
                    <h4 class="mb-0"><i class="bi bi-trophy me-2 cg"></i> TOP 3 THEATERS BY OCCUPANCY</h4>
                </div>
                <div class="p-4">
                    <asp:Repeater ID="rptTop3" runat="server" OnItemDataBound="rptTop3_ItemDataBound">
                        <ItemTemplate>
                            <div class="podium-card rank-<%# Container.ItemIndex + 1 %>">
                                <div class="podium-rank">
                                    <span class="rank-num"><%# Container.ItemIndex + 1 %></span>
                                    <span class="rank-medal"><%# Container.ItemIndex == 0 ? "🥇" : Container.ItemIndex == 1 ? "🥈" : "🥉" %></span>
                                </div>
                                <div class="podium-body">
                                    <div class="podium-theater">
                                        <span class="podium-name cg"><%# Eval("THEATER_NAME") %></span>
                                        <span class="cd ms-2" style="font-size:.75rem;"><%# Eval("THEATER_CITY") %></span>
                                    </div>
                                    <div class="podium-details">
                                        <span class="detail-chip"><i class="bi bi-geo-alt me-1"></i><%# Eval("THEATER_CITY") %></span>
                                        <span class="detail-chip"><i class="bi bi-telephone me-1"></i><%# Eval("THEATER_PHONE") %></span>
                                        <span class="detail-chip"><i class="bi bi-ticket me-1"></i><%# Eval("PAID_TICKETS") %> paid tickets</span>
                                        <span class="detail-chip"><i class="bi bi-people me-1"></i><%# Eval("TOTAL_CAPACITY") %> total seats</span>
                                    </div>
                                    <div class="occ-bar-wrap">
                                        <div class="occ-bar-track">
                                            <div class="occ-bar-fill rank-fill-<%# Container.ItemIndex + 1 %>"
                                                 style="width:<%# Eval("OCCUPANCY_PCT", "{0:N1}") %>%"></div>
                                        </div>
                                        <span class="occ-pct rank-pct-<%# Container.ItemIndex + 1 %>">
                                            <%# Eval("OCCUPANCY_PCT", "{0:N1}") %>%
                                        </span>
                                    </div>
                                </div>
                                <div class="podium-stats">
                                    <div class="pstat">
                                        <div class="pstat-label">HALLS USED</div>
                                        <div class="pstat-val"><asp:Label ID="lblHallCount" runat="server" /></div>
                                    </div>
                                    <div class="pstat">
                                        <div class="pstat-label">SHOWS RUN</div>
                                        <div class="pstat-val"><asp:Label ID="lblShowCount" runat="server" /></div>
                                    </div>
                                    <div class="pstat">
                                        <div class="pstat-label">REVENUE (रू)</div>
                                        <div class="pstat-val cg"><asp:Label ID="lblRevenue" runat="server" /></div>
                                    </div>
                                </div>
                            </div>
                        </ItemTemplate>
                    </asp:Repeater>
                    <asp:Panel ID="pnlNoTop3" runat="server" Visible="false">
                        <div class="text-center py-5 cd">
                            <i class="bi bi-bar-chart mb-2 d-block" style="font-size:2.5rem;"></i>
                            No occupancy data found for this movie. No paid tickets recorded.
                        </div>
                    </asp:Panel>
                </div>
            </div>

            <!-- Full Detail Table -->
            <div class="cc">
                <div class="cc-header">
                    <h4 class="mb-0"><i class="bi bi-table me-2 cg"></i> DETAILED BREAKDOWN — TOP 3</h4>
                </div>
                <div class="p-0">
                    <div class="table-responsive">
                        <table class="ct mb-0">
                            <thead>
                                <tr>
                                    <th class="ps-3">RANK</th>
                                    <th>THEATER</th>
                                    <th>CITY</th>
                                    <th>PHONE</th>
                                    <th>HALL</th>
                                    <th>HALL TYPE</th>
                                    <th>HALL CAPACITY</th>
                                    <th>PAID TICKETS</th>
                                    <th>TOTAL CAPACITY</th>
                                    <th>OCCUPANCY %</th>
                                    <th>SHOWS RUN</th>
                                    <th class="pe-3">REVENUE (रू)</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater ID="rptDetail" runat="server">
                                    <ItemTemplate>
                                        <tr class="ct-row">
                                            <td class="ps-3">
                                                <span class="rank-badge rank-badge-<%# Container.ItemIndex + 1 %>">
                                                    #<%# Container.ItemIndex + 1 %>
                                                </span>
                                            </td>
                                            <td class="cg fw-bold" style="max-width:130px;overflow:hidden;text-overflow:ellipsis;" title='<%# Eval("THEATER_NAME") %>'><%# Eval("THEATER_NAME") %></td>
                                            <td><%# Eval("THEATER_CITY") %></td>
                                            <td><%# Eval("THEATER_PHONE") %></td>
                                            <td><%# Eval("HALL_NAMES") %></td>
                                            <td><%# Eval("HALL_TYPES") %></td>
                                            <td><%# Eval("TOTAL_CAPACITY") %></td>
                                            <td class="cg fw-bold"><%# Eval("PAID_TICKETS") %></td>
                                            <td><%# Eval("TOTAL_CAPACITY") %></td>
                                            <td>
                                                <span class="occ-chip occ-<%# Convert.ToDecimal(Eval("OCCUPANCY_PCT")) >= 75 ? "high" : Convert.ToDecimal(Eval("OCCUPANCY_PCT")) >= 40 ? "mid" : "low" %>">
                                                    <%# Eval("OCCUPANCY_PCT", "{0:N1}") %>%
                                                </span>
                                            </td>
                                            <td><%# Eval("SHOW_COUNT") %></td>
                                            <td class="pe-3 cg"><%# Eval("TOTAL_REVENUE", "{0:N0}") %></td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                </div>
            </div>

        </asp:Panel>

    </div>

    <style>
        :root{--g:#D4AF37;--p:#6B4F8F;--dark:#0A0A0F;--surf:#14141C;--txt:#F0F0F0;--dim:#A0A0B0;--bdr:rgba(212,175,55,0.15);--bdr2:rgba(255,255,255,0.05)}
        .cg{color:var(--g)!important}.cd{color:var(--dim)!important}
        .cfl{display:block;color:var(--dim);font-size:.7rem;margin-bottom:.2rem;text-transform:uppercase;letter-spacing:.5px}
        .cfc{width:100%;padding:.5rem .8rem;background:rgba(0,0,0,.3);border:1px solid var(--bdr2);border-radius:4px;color:var(--txt);font-size:.85rem}
        .cfc:focus{outline:none;border-color:var(--g)}
        .cfc option{background:var(--surf);color:var(--txt)}
        .cbg{background:var(--g);color:#0A0A0F;border:1px solid var(--g);padding:.5rem 1rem;border-radius:4px;font-size:.8rem;font-weight:600;cursor:pointer;transition:all .2s}
        .cbg:hover{background:transparent;color:var(--g)}
        .cc{background:var(--surf);border:1px solid var(--bdr);border-radius:6px;overflow:hidden}
        .cc-header{padding:.75rem 1.25rem;border-bottom:1px solid var(--bdr);background:rgba(0,0,0,.2)}
        .cc-header h4{color:var(--txt);font-size:.8rem;font-weight:500;text-transform:uppercase;letter-spacing:.5px;display:flex;align-items:center;margin:0}
        .alert-err{background:rgba(255,0,0,.12);border-left:4px solid #FF0000;color:#FF5555;padding:.75rem 1.25rem;border-radius:4px;font-size:.85rem}
        .info-block{display:flex;flex-direction:column;padding:.6rem .8rem;background:rgba(0,0,0,.2);border:1px solid var(--bdr2);border-radius:4px}
        .info-label{font-size:.65rem;color:var(--dim);text-transform:uppercase;letter-spacing:.5px;margin-bottom:.25rem}
        .info-val{font-size:.9rem;color:var(--txt)}

        /* Podium Cards */
        .podium-card{display:flex;align-items:center;gap:1rem;padding:1rem 1.25rem;border:1px solid var(--bdr2);border-radius:6px;margin-bottom:.75rem;background:rgba(0,0,0,.15);transition:border-color .2s}
        .podium-card:hover{border-color:var(--bdr)}
        .podium-card.rank-1{border-left:3px solid #D4AF37}
        .podium-card.rank-2{border-left:3px solid #A0A0B0}
        .podium-card.rank-3{border-left:3px solid #CD7F32}
        .podium-rank{display:flex;flex-direction:column;align-items:center;min-width:48px}
        .rank-num{font-size:1.8rem;font-weight:300;color:var(--dim);line-height:1}
        .rank-medal{font-size:1.4rem}
        .podium-body{flex:1}
        .podium-theater{margin-bottom:.4rem}
        .podium-name{font-size:1rem;font-weight:500}
        .podium-details{display:flex;flex-wrap:wrap;gap:.4rem;margin-bottom:.5rem}
        .detail-chip{background:rgba(255,255,255,.04);border:1px solid var(--bdr2);border-radius:20px;padding:.1rem .6rem;font-size:.68rem;color:var(--dim)}
        .occ-bar-wrap{display:flex;align-items:center;gap:.75rem}
        .occ-bar-track{flex:1;height:6px;background:rgba(255,255,255,.06);border-radius:3px;overflow:hidden}
        .occ-bar-fill{height:100%;border-radius:3px;transition:width 1s ease}
        .rank-fill-1{background:var(--g)}
        .rank-fill-2{background:#A0A0B0}
        .rank-fill-3{background:#CD7F32}
        .occ-pct{font-size:.9rem;font-weight:600;min-width:48px;text-align:right}
        .rank-pct-1{color:var(--g)}
        .rank-pct-2{color:#A0A0B0}
        .rank-pct-3{color:#CD7F32}
        .podium-stats{display:flex;flex-direction:column;gap:.4rem;min-width:130px}
        .pstat{text-align:right}
        .pstat-label{font-size:.6rem;color:var(--dim);text-transform:uppercase;letter-spacing:.5px}
        .pstat-val{font-size:.95rem;color:var(--txt);font-weight:500}

        /* Table */
        .ct{width:100%;font-size:.78rem;border-collapse:collapse}
        .ct thead th{background:rgba(0,0,0,.3);color:var(--dim);font-size:.63rem;font-weight:500;text-transform:uppercase;letter-spacing:.5px;border-bottom:1px solid var(--bdr);padding:.55rem .5rem;white-space:nowrap}
        .ct tbody td{border-bottom:1px solid var(--bdr2);padding:.55rem .5rem;vertical-align:middle;white-space:nowrap;color:var(--txt)}
        .ct-row:hover td{background:rgba(255,255,255,.02)}
        .rank-badge{padding:.15rem .6rem;border-radius:4px;font-size:.7rem;font-weight:700}
        .rank-badge-1{background:rgba(212,175,55,.2);color:#D4AF37;border:1px solid #D4AF37}
        .rank-badge-2{background:rgba(160,160,176,.15);color:#A0A0B0;border:1px solid #A0A0B0}
        .rank-badge-3{background:rgba(205,127,50,.15);color:#CD7F32;border:1px solid #CD7F32}
        .occ-chip{padding:.15rem .65rem;border-radius:20px;font-size:.7rem;font-weight:600;border:1px solid transparent}
        .occ-high{background:rgba(76,201,240,.15);color:#4cc9f0;border-color:#4cc9f0}
        .occ-mid{background:rgba(255,193,7,.15);color:#ffc107;border-color:#ffc107}
        .occ-low{background:rgba(239,35,60,.15);color:#ef233c;border-color:#ef233c}
    </style>

</asp:Content>
