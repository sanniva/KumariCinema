<%@ Page Title="User Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="User.aspx.cs" Inherits="KumariCinema.BasicForms.User" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">
    
    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <!-- Main Content Wrapper - FIXED: No min-height forcing scroll -->
    <div style="display: flex; flex-direction: column; width: 100%;">
        
        <!-- Header Row: Title Left | Button Right -->
        <div class="d-flex justify-content-between align-items-center mb-2">
            <div>
                <h1 class="page-title" style="font-size: 1.8rem; font-weight: 400; margin: 0 0 0.25rem 0;">
                    <span class="custom-gold">USER</span> MANAGEMENT
                </h1>
                <p class="custom-text-dim small text-uppercase tracking-wide mt-1 mb-0" style="font-size: 0.75rem; font-weight: 300; letter-spacing: 1.5px;">
                    MANAGE CUSTOMERS & MOVIEGOERS
                </p>
            </div>
            <!-- ADD NEW USER BUTTON ON THE RIGHT -->
            <button type="button" onclick="openAddModal()" class="custom-btn-gold">
                <i class="bi bi-plus-lg me-2"></i> ADD NEW USER
            </button>
        </div>

        <!-- Total Users Counter (Below Header) -->
        <div class="mb-3">
            <span class="custom-text-dim" style="font-size: 0.85rem;">Total Users:</span>
            <span class="custom-gold fw-semibold ms-2" style="font-size: 1.8rem; font-weight: 400;">
                <asp:Label ID="lblTotalUsers" runat="server" Text="0" />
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

        <!-- Users Grid - FIXED: Auto height, no stretching -->
        <div class="custom-card" style="margin-bottom: 1.5rem; width: 100%;">
            <div class="custom-card-header">
                <h4 class="mb-0"><i class="bi bi-people-fill me-2 custom-gold"></i> REGISTERED USERS</h4>
            </div>
            <div class="p-0">
                <div class="table-responsive">
                    <table class="table custom-table mb-0" style="table-layout: fixed;">
                        <colgroup>
                            <col style="width: 60px">
                            <col style="width: 120px">
                            <col style="width: 180px">
                            <col style="width: 100px">
                            <col style="width: 200px"> <!-- Fixed width for address -->
                            <col style="width: 100px">
                        </colgroup>
                        <thead class="custom-table-header">
                            <tr>
                                <th class="ps-4">ID</th>
                                <th>USERNAME</th>
                                <th>EMAIL</th>
                                <th>PHONE</th>
                                <th>ADDRESS</th>
                                <th class="pe-4">ACTIONS</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptUsers" runat="server">
                                <ItemTemplate>
                                    <tr class="custom-table-row">
                                        <td class="ps-4"><span class="custom-gold fw-bold">#<%# Eval("USER_ID") %></span></td>
                                        <td><%# Eval("USERNAME") %></td>
                                        <td><%# Eval("EMAIL") %></td>
                                        <td><%# Eval("PHONE_NUMBER") %></td>
                                        <td style="overflow: hidden; text-overflow: ellipsis; white-space: nowrap;" title='<%# Eval("ADDRESS") %>'>
                                            <%# Eval("ADDRESS") ?? "-" %>
                                        </td>
                                        <td class="pe-4">
                                            <div class="d-flex gap-1">
                                                <button type="button"
                                                    class="custom-btn-icon edit-btn" 
                                                    data-id='<%# Eval("USER_ID") %>'
                                                    data-username='<%# Eval("USERNAME") %>'
                                                    data-email='<%# Eval("EMAIL") %>'
                                                    data-phone='<%# Eval("PHONE_NUMBER") %>'
                                                    data-address='<%# Eval("ADDRESS") %>'
                                                    onclick="openEditModal(this)">
                                                    <i class="bi bi-pencil-square"></i>
                                                </button>
                                                <button type="button"
                                                    class="custom-btn-icon delete-btn"
                                                    data-id='<%# Eval("USER_ID") %>'
                                                    data-username='<%# Eval("USERNAME") %>'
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
                                    <td colspan="6" class="text-center py-4 custom-text-dim">
                                        <i class="bi bi-person-slash mb-2 d-block" style="font-size: 2rem;"></i>
                                        No users found. Click "ADD NEW USER" to create one.
                                    </td>
                                </tr>
                            </asp:Panel>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>
        
        <!-- No spacer needed - footer will naturally be below -->
        
    </div> <!-- End Main Content Wrapper -->

    <!-- ADD/EDIT MODAL -->
    <div id="userModal" class="modal fade" tabindex="-1" style="display: none;" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content custom-modal-content">
                <div class="modal-header custom-modal-header">
                    <h5 class="modal-title" id="modalTitle">
                        <i class="bi bi-person-plus-fill me-2 custom-gold"></i> ADD USER
                    </h5>
                    <button type="button" class="btn-close btn-close-white" onclick="closeModal()" aria-label="Close"></button>
                </div>
                <asp:Panel ID="pnlUserForm" runat="server" DefaultButton="btnSave">
                    <asp:HiddenField ID="hfUserId" runat="server" />
                    
                    <div class="modal-body">
                        <div class="mb-3">
                            <label class="custom-form-label">USERNAME <span class="custom-gold">*</span></label>
                            <asp:TextBox ID="txtUsername" runat="server" CssClass="custom-form-control" placeholder="Enter username" />
                        </div>
                        
                        <div class="mb-3">
                            <label class="custom-form-label">EMAIL <span class="custom-gold">*</span></label>
                            <asp:TextBox ID="txtEmail" runat="server" CssClass="custom-form-control" TextMode="Email" placeholder="user@example.com" />
                        </div>
                        
                        <div class="mb-3">
                            <label class="custom-form-label">PHONE <span class="custom-gold">*</span></label>
                            <asp:TextBox ID="txtPhone" runat="server" CssClass="custom-form-control" placeholder="9841XXXXXX" />
                        </div>
                        
                        <div class="mb-3">
                            <label class="custom-form-label">ADDRESS</label>
                            <asp:TextBox ID="txtAddress" runat="server" CssClass="custom-form-control" placeholder="Enter full address" />
                        </div>
                    </div>
                    
                    <div class="modal-footer custom-modal-footer">
                        <button type="button" onclick="closeModal()" class="custom-btn-outline">CANCEL</button>
                        <asp:Button ID="btnSave" runat="server" Text="ADD USER" CssClass="custom-btn-gold" OnClick="btnSave_Click" />
                    </div>
                </asp:Panel>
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
                    <i class="bi bi-person-slash mb-3" style="font-size: 2.5rem; color: #8A6EAA;"></i>
                    <p class="custom-text-dim mb-2">Are you sure you want to delete user:</p>
                    <p class="custom-gold fw-semibold" style="font-size: 1.1rem;" id="deleteUserName"></p>
                </div>
                <div class="modal-footer custom-modal-footer justify-content-center">
                    <button type="button" onclick="closeDeleteModal()" class="custom-btn-outline">CANCEL</button>
                    <asp:HiddenField ID="hfDeleteUserId" runat="server" />
                    <asp:Button ID="btnConfirmDelete" runat="server" Text="DELETE" CssClass="custom-btn-delete" OnClick="btnConfirmDelete_Click" />
                </div>
            </div>
        </div>
    </div>

    <!-- COMPACT CSS - FIXED for proper layout -->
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

        /* FIX: MasterPage main container should handle layout */
        main.container {
            min-height: calc(100vh - 150px); /* Adjust based on your header/footer height */
            display: flex;
            flex-direction: column;
            padding-bottom: 20px; /* Add some space at bottom */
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

        /* Custom Buttons */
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

        /* Custom Table - FIXED LAYOUT */
        .custom-table {
            --bs-table-bg: transparent;
            --bs-table-color: var(--custom-text);
            margin-bottom: 0;
            font-size: 0.8rem;
            table-layout: fixed;
            width: 100%;
            background-color: transparent;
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
        
        .custom-table thead th.ps-4 {
            padding-left: 1rem !important;
        }
        
        .custom-table thead th.pe-4 {
            padding-right: 1rem !important;
        }
        
        .custom-table tbody td {
            border-bottom: 1px solid var(--custom-border-light);
            padding: 0.6rem 0.5rem;
            vertical-align: middle;
            white-space: nowrap;
            overflow: hidden;
            text-overflow: ellipsis;
            background-color: transparent;
        }
        
        .custom-table tbody td.ps-4 {
            padding-left: 1rem !important;
        }
        
        .custom-table tbody td.pe-4 {
            padding-right: 1rem !important;
        }
        
        .custom-table tbody tr:last-child td {
            border-bottom: none;
        }
        
        .custom-table-row:hover td {
            background-color: rgba(255, 255, 255, 0.02) !important;
        }

        /* Column widths via colgroup */
        col:nth-child(1) { width: 60px; }
        col:nth-child(2) { width: 120px; }
        col:nth-child(3) { width: 180px; }
        col:nth-child(4) { width: 100px; }
        col:nth-child(5) { width: 200px; } /* Fixed width for address */
        col:nth-child(6) { width: 100px; }

        /* Custom Modal */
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

        /* Custom Form Controls */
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

        .tracking-wide {
            letter-spacing: 1.5px;
        }

        /* Responsive */
        @media (max-width: 768px) {
            .d-flex.justify-content-between {
                flex-direction: column;
                align-items: flex-start !important;
                gap: 0.75rem;
            }
            
            .custom-btn-gold {
                align-self: flex-end;
            }
            
            /* On mobile, allow horizontal scroll */
            .table-responsive {
                overflow-x: auto;
            }
            
            main.container {
                min-height: calc(100vh - 200px);
                padding-bottom: 15px;
            }
        }
    </style>

    <script type="text/javascript">
        function openAddModal() {
            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-person-plus-fill me-2"></i> ADD USER';
            document.getElementById('<%= hfUserId.ClientID %>').value = '';
            document.getElementById('<%= txtUsername.ClientID %>').value = '';
            document.getElementById('<%= txtEmail.ClientID %>').value = '';
            document.getElementById('<%= txtPhone.ClientID %>').value = '';
            document.getElementById('<%= txtAddress.ClientID %>').value = '';
            document.getElementById('<%= btnSave.ClientID %>').value = 'ADD USER';
            
            var modal = new bootstrap.Modal(document.getElementById('userModal'));
            modal.show();
        }
        
        function openEditModal(button) {
            var id = button.getAttribute('data-id');
            var username = button.getAttribute('data-username');
            var email = button.getAttribute('data-email');
            var phone = button.getAttribute('data-phone');
            var address = button.getAttribute('data-address');
            
            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-pencil-square me-2"></i> EDIT USER';
            document.getElementById('<%= hfUserId.ClientID %>').value = id;
            document.getElementById('<%= txtUsername.ClientID %>').value = username;
            document.getElementById('<%= txtEmail.ClientID %>').value = email;
            document.getElementById('<%= txtPhone.ClientID %>').value = phone;
            document.getElementById('<%= txtAddress.ClientID %>').value = address || '';
            document.getElementById('<%= btnSave.ClientID %>').value = 'UPDATE USER';
            
            var modal = new bootstrap.Modal(document.getElementById('userModal'));
            modal.show();
        }
        
        function closeModal() {
            var modal = bootstrap.Modal.getInstance(document.getElementById('userModal'));
            if (modal) modal.hide();
        }
        
        function openDeleteModal(button) {
            var id = button.getAttribute('data-id');
            var username = button.getAttribute('data-username');
            
            document.getElementById('<%= hfDeleteUserId.ClientID %>').value = id;
            document.getElementById('deleteUserName').innerText = username;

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
