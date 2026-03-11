<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="KumariCinema.Dashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    
    <%-- Hidden fields to safely pass JSON from C# to JavaScript --%>
    <asp:HiddenField ID="hfSalesLabels"    runat="server" />
    <asp:HiddenField ID="hfSalesData"      runat="server" />
    <asp:HiddenField ID="hfOccLabels"      runat="server" />
    <asp:HiddenField ID="hfOccData"        runat="server" />

    <style>
        .chart-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 1.5rem;
            margin-bottom: 2rem;
            width: 100%;
        }
        .chart-container {
            background: var(--surface);
            border: 1px solid var(--border-light);
            border-radius: 8px;
            padding: 1.25rem;
            height: 350px;
            display: flex;
            flex-direction: column;
            width: 100%;
        }
        .chart-container h4 {
            color: var(--text-dim);
            font-size: 0.7rem;
            font-weight: 400;
            margin: 0 0 1rem 0;
            text-transform: uppercase;
            letter-spacing: 1px;
            display: flex;
            align-items: center;
            gap: 6px;
        }
        .chart-container h4 i { color: var(--gold); font-size: 0.7rem; }
        .chart-wrapper {
            flex: 1;
            width: 100%;
            position: relative;
        }
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 1.5rem;
            margin-bottom: 2rem;
        }
        .stat-card {
            background: var(--surface);
            border: 1px solid var(--border-light);
            border-radius: 8px;
            padding: 1.25rem;
            transition: transform 0.2s ease;
        }
        .stat-card:hover { transform: translateY(-2px); border-color: var(--gold); }
        .stat-icon {
            width: 36px; height: 36px; border-radius: 6px;
            display: flex; align-items: center; justify-content: center;
            margin-bottom: 0.75rem;
            background: rgba(212, 175, 55, 0.05);
        }
        .stat-icon i { font-size: 1rem; color: var(--gold); }
        .stat-value { font-size: 1.5rem; font-weight: 400; margin: 0.25rem 0; color: var(--text); }
        .stat-label { color: var(--text-dim); font-size: 0.7rem; text-transform: uppercase; letter-spacing: 0.5px; margin: 0; }
        @media (max-width: 992px) {
            .stats-grid { grid-template-columns: repeat(2, 1fr); }
            .chart-row  { grid-template-columns: 1fr; }
        }
        @media (max-width: 768px) { .stats-grid { grid-template-columns: 1fr; } }
    </style>

    <div class="page-header">
        <h1 class="page-title"><span class="gold">KUMARI</span> CINEMA</h1>
        <p class="page-subtitle">PREMIUM EXPERIENCE • ADMIN DASHBOARD</p>
    </div>

    <!-- Stats -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon"><i class="fas fa-film"></i></div>
            <div class="stat-value"><asp:Label ID="lblTotalMovies" runat="server" Text="0" /></div>
            <p class="stat-label">MOVIES</p>
        </div>
        <div class="stat-card">
            <div class="stat-icon"><i class="fas fa-ticket-alt"></i></div>
            <div class="stat-value"><asp:Label ID="lblTotalTickets" runat="server" Text="0" /></div>
            <p class="stat-label">TICKETS SOLD</p>
        </div>
        <div class="stat-card">
            <div class="stat-icon"><i class="fas fa-rupee-sign"></i></div>
            <div class="stat-value">&#2358; <asp:Label ID="lblTotalRevenue" runat="server" Text="0" /></div>
            <p class="stat-label">BOX OFFICE</p>
        </div>
        <div class="stat-card">
            <div class="stat-icon"><i class="fas fa-percent"></i></div>
            <div class="stat-value"><asp:Label ID="lblAvgOccupancy" runat="server" Text="0" />%</div>
            <p class="stat-label">OCCUPANCY</p>
        </div>
    </div>

    <!-- Charts -->
    <div class="chart-row">
        <div class="chart-container">
            <h4><i class="fas fa-chart-line"></i> MONTHLY SALES</h4>
            <div class="chart-wrapper">
                <canvas id="salesChart"></canvas>
            </div>
        </div>
        <div class="chart-container">
            <h4><i class="fas fa-chart-bar"></i> THEATER OCCUPANCY</h4>
            <div class="chart-wrapper">
                <canvas id="occupancyChart"></canvas>
            </div>
        </div>
    </div>

    <!-- Recent Tickets -->
    <div class="card">
        <div class="card-header">
            <h4><i class="fas fa-history"></i> RECENT TICKET SALES</h4>
        </div>
        <div class="card-body">
            <div class="table-container">
                <asp:Repeater ID="rptRecentTickets" runat="server">
                    <HeaderTemplate>
                        <table><thead><tr>
                            <th>TICKET #</th><th>CUSTOMER</th><th>MOVIE</th>
                            <th>PRICE</th><th>STATUS</th><th>SHOW TIME</th><th>ACTION</th>
                        </tr></thead><tbody>
                    </HeaderTemplate>
                    <ItemTemplate>
                        <tr>
                            <td><span class="text-gold">#<%# Eval("TICKET_ID") %></span></td>
                            <td><%# Eval("USERNAME") %></td>
                            <td><%# Eval("MOVIE_TITLE") %></td>
                            <td><span class="text-gold">&#2358; <%# Eval("FINAL_PRICE", "{0:N0}") %></span></td>
                            <td>
                                <span class='badge <%# Eval("PAYMENT_STATUS").ToString() == "Paid" ? "badge-paid" : "badge-pending" %>'>
                                    <%# Eval("PAYMENT_STATUS") %>
                                </span>
                            </td>
                            <td><%# Eval("SHOW_TIME") %></td>
                            <td>
                                <a href='/BasicForms/Ticket.aspx?id=<%# Eval("TICKET_ID") %>' class="btn-select">
                                    VIEW <i class="fas fa-chevron-right"></i>
                                </a>
                            </td>
                        </tr>
                    </ItemTemplate>
                    <FooterTemplate></tbody></table></FooterTemplate>
                </asp:Repeater>
            </div>
            <div class="ticket-footer">
                <span>Total: <span class="text-gold"><asp:Label ID="lblRecentCount" runat="server" Text="0" /></span> recent tickets</span>
                <a href="/BasicForms/Ticket.aspx" class="btn-outline">VIEW ALL <i class="fas fa-arrow-right"></i></a>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    <script type="text/javascript">
        document.addEventListener('DOMContentLoaded', function () {

            // Read JSON directly from hidden fields - no parsing issues
            var salesLabels = JSON.parse(document.getElementById('<%= hfSalesLabels.ClientID %>').value || '[]');
            var salesData   = JSON.parse(document.getElementById('<%= hfSalesData.ClientID %>').value   || '[]');
            var occLabels   = JSON.parse(document.getElementById('<%= hfOccLabels.ClientID %>').value   || '[]');
            var occData     = JSON.parse(document.getElementById('<%= hfOccData.ClientID %>').value || '[]');

            // Fallback demo data if DB returned nothing
            if (salesLabels.length === 0) { salesLabels = ['Oct', 'Nov', 'Dec', 'Jan', 'Feb', 'Mar']; salesData = [0, 0, 0, 0, 0, 0]; }
            if (occLabels.length === 0) { occLabels = ['No Data']; occData = [0]; }

            var gold = '#D4AF37';
            var dim = '#A0A0B0';
            var surf = '#14141C';
            var gridColor = 'rgba(212,175,55,0.1)';

            // ── Monthly Sales (Line) ──
            new Chart(document.getElementById('salesChart'), {
                type: 'line',
                data: {
                    labels: salesLabels,
                    datasets: [{
                        data: salesData,
                        borderColor: gold,
                        backgroundColor: 'rgba(212,175,55,0.10)',
                        borderWidth: 2,
                        pointRadius: 4,
                        pointBackgroundColor: gold,
                        pointBorderColor: '#fff',
                        pointBorderWidth: 2,
                        fill: true,
                        tension: 0.3
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            backgroundColor: surf, titleColor: gold,
                            bodyColor: '#F0F0F0', borderColor: gold, borderWidth: 1,
                            callbacks: { label: function (c) { return 'Tickets: ' + c.raw; } }
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true,
                            grid: { color: gridColor },
                            ticks: { color: dim, font: { size: 11 } }
                        },
                        x: {
                            grid: { display: false },
                            ticks: { color: dim, font: { size: 11 } }
                        }
                    }
                }
            });

            // ── Theater Occupancy (Bar) ──
            new Chart(document.getElementById('occupancyChart'), {
                type: 'bar',
                data: {
                    labels: occLabels,
                    datasets: [{
                        data: occData,
                        backgroundColor: 'rgba(212,175,55,0.75)',
                        borderColor: gold,
                        borderWidth: 1,
                        borderRadius: 4,
                        barPercentage: 0.6
                    }]
                },
                options: {
                    responsive: true,
                    maintainAspectRatio: false,
                    plugins: {
                        legend: { display: false },
                        tooltip: {
                            backgroundColor: surf, titleColor: gold,
                            bodyColor: '#F0F0F0', borderColor: gold, borderWidth: 1,
                            callbacks: { label: function (c) { return c.raw + '%'; } }
                        }
                    },
                    scales: {
                        y: {
                            beginAtZero: true, max: 100,
                            grid: { color: gridColor },
                            ticks: { color: dim, font: { size: 11 }, callback: function (v) { return v + '%'; } }
                        },
                        x: {
                            grid: { display: false },
                            ticks: { color: dim, font: { size: 11 }, maxRotation: 30 }
                        }
                    }
                }
            });
        });
    </script>

</asp:Content>
