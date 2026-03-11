<%@ Page Title="Showtime Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Showtime.aspx.cs" Inherits="KumariCinema.BasicForms.Showtime" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- ScriptManager for UpdatePanel -->
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

    <!-- Main Content Wrapper -->
    <div style="display: flex; flex-direction: column; width: 100%;">
        
        <!-- Header Row: Title Left | Button Right -->
        <div class="d-flex justify-content-between align-items-center mb-2">
            <div>
                <h1 class="page-title" style="font-size: 1.8rem; font-weight: 400; margin: 0 0 0.25rem 0;">
                    <span class="custom-gold">SHOWTIME</span> MANAGEMENT
                </h1>
                <p class="custom-text-dim small text-uppercase tracking-wide mt-1 mb-0" style="font-size: 0.75rem; font-weight: 300; letter-spacing: 1.5px;">
                    SCHEDULE & MANAGE MOVIE SHOWTIMES
                </p>
            </div>
            <!-- ADD NEW SHOWTIME BUTTON ON THE RIGHT -->
            <button type="button" onclick="openAddModal()" class="custom-btn-gold">
                <i class="bi bi-plus-lg me-2"></i> ADD NEW SHOWTIME
            </button>
        </div>

        <!-- Total Showtimes Counter (Below Header) -->
        <div class="mb-3">
            <span class="custom-text-dim" style="font-size: 0.85rem;">Total Showtimes:</span>
            <span class="custom-gold fw-semibold ms-2" style="font-size: 1.8rem; font-weight: 400;">
                <asp:Label ID="lblTotalShowtimes" runat="server" Text="0" />
            </span>
        </div>

        <!-- Error Alert -->
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="custom-alert-error mb-4">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>
            <div>
                <strong class="d-block mb-1" style="color: #FF5555;">ERROR</strong>
                <asp:Label ID="lblErrorMessage" runat="server" CssClass="text-white" />
            </div>
        </asp:Panel>

        <!-- Success Alert -->
        <asp:Panel ID="pnlSuccess" runat="server" Visible="false" CssClass="custom-alert-success mb-4">
            <i class="bi bi-check-circle-fill me-2"></i>
            <asp:Label ID="lblSuccessMessage" runat="server" />
        </asp:Panel>

        <!-- Showtimes Grid -->
        <div class="custom-card" style="margin-bottom: 1.5rem; width: 100%;">
            <div class="custom-card-header">
                <h4 class="mb-0"><i class="bi bi-clock me-2 custom-gold"></i> SCHEDULED SHOWTIMES</h4>
            </div>
            <div class="p-0">
                <div class="table-responsive">
                    <table class="table custom-table mb-0" style="table-layout: fixed;">
                        <colgroup>
                            <col style="width: 50px">   <!-- ID -->
                            <col style="width: 150px">  <!-- MOVIE -->
                            <col style="width: 120px">  <!-- THEATER -->
                            <col style="width: 80px">   <!-- HALL -->
                            <col style="width: 90px">   <!-- DATE -->
                            <col style="width: 70px">   <!-- TIME -->
                            <col style="width: 70px">   <!-- PRICE -->
                            <col style="width: 80px">   <!-- SEATS -->
                            <col style="width: 80px">   <!-- STATUS -->
                            <col style="width: 100px">  <!-- ACTIONS -->
                        </colgroup>
                        <thead class="custom-table-header">
                            <tr>
                                <th class="ps-4">ID</th>
                                <th>MOVIE</th>
                                <th>THEATER</th>
                                <th>HALL</th>
                                <th>DATE</th>
                                <th>TIME</th>
                                <th>PRICE</th>
                                <th>SEATS</th>
                                <th>STATUS</th>
                                <th class="pe-4">ACTIONS</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptShowtimes" runat="server">
                                <ItemTemplate>
                                    <tr class="custom-table-row">
                                        <td class="ps-4"><span class="custom-gold fw-bold">#<%# Eval("SHOW_ID") %></span></td>
                                        <td style="overflow: hidden; text-overflow: ellipsis; white-space: nowrap;" title='<%# Eval("MOVIE_TITLE") %>'>
                                            <%# Eval("MOVIE_TITLE") %>
                                        </td>
                                        <td><%# Eval("THEATER_NAME") %></td>
                                        <td><%# Eval("HALL_NAME") %></td>
                                        <td><%# Convert.ToDateTime(Eval("SHOW_DATE")).ToString("yyyy-MM-dd") %></td>
                                        <td><%# Convert.ToDateTime(Eval("SHOW_TIME")).ToString("HH:mm") %></td>
                                        <td><span class="custom-gold fw-bold">रू <%# Eval("BASE_PRICE", "{0:N0}") %></span></td>
                                        <td><%# Eval("AVAILABLE_SEATS") %></td>
                                        <td>
                                            <span class='badge' style='background: <%# 
                                                Eval("SHOW_STATUS").ToString() == "Scheduled" ? "rgba(76,201,240,0.2)" :
                                                Eval("SHOW_STATUS").ToString() == "Cancelled" ? "rgba(239,35,60,0.2)" :
                                                "rgba(114,137,218,0.2)" %>; 
                                                color: <%# 
                                                Eval("SHOW_STATUS").ToString() == "Scheduled" ? "#4cc9f0" :
                                                Eval("SHOW_STATUS").ToString() == "Cancelled" ? "#ef233c" :
                                                "#7289da" %>; 
                                                border: 1px solid <%# 
                                                Eval("SHOW_STATUS").ToString() == "Scheduled" ? "#4cc9f0" :
                                                Eval("SHOW_STATUS").ToString() == "Cancelled" ? "#ef233c" :
                                                "#7289da" %>; 
                                                padding: 0.2rem 0.6rem; border-radius: 20px; font-size: 0.7rem;'>
                                                <%# Eval("SHOW_STATUS") %>
                                            </span>
                                        </td>
                                        <td class="pe-4">
                                            <div class="d-flex gap-1">
                                                <button type="button"
                                                    class="custom-btn-icon edit-btn" 
                                                    data-id='<%# Eval("SHOW_ID") %>'
                                                    data-movie='<%# Eval("MOVIE_ID") %>'
                                                    data-theater='<%# Eval("THEATER_ID") %>'
                                                    data-hall='<%# Eval("HALL_ID") %>'
                                                    data-date='<%# Convert.ToDateTime(Eval("SHOW_DATE")).ToString("yyyy-MM-dd") %>'
                                                    data-time='<%# Convert.ToDateTime(Eval("SHOW_TIME")).ToString("HH:mm") %>'
                                                    data-price='<%# Eval("BASE_PRICE") %>'
                                                    data-seats='<%# Eval("AVAILABLE_SEATS") %>'
                                                    data-status='<%# Eval("SHOW_STATUS") %>'
                                                    onclick="openEditModal(this)">
                                                    <i class="bi bi-pencil-square"></i>
                                                </button>
                                                <button type="button"
                                                    class="custom-btn-icon delete-btn"
                                                    data-id='<%# Eval("SHOW_ID") %>'
                                                    data-info='<%# Eval("MOVIE_TITLE") %> - <%# Convert.ToDateTime(Eval("SHOW_DATE")).ToString("yyyy-MM-dd") %>'
                                                    onclick="openDeleteModal(this)">
                                                    <i class="bi bi-trash3"></i>
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>
                            
                            <asp:Panel ID="pnlNoData" runat="server" Visible="false">
                                <tr>
                                    <td colspan="10" class="text-center py-4 custom-text-dim">
                                        <i class="bi bi-clock mb-2 d-block" style="font-size: 2rem;"></i>
                                        No showtimes found. Click "ADD NEW SHOWTIME" to create one.
                                    </td>
                                </tr>
                            </asp:Panel>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
        
    </div> <!-- End Main Content Wrapper -->

    <!-- ADD/EDIT MODAL with UpdatePanel for cascading dropdowns -->
    <div id="showtimeModal" class="modal fade" tabindex="-1" style="display: none;" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content custom-modal-content">
                <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>
                        <div class="modal-header custom-modal-header">
                            <h5 class="modal-title" id="modalTitle">
                                <i class="bi bi-clock me-2 custom-gold"></i> ADD SHOWTIME
                            </h5>
                            <button type="button" class="btn-close btn-close-white" onclick="closeModal()" aria-label="Close"></button>
                        </div>
                        
                        <asp:HiddenField ID="hfShowId" runat="server" />
                        
                        <div class="modal-body">
                            <!-- MOVIE Dropdown -->
                            <div class="mb-3">
                                <label class="custom-form-label">MOVIE <span class="custom-gold">*</span></label>
                                <asp:DropDownList ID="ddlMovie" runat="server" CssClass="custom-form-control">
                                    <asp:ListItem Value="">-- Select Movie --</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            
                            <!-- THEATER Dropdown with AutoPostBack -->
                            <div class="mb-3">
                                <label class="custom-form-label">THEATER <span class="custom-gold">*</span></label>
                                <asp:DropDownList ID="ddlTheater" runat="server" CssClass="custom-form-control" AutoPostBack="true" OnSelectedIndexChanged="ddlTheater_SelectedIndexChanged">
                                    <asp:ListItem Value="">-- Select Theater --</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            
                            <!-- HALL Dropdown -->
                            <div class="mb-3">
                                <label class="custom-form-label">HALL <span class="custom-gold">*</span></label>
                                <asp:DropDownList ID="ddlHall" runat="server" CssClass="custom-form-control">
                                    <asp:ListItem Value="">-- Select Hall --</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            
                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <label class="custom-form-label">DATE <span class="custom-gold">*</span></label>
                                    <asp:TextBox ID="txtShowDate" runat="server" CssClass="custom-form-control" TextMode="Date" />
                                </div>
                                <div class="col-md-6">
                                    <label class="custom-form-label">TIME <span class="custom-gold">*</span></label>
                                    <asp:TextBox ID="txtShowTime" runat="server" CssClass="custom-form-control" TextMode="Time" />
                                </div>
                            </div>
                            
                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <label class="custom-form-label">PRICE (रू) <span class="custom-gold">*</span></label>
                                    <asp:TextBox ID="txtPrice" runat="server" CssClass="custom-form-control" TextMode="Number" step="0.01" min="0" placeholder="390" />
                                </div>
                                <div class="col-md-6">
                                    <label class="custom-form-label">SEATS <span class="custom-gold">*</span></label>
                                    <asp:TextBox ID="txtSeats" runat="server" CssClass="custom-form-control" TextMode="Number" min="0" placeholder="150" />
                                </div>
                            </div>
                            
                            <div class="mb-3">
                                <label class="custom-form-label">STATUS</label>
                                <asp:DropDownList ID="ddlStatus" runat="server" CssClass="custom-form-control">
                                    <asp:ListItem Value="Scheduled">Scheduled</asp:ListItem>
                                    <asp:ListItem Value="Cancelled">Cancelled</asp:ListItem>
                                    <asp:ListItem Value="Completed">Completed</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        
                        <div class="modal-footer custom-modal-footer">
                            <button type="button" onclick="closeModal()" class="custom-btn-outline">CANCEL</button>
                            <asp:Button ID="btnSave" runat="server" Text="ADD SHOWTIME" CssClass="custom-btn-gold" OnClick="btnSave_Click" />
                        </div>
                    </ContentTemplate>
                    <Triggers>
                        <asp:AsyncPostBackTrigger ControlID="ddlTheater" EventName="SelectedIndexChanged" />
                    </Triggers>
                </asp:UpdatePanel>
            </div>
        </div>
    </div>

    <!-- DELETE CONFIRMATION MODAL -->
    <div id="deleteModal" class="modal fade" tabindex="-1" style="display: none;" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content custom-modal-content">
                <div class="modal-header custom-modal-header">
                    <h5 class="modal-title" style="color: #8A6EAA;">
                        <i class="bi bi-exclamation-triangle-fill me-2" style="color: #8A6EAA;"></i> CONFIRM DELETE
                    </h5>
                    <button type="button" class="btn-close btn-close-white" onclick="closeDeleteModal()" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center py-4">
                    <i class="bi bi-clock mb-3" style="font-size: 2.5rem; color: #8A6EAA;"></i>
                    <p class="custom-text-dim mb-2">Are you sure you want to delete showtime:</p>
                    <p class="custom-gold fw-semibold" style="font-size: 1.1rem;" id="deleteShowtimeInfo"></p>
                </div>
                <div class="modal-footer custom-modal-footer justify-content-center">
                    <button type="button" onclick="closeDeleteModal()" class="custom-btn-outline">CANCEL</button>
                    <asp:HiddenField ID="hfDeleteShowId" runat="server" />
                    <asp:Button ID="btnConfirmDelete" runat="server" Text="DELETE" CssClass="custom-btn-delete" OnClick="btnConfirmDelete_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- COMPACT CSS - Same as Theater.aspx -->
    <style>
        /* 🎬 KUMARI CINEMA COMPACT THEME 🎬 */
        :root {
            --custom-gold: #D4AF37;
            --custom-gold-soft: #C5A028;
            --custom-purple: #6B4F8F;
            --custom-purple-soft: #8A6EAA;
            --custom-dark: #0A0A0F;
            --custom-surface: #14141C;
            --custom-text: #F0F0F0;
            --custom-text-dim: #A0A0B0;
            --custom-border: rgba(212, 175, 55, 0.15);
            --custom-border-light: rgba(255, 255, 255, 0.05);
            --custom-error: #FF5555;
            --custom-error-bg: rgba(255, 0, 0, 0.15);
        }

        /* FIX: Allow natural page flow */
        html, body {
            height: 100%;
            margin: 0;
            padding: 0;
            background-color: var(--custom-dark);
        }

        /* FIX: MasterPage main container should handle layout */
        main.container {
            min-height: calc(100vh - 150px);
            display: flex;
            flex-direction: column;
        }

        .custom-gold {
            color: var(--custom-gold) !important;
        }
        
        .custom-text-dim {
            color: var(--custom-text-dim) !important;
        }

        /* Custom Alerts */
        .custom-alert-error {
            background: var(--custom-error-bg);
            border-left: 4px solid #FF0000;
            color: #FF5555;
            padding: 0.75rem 1.25rem;
            border-radius: 4px;
            display: flex;
            align-items: flex-start;
            gap: 10px;
            font-size: 0.85rem;
        }
        
        .custom-alert-success {
            background: rgba(212, 175, 55, 0.1);
            border-left: 4px solid var(--custom-gold);
            color: var(--custom-gold);
            padding: 0.75rem 1.25rem;
            border-radius: 4px;
            display: flex;
            align-items: center;
            gap: 10px;
            font-size: 0.85rem;
        }

        /* Custom Cards */
        .custom-card {
            background-color: var(--custom-surface);
            border: 1px solid var(--custom-border);
            border-radius: 6px;
            overflow: hidden;
            margin-bottom: 1.5rem;
            width: 100%;
        }
        
        .custom-card-header {
            padding: 0.75rem 1.25rem;
            border-bottom: 1px solid var(--custom-border);
            background: rgba(0, 0, 0, 0.2);
        }
        
        .custom-card-header h4 {
            color: var(--custom-text);
            font-size: 0.8rem;
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            display: flex;
            align-items: center;
            margin: 0;
        }

        /* Custom Buttons - EXACT same as Theater.aspx */
        .custom-btn-gold {
            background: var(--custom-gold);
            color: var(--custom-dark);
            border: 1px solid var(--custom-gold);
            padding: 0.4rem 1.2rem;
            border-radius: 4px;
            font-size: 0.8rem;
            font-weight: 500;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            transition: all 0.2s ease;
            text-decoration: none;
            white-space: nowrap;
        }
        
        .custom-btn-gold:hover {
            background: transparent;
            color: var(--custom-gold);
        }
        
        .custom-btn-outline {
            background: transparent;
            border: 1px solid var(--custom-border);
            color: var(--custom-text-dim);
            padding: 0.4rem 1.2rem;
            border-radius: 4px;
            font-size: 0.8rem;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            transition: all 0.2s ease;
            text-decoration: none;
        }
        
        .custom-btn-outline:hover {
            border-color: var(--custom-gold);
            color: var(--custom-gold);
        }
        
        .custom-btn-delete {
            background: var(--custom-purple);
            color: white;
            border: 1px solid var(--custom-purple);
            padding: 0.4rem 1.2rem;
            border-radius: 4px;
            font-size: 0.8rem;
            font-weight: 500;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            transition: all 0.2s ease;
        }
        
        .custom-btn-delete:hover {
            background: transparent;
            color: var(--custom-purple-soft);
        }
        
        .custom-btn-icon {
            padding: 0.2rem 0.6rem;
            border: 1px solid var(--custom-border);
            border-radius: 4px;
            color: var(--custom-text-dim);
            background: transparent;
            font-size: 0.8rem;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            transition: all 0.2s ease;
            cursor: pointer;
        }
        
        .custom-btn-icon i {
            font-size: 0.8rem;
        }
        
        .custom-btn-icon.edit-btn:hover {
            border-color: var(--custom-gold);
            color: var(--custom-gold);
        }
        
        .custom-btn-icon.delete-btn:hover {
            border-color: var(--custom-purple);
            color: var(--custom-purple-soft);
        }

        /* Custom Table - EXACT same as Theater.aspx */
        .custom-table {
            --bs-table-bg: transparent;
            --bs-table-color: var(--custom-text);
            margin-bottom: 0;
            font-size: 0.8rem;
            table-layout: fixed;
            width: 100%;
        }
        
        .custom-table thead th {
            background-color: rgba(0, 0, 0, 0.3);
            color: var(--custom-text-dim);
            font-size: 0.65rem;
            font-weight: 500;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--custom-border);
            padding: 0.6rem 0.5rem;
            white-space: nowrap;
        }
        
        .custom-table tbody td {
            border-bottom: 1px solid var(--custom-border-light);
            padding: 0.6rem 0.5rem;
            vertical-align: middle;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
        }
        
        .custom-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .custom-table-row:hover td {
            background-color: rgba(255, 255, 255, 0.02) !important;
        }

        /* Column widths via colgroup */
        col:nth-child(1) { width: 50px; }
        col:nth-child(2) { width: 150px; }
        col:nth-child(3) { width: 120px; }
        col:nth-child(4) { width: 80px; }
        col:nth-child(5) { width: 90px; }
        col:nth-child(6) { width: 70px; }
        col:nth-child(7) { width: 70px; }
        col:nth-child(8) { width: 80px; }
        col:nth-child(9) { width: 80px; }
        col:nth-child(10) { width: 100px; }

        /* Custom Modal - EXACT same as Theater.aspx */
        .custom-modal-content {
            background-color: var(--custom-surface);
            border: 1px solid var(--custom-border);
            border-radius: 8px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.5);
        }
        
        .custom-modal-header {
            padding: 1rem 1.25rem;
            border-bottom: 1px solid var(--custom-border-light);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .custom-modal-header .modal-title {
            color: var(--custom-gold);
            font-size: 1rem;
            font-weight: 500;
        }
        
        .custom-modal-footer {
            padding: 1rem 1.25rem;
            border-top: 1px solid var(--custom-border-light);
            display: flex;
            justify-content: flex-end;
            gap: 0.75rem;
        }
        
        .btn-close-white {
            filter: invert(1) grayscale(100%) brightness(200%);
            font-size: 0.8rem;
        }

        /* Custom Form Controls - EXACT same as Theater.aspx */
        .custom-form-label {
            display: block;
            color: var(--custom-text-dim);
            font-size: 0.7rem;
            margin-bottom: 0.2rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .custom-form-control {
            width: 100%;
            padding: 0.5rem 0.8rem;
            background: rgba(0, 0, 0, 0.3);
            border: 1px solid var(--custom-border-light);
            border-radius: 4px;
            color: var(--custom-text);
            font-size: 0.85rem;
        }
        
        .custom-form-control:focus {
            outline: none;
            border-color: var(--custom-gold);
        }
        
        .custom-form-control option {
            background: var(--custom-surface);
            color: var(--custom-text);
        }

        .tracking-wide {
            letter-spacing: 1.5px;
        }

        /* Responsive - EXACT same as Theater.aspx */
        @media (max-width: 768px) {
            .d-flex.justify-content-between {
                flex-direction: column;
                align-items: flex-start !important;
                gap: 0.75rem;
            }
            
            .custom-btn-gold {
                align-self: flex-end;
            }
            
            .table-responsive {
                overflow-x: auto;
            }
        }
    </style>

    <script type="text/javascript">
        var currentHallId = null;

        function openAddModal() {
            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-clock me-2"></i> ADD SHOWTIME';
            document.getElementById('<%= hfShowId.ClientID %>').value = '';
            document.getElementById('<%= ddlMovie.ClientID %>').value = '';
            document.getElementById('<%= ddlTheater.ClientID %>').value = '';
            
            // Clear hall dropdown
            var ddlHall = document.getElementById('<%= ddlHall.ClientID %>');
            while (ddlHall.options.length > 0) {
                ddlHall.remove(0);
            }
            var option = document.createElement('option');
            option.value = '';
            option.text = '-- Select Hall --';
            ddlHall.appendChild(option);
            
            document.getElementById('<%= txtShowDate.ClientID %>').value = '';
            document.getElementById('<%= txtShowTime.ClientID %>').value = '';
            document.getElementById('<%= txtPrice.ClientID %>').value = '';
            document.getElementById('<%= txtSeats.ClientID %>').value = '';
            document.getElementById('<%= ddlStatus.ClientID %>').value = 'Scheduled';
            document.getElementById('<%= btnSave.ClientID %>').value = 'ADD SHOWTIME';
            
            var modal = new bootstrap.Modal(document.getElementById('showtimeModal'));
            modal.show();
        }
        
        function openEditModal(button) {
            var id = button.getAttribute('data-id');
            var movie = button.getAttribute('data-movie');
            var theater = button.getAttribute('data-theater');
            var hall = button.getAttribute('data-hall');
            var date = button.getAttribute('data-date');
            var time = button.getAttribute('data-time');
            var price = button.getAttribute('data-price');
            var seats = button.getAttribute('data-seats');
            var status = button.getAttribute('data-status');
            
            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-pencil-square me-2"></i> EDIT SHOWTIME';
            document.getElementById('<%= hfShowId.ClientID %>').value = id;
            document.getElementById('<%= ddlMovie.ClientID %>').value = movie;
            document.getElementById('<%= ddlTheater.ClientID %>').value = theater;
            
            // Store hall ID for later
            currentHallId = hall;
            
            document.getElementById('<%= txtShowDate.ClientID %>').value = date;
            document.getElementById('<%= txtShowTime.ClientID %>').value = time;
            document.getElementById('<%= txtPrice.ClientID %>').value = price;
            document.getElementById('<%= txtSeats.ClientID %>').value = seats;
            document.getElementById('<%= ddlStatus.ClientID %>').value = status;
            document.getElementById('<%= btnSave.ClientID %>').value = 'UPDATE SHOWTIME';
            
            var modal = new bootstrap.Modal(document.getElementById('showtimeModal'));
            modal.show();
            
            // Trigger theater change to load halls
            setTimeout(function() {
                __doPostBack('<%= ddlTheater.UniqueID %>', '');
            }, 200);
        }
        
        // Set hall value after postback
        function setHallValue() {
            var ddlHall = document.getElementById('<%= ddlHall.ClientID %>');
            if (currentHallId && ddlHall.options.length > 1) {
                ddlHall.value = currentHallId;
            }
        }
        
        // Handle postback
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function(sender, args) {
            setHallValue();
        });
        
        function closeModal() {
            var modal = bootstrap.Modal.getInstance(document.getElementById('showtimeModal'));
            if (modal) modal.hide();
        }
        
        function openDeleteModal(button) {
            var id = button.getAttribute('data-id');
            var info = button.getAttribute('data-info');
            
            document.getElementById('<%= hfDeleteShowId.ClientID %>').value = id;
            document.getElementById('deleteShowtimeInfo').innerText = info;

            var modal = new bootstrap.Modal(document.getElementById('deleteModal'));
            modal.show();
        }

        function closeDeleteModal() {
            var modal = bootstrap.Modal.getInstance(document.getElementById('deleteModal'));
            if (modal) modal.hide();
        }

        // Auto-hide alerts after 5 seconds
        setTimeout(function () {
            var errorAlert = document.querySelector('.custom-alert-error');
            var successAlert = document.querySelector('.custom-alert-success');
            if (errorAlert) {
                setTimeout(function () { errorAlert.style.display = 'none'; }, 5000);
            }
            if (successAlert) {
                setTimeout(function () { successAlert.style.display = 'none'; }, 5000);
            }
        }, 5000);
    </script>
</asp:Content>