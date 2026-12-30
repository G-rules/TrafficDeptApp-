<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.traffic.model.Driver, java.util.List" %>
<%
    List<Driver> drivers = (List<Driver>) request.getAttribute("drivers");
    String msg = request.getParameter("msg");
    String search = request.getParameter("search");
    String ctx = request.getContextPath();
%>

<jsp:include page="header.jsp"/>

<style>
/* ── Modal overlay: hidden by default, flex when open ── */
.modal-overlay {
    display: none;
    position: fixed;
    inset: 0;
    background: rgba(0, 0, 0, 0.55);
    z-index: 1000;
    justify-content: center;
    align-items: center;
}
.modal-overlay.is-open {
    display: flex;
}

/* ── Modal box ── */
.modal {
    position: relative;
    background: #ffffff;
    color: #1a1a1a;
    border-radius: 12px;
    padding: 32px;
    width: 100%;
    max-width: 560px;
    max-height: 90vh;
    overflow-y: auto;
    box-shadow: 0 8px 40px rgba(0,0,0,0.25);
}

.modal h2 {
    margin: 0 0 24px 0;
    font-size: 20px;
    font-weight: 700;
    color: #1a1a1a;
}

/* Close button */
.modal-close {
    position: absolute;
    top: 16px;
    right: 16px;
    background: #f0f0f0;
    border: none;
    border-radius: 50%;
    width: 32px;
    height: 32px;
    font-size: 16px;
    cursor: pointer;
    color: #444;
    display: flex;
    align-items: center;
    justify-content: center;
    line-height: 1;
}
.modal-close:hover {
    background: #e0e0e0;
    color: #111;
}

/* Form layout inside modal */
.modal .form-row {
    display: flex;
    gap: 16px;
}
.modal .form-group {
    display: flex;
    flex-direction: column;
    flex: 1;
    margin-bottom: 16px;
}
.modal .form-group label {
    font-size: 13px;
    font-weight: 600;
    color: #444;
    margin-bottom: 6px;
}
.modal .form-group input,
.modal .form-group select {
    background: #f7f7f7;
    border: 1.5px solid #ddd;
    border-radius: 8px;
    padding: 10px 12px;
    font-size: 14px;
    color: #1a1a1a;
    outline: none;
    transition: border-color 0.2s;
    width: 100%;
    box-sizing: border-box;
}
.modal .form-group input:focus,
.modal .form-group select:focus {
    border-color: var(--accent, #2563eb);
    background: #ffffff;
}
.modal .form-group input[readonly],
.modal .form-group input:disabled {
    opacity: 0.55;
    cursor: not-allowed;
}

/* Force dropdown options to be light */
.modal .form-group select {
    appearance: auto;
    -webkit-appearance: auto;
    background-color: #f7f7f7 !important;
    color: #1a1a1a !important;
}
.modal .form-group select option {
    background-color: #ffffff !important;
    color: #1a1a1a !important;
}

/* Section divider label inside modal */
.modal .section-label {
    font-size: 12px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: 0.8px;
    color: #888;
    margin-bottom: 12px;
}
.modal hr {
    border: none;
    border-top: 1px solid #e5e5e5;
    margin: 16px 0;
}
</style>

<div class="page-header">
    <h2>Drivers</h2>
    <p>Manage registered drivers in the system</p>
</div>

<% if (msg != null && !msg.isEmpty()) { %>
<div class="alert alert-success">&#x2705; <%= msg %></div>
<% } %>

<div class="toolbar">
    <form method="get" action="<%= ctx %>/app/drivers" style="display:flex;gap:8px;flex:1;">
        <div class="search-box" style="flex:1">
            &#x1F50D;
            <input type="text" name="search"
                   placeholder="Search by name or ID&hellip;"
                   value="<%= search != null ? search : "" %>">
        </div>
        <button type="submit" class="btn btn-outline">Search</button>
        <% if (search != null && !search.isEmpty()) { %>
        <a href="<%= ctx %>/app/drivers" class="btn btn-outline">Clear</a>
        <% } %>
    </form>
    <button class="btn btn-primary" onclick="openModal('addDriverModal')">+ Add Driver</button>
</div>

<div class="card">
    <div class="table-wrap">

        <% if (drivers == null || drivers.isEmpty()) { %>
        <div class="empty-state">
            <div class="icon">&#x1F464;</div>
            <p>No drivers found.</p>
        </div>
        <% } else { %>

        <table>
            <thead>
                <tr>
                    <th>Driver ID</th>
                    <th>Full Name</th>
                    <th>Date of Birth</th>
                    <th>Phone</th>
                    <th>Licence No.</th>
                    <th>Licence Expiry</th>
                    <th>Licence Status</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% for (Driver d : drivers) {
                    String ls = d.getLicenceStatus();
                    String lsColor = "#22c55e";
                    if ("Expired".equalsIgnoreCase(ls))   lsColor = "#ef4444";
                    if ("Suspended".equalsIgnoreCase(ls)) lsColor = "#f97316";
                    if (ls == null || ls.isEmpty())        lsColor = "#6b7280";
                %>
                <tr>
                    <td style="font-family:monospace;color:var(--accent)"><%= d.getDriverId() %></td>
                    <td><strong><%= d.getFullName() %></strong></td>
                    <td style="color:var(--text2)"><%= d.getDateOfBirth() %></td>
                    <td><%= d.getPhoneNumber() %></td>
                    <td style="font-family:monospace;color:var(--text2)">
                        <%= d.getLicenceNumber() != null ? d.getLicenceNumber() : "&mdash;" %>
                    </td>
                    <td style="color:var(--text2)">
                        <%= d.getLicenceExpiryDateStr() != null ? d.getLicenceExpiryDateStr() : "&mdash;" %>
                    </td>
                    <td>
                        <span style="background:<%= lsColor %>22;color:<%= lsColor %>;
                                     border:1px solid <%= lsColor %>66;border-radius:20px;
                                     padding:2px 10px;font-size:11px;font-weight:700;text-transform:uppercase;">
                            <%= ls != null && !ls.isEmpty() ? ls : "N/A" %>
                        </span>
                    </td>
                    <td>
                        <div style="display:flex;gap:6px;align-items:center;">

                            <!-- EDIT BUTTON -->
                            <button type="button" class="btn btn-outline"
                                    onclick='openEditDriver(
                                        "<%= d.getDriverId() %>",
                                        "<%= d.getFirstName()  != null ? d.getFirstName().replace("\"","\\\"")  : "" %>",
                                        "<%= d.getLastName()   != null ? d.getLastName().replace("\"","\\\"")   : "" %>",
                                        "<%= d.getDateOfBirth() %>",
                                        "<%= d.getPhoneNumber() %>",
                                        "<%= d.getLicenceNumber()       != null ? d.getLicenceNumber().replace("\"","\\\"") : "" %>",
                                        "<%= d.getLicenceIssueDateStr() != null ? d.getLicenceIssueDateStr()  : "" %>",
                                        "<%= d.getLicenceExpiryDateStr()!= null ? d.getLicenceExpiryDateStr() : "" %>",
                                        "<%= d.getLicenceStatus()       != null ? d.getLicenceStatus()        : "Valid" %>"
                                    )'>
                                Edit
                            </button>

                            <!-- DELETE BUTTON -->
                            <form method="post" action="<%= ctx %>/app/drivers/delete"
                                  onsubmit="return confirm('Delete this driver?');">
                                <input type="hidden" name="driver_id" value="<%= d.getDriverId() %>">
                                <button type="submit" class="btn btn-danger">Delete</button>
                            </form>

                        </div>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>

        <% } %>
    </div>
    <div style="margin-top:12px;font-size:12px;color:var(--text2)">
        <%= drivers != null ? drivers.size() : 0 %> record(s)
    </div>
</div>

<!-- ══════════════════════════════════════
     ADD DRIVER MODAL
══════════════════════════════════════ -->
<div class="modal-overlay" id="addDriverModal">
    <div class="modal">
        <button class="modal-close" onclick="closeModal('addDriverModal')">&#x2715;</button>
        <h2>Add New Driver</h2>
        <form method="post" action="<%= ctx %>/app/drivers/add">

            <div class="form-row">
                <div class="form-group">
                    <label>Driver ID</label>
                    <input type="text" name="driver_id" placeholder="e.g. D006" required>
                </div>
                <div class="form-group">
                    <label>Phone Number</label>
                    <input type="text" name="phone_number" placeholder="e.g. 0712345678" required>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>First Name</label>
                    <input type="text" name="first_name" required>
                </div>
                <div class="form-group">
                    <label>Last Name</label>
                    <input type="text" name="last_name" required>
                </div>
            </div>

            <div class="form-group">
                <label>Date of Birth</label>
                <input type="date" name="date_of_birth" required>
            </div>

            <hr>
            <div class="section-label">&#x1FAA6; Licence Details</div>

            <div class="form-row">
                <div class="form-group">
                    <label>Licence Number</label>
                    <input type="text" name="licence_number" placeholder="e.g. LIC-123456">
                </div>
                <div class="form-group">
                    <label>Licence Status</label>
                    <select name="licence_status">
                        <option value="Valid">Valid</option>
                        <option value="Expired">Expired</option>
                        <option value="Suspended">Suspended</option>
                    </select>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>Issue Date</label>
                    <input type="date" id="add_issue_date" name="licence_issue_date">
                </div>
                <div class="form-group">
                    <label>Expiry Date <span style="color:#888;font-weight:400;">(5 yrs from issue)</span></label>
                    <input type="date" id="add_expiry_date" name="licence_expiry_date">
                </div>
            </div>

            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;">
                Save Driver
            </button>
        </form>
    </div>
</div>

<!-- ══════════════════════════════════════
     EDIT DRIVER MODAL
══════════════════════════════════════ -->
<div class="modal-overlay" id="editDriverModal">
    <div class="modal">
        <button class="modal-close" onclick="closeModal('editDriverModal')">&#x2715;</button>
        <h2>Edit Driver</h2>
        <form method="post" action="<%= ctx %>/app/drivers/update">

            <div class="form-row">
                <div class="form-group">
                    <label>Driver ID</label>
                    <input type="text" id="edit_driver_id" name="driver_id" readonly>
                </div>
                <div class="form-group">
                    <label>Phone Number</label>
                    <input type="text" id="edit_phone_number" name="phone_number" required>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>First Name</label>
                    <input type="text" id="edit_first_name" name="first_name" required>
                </div>
                <div class="form-group">
                    <label>Last Name</label>
                    <input type="text" id="edit_last_name" name="last_name" required>
                </div>
            </div>

            <div class="form-group">
                <label>Date of Birth</label>
                <input type="date" id="edit_date_of_birth" name="date_of_birth" required>
            </div>

            <hr>
            <div class="section-label">&#x1FAA6; Licence Details</div>

            <div class="form-row">
                <div class="form-group">
                    <label>Licence Number</label>
                    <input type="text" id="edit_licence_number" name="licence_number" placeholder="e.g. LIC-123456">
                </div>
                <div class="form-group">
                    <label>Licence Status</label>
                    <select id="edit_licence_status" name="licence_status">
                        <option value="Valid">Valid</option>
                        <option value="Expired">Expired</option>
                        <option value="Suspended">Suspended</option>
                    </select>
                </div>
            </div>

            <div class="form-row">
                <div class="form-group">
                    <label>Issue Date</label>
                    <input type="date" id="edit_licence_issue_date" name="licence_issue_date">
                </div>
                <div class="form-group">
                    <label>Expiry Date <span style="color:#888;font-weight:400;">(5 yrs from issue)</span></label>
                    <input type="date" id="edit_licence_expiry_date" name="licence_expiry_date">
                </div>
            </div>

            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;">
                Update Driver
            </button>
        </form>
    </div>
</div>

<!-- ══════════════════════════════════════
     JavaScript
══════════════════════════════════════ -->
<script>
    /* ── Modal helpers ── */
    function openModal(id) {
        var overlay = document.getElementById(id);
        if (!overlay) { console.error('Modal not found: ' + id); return; }
        overlay.classList.add('is-open');
        document.body.style.overflow = 'hidden';
    }

    function closeModal(id) {
        var overlay = document.getElementById(id);
        if (!overlay) return;
        overlay.classList.remove('is-open');
        document.body.style.overflow = '';
    }

    /* ── Pre-populate and open Edit modal ── */
    function openEditDriver(id, first, last, dob, phone, licNo, licIssue, licExpiry, licStatus) {
        document.getElementById('edit_driver_id').value           = id;
        document.getElementById('edit_first_name').value          = first;
        document.getElementById('edit_last_name').value           = last;
        document.getElementById('edit_date_of_birth').value       = dob;
        document.getElementById('edit_phone_number').value        = phone;
        document.getElementById('edit_licence_number').value      = licNo     || '';
        document.getElementById('edit_licence_issue_date').value  = licIssue  || '';
        document.getElementById('edit_licence_expiry_date').value = licExpiry || '';
        var sel = document.getElementById('edit_licence_status');
        for (var i = 0; i < sel.options.length; i++) {
            sel.options[i].selected = (sel.options[i].value === licStatus);
        }
        openModal('editDriverModal');
    }

    document.addEventListener('DOMContentLoaded', function () {

        /* ── Close on backdrop click ── */
        document.querySelectorAll('.modal-overlay').forEach(function (overlay) {
            overlay.addEventListener('click', function (e) {
                if (e.target === overlay) closeModal(overlay.id);
            });
        });

        /* ── Close on Escape key ── */
        document.addEventListener('keydown', function (e) {
            if (e.key === 'Escape') {
                document.querySelectorAll('.modal-overlay.is-open').forEach(function (o) {
                    closeModal(o.id);
                });
            }
        });

        /* ── Auto-calculate expiry = issue date + 5 years ── */
        function autoExpiry(issueId, expiryId) {
            var issueEl  = document.getElementById(issueId);
            var expiryEl = document.getElementById(expiryId);
            if (!issueEl || !expiryEl) return;
            issueEl.addEventListener('change', function () {
                if (this.value) {
                    var d = new Date(this.value);
                    d.setFullYear(d.getFullYear() + 5);
                    expiryEl.value = d.toISOString().split('T')[0];
                }
            });
        }
        autoExpiry('add_issue_date',         'add_expiry_date');
        autoExpiry('edit_licence_issue_date', 'edit_licence_expiry_date');
    });
</script>

<jsp:include page="footer.jsp"/>
