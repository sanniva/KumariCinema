<%@ Page Title="User Ticket History" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="UserTicket.aspx.cs" Inherits="KumariCinema.ComplexForms.UserTicket" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

    <!-- Bootstrap CSS -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css">

    <style>
        /* Custom theme overrides - keeping exact UI colors */
        :root {
            --gold: #D4AF37;
            --gold-soft: #C5A028;
            --purple: #6B4F8F;
            --purple-soft: #9B7BB5;
            --background: #0A0A0A;
            --surface: #141414;
            --text: #FFFFFF;
            --text-dim: #888888;
            --border: #333333;
            --border-light: #2A2A2A;
            --error: #FF5555;
            --success: #4cc9f0;
        }

        body {
            background-color: var(--background);
            color: var(--text);
        }

        .page-header {
            margin-bottom: 2rem;
        }

        .page-title {
            font-size: 2rem;
            font-weight: 700;
            margin-bottom: 0.5rem;
        }

        .gold {
            color: var(--gold);
        }

        .page-subtitle {
            color: var(--text-dim);
            font-size: 0.9rem;
        }

        /* Alert styles */
        .alert-error {
            background: rgba(255, 0, 0, 0.15);
            border-left: 4px solid #FF0000;
            color: #FF5555;
            padding: 1rem 1.5rem;
            border-radius: 4px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: flex-start;
            gap: 10px;
        }

        .alert-error i {
            color: #FF0000;
            font-size: 1.2rem;
            margin-top: 2px;
        }

        /* Card styles */
        .card {
            background-color: var(--surface);
            border: 1px solid var(--border-light);
            border-radius: 8px;
            margin-bottom: 1.5rem;
            overflow: hidden;
        }

        .card-header {
            background: rgba(0, 0, 0, 0.2);
            padding: 1.25rem 1.5rem;
            border-bottom: 1px solid var(--border-light);
        }

        .card-header h4 {
            margin: 0;
            font-size: 1rem;
            font-weight: 500;
            color: var(--text);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .card-header h4 i {
            color: var(--gold);
        }

        .card-body {
            padding: 1.5rem;
        }

        /* Form styles */
        .form-label {
            display: block;
            color: var(--text-dim);
            font-size: 0.8rem;
            margin-bottom: 0.5rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .form-input {
            background: rgba(0, 0, 0, 0.3);
            border: 1px solid var(--border-light);
            color: var(--text);
            padding: 0.75rem 1rem;
            border-radius: 4px;
            font-size: 0.95rem;
            width: 100%;
        }

        .form-input:focus {
            outline: none;
            border-color: var(--gold);
            box-shadow: 0 0 0 2px rgba(212, 175, 55, 0.1);
        }

        /* User details grid */
        .user-details-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 1.5rem;
        }

        .user-detail-label {
            color: var(--text-dim);
            font-size: 0.8rem;
            text-transform: uppercase;
            margin-bottom: 0.25rem;
        }

        .user-detail-value {
            color: var(--text);
            font-size: 1.1rem;
        }

        .user-detail-value.gold {
            color: var(--gold);
            font-size: 1.2rem;
            font-weight: 600;
        }

        /* Summary stats */
        .summary-stats {
            display: grid;
            grid-template-columns: repeat(3, 1fr);
            gap: 1rem;
            margin-bottom: 2rem;
            padding: 1rem;
            background: rgba(0,0,0,0.2);
            border-radius: 8px;
        }

        .stat-item {
            text-align: center;
        }

        .stat-number {
            color: var(--gold);
            font-size: 2rem;
            font-weight: 700;
            line-height: 1.2;
        }

        .stat-label {
            color: var(--text-dim);
            font-size: 0.8rem;
            text-transform: uppercase;
        }

        /* Table styles - NO HORIZONTAL SCROLL */
        .table-responsive {
            overflow: visible;
        }

        .table {
            width: 100%;
            border-collapse: collapse;
            table-layout: fixed;
            color: var(--text);
        }

        .table thead th {
            padding: 0.75rem 0.5rem;
            font-size: 0.75rem;
            font-weight: 500;
            color: var(--text-dim);
            text-transform: uppercase;
            letter-spacing: 0.5px;
            background: rgba(0, 0, 0, 0.3);
            border-bottom: 1px solid var(--border-light);
            white-space: normal;
            word-wrap: break-word;
            border: none;
        }

        .table tbody td {
            padding: 0.75rem 0.5rem;
            font-size: 0.85rem;
            color: var(--text);
            border-bottom: 1px solid rgba(255, 255, 255, 0.05);
            white-space: normal;
            word-wrap: break-word;
            vertical-align: middle;
        }

        .table tbody tr:last-child td {
            border-bottom: none;
        }

        .table tbody tr:hover td {
            background: rgba(212, 175, 55, 0.05);
        }

        .text-gold {
            color: var(--gold);
        }

        .fw-600 {
            font-weight: 600;
        }

        /* Badge styles */
        .badge {
            padding: 0.2rem 0.6rem;
            border-radius: 20px;
            font-size: 0.65rem;
            font-weight: 600;
            display: inline-block;
            text-transform: uppercase;
            white-space: nowrap;
        }

        .badge-paid {
            background: rgba(76, 201, 240, 0.2);
            color: #4cc9f0;
            border: 1px solid #4cc9f0;
        }

        .badge-pending {
            background: rgba(212, 175, 55, 0.1);
            color: var(--gold);
            border: 1px solid var(--gold);
        }

        /* Ticket count footer */
        .ticket-footer {
            margin-top: 1rem;
            padding: 0.75rem;
            background: rgba(0,0,0,0.2);
            border-radius: 4px;
            text-align: right;
            color: var(--text-dim);
        }

        /* No data styles */
        .no-data-container {
            text-align: center;
            padding: 3rem;
        }

        .no-data-icon {
            font-size: 3rem;
            color: var(--text-dim);
            margin-bottom: 1rem;
        }

        .no-data-title {
            color: var(--text-dim);
            margin-bottom: 0.5rem;
            font-size: 1.5rem;
        }

        .no-data-text {
            color: var(--text-dim);
        }

        /* Responsive */
        @@media (max-width: 1200px) {
            .table thead th,
            .table tbody td {
                font-size: 0.75rem;
                padding: 0.5rem 0.25rem;
            }
            
            .badge {
                font-size: 0.6rem;
                padding: 0.15rem 0.4rem;
            }
        }
        
        @@media (max-width: 768px) {
            .summary-stats {
                grid-template-columns: 1fr;
            }
            
            .user-details-grid {
                grid-template-columns: 1fr;
            }
            
            .table {
                font-size: 0.7rem;
            }
            
            .table thead th,
            .table tbody td {
                padding: 0.4rem 0.2rem;
            }
        }

        /* Column width classes */
        .col-ticket { width: 6%; }
        .col-movie { width: 12%; }
        .col-theater { width: 10%; }
        .col-hall { width: 8%; }
        .col-seat { width: 6%; }
        .col-date { width: 8%; }
        .col-time { width: 6%; }
        .col-price { width: 6%; }
        .col-payment { width: 8%; }
        .col-channel { width: 8%; }
        .col-status { width: 6%; }
    </style>

    <div class="container-fluid px-4 py-3">
        <!-- Header -->
        <div class="row mb-4">
            <div class="col-12">
                <h1 class="page-title">
                    <span class="gold">TICKET</span> HISTORY
                </h1>
                <p class="page-subtitle">VIEW USER PURCHASES - LAST 6 MONTHS</p>
            </div>
        </div>

        <!-- Error Alert -->
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-error" role="alert">
            <i class="fas fa-exclamation-triangle"></i>
            <div style="flex: 1;">
                <strong style="color: #FF5555; display: block; margin-bottom: 5px;">ERROR</strong>
                <asp:Label ID="lblErrorMessage" runat="server" />
            </div>
        </asp:Panel>

        <!-- User Selection Card -->
        <div class="card">
            <div class="card-header">
                <h4><i class="fas fa-user-search"></i> SELECT USER</h4>
            </div>
            <div class="card-body">
                <div style="max-width: 500px; margin: 0 auto;">
                    <label class="form-label">CHOOSE USER</label>
                    <asp:DropDownList ID="ddlUser" runat="server" CssClass="form-input" AutoPostBack="true" OnSelectedIndexChanged="ddlUser_SelectedIndexChanged">
                        <asp:ListItem Value="">-- Select a User --</asp:ListItem>
                    </asp:DropDownList>
                </div>
            </div>
        </div>

        <!-- User Details Card (shows when user selected) -->
        <asp:Panel ID="pnlUserDetails" runat="server" Visible="false">
            <div class="card">
                <div class="card-header">
                    <h4><i class="fas fa-user-circle"></i> USER INFORMATION</h4>
                </div>
                <div class="card-body">
                    <div class="user-details-grid">
                        <div>
                            <div class="user-detail-label">User ID</div>
                            <div class="user-detail-value gold">#<asp:Label ID="lblUserId" runat="server" /></div>
                        </div>
                        <div>
                            <div class="user-detail-label">Username</div>
                            <div class="user-detail-value"><asp:Label ID="lblUsername" runat="server" /></div>
                        </div>
                        <div>
                            <div class="user-detail-label">Email</div>
                            <div class="user-detail-value"><asp:Label ID="lblEmail" runat="server" /></div>
                        </div>
                        <div>
                            <div class="user-detail-label">Phone</div>
                            <div class="user-detail-value"><asp:Label ID="lblPhone" runat="server" /></div>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Ticket History Card -->
            <div class="card">
                <div class="card-header">
                    <h4><i class="fas fa-history"></i> TICKET HISTORY (LAST 6 MONTHS)</h4>
                </div>
                <div class="card-body">
                    <asp:Panel ID="pnlTicketData" runat="server" Visible="false">
                        <!-- Summary Stats -->
                        <div class="summary-stats">
                            <div class="stat-item">
                                <div class="stat-number"><asp:Label ID="lblTotalTickets" runat="server" Text="0" /></div>
                                <div class="stat-label">Total Tickets</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number gold">रू <asp:Label ID="lblTotalSpent" runat="server" Text="0" /></div>
                                <div class="stat-label">Total Spent</div>
                            </div>
                            <div class="stat-item">
                                <div class="stat-number gold">रू <asp:Label ID="lblAvgPrice" runat="server" Text="0" /></div>
                                <div class="stat-label">Avg. Price</div>
                            </div>
                        </div>

                        <!-- Tickets Table - NO HORIZONTAL SCROLL -->
                        <div class="table-responsive">
                            <table class="table">
                                <thead>
                                    <tr>
                                        <th style="width: 6%;">TICKET</th>
                                        <th style="width: 12%;">MOVIE</th>
                                        <th style="width: 10%;">THEATER</th>
                                        <th style="width: 8%;">HALL</th>
                                        <th style="width: 6%;">SEAT</th>
                                        <th style="width: 8%;">DATE</th>
                                        <th style="width: 6%;">TIME</th>
                                        <th style="width: 6%;">PRICE</th>
                                        <th style="width: 8%;">PAYMENT</th>
                                        <th style="width: 8%;">CHANNEL</th>
                                        <th style="width: 6%;">STATUS</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    <asp:Repeater ID="rptTickets" runat="server">
                                        <ItemTemplate>
                                            <tr>
                                                <td><span class="text-gold">#<%# Eval("TICKET_ID") %></span></td>
                                                <td><strong><%# Eval("MOVIE_TITLE") %></strong></td>
                                                <td><%# Eval("THEATER_NAME") %></td>
                                                <td><%# Eval("HALL_NAME") %></td>
                                                <td style="font-family: monospace;"><%# Eval("SEAT_NUMBER") %></td>
                                                <td><%# Eval("SHOW_DATE", "{0:MMM dd}") %></td>
                                                <td><%# Eval("SHOW_TIME") %></td>
                                                <td><span class="text-gold fw-600">रू <%# Eval("FINAL_PRICE", "{0:N0}") %></span></td>
                                                <td><%# string.IsNullOrEmpty(Eval("PAYMENT_METHOD").ToString()) ? "-" : Eval("PAYMENT_METHOD") %></td>
                                                <td><%# string.IsNullOrEmpty(Eval("BOOKING_CHANNEL").ToString()) ? "-" : Eval("BOOKING_CHANNEL") %></td>
                                                <td>
                                                    <span class="badge badge-paid">
                                                        ✅ PAID
                                                    </span>
                                                </td>
                                            </tr>
                                        </ItemTemplate>
                                    </asp:Repeater>
                                </tbody>
                            </table>
                        </div>

                        <!-- Ticket count footer -->
                        <div class="ticket-footer">
                            Showing <span class="text-gold"><asp:Label ID="lblTicketCount" runat="server" Text="0" /></span> tickets
                        </div>
                    </asp:Panel>

                    <!-- No Data Panel -->
                    <asp:Panel ID="pnlNoData" runat="server" Visible="false">
                        <div class="no-data-container">
                            <i class="fas fa-ticket-alt no-data-icon"></i>
                            <h3 class="no-data-title">No tickets found</h3>
                            <p class="no-data-text">This user hasn't purchased any tickets in the last 6 months.</p>
                        </div>
                    </asp:Panel>
                </div>
            </div>
        </asp:Panel>
    </div>
</asp:Content>