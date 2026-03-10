<%@ Page Title="Showtime Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Showtime.aspx.cs" Inherits="KumariCinema.BasicForms.Showtime" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    
    <!-- Font Awesome Icons -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.0.0/css/all.min.css" />

    <div class="page-header">
        <h1 class="page-title">
            <span class="gold">SHOWTIME</span> MANAGEMENT
        </h1>
        <p class="page-subtitle">SCHEDULE & MANAGE MOVIE SHOWTIMES</p>
    </div>

    <!-- Alert Messages -->
    <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-error">
        <i class="fas fa-exclamation-triangle"></i>
        <div>
            <strong style="color: #FF5555; display: block; margin-bottom: 5px;">ERROR</strong>
            <asp:Label ID="lblErrorMessage" runat="server" />
        </div>
    </asp:Panel>

    <asp:Panel ID="pnlSuccess" runat="server" Visible="false" CssClass="alert-success">
        <i class="fas fa-check-circle"></i>
        <asp:Label ID="lblSuccessMessage" runat="server" />
    </asp:Panel>

    <!-- Action Bar -->
    <div style="display: flex; justify-content: space-between; align-items: center; margin-bottom: 2rem;">
        <div>
            <span style="color: var(--text-dim);">Total Showtimes:</span>
            <span class="text-gold" style="font-size: 1.5rem; font-weight: 600; margin-left: 0.5rem;">
                <asp:Label ID="lblTotalShowtimes" runat="server" Text="0" />
            </span>
        </div>
        <button type="button" onclick="openAddModal()" class="btn btn-gold" style="display: flex; align-items: center; gap: 0.5rem;">
            <i class="fas fa-plus"></i> ADD SHOWTIME
        </button>
    </div>

    <!-- Showtimes Grid -->
    <div class="card">
        <div class="card-header">
            <h4><i class="fas fa-clock"></i> SCHEDULED SHOWTIMES</h4>
        </div>
        <div class="card-body" style="padding: 0;">
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>MOVIE</th>
                            <th>THEATER</th>
                            <th>HALL</th>
                            <th>DATE</th>
                            <th>TIME</th>
                            <th>PRICE</th>
                            <th>SEATS</th>
                            <th>STATUS</th>
                            <th>ACTIONS</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptShowtimes" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td><span class="text-gold">#<%# Eval("SHOW_ID") %></span></td>
                                    <td><%# Eval("MOVIE_TITLE") %></td>
                                    <td><%# Eval("THEATER_NAME") %></td>
                                    <td><%# Eval("HALL_NAME") %></td>
                                    <td><%# Eval("SHOW_DATE") %></td>
                                    <td><%# Eval("SHOW_TIME") %></td>
                                    <td><span style="color: var(--gold); font-weight: 600;">रू <%# Eval("BASE_PRICE", "{0:N0}") %></span></td>
                                    <td><%# Eval("AVAILABLE_SEATS") %></td>
                                    <td>
                                        <span class='badge <%# 
                                            Eval("SHOW_STATUS").ToString() == "Scheduled" ? "badge-scheduled" :
                                            Eval("SHOW_STATUS").ToString() == "Cancelled" ? "badge-cancelled" :
                                            "badge-completed" %>'>
                                            <%# Eval("SHOW_STATUS") %>
                                        </span>
                                    </td>
                                    <td>
                                        <div style="display: flex; gap: 0.5rem;">
                                            <button type="button"
                                                class="btn-select edit-btn" 
                                                style="border-color: var(--gold);"
                                                data-id='<%# Eval("SHOW_ID") %>'
                                                data-movie='<%# Eval("MOVIE_ID") %>'
                                                data-theater='<%# Eval("THEATER_ID") %>'
                                                data-hall='<%# Eval("HALL_ID") %>'
                                                data-date='<%# Eval("SHOW_DATE") %>'
                                                data-time='<%# Eval("SHOW_TIME") %>'
                                                data-price='<%# Eval("BASE_PRICE") %>'
                                                data-seats='<%# Eval("AVAILABLE_SEATS") %>'
                                                data-status='<%# Eval("SHOW_STATUS") %>'
                                                onclick="openEditModal(this)">
                                                <i class="fas fa-edit"></i>
                                            </button>
                                            <button type="button"
                                                class="btn-select delete-btn"
                                                style="border-color: var(--purple); color: var(--purple-soft);"
                                                data-id='<%# Eval("SHOW_ID") %>'
                                                data-info='<%# Eval("MOVIE_TITLE") %> - <%# Eval("SHOW_DATE") %>'
                                                onclick="openDeleteModal(this)">
                                                <i class="fas fa-trash"></i>
                                            </button>
                                        </div>
                                    </td>
                                </tr>
                            </ItemTemplate>
                        </asp:Repeater>
                        
                        <asp:Panel ID="pnlNoData" runat="server" Visible="false">
                            <tr>
                                <td colspan="10" style="text-align: center; padding: 3rem; color: var(--text-dim);">
                                    <i class="fas fa-clock" style="font-size: 2rem; margin-bottom: 1rem; display: block;"></i>
                                    No showtimes found. Click "ADD SHOWTIME" to create one.
                                </td>
                            </tr>
                        </asp:Panel>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- ADD/EDIT MODAL -->
    <div id="showtimeModal" class="modal" style="display: none;">
        <div class="modal-content">
            <div class="modal-header">
                <h3 id="modalTitle" style="margin: 0;"><i class="fas fa-clock"></i> ADD SHOWTIME</h3>
                <button type="button" onclick="closeModal()" style="background: none; border: none; color: var(--text-dim); font-size: 1.5rem; cursor: pointer;">&times;</button>
            </div>
            
            <asp:Panel ID="pnlShowtimeForm" runat="server" DefaultButton="btnSave">
                <asp:HiddenField ID="hfShowId" runat="server" />
                
                <div class="modal-body">
                    <!-- MOVIE Dropdown -->
                    <div class="form-group">
                        <label class="form-label">MOVIE <span style="color: var(--gold);">*</span></label>
                        <asp:DropDownList ID="ddlMovie" runat="server" CssClass="form-input">
                            <asp:ListItem Value="">-- Select Movie --</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    
                    <!-- THEATER Dropdown -->
                    <div class="form-group">
                        <label class="form-label">THEATER <span style="color: var(--gold);">*</span></label>
                        <asp:DropDownList ID="ddlTheater" runat="server" CssClass="form-input" AutoPostBack="true" OnSelectedIndexChanged="ddlTheater_SelectedIndexChanged">
                            <asp:ListItem Value="">-- Select Theater --</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    
                    <!-- HALL Dropdown -->
                    <div class="form-group">
                        <label class="form-label">HALL <span style="color: var(--gold);">*</span></label>
                        <asp:DropDownList ID="ddlHall" runat="server" CssClass="form-input">
                            <asp:ListItem Value="">-- Select Hall --</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    
                    <div class="form-row" style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem;">
                        <div class="form-group">
                            <label class="form-label">DATE <span style="color: var(--gold);">*</span></label>
                            <asp:TextBox ID="txtShowDate" runat="server" CssClass="form-input" TextMode="Date" />
                        </div>
                        <div class="form-group">
                            <label class="form-label">TIME <span style="color: var(--gold);">*</span></label>
                            <asp:TextBox ID="txtShowTime" runat="server" CssClass="form-input" TextMode="Time" />
                        </div>
                    </div>
                    
                    <div class="form-row" style="display: grid; grid-template-columns: 1fr 1fr; gap: 1rem;">
                        <div class="form-group">
                            <label class="form-label">PRICE (रू) <span style="color: var(--gold);">*</span></label>
                            <asp:TextBox ID="txtPrice" runat="server" CssClass="form-input" TextMode="Number" step="0.01" min="0" placeholder="390" />
                        </div>
                        <div class="form-group">
                            <label class="form-label">SEATS <span style="color: var(--gold);">*</span></label>
                            <asp:TextBox ID="txtSeats" runat="server" CssClass="form-input" TextMode="Number" min="0" placeholder="150" />
                        </div>
                    </div>
                    
                    <div class="form-group">
                        <label class="form-label">STATUS</label>
                        <asp:DropDownList ID="ddlStatus" runat="server" CssClass="form-input">
                            <asp:ListItem Value="Scheduled">Scheduled</asp:ListItem>
                            <asp:ListItem Value="Cancelled">Cancelled</asp:ListItem>
                            <asp:ListItem Value="Completed">Completed</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                </div>
                
                <div class="modal-footer">
                    <button type="button" onclick="closeModal()" class="btn btn-outline">CANCEL</button>
                    <asp:Button ID="btnSave" runat="server" Text="ADD SHOWTIME" CssClass="btn btn-gold" OnClick="btnSave_Click" />
                </div>
            </asp:Panel>
        </div>
    </div>

    <!-- DELETE CONFIRMATION MODAL -->
    <div id="deleteModal" class="modal" style="display: none;">
        <div class="modal-content" style="max-width: 400px;">
            <div class="modal-header">
                <h3 style="margin: 0; color: var(--purple-soft);"><i class="fas fa-exclamation-triangle"></i> CONFIRM DELETE</h3>
                <button type="button" onclick="closeDeleteModal()" style="background: none; border: none; color: var(--text-dim); font-size: 1.5rem; cursor: pointer;">&times;</button>
            </div>
            <div class="modal-body" style="text-align: center; padding: 2rem;">
                <i class="fas fa-clock" style="font-size: 3rem; color: var(--purple-soft); margin-bottom: 1rem;"></i>
                <p style="color: var(--text-dim); margin-bottom: 1rem;">Are you sure you want to delete showtime:</p>
                <p style="color: var(--gold); font-size: 1.2rem; font-weight: 500;" id="deleteShowtimeInfo"></p>
            </div>
            <div class="modal-footer" style="justify-content: center;">
                <button type="button" onclick="closeDeleteModal()" class="btn btn-outline">CANCEL</button>
                <asp:HiddenField ID="hfDeleteShowId" runat="server" />
                <asp:Button ID="btnConfirmDelete" runat="server" Text="DELETE" CssClass="btn" style="background: var(--purple); color: white; border: none;" OnClick="btnConfirmDelete_Click" />
            </div>
        </div>
    </div>

    <!-- Modal Styles -->
    <style>
        .modal {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.8);
            backdrop-filter: blur(5px);
            z-index: 10000;
            display: none;
            align-items: center;
            justify-content: center;
        }
        
        .modal-content {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 8px;
            width: 90%;
            max-width: 600px;
            box-shadow: 0 20px 40px rgba(0, 0, 0, 0.5);
            max-height: 90vh;
            overflow-y: auto;
        }
        
        .modal-header {
            padding: 1.5rem;
            border-bottom: 1px solid var(--border-light);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .modal-body {
            padding: 1.5rem;
        }
        
        .modal-footer {
            padding: 1.5rem;
            border-top: 1px solid var(--border-light);
            display: flex;
            justify-content: flex-end;
            gap: 0.75rem;
        }
        
        .form-group {
            margin-bottom: 1.25rem;
        }
        
        .form-group:last-child {
            margin-bottom: 0;
        }
        
        .form-input {
            width: 100%;
            padding: 0.75rem 1rem;
            background: rgba(0, 0, 0, 0.3);
            border: 1px solid var(--border-light);
            border-radius: 4px;
            color: var(--text);
            font-size: 0.95rem;
        }
        
        .form-input:focus {
            outline: none;
            border-color: var(--gold);
        }
        
        .form-input option {
            background: var(--surface);
            color: var(--text);
        }
        
        .form-label {
            display: block;
            color: var(--text-dim);
            font-size: 0.8rem;
            margin-bottom: 0.5rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        /* Alert Styles */
        .alert-error {
            background: rgba(255, 0, 0, 0.15);
            border-left: 4px solid #FF0000;
            color: #FF5555;
            font-weight: 500;
            padding: 1rem 1.5rem;
            border-radius: 4px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: flex-start;
            gap: 10px;
        }
        
        .alert-success {
            background: rgba(212, 175, 55, 0.1);
            border-left: 4px solid var(--gold);
            color: var(--gold);
            padding: 1rem 1.5rem;
            border-radius: 4px;
            margin-bottom: 1.5rem;
            display: flex;
            align-items: center;
            gap: 10px;
        }
        
        .btn {
            padding: 0.6rem 1.2rem;
            border: none;
            border-radius: 4px;
            font-size: 0.85rem;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s ease;
        }
        
        .btn-gold {
            background: var(--gold);
            color: var(--background);
        }
        
        .btn-gold:hover {
            background: var(--gold-soft);
        }
        
        .btn-outline {
            border: 1px solid var(--border);
            color: var(--text-dim);
            background: transparent;
        }
        
        .btn-outline:hover {
            border-color: var(--gold);
            color: var(--gold);
        }
        
        .btn-select {
            padding: 0.2rem 0.8rem;
            border: 1px solid var(--border);
            border-radius: 4px;
            color: var(--text-dim);
            background: transparent;
            font-size: 0.75rem;
            display: inline-flex;
            align-items: center;
            gap: 4px;
            transition: all 0.2s ease;
            cursor: pointer;
        }
        
        .btn-select:hover {
            border-color: var(--gold);
            color: var(--gold);
        }
        
        .text-gold {
            color: var(--gold);
        }
        
        /* Badge Styles */
        .badge-scheduled {
            background: rgba(76,201,240,0.2);
            color: #4cc9f0;
            border: 1px solid #4cc9f0;
            padding: 0.2rem 0.8rem;
            border-radius: 20px;
            font-size: 0.7rem;
            font-weight: 600;
            display: inline-block;
        }
        
        .badge-cancelled {
            background: rgba(239,35,60,0.2);
            color: #ef233c;
            border: 1px solid #ef233c;
            padding: 0.2rem 0.8rem;
            border-radius: 20px;
            font-size: 0.7rem;
            font-weight: 600;
            display: inline-block;
        }
        
        .badge-completed {
            background: rgba(114,137,218,0.2);
            color: #7289da;
            border: 1px solid #7289da;
            padding: 0.2rem 0.8rem;
            border-radius: 20px;
            font-size: 0.7rem;
            font-weight: 600;
            display: inline-block;
        }
    </style>

    <script type="text/javascript">
        function openAddModal() {
            document.getElementById('modalTitle').innerHTML = '<i class="fas fa-clock"></i> ADD SHOWTIME';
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
            document.getElementById('showtimeModal').style.display = 'flex';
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
            
            document.getElementById('modalTitle').innerHTML = '<i class="fas fa-edit"></i> EDIT SHOWTIME';
            document.getElementById('<%= hfShowId.ClientID %>').value = id;
            document.getElementById('<%= ddlMovie.ClientID %>').value = movie;
            document.getElementById('<%= ddlTheater.ClientID %>').value = theater;
            
            // Clear hall dropdown
            var ddlHall = document.getElementById('<%= ddlHall.ClientID %>');
            while (ddlHall.options.length > 0) {
                ddlHall.remove(0);
            }
            var option = document.createElement('option');
            option.value = '';
            option.text = '-- Select Hall --';
            ddlHall.appendChild(option);
            
            document.getElementById('<%= txtShowDate.ClientID %>').value = date;
            document.getElementById('<%= txtShowTime.ClientID %>').value = time;
            document.getElementById('<%= txtPrice.ClientID %>').value = price;
            document.getElementById('<%= txtSeats.ClientID %>').value = seats;
            document.getElementById('<%= ddlStatus.ClientID %>').value = status;
            document.getElementById('<%= btnSave.ClientID %>').value = 'UPDATE SHOWTIME';
            document.getElementById('showtimeModal').style.display = 'flex';
            
            // Trigger theater change to load halls
            setTimeout(function() {
                __doPostBack('<%= ddlTheater.UniqueID %>', '');
            }, 200);
        }
        
        // Set hall value after postback
        function setHallValue() {
            var hfShowId = document.getElementById('<%= hfShowId.ClientID %>').value;
            if (!hfShowId) return;
            
            var buttons = document.querySelectorAll('.edit-btn');
            var hallId = null;
            
            for (var i = 0; i < buttons.length; i++) {
                if (buttons[i].getAttribute('data-id') == hfShowId) {
                    hallId = buttons[i].getAttribute('data-hall');
                    break;
                }
            }
            
            if (hallId) {
                var ddlHall = document.getElementById('<%= ddlHall.ClientID %>');
                var checkInterval = setInterval(function() {
                    if (ddlHall.options.length > 1) {
                        ddlHall.value = hallId;
                        clearInterval(checkInterval);
                    }
                }, 100);
            }
        }
        
        // Handle postback
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function(sender, args) {
            setHallValue();
        });
        
        function closeModal() {
            document.getElementById('showtimeModal').style.display = 'none';
        }
        
        function openDeleteModal(button) {
            var id = button.getAttribute('data-id');
            var info = button.getAttribute('data-info');
            
            document.getElementById('<%= hfDeleteShowId.ClientID %>').value = id;
            document.getElementById('deleteShowtimeInfo').innerText = info;
            document.getElementById('deleteModal').style.display = 'flex';
        }

        function closeDeleteModal() {
            document.getElementById('deleteModal').style.display = 'none';
        }

        // Close modal when clicking outside
        window.onclick = function (event) {
            var showtimeModal = document.getElementById('showtimeModal');
            var deleteModal = document.getElementById('deleteModal');
            if (event.target == showtimeModal) {
                showtimeModal.style.display = 'none';
            }
            if (event.target == deleteModal) {
                deleteModal.style.display = 'none';
            }
        }

        // Auto-hide alerts after 5 seconds
        setTimeout(function () {
            var errorAlert = document.querySelector('.alert-error');
            var successAlert = document.querySelector('.alert-success');
            if (errorAlert) {
                setTimeout(function () { errorAlert.style.display = 'none'; }, 5000);
            }
            if (successAlert) {
                setTimeout(function () { successAlert.style.display = 'none'; }, 5000);
            }
        }, 5000);
    </script>
</asp:Content>