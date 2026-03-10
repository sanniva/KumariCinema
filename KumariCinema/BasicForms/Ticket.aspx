<%@ Page Title="Ticket Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Ticket.aspx.cs" Inherits="KumariCinema.BasicForms.Ticket" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    
    <!-- Add ScriptManager if not in MasterPage -->
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

    <div class="page-header">
        <h1 class="page-title">
            <span class="gold">TICKET</span> MANAGEMENT
        </h1>
        <p class="page-subtitle">MANAGE BOOKINGS & TICKET SALES</p>
    </div>

    <!-- Error Alert -->
    <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="alert-error">
        <i class="fas fa-exclamation-triangle"></i>
        <div>
            <strong style="color: #FF5555; display: block; margin-bottom: 5px;">ERROR</strong>
            <asp:Label ID="lblErrorMessage" runat="server" />
        </div>
    </asp:Panel>

    <!-- Success Alert -->
    <asp:Panel ID="pnlSuccess" runat="server" Visible="false" CssClass="alert-success">
        <i class="fas fa-check-circle"></i>
        <asp:Label ID="lblSuccessMessage" runat="server" />
    </asp:Panel>

    <!-- Action Bar -->
    <div class="action-bar">
        <div class="total-count">
            <span class="count-label">Total Tickets:</span>
            <span class="count-value">
                <asp:Label ID="lblTotalTickets" runat="server" Text="0" />
            </span>
        </div>
        <button type="button" onclick="openAddModal()" class="btn-gold-action">
            <i class="fas fa-plus"></i> BOOK NEW TICKET
        </button>
    </div>

    <!-- Tickets Grid -->
    <div class="card">
        <div class="card-header">
            <h4><i class="fas fa-ticket-alt"></i> BOOKED TICKETS</h4>
        </div>
        <div class="card-body" style="padding: 0;">
            <div class="table-container">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>USER</th>
                            <th>MOVIE</th>
                            <th>THEATER</th>
                            <th>HALL</th>
                            <th>SEAT</th>
                            <th>SHOW DATE</th>
                            <th>SHOW TIME</th>
                            <th>PRICE</th>
                            <th>STATUS</th>
                            <th>PAYMENT</th>
                            <th>BOOKED AT</th>
                            <th>ACTIONS</th>
                        </tr>
                    </thead>
                    <tbody>
                        <asp:Repeater ID="rptTickets" runat="server">
                            <ItemTemplate>
                                <tr>
                                    <td><span class="text-gold">#<%# Eval("TICKET_ID") %></span></td>
                                    <td><%# Eval("USERNAME") %></td>
                                    <td><%# Eval("MOVIE_TITLE") %></td>
                                    <td><%# Eval("THEATER_NAME") %></td>
                                    <td><%# Eval("HALL_NAME") %></td>
                                    <td><%# Eval("SEAT_NUMBER") %></td>
                                    <td><%# Eval("SHOW_DATE", "{0:yyyy-MM-dd}") %></td>
                                    <td><%# Eval("SHOW_TIME") %></td>
                                    <td><span class="text-gold">रू <%# Eval("FINAL_PRICE", "{0:N0}") %></span></td>
                                    <td>
                                        <span class='badge <%# Eval("TICKET_STATUS").ToString() == "Booked" ? "badge-paid" : "badge-pending" %>'>
                                            <%# Eval("TICKET_STATUS") %>
                                        </span>
                                    </td>
                                    <td>
                                        <span class='badge <%# Eval("PAYMENT_STATUS").ToString() == "Paid" ? "badge-paid" : "badge-pending" %>'>
                                            <%# Eval("PAYMENT_STATUS") %>
                                        </span>
                                    </td>
                                    <td><%# Eval("RESERVATION_TIME", "{0:yyyy-MM-dd HH:mm}") %></td>
                                    <td>
                                        <div class="action-buttons">
                                            <button type="button"
                                                class="action-btn edit-btn" 
                                                data-id='<%# Eval("TICKET_ID") %>'
                                                data-user='<%# Eval("USER_ID") %>'
                                                data-show='<%# Eval("SHOW_ID") %>'
                                                data-seat='<%# Eval("SEAT_NUMBER") %>'
                                                data-status='<%# Eval("TICKET_STATUS") %>'
                                                data-payment='<%# Eval("PAYMENT_STATUS") %>'
                                                data-price='<%# Eval("FINAL_PRICE") %>'
                                                data-method='<%# Eval("PAYMENT_METHOD") %>'
                                                data-channel='<%# Eval("BOOKING_CHANNEL") %>'
                                                onclick="openEditModal(this)">
                                                <i class="fas fa-edit"></i>
                                            </button>
                                            <button type="button"
                                                class="action-btn delete-btn"
                                                data-id='<%# Eval("TICKET_ID") %>'
                                                data-info='<%# Eval("USERNAME") %> - <%# Eval("SEAT_NUMBER") %>'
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
                                <td colspan="13" class="no-data">
                                    <i class="fas fa-ticket-alt"></i>
                                    No tickets found. Click "BOOK NEW TICKET" to create one.
                                </td>
                            </tr>
                        </asp:Panel>
                    </tbody>
                </table>
            </div>
        </div>
    </div>

    <!-- ADD/EDIT MODAL - FIXED OVERFLOW -->
    <div id="ticketModal" class="modal" style="display: none;">
        <div class="modal-content" style="max-width: 600px;">
            <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional">
                <ContentTemplate>
                    <div class="modal-header">
                        <h3 id="modalTitle"><i class="fas fa-ticket-alt"></i> BOOK TICKET</h3>
                        <button type="button" onclick="closeModal()" class="modal-close">&times;</button>
                    </div>
                    
                    <asp:HiddenField ID="hfTicketId" runat="server" />
                    
                    <div class="modal-body">
                        <div class="form-row">
                            <div class="form-col">
                                <label class="form-label">USER <span class="required-star">*</span></label>
                                <asp:DropDownList ID="ddlUser" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="">Select User</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="form-col">
                                <label class="form-label">SHOWTIME <span class="required-star">*</span></label>
                                <asp:DropDownList ID="ddlShowtime" runat="server" CssClass="form-control" AutoPostBack="true" OnSelectedIndexChanged="ddlShowtime_SelectedIndexChanged">
                                    <asp:ListItem Value="">Select Showtime</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-col">
                                <label class="form-label">SEAT <span class="required-star">*</span></label>
                                <asp:TextBox ID="txtSeatNumber" runat="server" CssClass="form-control" placeholder="A1" />
                            </div>
                            <div class="form-col">
                                <label class="form-label">CHANNEL</label>
                                <asp:DropDownList ID="ddlChannel" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="Online">Online</asp:ListItem>
                                    <asp:ListItem Value="Counter">Counter</asp:ListItem>
                                    <asp:ListItem Value="Mobile">Mobile</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-col">
                                <label class="form-label">TICKET STATUS</label>
                                <asp:DropDownList ID="ddlTicketStatus" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="Booked">Booked</asp:ListItem>
                                    <asp:ListItem Value="Cancelled">Cancelled</asp:ListItem>
                                    <asp:ListItem Value="Expired">Expired</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                            <div class="form-col">
                                <label class="form-label">PAYMENT STATUS</label>
                                <asp:DropDownList ID="ddlPaymentStatus" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="Paid">Paid</asp:ListItem>
                                    <asp:ListItem Value="Pending">Pending</asp:ListItem>
                                    <asp:ListItem Value="Failed">Failed</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                        
                        <div class="form-row">
                            <div class="form-col">
                                <label class="form-label">PRICE (रू) <span class="required-star">*</span></label>
                                <asp:TextBox ID="txtFinalPrice" runat="server" CssClass="form-control" TextMode="Number" placeholder="350" />
                            </div>
                            <div class="form-col">
                                <label class="form-label">PAYMENT METHOD</label>
                                <asp:DropDownList ID="ddlPaymentMethod" runat="server" CssClass="form-control">
                                    <asp:ListItem Value="">Select</asp:ListItem>
                                    <asp:ListItem Value="Cash">Cash</asp:ListItem>
                                    <asp:ListItem Value="Card">Card</asp:ListItem>
                                    <asp:ListItem Value="Online">Online</asp:ListItem>
                                </asp:DropDownList>
                            </div>
                        </div>
                    </div>
                    
                    <div class="modal-footer">
                        <button type="button" onclick="closeModal()" class="btn btn-outline">CANCEL</button>
                        <asp:Button ID="btnSave" runat="server" Text="BOOK TICKET" CssClass="btn-gold" OnClick="btnSave_Click" />
                    </div>
                </ContentTemplate>
                <Triggers>
                    <asp:AsyncPostBackTrigger ControlID="ddlShowtime" EventName="SelectedIndexChanged" />
                </Triggers>
            </asp:UpdatePanel>
        </div>
    </div>

    <!-- DELETE CONFIRMATION MODAL -->
    <div id="deleteModal" class="modal" style="display: none;">
        <div class="modal-content" style="max-width: 350px;">
            <div class="modal-header">
                <h3 style="color: var(--purple-soft);"><i class="fas fa-exclamation-triangle"></i> CONFIRM DELETE</h3>
                <button type="button" onclick="closeDeleteModal()" class="modal-close">&times;</button>
            </div>
            <div class="modal-body text-center">
                <i class="fas fa-ticket-alt delete-icon"></i>
                <p class="delete-text">Are you sure you want to delete this ticket?</p>
                <p class="delete-info" id="deleteTicketInfo"></p>
            </div>
            <div class="modal-footer center">
                <button type="button" onclick="closeDeleteModal()" class="btn btn-outline">CANCEL</button>
                <asp:HiddenField ID="hfDeleteTicketId" runat="server" />
                <asp:Button ID="btnConfirmDelete" runat="server" Text="DELETE" CssClass="btn-delete" OnClick="btnConfirmDelete_Click" />
            </div>
        </div>
    </div>

    <style>
        /* ===== GLOBAL STYLES ===== */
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
            --success: #D4AF37;
        }

        * {
            box-sizing: border-box;
        }

        /* ===== ACTION BAR ===== */
        .action-bar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 2rem;
            background: var(--surface);
            padding: 1rem 1.5rem;
            border-radius: 8px;
            border: 1px solid var(--border-light);
        }

        .total-count {
            display: flex;
            align-items: center;
            gap: 0.5rem;
        }

        .count-label {
            color: var(--text-dim);
            font-size: 0.9rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }

        .count-value {
            color: var(--gold);
            font-size: 1.8rem;
            font-weight: 600;
            line-height: 1;
        }

        .btn-gold-action {
            background: var(--gold);
            color: var(--background);
            border: none;
            padding: 0.75rem 1.5rem;
            border-radius: 6px;
            font-size: 0.9rem;
            font-weight: 600;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 0.5rem;
            transition: all 0.2s ease;
            border: 1px solid var(--gold);
        }

        .btn-gold-action:hover {
            background: transparent;
            color: var(--gold);
        }

        /* ===== MODAL STYLES ===== */
        .modal {
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0, 0, 0, 0.9);
            backdrop-filter: blur(5px);
            z-index: 10000;
            display: none;
            align-items: center;
            justify-content: center;
        }
        
        .modal-content {
            background: var(--surface);
            border: 1px solid var(--border);
            border-radius: 12px;
            width: 90%;
            box-shadow: 0 25px 50px rgba(0, 0, 0, 0.5);
            animation: modalFadeIn 0.3s ease;
        }
        
        @keyframes modalFadeIn {
            from { opacity: 0; transform: translateY(-20px); }
            to { opacity: 1; transform: translateY(0); }
        }
        
        .modal-header {
            padding: 1.25rem 1.5rem;
            border-bottom: 1px solid var(--border-light);
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        
        .modal-header h3 {
            margin: 0;
            font-size: 1.2rem;
            color: var(--gold);
            font-weight: 500;
            letter-spacing: 0.5px;
        }
        
        .modal-header h3 i {
            margin-right: 0.5rem;
        }
        
        .modal-close {
            background: none;
            border: none;
            color: var(--text-dim);
            font-size: 1.8rem;
            cursor: pointer;
            line-height: 1;
            padding: 0;
            transition: color 0.2s ease;
        }
        
        .modal-close:hover {
            color: var(--gold);
        }
        
        .modal-body {
            padding: 1.5rem;
        }
        
        .modal-footer {
            padding: 1.25rem 1.5rem;
            border-top: 1px solid var(--border-light);
            display: flex;
            justify-content: flex-end;
            gap: 0.75rem;
        }
        
        .modal-footer.center {
            justify-content: center;
        }

        /* ===== FORM STYLES ===== */
        .form-row {
            display: flex;
            gap: 1rem;
            margin-bottom: 1rem;
        }
        
        .form-row:last-child {
            margin-bottom: 0;
        }
        
        .form-col {
            flex: 1;
            min-width: 0; /* Prevents overflow */
        }
        
        .form-label {
            display: block;
            color: var(--text-dim);
            font-size: 0.75rem;
            margin-bottom: 0.3rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            font-weight: 500;
        }
        
        .required-star {
            color: var(--gold);
        }
        
        .form-control {
            width: 100%;
            padding: 0.6rem 0.8rem;
            background: rgba(0, 0, 0, 0.3);
            border: 1px solid var(--border-light);
            border-radius: 4px;
            color: var(--text);
            font-size: 0.9rem;
            transition: all 0.2s ease;
            box-sizing: border-box;
        }
        
        .form-control:focus {
            outline: none;
            border-color: var(--gold);
            box-shadow: 0 0 0 2px rgba(212, 175, 55, 0.1);
        }
        
        .form-control option {
            background: var(--surface);
            color: var(--text);
        }

        /* ===== BUTTON STYLES ===== */
        .btn {
            padding: 0.6rem 1.5rem;
            border: none;
            border-radius: 4px;
            font-size: 0.85rem;
            font-weight: 500;
            cursor: pointer;
            display: inline-flex;
            align-items: center;
            gap: 6px;
            transition: all 0.2s ease;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        
        .btn-gold {
            background: var(--gold);
            color: var(--background);
            border: 1px solid var(--gold);
        }
        
        .btn-gold:hover {
            background: transparent;
            color: var(--gold);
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
        
        .btn-delete {
            background: var(--purple);
            color: white;
            border: none;
            padding: 0.6rem 1.5rem;
            border-radius: 4px;
            font-size: 0.85rem;
            font-weight: 500;
            cursor: pointer;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border: 1px solid var(--purple);
        }
        
        .btn-delete:hover {
            background: transparent;
            color: var(--purple-soft);
        }

        /* ===== TABLE STYLES ===== */
        .table-container {
            overflow-x: auto;
        }
        
        table {
            width: 100%;
            border-collapse: collapse;
        }
        
        th {
            text-align: left;
            padding: 1rem 1rem;
            color: var(--text-dim);
            font-weight: 500;
            font-size: 0.75rem;
            text-transform: uppercase;
            letter-spacing: 0.5px;
            border-bottom: 1px solid var(--border);
            white-space: nowrap;
        }
        
        td {
            padding: 1rem 1rem;
            border-bottom: 1px solid var(--border-light);
            color: var(--text);
            font-size: 0.9rem;
        }
        
        tr:last-child td {
            border-bottom: none;
        }
        
        tr:hover td {
            background: rgba(255, 255, 255, 0.02);
        }

        .action-buttons {
            display: flex;
            gap: 0.3rem;
        }
        
        .action-btn {
            padding: 0.25rem 0.6rem;
            border: 1px solid var(--border);
            border-radius: 4px;
            color: var(--text-dim);
            background: transparent;
            font-size: 0.7rem;
            cursor: pointer;
            transition: all 0.2s ease;
        }
        
        .action-btn.edit-btn:hover {
            border-color: var(--gold);
            color: var(--gold);
        }
        
        .action-btn.delete-btn:hover {
            border-color: var(--purple);
            color: var(--purple-soft);
        }

        .no-data {
            text-align: center;
            padding: 3rem !important;
            color: var(--text-dim);
        }
        
        .no-data i {
            font-size: 2rem;
            margin-bottom: 1rem;
            display: block;
        }

        /* ===== BADGE STYLES ===== */
        .badge {
            padding: 0.2rem 0.6rem;
            border-radius: 20px;
            font-size: 0.65rem;
            font-weight: 500;
            display: inline-block;
            white-space: nowrap;
        }
        
        .badge-paid {
            background: rgba(212, 175, 55, 0.1);
            color: var(--gold);
            border: 1px solid var(--gold);
        }
        
        .badge-pending {
            background: rgba(107, 79, 143, 0.1);
            color: var(--purple-soft);
            border: 1px solid var(--purple);
        }

        /* ===== DELETE MODAL STYLES ===== */
        .text-center {
            text-align: center;
        }

        .delete-icon {
            font-size: 2.5rem;
            color: var(--purple-soft);
            margin-bottom: 0.75rem;
            display: block;
        }

        .delete-text {
            color: var(--text-dim);
            margin-bottom: 0.3rem;
            font-size: 0.9rem;
        }

        .delete-info {
            color: var(--gold);
            font-size: 1rem;
            font-weight: 500;
            margin: 0;
        }

        .text-gold {
            color: var(--gold);
        }

        /* Responsive adjustments */
        @media (max-width: 768px) {
            .action-bar {
                flex-direction: column;
                gap: 1rem;
                align-items: stretch;
            }
            
            .btn-gold-action {
                justify-content: center;
            }
            
            .form-row {
                flex-direction: column;
                gap: 1rem;
            }
        }
    </style>

    <script type="text/javascript">
        // Store edit data globally
        var editData = null;
        
        function openAddModal() {
            document.getElementById('modalTitle').innerHTML = '<i class="fas fa-ticket-alt"></i> BOOK TICKET';
            document.getElementById('<%= hfTicketId.ClientID %>').value = '';
            
            // Reset all dropdowns
            var ddlUser = document.getElementById('<%= ddlUser.ClientID %>');
            var ddlShowtime = document.getElementById('<%= ddlShowtime.ClientID %>');
            var ddlChannel = document.getElementById('<%= ddlChannel.ClientID %>');
            var ddlTicketStatus = document.getElementById('<%= ddlTicketStatus.ClientID %>');
            var ddlPaymentStatus = document.getElementById('<%= ddlPaymentStatus.ClientID %>');
            var ddlPaymentMethod = document.getElementById('<%= ddlPaymentMethod.ClientID %>');
            
            if (ddlUser) ddlUser.value = '';
            if (ddlShowtime) ddlShowtime.value = '';
            if (ddlChannel) ddlChannel.value = 'Online';
            if (ddlTicketStatus) ddlTicketStatus.value = 'Booked';
            if (ddlPaymentStatus) ddlPaymentStatus.value = 'Pending';
            if (ddlPaymentMethod) ddlPaymentMethod.value = '';
            
            var txtSeat = document.getElementById('<%= txtSeatNumber.ClientID %>');
            var txtPrice = document.getElementById('<%= txtFinalPrice.ClientID %>');
            
            if (txtSeat) txtSeat.value = '';
            if (txtPrice) txtPrice.value = '';
            
            var btnSave = document.getElementById('<%= btnSave.ClientID %>');
            if (btnSave) btnSave.value = 'BOOK TICKET';
            
            document.getElementById('ticketModal').style.display = 'flex';
        }
        
        function openEditModal(button) {
            // Store edit data
            editData = {
                id: button.getAttribute('data-id'),
                user: button.getAttribute('data-user'),
                show: button.getAttribute('data-show'),
                seat: button.getAttribute('data-seat'),
                status: button.getAttribute('data-status'),
                payment: button.getAttribute('data-payment'),
                price: button.getAttribute('data-price'),
                method: button.getAttribute('data-method'),
                channel: button.getAttribute('data-channel')
            };
            
            // Set the hidden field
            document.getElementById('<%= hfTicketId.ClientID %>').value = editData.id;
            
            // Set user dropdown
            var ddlUser = document.getElementById('<%= ddlUser.ClientID %>');
            if (ddlUser) ddlUser.value = editData.user;
            
            // Set showtime dropdown
            var ddlShowtime = document.getElementById('<%= ddlShowtime.ClientID %>');
            if (ddlShowtime) {
                ddlShowtime.value = editData.show;
            }
            
            // Set modal title and button text
            document.getElementById('modalTitle').innerHTML = '<i class="fas fa-edit"></i> EDIT TICKET';
            var btnSave = document.getElementById('<%= btnSave.ClientID %>');
            if (btnSave) btnSave.value = 'UPDATE TICKET';
            
            // Show the modal immediately
            document.getElementById('ticketModal').style.display = 'flex';
            
            // Set other values
            setEditValues();
        }
        
        function setEditValues() {
            if (editData) {
                var txtSeat = document.getElementById('<%= txtSeatNumber.ClientID %>');
                var ddlChannel = document.getElementById('<%= ddlChannel.ClientID %>');
                var ddlTicketStatus = document.getElementById('<%= ddlTicketStatus.ClientID %>');
                var ddlPaymentStatus = document.getElementById('<%= ddlPaymentStatus.ClientID %>');
                var txtPrice = document.getElementById('<%= txtFinalPrice.ClientID %>');
                var ddlPaymentMethod = document.getElementById('<%= ddlPaymentMethod.ClientID %>');
                
                if (txtSeat) txtSeat.value = editData.seat;
                if (ddlChannel) ddlChannel.value = editData.channel || 'Online';
                if (ddlTicketStatus) ddlTicketStatus.value = editData.status;
                if (ddlPaymentStatus) ddlPaymentStatus.value = editData.payment;
                if (txtPrice) txtPrice.value = editData.price;
                if (ddlPaymentMethod) ddlPaymentMethod.value = editData.method || '';
            }
        }
        
        function closeModal() {
            document.getElementById('ticketModal').style.display = 'none';
            editData = null;
        }
        
        function openDeleteModal(button) {
            var id = button.getAttribute('data-id');
            var info = button.getAttribute('data-info');
            
            document.getElementById('<%= hfDeleteTicketId.ClientID %>').value = id;
            document.getElementById('deleteTicketInfo').innerText = info;
            document.getElementById('deleteModal').style.display = 'flex';
        }

        function closeDeleteModal() {
            document.getElementById('deleteModal').style.display = 'none';
        }

        // Close modal when clicking outside
        window.onclick = function (event) {
            var ticketModal = document.getElementById('ticketModal');
            var deleteModal = document.getElementById('deleteModal');
            if (event.target == ticketModal) {
                ticketModal.style.display = 'none';
                editData = null;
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
                setTimeout(function () {
                    errorAlert.style.display = 'none';
                }, 5000);
            }
            if (successAlert) {
                setTimeout(function () {
                    successAlert.style.display = 'none';
                }, 5000);
            }
        }, 5000);

        // This ensures modal stays visible after async postback
        Sys.WebForms.PageRequestManager.getInstance().add_endRequest(function (sender, args) {
            var modal = document.getElementById('ticketModal');
            if (modal && modal.style.display === 'flex') {
                setEditValues();
            }
        });
    </script>
</asp:Content>