<%@ Page Title="Ticket Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Ticket.aspx.cs" Inherits="KumariCinema.BasicForms.Ticket" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

    <div style="display: flex; flex-direction: column; width: 100%;">

        <!-- Header Row -->
        <div class="d-flex justify-content-between align-items-center mb-2">
            <div>
                <h1 class="page-title" style="font-size: 1.8rem; font-weight: 400; margin: 0 0 0.25rem 0;">
                    <span class="custom-gold">TICKET</span> MANAGEMENT
                </h1>
                <p class="custom-text-dim small text-uppercase tracking-wide mt-1 mb-0" style="font-size: 0.75rem; font-weight: 300; letter-spacing: 1.5px;">
                    MANAGE BOOKINGS & TICKET SALES
                </p>
            </div>
            <button type="button" onclick="openAddModal()" class="custom-btn-gold">
                <i class="bi bi-plus-lg me-2"></i> BOOK NEW TICKET
            </button>
        </div>

        <!-- Counter -->
        <div class="mb-3">
            <span class="custom-text-dim" style="font-size: 0.85rem;">Total Tickets:</span>
            <span class="custom-gold fw-semibold ms-2" style="font-size: 1.8rem; font-weight: 400;">
                <asp:Label ID="lblTotalTickets" runat="server" Text="0" />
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

        <!-- Tickets Table -->
        <div class="custom-card" style="margin-bottom: 1.5rem; width: 100%;">
            <div class="custom-card-header">
                <h4 class="mb-0"><i class="bi bi-ticket-perforated me-2 custom-gold"></i> BOOKED TICKETS</h4>
            </div>
            <div class="p-0">
                <div class="table-responsive">
                    <table class="table custom-table mb-0" style="table-layout: fixed;">
                        <colgroup>
                            <col style="width: 70px">
                            <col style="width: 100px">
                            <col style="width: 140px">
                            <col style="width: 120px">
                            <col style="width: 70px">
                            <col style="width: 55px">
                            <col style="width: 90px">
                            <col style="width: 60px">
                            <col style="width: 70px">
                            <col style="width: 75px">
                            <col style="width: 75px">
                            <col style="width: 130px">
                            <col style="width: 90px">
                        </colgroup>
                        <thead class="custom-table-header">
                            <tr>
                                <th class="ps-3">ID</th>
                                <th>USER</th>
                                <th>MOVIE</th>
                                <th>THEATER</th>
                                <th>HALL</th>
                                <th>SEAT</th>
                                <th>SHOW DATE</th>
                                <th>TIME</th>
                                <th>PRICE</th>
                                <th>STATUS</th>
                                <th>PAYMENT</th>
                                <th>BOOKED AT</th>
                                <th class="pe-4">ACTIONS</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptTickets" runat="server">
                                <ItemTemplate>
                                    <tr class="custom-table-row">
                                        <td class="ps-3" style="overflow:visible;"><span class="custom-gold fw-bold">#<%# Eval("TICKET_ID") %></span></td>
                                        <td><%# Eval("USERNAME") %></td>
                                        <td style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title='<%# Eval("MOVIE_TITLE") %>'><%# Eval("MOVIE_TITLE") %></td>
                                        <td style="overflow:hidden;text-overflow:ellipsis;white-space:nowrap;" title='<%# Eval("THEATER_NAME") %>'><%# Eval("THEATER_NAME") %></td>
                                        <td><%# Eval("HALL_NAME") %></td>
                                        <td><%# Eval("SEAT_NUMBER") %></td>
                                        <td><%# Convert.ToDateTime(Eval("SHOW_DATE")).ToString("yyyy-MM-dd") %></td>
                                        <td><%# Eval("SHOW_TIME") %></td>
                                        <td><span class="custom-gold fw-bold">&#x930;&#x942; <%# Eval("FINAL_PRICE", "{0:N0}") %></span></td>
                                        <td>
                                            <span class="tk-badge <%# Eval("TICKET_STATUS").ToString() == "Booked" ? "badge-booked" : Eval("TICKET_STATUS").ToString() == "Cancelled" ? "badge-cancelled" : "badge-expired" %>">
                                                <%# Eval("TICKET_STATUS") %>
                                            </span>
                                        </td>
                                        <td>
                                            <span class="tk-badge <%# Eval("PAYMENT_STATUS").ToString() == "Paid" ? "badge-paid" : Eval("PAYMENT_STATUS").ToString() == "Pending" ? "badge-pending" : "badge-failed" %>">
                                                <%# Eval("PAYMENT_STATUS") %>
                                            </span>
                                        </td>
                                        <td><%# Convert.ToDateTime(Eval("RESERVATION_TIME")).ToString("yyyy-MM-dd HH:mm") %></td>
                                        <td class="pe-4">
                                            <div class="d-flex gap-1">
                                                <button type="button"
                                                    class="custom-btn-icon edit-btn"
                                                    data-id='<%# Eval("TICKET_ID") %>'
                                                    data-username='<%# Eval("USERNAME") %>'
                                                    data-show='<%# Eval("SHOW_ID") %>'
                                                    data-seat='<%# Eval("SEAT_NUMBER") %>'
                                                    data-status='<%# Eval("TICKET_STATUS") %>'
                                                    data-payment='<%# Eval("PAYMENT_STATUS") %>'
                                                    data-price='<%# Eval("FINAL_PRICE") %>'
                                                    data-method='<%# Eval("PAYMENT_METHOD") %>'
                                                    data-channel='<%# Eval("BOOKING_CHANNEL") %>'
                                                    onclick="openEditModal(this)">
                                                    <i class="bi bi-pencil-square"></i>
                                                </button>
                                                <button type="button"
                                                    class="custom-btn-icon delete-btn"
                                                    data-id='<%# Eval("TICKET_ID") %>'
                                                    data-info='<%# Eval("USERNAME") %> &#8212; Seat <%# Eval("SEAT_NUMBER") %>'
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
                                    <td colspan="13" class="text-center py-4 custom-text-dim">
                                        <i class="bi bi-ticket mb-2 d-block" style="font-size: 2rem;"></i>
                                        No tickets found. Click "BOOK NEW TICKET" to create one.
                                    </td>
                                </tr>
                            </asp:Panel>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

    </div>

    <!-- ===== ADD/EDIT MODAL ===== -->
    <div id="ticketModal" class="modal fade" tabindex="-1" style="display:none;" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-lg">
            <div class="modal-content custom-modal-content">
                <asp:UpdatePanel ID="upModal" runat="server" UpdateMode="Conditional">
                    <ContentTemplate>

                        <div class="modal-header custom-modal-header">
                            <h5 class="modal-title" id="modalTitle">
                                <i class="bi bi-ticket-perforated me-2 custom-gold"></i> BOOK TICKET
                            </h5>
                            <button type="button" class="btn-close btn-close-white" onclick="closeModal()" aria-label="Close"></button>
                        </div>

                        <asp:HiddenField ID="hfTicketId" runat="server" />

                        <div class="modal-body">

                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <label class="custom-form-label">USERNAME <span class="custom-gold">*</span></label>
                                    <asp:TextBox ID="txtUsername" runat="server" CssClass="custom-form-control" placeholder="e.g. amira_r" />
                                </div>
                                <div class="col-md-6">
                                    <label class="custom-form-label">SHOWTIME <span class="custom-gold">*</span></label>
                                    <asp:DropDownList ID="ddlShowtime" runat="server" CssClass="custom-form-control"
                                        AutoPostBack="true" OnSelectedIndexChanged="ddlShowtime_SelectedIndexChanged">
                                        <asp:ListItem Value="">-- Select Showtime --</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <label class="custom-form-label">SEAT NUMBER <span class="custom-gold">*</span></label>
                                    <asp:TextBox ID="txtSeatNumber" runat="server" CssClass="custom-form-control" placeholder="e.g. A1" />
                                </div>
                                <div class="col-md-6">
                                    <label class="custom-form-label">BOOKING CHANNEL</label>
                                    <asp:DropDownList ID="ddlChannel" runat="server" CssClass="custom-form-control">
                                        <asp:ListItem Value="Online">Online</asp:ListItem>
                                        <asp:ListItem Value="Counter">Counter</asp:ListItem>
                                        <asp:ListItem Value="Mobile">Mobile</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <label class="custom-form-label">TICKET STATUS</label>
                                    <asp:DropDownList ID="ddlTicketStatus" runat="server" CssClass="custom-form-control">
                                        <asp:ListItem Value="Booked">Booked</asp:ListItem>
                                        <asp:ListItem Value="Cancelled">Cancelled</asp:ListItem>
                                        <asp:ListItem Value="Expired">Expired</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                                <div class="col-md-6">
                                    <label class="custom-form-label">PAYMENT STATUS</label>
                                    <asp:DropDownList ID="ddlPaymentStatus" runat="server" CssClass="custom-form-control">
                                        <asp:ListItem Value="Paid">Paid</asp:ListItem>
                                        <asp:ListItem Value="Pending">Pending</asp:ListItem>
                                        <asp:ListItem Value="Failed">Failed</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                            </div>

                            <div class="row mb-3">
                                <div class="col-md-6">
                                    <label class="custom-form-label">PRICE (&#x930;&#x942;) <span class="custom-gold">*</span></label>
                                    <asp:TextBox ID="txtFinalPrice" runat="server" CssClass="custom-form-control" TextMode="Number" placeholder="350" />
                                </div>
                                <div class="col-md-6">
                                    <label class="custom-form-label">PAYMENT METHOD</label>
                                    <asp:DropDownList ID="ddlPaymentMethod" runat="server" CssClass="custom-form-control">
                                        <asp:ListItem Value="">-- Select --</asp:ListItem>
                                        <asp:ListItem Value="Cash">Cash</asp:ListItem>
                                        <asp:ListItem Value="Card">Card</asp:ListItem>
                                        <asp:ListItem Value="Online">Online</asp:ListItem>
                                    </asp:DropDownList>
                                </div>
                            </div>

                        </div>

                        <div class="modal-footer custom-modal-footer">
                            <button type="button" onclick="closeModal()" class="custom-btn-outline">CANCEL</button>
                            <asp:Button ID="btnSave" runat="server" Text="BOOK TICKET" CssClass="custom-btn-gold" OnClick="btnSave_Click" />
                        </div>

                    </ContentTemplate>
                    <Triggers>
                        <asp:AsyncPostBackTrigger ControlID="ddlShowtime" EventName="SelectedIndexChanged" />
                    </Triggers>
                </asp:UpdatePanel>
            </div>
        </div>
    </div>

    <!-- ===== DELETE MODAL ===== -->
    <div id="deleteModal" class="modal fade" tabindex="-1" style="display:none;" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content custom-modal-content">
                <div class="modal-header custom-modal-header">
                    <h5 class="modal-title" style="color: #8A6EAA;">
                        <i class="bi bi-exclamation-triangle-fill me-2" style="color: #8A6EAA;"></i> CONFIRM DELETE
                    </h5>
                    <button type="button" class="btn-close btn-close-white" onclick="closeDeleteModal()" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center py-4">
                    <i class="bi bi-ticket mb-3" style="font-size: 2.5rem; color: #8A6EAA; display: block;"></i>
                    <p class="custom-text-dim mb-2">Are you sure you want to delete this ticket?</p>
                    <p class="custom-gold fw-semibold" style="font-size: 1.1rem;" id="deleteTicketInfo"></p>
                </div>
                <div class="modal-footer custom-modal-footer justify-content-center">
                    <button type="button" onclick="closeDeleteModal()" class="custom-btn-outline">CANCEL</button>
                    <asp:HiddenField ID="hfDeleteTicketId" runat="server" />
                    <asp:Button ID="btnConfirmDelete" runat="server" Text="DELETE" CssClass="custom-btn-delete" OnClick="btnConfirmDelete_Click" />
                </div>
            </div>
        </div>
    </div>

    <style>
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
        }
        html, body { height: 100%; margin: 0; padding: 0; background-color: var(--custom-dark); }
        main.container { min-height: calc(100vh - 150px); display: flex; flex-direction: column; }
        .custom-gold { color: var(--custom-gold) !important; }
        .custom-text-dim { color: var(--custom-text-dim) !important; }

        .custom-alert-error {
            background: rgba(255,0,0,0.15); border-left: 4px solid #FF0000;
            color: #FF5555; padding: 0.75rem 1.25rem; border-radius: 4px;
            display: flex; align-items: flex-start; gap: 10px; font-size: 0.85rem;
        }
        .custom-alert-success {
            background: rgba(212,175,55,0.1); border-left: 4px solid var(--custom-gold);
            color: var(--custom-gold); padding: 0.75rem 1.25rem; border-radius: 4px;
            display: flex; align-items: center; gap: 10px; font-size: 0.85rem;
        }

        .custom-card { background-color: var(--custom-surface); border: 1px solid var(--custom-border); border-radius: 6px; overflow: hidden; margin-bottom: 1.5rem; width: 100%; }
        .custom-card-header { padding: 0.75rem 1.25rem; border-bottom: 1px solid var(--custom-border); background: rgba(0,0,0,0.2); }
        .custom-card-header h4 { color: var(--custom-text); font-size: 0.8rem; font-weight: 500; text-transform: uppercase; letter-spacing: 0.5px; display: flex; align-items: center; margin: 0; }

        .custom-btn-gold { background: var(--custom-gold); color: var(--custom-dark); border: 1px solid var(--custom-gold); padding: 0.4rem 1.2rem; border-radius: 4px; font-size: 0.8rem; font-weight: 500; cursor: pointer; display: inline-flex; align-items: center; transition: all 0.2s ease; text-decoration: none; white-space: nowrap; }
        .custom-btn-gold:hover { background: transparent; color: var(--custom-gold); }
        .custom-btn-outline { background: transparent; border: 1px solid var(--custom-border); color: var(--custom-text-dim); padding: 0.4rem 1.2rem; border-radius: 4px; font-size: 0.8rem; cursor: pointer; display: inline-flex; align-items: center; transition: all 0.2s ease; text-decoration: none; }
        .custom-btn-outline:hover { border-color: var(--custom-gold); color: var(--custom-gold); }
        .custom-btn-delete { background: var(--custom-purple); color: white; border: 1px solid var(--custom-purple); padding: 0.4rem 1.2rem; border-radius: 4px; font-size: 0.8rem; font-weight: 500; cursor: pointer; display: inline-flex; align-items: center; transition: all 0.2s ease; }
        .custom-btn-delete:hover { background: transparent; color: var(--custom-purple-soft); }
        .custom-btn-icon { padding: 0.2rem 0.6rem; border: 1px solid var(--custom-border); border-radius: 4px; color: var(--custom-text-dim); background: transparent; font-size: 0.8rem; display: inline-flex; align-items: center; gap: 4px; transition: all 0.2s ease; cursor: pointer; }
        .custom-btn-icon i { font-size: 0.8rem; }
        .custom-btn-icon.edit-btn:hover { border-color: var(--custom-gold); color: var(--custom-gold); }
        .custom-btn-icon.delete-btn:hover { border-color: var(--custom-purple); color: var(--custom-purple-soft); }

        .custom-table { --bs-table-bg: transparent; --bs-table-color: var(--custom-text); margin-bottom: 0; font-size: 0.8rem; table-layout: fixed; width: 100%; }
        .custom-table thead th { background-color: rgba(0,0,0,0.3); color: var(--custom-text-dim); font-size: 0.65rem; font-weight: 500; text-transform: uppercase; letter-spacing: 0.5px; border-bottom: 1px solid var(--custom-border); padding: 0.6rem 0.5rem; white-space: nowrap; }
        .custom-table tbody td { border-bottom: 1px solid var(--custom-border-light); padding: 0.6rem 0.5rem; vertical-align: middle; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; color: var(--custom-text); }
        .custom-table tbody tr:last-child td { border-bottom: none; }
        .custom-table-row:hover td { background-color: rgba(255,255,255,0.02) !important; }

        .tk-badge { padding: 0.15rem 0.65rem; border-radius: 20px; font-size: 0.65rem; font-weight: 600; display: inline-block; border: 1px solid transparent; }
        .badge-booked    { background: rgba(76,201,240,0.15);  color: #4cc9f0; border-color: #4cc9f0; }
        .badge-cancelled { background: rgba(239,35,60,0.15);   color: #ef233c; border-color: #ef233c; }
        .badge-expired   { background: rgba(160,160,176,0.15); color: #A0A0B0; border-color: #A0A0B0; }
        .badge-paid      { background: rgba(212,175,55,0.15);  color: #D4AF37; border-color: #D4AF37; }
        .badge-pending   { background: rgba(255,193,7,0.15);   color: #ffc107; border-color: #ffc107; }
        .badge-failed    { background: rgba(239,35,60,0.15);   color: #ef233c; border-color: #ef233c; }

        .custom-modal-content { background-color: var(--custom-surface); border: 1px solid var(--custom-border); border-radius: 8px; box-shadow: 0 20px 40px rgba(0,0,0,0.5); }
        .custom-modal-header { padding: 1rem 1.25rem; border-bottom: 1px solid var(--custom-border-light); display: flex; justify-content: space-between; align-items: center; }
        .custom-modal-header .modal-title { color: var(--custom-gold); font-size: 1rem; font-weight: 500; }
        .modal-body { background-color: var(--custom-surface); padding: 1.25rem; color: var(--custom-text); }
        .custom-modal-footer { padding: 1rem 1.25rem; border-top: 1px solid var(--custom-border-light); background-color: var(--custom-surface); display: flex; justify-content: flex-end; gap: 0.75rem; }
        .btn-close-white { filter: invert(1) grayscale(100%) brightness(200%); font-size: 0.8rem; }

        .custom-form-label { display: block; color: var(--custom-text-dim); font-size: 0.7rem; margin-bottom: 0.2rem; text-transform: uppercase; letter-spacing: 0.5px; }
        .custom-form-control { width: 100%; padding: 0.5rem 0.8rem; background: rgba(0,0,0,0.3); border: 1px solid var(--custom-border-light); border-radius: 4px; color: var(--custom-text); font-size: 0.85rem; }
        .custom-form-control:focus { outline: none; border-color: var(--custom-gold); }
        .custom-form-control option { background: var(--custom-surface); color: var(--custom-text); }
        .tracking-wide { letter-spacing: 1.5px; }

        @media (max-width: 768px) {
            .d-flex.justify-content-between { flex-direction: column; align-items: flex-start !important; gap: 0.75rem; }
            .custom-btn-gold { align-self: flex-end; }
            .table-responsive { overflow-x: auto; }
        }
    </style>

    <script type="text/javascript">
        function openAddModal() {
            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-ticket-perforated me-2"></i> BOOK TICKET';
            document.getElementById('<%= hfTicketId.ClientID %>').value = '';
            document.getElementById('<%= txtUsername.ClientID %>').value = '';
            document.getElementById('<%= ddlShowtime.ClientID %>').value = '';
            document.getElementById('<%= txtSeatNumber.ClientID %>').value = '';
            document.getElementById('<%= ddlChannel.ClientID %>').value = 'Online';
            document.getElementById('<%= ddlTicketStatus.ClientID %>').value = 'Booked';
            document.getElementById('<%= ddlPaymentStatus.ClientID %>').value = 'Pending';
            document.getElementById('<%= txtFinalPrice.ClientID %>').value = '';
            document.getElementById('<%= ddlPaymentMethod.ClientID %>').value = '';
            document.getElementById('<%= btnSave.ClientID %>').value = 'BOOK TICKET';
            new bootstrap.Modal(document.getElementById('ticketModal')).show();
        }

        function openEditModal(btn) {
            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-pencil-square me-2"></i> EDIT TICKET';
            document.getElementById('<%= hfTicketId.ClientID %>').value       = btn.getAttribute('data-id');
            document.getElementById('<%= txtUsername.ClientID %>').value      = btn.getAttribute('data-username');
            document.getElementById('<%= ddlShowtime.ClientID %>').value      = btn.getAttribute('data-show');
            document.getElementById('<%= txtSeatNumber.ClientID %>').value    = btn.getAttribute('data-seat');
            document.getElementById('<%= ddlTicketStatus.ClientID %>').value  = btn.getAttribute('data-status');
            document.getElementById('<%= ddlPaymentStatus.ClientID %>').value = btn.getAttribute('data-payment');
            document.getElementById('<%= txtFinalPrice.ClientID %>').value    = btn.getAttribute('data-price');
            document.getElementById('<%= ddlPaymentMethod.ClientID %>').value = btn.getAttribute('data-method') || '';
            document.getElementById('<%= ddlChannel.ClientID %>').value = btn.getAttribute('data-channel') || 'Online';
            document.getElementById('<%= btnSave.ClientID %>').value = 'UPDATE TICKET';
            new bootstrap.Modal(document.getElementById('ticketModal')).show();
        }

        function closeModal() {
            var m = bootstrap.Modal.getInstance(document.getElementById('ticketModal'));
            if (m) m.hide();
        }

        function openDeleteModal(btn) {
            document.getElementById('<%= hfDeleteTicketId.ClientID %>').value = btn.getAttribute('data-id');
            document.getElementById('deleteTicketInfo').innerText = btn.getAttribute('data-info');
            new bootstrap.Modal(document.getElementById('deleteModal')).show();
        }

        function closeDeleteModal() {
            var m = bootstrap.Modal.getInstance(document.getElementById('deleteModal'));
            if (m) m.hide();
        }

        setTimeout(function () {
            var e = document.querySelector('.custom-alert-error');
            var s = document.querySelector('.custom-alert-success');
            if (e) setTimeout(function () { e.style.display = 'none'; }, 5000);
            if (s) setTimeout(function () { s.style.display = 'none'; }, 5000);
        }, 5000);
    </script>

</asp:Content>
