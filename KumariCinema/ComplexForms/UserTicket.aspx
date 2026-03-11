<%@ Page Title="User Ticket Report" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="UserTicket.aspx.cs" Inherits="KumariCinema.ComplexForms.UserTicket" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <div style="display:flex;flex-direction:column;width:100%;">

        <!-- Header -->
        <div class="d-flex justify-content-between align-items-center mb-3">
            <div>
                <h1 style="font-size:1.8rem;font-weight:400;margin:0 0 0.25rem 0;">
                    <span class="cg">USER</span> TICKET REPORT
                </h1>
                <p class="cd small mb-0" style="font-size:0.75rem;font-weight:300;letter-spacing:1.5px;text-transform:uppercase;">
                    VIEW TICKET HISTORY FOR ANY USER — LAST 6 MONTHS
                </p>
            </div>
        </div>

        <!-- Search Panel -->
        <div class="cc mb-4">
            <div class="cc-header">
                <h4 class="mb-0"><i class="bi bi-search me-2 cg"></i> SEARCH USER</h4>
            </div>
            <div class="p-3">
                <div class="row g-3 align-items-end">
                    <div class="col-md-5">
                        <label class="cfl">USERNAME</label>
                        <asp:DropDownList ID="ddlUsername" runat="server" CssClass="cfc">
                            <asp:ListItem Value="">-- Select User --</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="col-md-3">
                        <label class="cfl">FROM DATE</label>
                        <asp:TextBox ID="txtFromDate" runat="server" CssClass="cfc" TextMode="Date" />
                    </div>
                    <div class="col-md-3">
                        <label class="cfl">TO DATE</label>
                        <asp:TextBox ID="txtToDate" runat="server" CssClass="cfc" TextMode="Date" />
                    </div>
                    <div class="col-md-1">
                        <asp:Button ID="btnSearch" runat="server" Text="GO" CssClass="cbg w-100" OnClick="btnSearch_Click" />
                    </div>
                </div>
                <p class="cd mt-2 mb-0" style="font-size:0.7rem;">Leave dates blank to auto-use last 6 months.</p>
            </div>
        </div>

        <!-- Error / Success -->
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-err mb-3">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>
            <asp:Label ID="lblError" runat="server" />
        </asp:Panel>

        <!-- Results -->
        <asp:Panel ID="pnlResults" runat="server" Visible="false">

            <!-- User Info Card -->
            <div class="cc mb-4">
                <div class="cc-header">
                    <h4 class="mb-0"><i class="bi bi-person-circle me-2 cg"></i> USER DETAILS</h4>
                </div>
                <div class="p-3">
                    <div class="row g-3">
                        <div class="col-md-3">
                            <div class="info-block">
                                <span class="info-label">USER ID</span>
                                <span class="info-val cg"><asp:Label ID="lblUserId" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="info-block">
                                <span class="info-label">USERNAME</span>
                                <span class="info-val"><asp:Label ID="lblUsername" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="info-block">
                                <span class="info-label">EMAIL</span>
                                <span class="info-val"><asp:Label ID="lblEmail" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="info-block">
                                <span class="info-label">PHONE</span>
                                <span class="info-val"><asp:Label ID="lblPhone" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-6">
                            <div class="info-block">
                                <span class="info-label">ADDRESS</span>
                                <span class="info-val"><asp:Label ID="lblAddress" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="info-block">
                                <span class="info-label">PERIOD</span>
                                <span class="info-val cd"><asp:Label ID="lblPeriod" runat="server" /></span>
                            </div>
                        </div>
                        <div class="col-md-3">
                            <div class="info-block">
                                <span class="info-label">TOTAL TICKETS</span>
                                <span class="info-val cg" style="font-size:1.4rem;"><asp:Label ID="lblTotalCount" runat="server" /></span>
                            </div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Summary Stats -->
            <div class="row g-3 mb-4">
                <div class="col-md-3">
                    <div class="stat-card">
                        <div class="stat-icon"><i class="bi bi-ticket-perforated"></i></div>
                        <div class="stat-body">
                            <div class="stat-label">TOTAL SPENT</div>
                            <div class="stat-val cg">&#x930;&#x942; <asp:Label ID="lblTotalSpent" runat="server" Text="0" /></div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card">
                        <div class="stat-icon" style="color:#4cc9f0;"><i class="bi bi-check2-circle"></i></div>
                        <div class="stat-body">
                            <div class="stat-label">PAID TICKETS</div>
                            <div class="stat-val" style="color:#4cc9f0;"><asp:Label ID="lblPaidCount" runat="server" Text="0" /></div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card">
                        <div class="stat-icon" style="color:#ffc107;"><i class="bi bi-clock-history"></i></div>
                        <div class="stat-body">
                            <div class="stat-label">PENDING</div>
                            <div class="stat-val" style="color:#ffc107;"><asp:Label ID="lblPendingCount" runat="server" Text="0" /></div>
                        </div>
                    </div>
                </div>
                <div class="col-md-3">
                    <div class="stat-card">
                        <div class="stat-icon" style="color:#ef233c;"><i class="bi bi-x-circle"></i></div>
                        <div class="stat-body">
                            <div class="stat-label">CANCELLED/FAILED</div>
                            <div class="stat-val" style="color:#ef233c;"><asp:Label ID="lblOtherCount" runat="server" Text="0" /></div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Tickets Table -->
            <div class="cc">
                <div class="cc-header">
                    <h4 class="mb-0"><i class="bi bi-table me-2 cg"></i> TICKET HISTORY</h4>
                </div>
                <div class="p-0">
                    <div class="table-responsive">
                        <table class="ct mb-0">
                            <thead>
                                <tr>
                                    <th class="ps-3">TICKET ID</th>
                                    <th>MOVIE</th>
                                    <th>THEATER</th>
                                    <th>CITY</th>
                                    <th>HALL</th>
                                    <th>SEAT</th>
                                    <th>SHOW DATE</th>
                                    <th>SHOW TIME</th>
                                    <th>PRICE</th>
                                    <th>TICKET STATUS</th>
                                    <th>PAYMENT</th>
                                    <th>METHOD</th>
                                    <th class="pe-3">CHANNEL</th>
                                </tr>
                            </thead>
                            <tbody>
                                <asp:Repeater ID="rptTickets" runat="server">
                                    <ItemTemplate>
                                        <tr class="ct-row">
                                            <td class="ps-3 cg fw-bold">#<%# Eval("TICKET_ID") %></td>
                                            <td style="max-width:120px;overflow:hidden;text-overflow:ellipsis;" title='<%# Eval("MOVIE_TITLE") %>'><%# Eval("MOVIE_TITLE") %></td>
                                            <td style="max-width:110px;overflow:hidden;text-overflow:ellipsis;" title='<%# Eval("THEATER_NAME") %>'><%# Eval("THEATER_NAME") %></td>
                                            <td><%# Eval("THEATER_CITY") %></td>
                                            <td><%# Eval("HALL_NAME") %></td>
                                            <td><%# Eval("SEAT_NUMBER") %></td>
                                            <td><%# Convert.ToDateTime(Eval("SHOW_DATE")).ToString("yyyy-MM-dd") %></td>
                                            <td><%# Eval("SHOW_TIME") %></td>
                                            <td class="cg fw-bold">&#x930;&#x942; <%# Eval("FINAL_PRICE", "{0:N0}") %></td>
                                            <td>
                                                <span class="badge <%# Eval("TICKET_STATUS").ToString()=="Booked"?"b-booked":Eval("TICKET_STATUS").ToString()=="Cancelled"?"b-cancel":"b-expired" %>">
                                                    <%# Eval("TICKET_STATUS") %>
                                                </span>
                                            </td>
                                            <td>
                                                <span class="badge <%# Eval("PAYMENT_STATUS").ToString()=="Paid"?"b-paid":Eval("PAYMENT_STATUS").ToString()=="Pending"?"b-pend":"b-fail" %>">
                                                    <%# Eval("PAYMENT_STATUS") %>
                                                </span>
                                            </td>
                                            <td><%# Eval("PAYMENT_METHOD") ?? "—" %></td>
                                            <td class="pe-3"><%# Eval("BOOKING_CHANNEL") ?? "—" %></td>
                                        </tr>
                                    </ItemTemplate>
                                </asp:Repeater>
                            </tbody>
                        </table>
                    </div>
                    <asp:Panel ID="pnlNoTickets" runat="server" Visible="false">
                        <div class="text-center py-5 cd">
                            <i class="bi bi-ticket mb-2 d-block" style="font-size:2.5rem;"></i>
                            No tickets found for this user in the selected period.
                        </div>
                    </asp:Panel>
                </div>
            </div>

        </asp:Panel>

    </div>

    <style>
        :root {
            --g:#D4AF37; --p:#6B4F8F; --dark:#0A0A0F;
            --surf:#14141C; --txt:#F0F0F0; --dim:#A0A0B0;
            --bdr:rgba(212,175,55,0.15); --bdr2:rgba(255,255,255,0.05);
        }
        .cg{color:var(--g)!important} .cd{color:var(--dim)!important}
        .cfl{display:block;color:var(--dim);font-size:.7rem;margin-bottom:.2rem;text-transform:uppercase;letter-spacing:.5px}
        .cfc{width:100%;padding:.5rem .8rem;background:rgba(0,0,0,.3);border:1px solid var(--bdr2);border-radius:4px;color:var(--txt);font-size:.85rem}
        .cfc:focus{outline:none;border-color:var(--g)}
        .cbg{background:var(--g);color:#0A0A0F;border:1px solid var(--g);padding:.5rem 1rem;border-radius:4px;font-size:.8rem;font-weight:600;cursor:pointer;transition:all .2s}
        .cbg:hover{background:transparent;color:var(--g)}
        .cc{background:var(--surf);border:1px solid var(--bdr);border-radius:6px;overflow:hidden}
        .cc-header{padding:.75rem 1.25rem;border-bottom:1px solid var(--bdr);background:rgba(0,0,0,.2)}
        .cc-header h4{color:var(--txt);font-size:.8rem;font-weight:500;text-transform:uppercase;letter-spacing:.5px;display:flex;align-items:center;margin:0}
        .alert-err{background:rgba(255,0,0,.12);border-left:4px solid #FF0000;color:#FF5555;padding:.75rem 1.25rem;border-radius:4px;font-size:.85rem}
        .info-block{display:flex;flex-direction:column;padding:.6rem .8rem;background:rgba(0,0,0,.2);border:1px solid var(--bdr2);border-radius:4px}
        .info-label{font-size:.65rem;color:var(--dim);text-transform:uppercase;letter-spacing:.5px;margin-bottom:.25rem}
        .info-val{font-size:.9rem;color:var(--txt);font-weight:400}
        .stat-card{background:var(--surf);border:1px solid var(--bdr);border-radius:6px;padding:.9rem 1rem;display:flex;align-items:center;gap:.75rem}
        .stat-icon{font-size:1.6rem;color:var(--g)}
        .stat-label{font-size:.65rem;color:var(--dim);text-transform:uppercase;letter-spacing:.5px}
        .stat-val{font-size:1.4rem;font-weight:400;color:var(--txt)}
        .ct{width:100%;font-size:.78rem;border-collapse:collapse}
        .ct thead th{background:rgba(0,0,0,.3);color:var(--dim);font-size:.63rem;font-weight:500;text-transform:uppercase;letter-spacing:.5px;border-bottom:1px solid var(--bdr);padding:.55rem .5rem;white-space:nowrap}
        .ct tbody td{border-bottom:1px solid var(--bdr2);padding:.55rem .5rem;vertical-align:middle;white-space:nowrap;color:var(--txt)}
        .ct-row:hover td{background:rgba(255,255,255,.02)}
        .badge{padding:.15rem .6rem;border-radius:20px;font-size:.62rem;font-weight:600;border:1px solid transparent;display:inline-block}
        .b-booked{background:rgba(76,201,240,.15);color:#4cc9f0;border-color:#4cc9f0}
        .b-cancel{background:rgba(239,35,60,.15);color:#ef233c;border-color:#ef233c}
        .b-expired{background:rgba(160,160,176,.15);color:#A0A0B0;border-color:#A0A0B0}
        .b-paid{background:rgba(212,175,55,.15);color:#D4AF37;border-color:#D4AF37}
        .b-pend{background:rgba(255,193,7,.15);color:#ffc107;border-color:#ffc107}
        .b-fail{background:rgba(239,35,60,.15);color:#ef233c;border-color:#ef233c}
    </style>

</asp:Content>
