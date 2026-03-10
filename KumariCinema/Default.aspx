<%@ Page Title="Dashboard" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Default.aspx.cs" Inherits="KumariCinema.Dashboard" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    
    <style>
        /* Fix for charts side by side with visible numbers */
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
            height: 350px; /* Increased height for better visibility */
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
        
        .chart-container h4 i {
            color: var(--gold);
            font-size: 0.7rem;
        }
        
        .chart-wrapper {
            flex: 1;
            width: 100%;
            min-height: 250px;
            position: relative;
            background: rgba(0, 0, 0, 0.2); /* Slight background to see canvas */
            border-radius: 4px;
        }
        
        canvas {
            width: 100% !important;
            height: 100% !important;
            display: block;
        }
        
        /* Ensure stats grid is 4 columns */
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
        
        .stat-card:hover {
            transform: translateY(-2px);
            border-color: var(--gold);
        }
        
        .stat-icon {
            width: 36px;
            height: 36px;
            border-radius: 6px;
            display: flex;
            align-items: center;
            justify-content: center;
            margin-bottom: 0.75rem;
            background: rgba(212, 175, 55, 0.05);
        }
        
        .stat-icon i {
            font-size: 1rem;
            color: var(--gold);
        }
        
        .stat-value {
            font-size: 1.5rem;
            font-weight: 400;
            margin: 0.25rem 0;
            color: var(--text);
        }
        
        .stat-label {
            color: var(--text-dim);
            font-size: 0.7rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            margin: 0;
        }
        
        @media (max-width: 992px) {
            .stats-grid {
                grid-template-columns: repeat(2, 1fr);
            }
            .chart-row {
                grid-template-columns: 1fr;
            }
        }
        
        @media (max-width: 768px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }
        }
    </style>

    <div class="page-header">
        <h1 class="page-title">
            <span class="gold">KUMARI</span> CINEMA
        </h1>
        <p class="page-subtitle">PREMIUM EXPERIENCE • ADMIN DASHBOARD</p>
    </div>

    <!-- Stats Grid -->
    <div class="stats-grid">
        <div class="stat-card">
            <div class="stat-icon">
                <i class="fas fa-film"></i>
            </div>
            <div class="stat-value"><asp:Label ID="lblTotalMovies" runat="server" Text="0" /></div>
            <p class="stat-label">MOVIES</p>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon">
                <i class="fas fa-ticket-alt"></i>
            </div>
            <div class="stat-value"><asp:Label ID="lblTotalTickets" runat="server" Text="0" /></div>
            <p class="stat-label">TICKETS SOLD</p>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon">
                <i class="fas fa-rupee-sign"></i>
            </div>
            <div class="stat-value">रू <asp:Label ID="lblTotalRevenue" runat="server" Text="0" /></div>
            <p class="stat-label">BOX OFFICE</p>
        </div>
        
        <div class="stat-card">
            <div class="stat-icon">
                <i class="fas fa-percent"></i>
            </div>
            <div class="stat-value"><asp:Label ID="lblAvgOccupancy" runat="server" Text="0" />%</div>
            <p class="stat-label">OCCUPANCY</p>
            <asp:Literal ID="litOccupancyWidth" runat="server" Visible="false" />
        </div>
    </div>

    <!-- Charts - Side by Side -->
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
            <h4>
                <i class="fas fa-history"></i>
                RECENT TICKET SALES
            </h4>
        </div>
        <div class="card-body">
            <div class="table-container">
                <asp:Repeater ID="rptRecentTickets" runat="server">
                    <HeaderTemplate>
                        <table>
                            <thead>
                                <tr>
                                    <th>TICKET #</th>
                                    <th>CUSTOMER</th>
                                    <th>MOVIE</th>
                                    <th>PRICE</th>
                                    <th>STATUS</th>
                                    <th>SHOW TIME</th>
                                    <th>ACTION</th>
                                </tr>
                            </thead>
                            <tbody>
                    </HeaderTemplate>
                    <ItemTemplate>
                        <tr>
                            <td><span class="text-gold">#<%# Eval("TICKET_ID") %></span></td>
                            <td><%# Eval("USERNAME") %></td>
                            <td><%# Eval("MOVIE_TITLE") %></td>
                            <td><span class="text-gold">रू <%# Eval("FINAL_PRICE", "{0:N0}") %></span></td>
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
                    <FooterTemplate>
                            </tbody>
                        </table>
                    </FooterTemplate>
                </asp:Repeater>
            </div>
            <div class="ticket-footer">
                <span>Total: <span class="text-gold"><asp:Label ID="lblRecentCount" runat="server" Text="0" /></span> recent tickets</span>
                <a href="/BasicForms/Ticket.aspx" class="btn-outline">
                    VIEW ALL <i class="fas fa-arrow-right"></i>
                </a>
            </div>
        </div>
    </div>

    <script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.0/dist/chart.umd.min.js"></script>
    
    <script type="text/javascript">
        function createCharts() {
            if (typeof Chart === 'undefined') {
                setTimeout(createCharts, 100);
                return;
            }
            
            try {
                // FIXED: Added quotes around server tags to prevent parser errors
                var salesLabels = '<%= ViewState["SalesLabels"] ?? "[\'Jan\',\'Feb\',\'Mar\',\'Apr\',\'May\',\'Jun\']" %>';
                var salesData = '<%= ViewState["SalesData"] ?? "[45, 52, 38, 45, 65, 42]" %>';
                var occLabels = '<%= ViewState["OccupancyLabels"] ?? "[\'Hall A\',\'Hall B\',\'Hall C\',\'Hall D\',\'Hall E\']" %>';
                var occData = '<%= ViewState["OccupancyData"] ?? "[78, 82, 65, 45, 55]" %>';

                // Parse JSON strings back to arrays
                salesLabels = JSON.parse(salesLabels);
                salesData = JSON.parse(salesData);
                occLabels = JSON.parse(occLabels);
                occData = JSON.parse(occData);

                console.log('Sales Data:', salesData);
                console.log('Occupancy Data:', occData);

                // Get canvas elements
                const salesCanvas = document.getElementById('salesChart');
                const occCanvas = document.getElementById('occupancyChart');

                if (!salesCanvas || !occCanvas) {
                    console.error('Canvas elements not found');
                    return;
                }

                // Set explicit dimensions
                salesCanvas.style.width = '100%';
                salesCanvas.style.height = '250px';
                occCanvas.style.width = '100%';
                occCanvas.style.height = '250px';

                // Clear any existing charts
                if (window.salesChart) window.salesChart.destroy();
                if (window.occChart) window.occChart.destroy();

                // Sales Chart (Line) - with better visibility
                const salesCtx = salesCanvas.getContext('2d');
                window.salesChart = new Chart(salesCtx, {
                    type: 'line',
                    data: {
                        labels: salesLabels,
                        datasets: [{
                            label: 'Tickets Sold',
                            data: salesData,
                            borderColor: '#D4AF37',
                            backgroundColor: 'rgba(212, 175, 55, 0.15)',
                            borderWidth: 3,
                            pointRadius: 4,
                            pointBackgroundColor: '#D4AF37',
                            pointBorderColor: '#FFFFFF',
                            pointBorderWidth: 2,
                            fill: true,
                            tension: 0.2
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: true,
                        plugins: {
                            legend: { display: false },
                            tooltip: {
                                backgroundColor: '#14141C',
                                titleColor: '#D4AF37',
                                bodyColor: '#F0F0F0',
                                borderColor: '#D4AF37',
                                borderWidth: 1,
                                callbacks: {
                                    label: function (context) {
                                        return 'Tickets: ' + context.raw;
                                    }
                                }
                            }
                        },
                        scales: {
                            y: {
                                beginAtZero: true,
                                grid: {
                                    color: 'rgba(212, 175, 55, 0.15)',
                                    drawBorder: false
                                },
                                ticks: {
                                    color: '#A0A0B0',
                                    font: { size: 11, weight: '500' },
                                    stepSize: 10,
                                    callback: function (value) {
                                        return value;
                                    }
                                },
                                title: {
                                    display: true,
                                    text: 'Number of Tickets',
                                    color: '#A0A0B0',
                                    font: { size: 10 }
                                }
                            },
                            x: {
                                grid: { display: false },
                                ticks: {
                                    color: '#A0A0B0',
                                    font: { size: 11, weight: '500' }
                                }
                            }
                        }
                    }
                });

                // Occupancy Chart (Bar) - with better visibility
                const occCtx = occCanvas.getContext('2d');
                window.occChart = new Chart(occCtx, {
                    type: 'bar',
                    data: {
                        labels: occLabels,
                        datasets: [{
                            label: 'Occupancy %',
                            data: occData,
                            backgroundColor: '#D4AF37',
                            borderRadius: 6,
                            barPercentage: 0.6,
                            categoryPercentage: 0.8
                        }]
                    },
                    options: {
                        responsive: true,
                        maintainAspectRatio: true,
                        plugins: {
                            legend: { display: false },
                            tooltip: {
                                backgroundColor: '#14141C',
                                titleColor: '#D4AF37',
                                bodyColor: '#F0F0F0',
                                borderColor: '#D4AF37',
                                borderWidth: 1,
                                callbacks: {
                                    label: function (context) {
                                        return 'Occupancy: ' + context.raw + '%';
                                    }
                                }
                            }
                        },
                        scales: {
                            y: {
                                beginAtZero: true,
                                max: 100,
                                grid: {
                                    color: 'rgba(212, 175, 55, 0.15)',
                                    drawBorder: false
                                },
                                ticks: {
                                    color: '#A0A0B0',
                                    font: { size: 11, weight: '500' },
                                    stepSize: 20,
                                    callback: function (value) {
                                        return value + '%';
                                    }
                                },
                                title: {
                                    display: true,
                                    text: 'Occupancy Percentage',
                                    color: '#A0A0B0',
                                    font: { size: 10 }
                                }
                            },
                            x: {
                                grid: { display: false },
                                ticks: {
                                    color: '#A0A0B0',
                                    font: { size: 11, weight: '500' },
                                    maxRotation: 45,
                                    minRotation: 45
                                }
                            }
                        }
                    }
                });

                console.log('Charts created successfully');
            } catch (e) {
                console.error('Chart error:', e);
            }
        }

        // Initialize charts when page loads
        if (document.readyState === 'loading') {
            document.addEventListener('DOMContentLoaded', function () {
                setTimeout(createCharts, 200);
            });
        } else {
            setTimeout(createCharts, 200);
        }

        // Handle window resize
        window.addEventListener('resize', function () {
            if (window.salesChart) window.salesChart.resize();
            if (window.occChart) window.occChart.resize();
        });
    </script>
</asp:Content>