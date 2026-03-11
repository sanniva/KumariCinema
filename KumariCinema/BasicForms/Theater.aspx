<%@ Page Title="Theater Management" Language="C#" MasterPageFile="~/Site.Master" AutoEventWireup="true" CodeBehind="Theater.aspx.cs" Inherits="KumariCinema.BasicForms.Theater" %>

<asp:Content ID="Content1" ContentPlaceHolderID="MainContent" runat="server">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <asp:ScriptManager ID="ScriptManager1" runat="server"></asp:ScriptManager>

    <div style="display: flex; flex-direction: column; width: 100%;">

        <!-- Header -->
        <div class="d-flex justify-content-between align-items-center mb-2">
            <div>
                <h1 style="font-size: 1.8rem; font-weight: 400; margin: 0 0 0.25rem 0;">
                    <span class="custom-gold">THEATER</span> MANAGEMENT
                </h1>
                <p class="custom-text-dim small mb-0" style="font-size: 0.75rem; font-weight: 300; letter-spacing: 1.5px;">
                    MANAGE CINEMA THEATERS & LOCATIONS
                </p>
            </div>
            <button type="button" onclick="openAddModal()" class="custom-btn-gold">
                <i class="bi bi-plus-lg me-2"></i> ADD THEATER
            </button>
        </div>

        <!-- Stats -->
        <div class="row mb-4">
            <div class="col-md-3">
                <div class="custom-stat-card">
                    <div class="d-flex justify-content-between align-items-center">
                        <div>
                            <p class="custom-stat-label">TOTAL THEATERS</p>
                            <h3 class="custom-stat-value"><asp:Label ID="lblTotalTheaters" runat="server" Text="0" /></h3>
                        </div>
                        <i class="bi bi-building custom-stat-icon"></i>
                    </div>
                </div>
            </div>
        </div>

        <!-- Filter Section -->
        <div class="custom-filter-section mb-3">
            <div class="row align-items-center">
                <div class="col-md-8">
                    <div class="search-box">
                        <i class="bi bi-search"></i>
                        <asp:TextBox ID="txtSearch" runat="server" CssClass="custom-filter-input"
                            placeholder="Search theaters..." OnTextChanged="Filter_Changed" AutoPostBack="true" />
                    </div>
                </div>
                <div class="col-md-2 text-end">
                    <asp:Button ID="btnClearFilters" runat="server" CssClass="custom-btn-outline"
                        Text="CLEAR" OnClick="btnClearFilters_Click" />
                </div>
            </div>
        </div>

        <!-- Error / Success Alerts -->
        <asp:Panel ID="pnlError" runat="server" Visible="false" CssClass="custom-alert-error mb-3">
            <i class="bi bi-exclamation-triangle-fill me-2"></i>
            <div>
                <strong class="d-block mb-1" style="color:#FF5555;">ERROR</strong>
                <asp:Label ID="lblErrorMessage" runat="server" CssClass="text-white" />
            </div>
        </asp:Panel>

        <asp:Panel ID="pnlSuccess" runat="server" Visible="false" CssClass="custom-alert-success mb-3">
            <i class="bi bi-check-circle-fill me-2"></i>
            <asp:Label ID="lblSuccessMessage" runat="server" />
        </asp:Panel>

        <!-- ORA code panel (hidden by default) -->
        <asp:Panel ID="pnlOraCode" runat="server" Visible="false"></asp:Panel>

        <!-- Theaters Table -->
        <div class="custom-card">
            <div class="custom-card-header">
                <h4 class="mb-0"><i class="bi bi-building me-2 custom-gold"></i> ALL THEATERS</h4>
            </div>
            <div class="p-0">
                <div class="table-responsive">
                    <table class="table custom-table mb-0">
                        <thead class="custom-table-header">
                            <tr>
                                <th class="ps-4">ID</th>
                                <th>THEATER NAME</th>
                                <th>CITY</th>
                                <th>PHONE</th>
                                <th class="pe-4">ACTIONS</th>
                            </tr>
                        </thead>
                        <tbody>
                            <asp:Repeater ID="rptTheaters" runat="server">
                                <ItemTemplate>
                                    <tr class="custom-table-row">
                                        <td class="ps-4"><span class="custom-gold fw-bold">#<%# Eval("THEATER_ID") %></span></td>
                                        <td><strong><%# Eval("THEATER_NAME") %></strong></td>
                                        <td><%# Eval("THEATER_CITY") %></td>
                                        <td><%# Eval("THEATER_PHONE") %></td>
                                        <td class="pe-4">
                                            <div class="d-flex gap-1">
                                                <button type="button" class="custom-btn-icon edit-btn"
                                                    onclick='openEditModal(<%# Eval("THEATER_ID") %>, "<%# Eval("THEATER_NAME") %>", "<%# Eval("THEATER_CITY") %>", "<%# Eval("THEATER_PHONE") %>")'
                                                    title="Edit">
                                                    <i class="bi bi-pencil-square"></i>
                                                </button>
                                                <button type="button" class="custom-btn-icon delete-btn"
                                                    onclick='openDeleteModal(<%# Eval("THEATER_ID") %>, "<%# Eval("THEATER_NAME") %>")'
                                                    title="Delete">
                                                    <i class="bi bi-trash3"></i>
                                                </button>
                                            </div>
                                        </td>
                                    </tr>
                                </ItemTemplate>
                            </asp:Repeater>

                            <asp:Panel ID="pnlNoData" runat="server" Visible="false">
                                <tr>
                                    <td colspan="5" class="text-center py-4 custom-text-dim">
                                        <i class="bi bi-building mb-2 d-block" style="font-size:2rem;"></i>
                                        No theaters found. Click "ADD THEATER" to create one.
                                    </td>
                                </tr>
                            </asp:Panel>
                        </tbody>
                    </table>
                </div>
            </div>
        </div>

    </div><!-- End wrapper -->

    <!-- ADD / EDIT MODAL -->
    <div id="theaterModal" class="modal fade" tabindex="-1" style="display:none;" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered">
            <div class="modal-content custom-modal-content">
                <div class="modal-header custom-modal-header">
                    <h5 class="modal-title" id="modalTitle">
                        <i class="bi bi-building me-2 custom-gold"></i> ADD THEATER
                    </h5>
                    <button type="button" class="btn-close btn-close-white" onclick="closeModal()" aria-label="Close"></button>
                </div>

                <asp:HiddenField ID="hfTheaterId" runat="server" />

                <div class="modal-body">
                    <div class="mb-3">
                        <label class="custom-form-label">THEATER NAME <span class="custom-gold">*</span></label>
                        <asp:TextBox ID="txtTheaterName" runat="server" CssClass="custom-form-control" placeholder="e.g. QFX Civil Mall" />
                    </div>
                    <div class="mb-3">
                        <label class="custom-form-label">CITY <span class="custom-gold">*</span></label>
                        <asp:DropDownList ID="ddlCity" runat="server" CssClass="custom-form-control">
                            <asp:ListItem Value="">-- Select City --</asp:ListItem>
                            <asp:ListItem Value="Kathmandu">Kathmandu</asp:ListItem>
                            <asp:ListItem Value="Pokhara">Pokhara</asp:ListItem>
                            <asp:ListItem Value="Lalitpur">Lalitpur</asp:ListItem>
                            <asp:ListItem Value="Bhaktapur">Bhaktapur</asp:ListItem>
                            <asp:ListItem Value="Biratnagar">Biratnagar</asp:ListItem>
                            <asp:ListItem Value="Birgunj">Birgunj</asp:ListItem>
                            <asp:ListItem Value="Butwal">Butwal</asp:ListItem>
                            <asp:ListItem Value="Dharan">Dharan</asp:ListItem>
                            <asp:ListItem Value="Hetauda">Hetauda</asp:ListItem>
                            <asp:ListItem Value="Nepalgunj">Nepalgunj</asp:ListItem>
                        </asp:DropDownList>
                    </div>
                    <div class="mb-3">
                        <label class="custom-form-label">PHONE <span class="custom-gold">*</span></label>
                        <asp:TextBox ID="txtPhone" runat="server" CssClass="custom-form-control" placeholder="e.g. 01-4567890" />
                    </div>
                </div>

                <div class="modal-footer custom-modal-footer">
                    <button type="button" onclick="closeModal()" class="custom-btn-outline">CANCEL</button>
                    <asp:Button ID="btnSave" runat="server" Text="SAVE THEATER" CssClass="custom-btn-gold"
                        OnClick="btnSave_Click" CausesValidation="false"
                        OnClientClick="return validateTheaterForm();" />
                </div>
            </div>
        </div>
    </div>

    <!-- DELETE MODAL -->
    <div id="deleteModal" class="modal fade" tabindex="-1" style="display:none;" aria-hidden="true">
        <div class="modal-dialog modal-dialog-centered modal-sm">
            <div class="modal-content custom-modal-content">
                <div class="modal-header custom-modal-header">
                    <h5 class="modal-title" style="color:#e74c3c;">
                        <i class="bi bi-exclamation-triangle-fill me-2" style="color:#e74c3c;"></i> CONFIRM DELETE
                    </h5>
                    <button type="button" class="btn-close btn-close-white" onclick="closeDeleteModal()" aria-label="Close"></button>
                </div>
                <div class="modal-body text-center py-4">
                    <i class="bi bi-building mb-3" style="font-size:2.5rem; color:#e74c3c;"></i>
                    <p class="custom-text-dim mb-2">Are you sure you want to delete:</p>
                    <p class="custom-gold fw-semibold" style="font-size:1.1rem;" id="deleteTheaterName"></p>
                </div>
                <div class="modal-footer custom-modal-footer justify-content-center">
                    <button type="button" onclick="closeDeleteModal()" class="custom-btn-outline">CANCEL</button>
                    <asp:HiddenField ID="hfDeleteTheaterId" runat="server" />
                    <asp:Button ID="btnConfirmDelete" runat="server" Text="DELETE"
                        CssClass="custom-btn-delete" OnClick="btnConfirmDelete_Click" />
                </div>
            </div>
        </div>
    </div>

    <style>
        :root {
            --custom-gold: #D4AF37;
            --custom-dark: #0A0A0F;
            --custom-surface: #14141C;
            --custom-text: #F0F0F0;
            --custom-text-dim: #A0A0B0;
            --custom-border: rgba(212,175,55,0.15);
            --custom-border-light: rgba(255,255,255,0.05);
            --custom-success: #2ecc71;
            --custom-danger: #e74c3c;
        }
        html, body { background-color: var(--custom-dark); }
        .custom-gold { color: var(--custom-gold) !important; }
        .custom-text-dim { color: var(--custom-text-dim) !important; }
        .custom-alert-error { background: rgba(255,0,0,0.1); border-left: 4px solid red; color: #FF5555; padding: 0.75rem 1.25rem; border-radius: 4px; display: flex; align-items: flex-start; gap: 10px; font-size: 0.85rem; }
        .custom-alert-success { background: rgba(46,204,113,0.1); border-left: 4px solid var(--custom-success); color: var(--custom-success); padding: 0.75rem 1.25rem; border-radius: 4px; display: flex; align-items: center; gap: 10px; font-size: 0.85rem; }
        .custom-stat-card { background: var(--custom-surface); border: 1px solid var(--custom-border); border-radius: 6px; padding: 1rem; }
        .custom-stat-label { color: var(--custom-text-dim); font-size: 0.7rem; text-transform: uppercase; letter-spacing: 0.5px; margin-bottom: 0.25rem; }
        .custom-stat-value { color: var(--custom-gold); font-size: 1.5rem; font-weight: 500; margin: 0; }
        .custom-stat-icon { font-size: 2rem; color: var(--custom-text-dim); opacity: 0.5; }
        .custom-filter-section { background: var(--custom-surface); border: 1px solid var(--custom-border); border-radius: 6px; padding: 0.75rem 1rem; }
        .search-box { position: relative; width: 100%; }
        .search-box i { position: absolute; left: 10px; top: 50%; transform: translateY(-50%); color: var(--custom-text-dim); font-size: 0.8rem; }
        .custom-filter-input { width: 100%; padding: 0.4rem 0.8rem 0.4rem 2rem; background: rgba(0,0,0,0.3); border: 1px solid var(--custom-border-light); border-radius: 4px; color: var(--custom-text); font-size: 0.8rem; }
        .custom-filter-input:focus { outline: none; border-color: var(--custom-gold); }
        .custom-card { background-color: var(--custom-surface); border: 1px solid var(--custom-border); border-radius: 6px; overflow: hidden; margin-bottom: 1.5rem; }
        .custom-card-header { padding: 0.75rem 1.25rem; border-bottom: 1px solid var(--custom-border); background: rgba(0,0,0,0.2); display: flex; justify-content: space-between; align-items: center; }
        .custom-card-header h4 { color: var(--custom-text); font-size: 0.8rem; font-weight: 500; text-transform: uppercase; letter-spacing: 0.5px; display: flex; align-items: center; margin: 0; }
        .custom-table { --bs-table-bg: transparent; --bs-table-color: var(--custom-text); margin-bottom: 0; font-size: 0.85rem; width: 100%; }
        .custom-table thead th { background-color: rgba(0,0,0,0.3); color: var(--custom-text-dim); font-size: 0.65rem; font-weight: 500; text-transform: uppercase; letter-spacing: 0.5px; border-bottom: 1px solid var(--custom-border); padding: 0.6rem 0.75rem; white-space: nowrap; }
        .custom-table tbody td { border-bottom: 1px solid var(--custom-border-light); padding: 0.65rem 0.75rem; vertical-align: middle; }
        .custom-table tbody tr:last-child td { border-bottom: none; }
        .custom-table-row:hover td { background-color: rgba(255,255,255,0.02) !important; }
        .custom-btn-gold { background: var(--custom-gold); color: var(--custom-dark); border: 1px solid var(--custom-gold); padding: 0.4rem 1.2rem; border-radius: 4px; font-size: 0.8rem; font-weight: 500; cursor: pointer; display: inline-flex; align-items: center; transition: all 0.2s ease; white-space: nowrap; }
        .custom-btn-gold:hover { background: transparent; color: var(--custom-gold); }
        .custom-btn-outline { background: transparent; border: 1px solid var(--custom-border); color: var(--custom-text-dim); padding: 0.4rem 1.2rem; border-radius: 4px; font-size: 0.8rem; cursor: pointer; display: inline-flex; align-items: center; transition: all 0.2s ease; }
        .custom-btn-outline:hover { border-color: var(--custom-gold); color: var(--custom-gold); }
        .custom-btn-delete { background: var(--custom-danger); color: white; border: 1px solid var(--custom-danger); padding: 0.4rem 1.2rem; border-radius: 4px; font-size: 0.8rem; font-weight: 500; cursor: pointer; display: inline-flex; align-items: center; transition: all 0.2s ease; }
        .custom-btn-delete:hover { background: transparent; color: var(--custom-danger); }
        .custom-btn-icon { padding: 0.2rem 0.6rem; border: 1px solid var(--custom-border); border-radius: 4px; color: var(--custom-text-dim); background: transparent; font-size: 0.8rem; display: inline-flex; align-items: center; gap: 4px; transition: all 0.2s ease; cursor: pointer; }
        .custom-btn-icon.edit-btn:hover { border-color: var(--custom-gold); color: var(--custom-gold); }
        .custom-btn-icon.delete-btn:hover { border-color: var(--custom-danger); color: var(--custom-danger); }
        .custom-modal-content { background-color: var(--custom-surface); border: 1px solid var(--custom-border); border-radius: 8px; box-shadow: 0 20px 40px rgba(0,0,0,0.5); }
        .custom-modal-header { padding: 1rem 1.25rem; border-bottom: 1px solid var(--custom-border-light); display: flex; justify-content: space-between; align-items: center; }
        .custom-modal-header .modal-title { color: var(--custom-gold); font-size: 1rem; font-weight: 500; }
        .custom-modal-footer { padding: 1rem 1.25rem; border-top: 1px solid var(--custom-border-light); display: flex; justify-content: flex-end; gap: 0.75rem; }
        .btn-close-white { filter: invert(1) grayscale(100%) brightness(200%); font-size: 0.8rem; }
        .custom-form-label { display: block; color: var(--custom-text-dim); font-size: 0.7rem; margin-bottom: 0.2rem; text-transform: uppercase; letter-spacing: 0.5px; }
        .custom-form-control { width: 100%; padding: 0.5rem 0.8rem; background: rgba(0,0,0,0.3); border: 1px solid var(--custom-border-light); border-radius: 4px; color: var(--custom-text); font-size: 0.85rem; }
        .custom-form-control:focus { outline: none; border-color: var(--custom-gold); }
        .custom-form-control option { background: var(--custom-surface); color: var(--custom-text); }
    </style>

    <script type="text/javascript">
        function validateTheaterForm() {
            var name = document.getElementById('<%= txtTheaterName.ClientID %>').value.trim();
            var city = document.getElementById('<%= ddlCity.ClientID %>').value;
            var phone = document.getElementById('<%= txtPhone.ClientID %>').value.trim();
            if (!name) { alert('Theater name is required.'); return false; }
            if (!city) { alert('Please select a city.'); return false; }
            if (!phone) { alert('Phone is required.'); return false; }
            return true;
        }

        function openAddModal() {
            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-building me-2"></i> ADD THEATER';
            document.getElementById('<%= hfTheaterId.ClientID %>').value = '';
            document.getElementById('<%= txtTheaterName.ClientID %>').value = '';
            document.getElementById('<%= ddlCity.ClientID %>').value = '';
            document.getElementById('<%= txtPhone.ClientID %>').value = '';
            document.getElementById('<%= btnSave.ClientID %>').value = 'SAVE THEATER';
            var modal = new bootstrap.Modal(document.getElementById('theaterModal'));
            modal.show();
        }

        function openEditModal(id, name, city, phone) {
            document.getElementById('modalTitle').innerHTML = '<i class="bi bi-pencil-square me-2"></i> EDIT THEATER';
            document.getElementById('<%= hfTheaterId.ClientID %>').value = id;
            document.getElementById('<%= txtTheaterName.ClientID %>').value = name;
            document.getElementById('<%= ddlCity.ClientID %>').value = city;
            document.getElementById('<%= txtPhone.ClientID %>').value = phone;
            document.getElementById('<%= btnSave.ClientID %>').value = 'UPDATE THEATER';
            var modal = new bootstrap.Modal(document.getElementById('theaterModal'));
            modal.show();
        }

        function closeModal() {
            var modal = bootstrap.Modal.getInstance(document.getElementById('theaterModal'));
            if (modal) modal.hide();
        }

        function openDeleteModal(id, name) {
            document.getElementById('<%= hfDeleteTheaterId.ClientID %>').value = id;
            document.getElementById('deleteTheaterName').innerText = name;
            var modal = new bootstrap.Modal(document.getElementById('deleteModal'));
            modal.show();
        }

        function closeDeleteModal() {
            var modal = bootstrap.Modal.getInstance(document.getElementById('deleteModal'));
            if (modal) modal.hide();
        }

        setTimeout(function () {
            var e = document.querySelector('.custom-alert-error');
            var s = document.querySelector('.custom-alert-success');
            if (e) setTimeout(function () { e.style.display = 'none'; }, 5000);
            if (s) setTimeout(function () { s.style.display = 'none'; }, 5000);
        }, 100);
    </script>

</asp:Content>
