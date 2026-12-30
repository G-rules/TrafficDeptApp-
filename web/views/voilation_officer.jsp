<%-- 
    Document   : voilation_officer
    Created on : 03 Jun 2026
    Author     : malul
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.traffic.model.*, java.util.List, java.time.LocalDate" %>
<%
    List<Violation> violations = (List<Violation>) request.getAttribute("violations");
    List<Driver>    drivers    = (List<Driver>)    request.getAttribute("drivers");

    // Guard: if accessed directly without servlet, redirect to officer dashboard
    if (violations == null && drivers == null) {
        response.sendRedirect(request.getContextPath() + "/app/officer-dashboard");
        return;
    }

    String msg    = (String) request.getAttribute("msg");
    if (msg == null) msg = request.getParameter("msg");
    String search = request.getParameter("search");
    String ctx    = request.getContextPath();
    String today  = LocalDate.now().toString();
%>

<style>
/* ── PAGE HEADER ── */
.page-header { margin-bottom: 24px; }
.page-header h2 { font-size: 26px; font-weight: 800; color: #0f172a; margin-bottom: 4px; }
.page-header p  { color: #64748b; font-size: 14px; }

/* ── ALERTS ── */
.alert { padding: 12px 18px; border-radius: 10px; margin-bottom: 18px; font-size: 14px; font-weight: 500; }
.alert-success { background: #dcfce7; color: #166534; border: 1px solid #bbf7d0; }

/* ── TOOLBAR ── */
.toolbar { display: flex; gap: 12px; align-items: center; margin-bottom: 18px; flex-wrap: wrap; }
.search-box { display: flex; align-items: center; gap: 8px; background: #fff; border: 1px solid #e2e8f0; border-radius: 10px; padding: 10px 14px; flex: 1; }
.search-box input { border: none; outline: none; font-size: 14px; width: 100%; font-family: inherit; color: #0f172a; }
.btn { display: inline-flex; align-items: center; gap: 6px; padding: 10px 18px; border-radius: 10px; font-size: 14px; font-weight: 600; cursor: pointer; border: none; text-decoration: none; transition: .2s; font-family: inherit; }
.btn-primary { background: #4f46e5; color: #fff; }
.btn-primary:hover { background: #4338ca; }
.btn-outline { background: #fff; color: #4f46e5; border: 1px solid #c7d2fe; }
.btn-outline:hover { background: #eef2ff; }
.btn-back { background: #f8fafc; color: #475569; border: 1px solid #e2e8f0; }
.btn-back:hover { background: #e2e8f0; color: #0f172a; }
.btn-sm { padding: 6px 12px; font-size: 12px; border-radius: 8px; }
.btn-danger { background: #fee2e2; color: #dc2626; border: 1px solid #fecaca; }
.btn-danger:hover { background: #fecaca; }

/* ── CARD / TABLE ── */
.card { background: #fff; border-radius: 16px; padding: 24px; box-shadow: 0 4px 20px rgba(0,0,0,.05); }
.table-wrap { overflow-x: auto; }
table { width: 100%; border-collapse: collapse; }
thead th { background: #f8fafc; padding: 12px 14px; text-align: left; font-size: 12px; font-weight: 700; color: #64748b; text-transform: uppercase; letter-spacing: .5px; border-bottom: 2px solid #e2e8f0; }
tbody td { padding: 13px 14px; border-bottom: 1px solid #f1f5f9; font-size: 14px; color: #1e293b; vertical-align: middle; }
tbody tr:last-child td { border-bottom: none; }
tbody tr:hover td { background: #f8fafc; }
.empty-state { text-align: center; padding: 60px 20px; color: #94a3b8; }
.empty-state .icon { font-size: 48px; margin-bottom: 14px; }

/* ══════════════════════════════════════════
   MODAL
   ══════════════════════════════════════════ */
.modal-overlay {
    display: none;
    position: fixed;
    inset: 0;
    z-index: 9000;
    background: rgba(15, 23, 42, 0.45);
    backdrop-filter: blur(4px);
    align-items: center;
    justify-content: center;
}
.modal-overlay.open { display: flex; }

.modal {
    background: #ffffff;
    border-radius: 20px;
    padding: 32px;
    width: 520px;
    max-width: 94vw;
    max-height: 90vh;
    overflow-y: auto;
    position: relative;
    box-shadow: 0 24px 60px rgba(0, 0, 0, .18);
    animation: modalSlide .22s ease;
    color: #0f172a;
}
@keyframes modalSlide {
    from { opacity: 0; transform: translateY(18px) scale(.97); }
    to   { opacity: 1; transform: none; }
}
.modal h2 { font-size: 20px; font-weight: 800; color: #0f172a; margin-bottom: 22px; }
.modal-close {
    position: absolute; top: 18px; right: 20px;
    background: #f1f5f9; border: none; width: 32px; height: 32px;
    border-radius: 8px; font-size: 16px; cursor: pointer; color: #64748b;
    display: flex; align-items: center; justify-content: center; transition: .15s;
}
.modal-close:hover { background: #fee2e2; color: #dc2626; }

/* Form inside modal */
.form-group { margin-bottom: 16px; }
.form-group label { display: block; font-size: 13px; font-weight: 600; color: #374151; margin-bottom: 6px; }
.form-group input,
.form-group select,
.form-group textarea {
    color-scheme: light;
    width: 100%; padding: 10px 14px; border: 1.5px solid #e2e8f0;
    border-radius: 10px; font-size: 14px; font-family: inherit;
    color: #0f172a; background: #fff; outline: none;
    transition: border-color .2s; box-sizing: border-box;
}
.form-group select option { background-color: #ffffff; color: #0f172a; }
.form-group input:focus,
.form-group select:focus,
.form-group textarea:focus { border-color: #6366f1; box-shadow: 0 0 0 3px rgba(99,102,241,.12); }
.form-group input:disabled { background: #f8fafc; color: #94a3b8; cursor: not-allowed; }
.form-group textarea { resize: vertical; }
</style>

<!-- ── PAGE HEADER with Back Button ── -->
<div class="page-header" style="display:flex; align-items:flex-start; justify-content:space-between; flex-wrap:wrap; gap:12px; margin-bottom:24px;">
    <div>
        <h2>Violations</h2>
        <p>Record and track traffic violations</p>
    </div>
    <a href="<%= ctx %>/app/officer-dashboard" class="btn btn-back" style="align-self:center;">
        ← Back to Dashboard
    </a>
</div>

<% if (msg != null && !msg.isEmpty()) { %>
<div class="alert alert-success">✅ <%= msg %></div>
<% } %>

<div class="toolbar">
    <form method="get" action="<%= ctx %>/app/officer-violations" style="display:flex;gap:8px;flex:1;">
        <div class="search-box" style="flex:1">
            🔍 <input type="text" name="search"
                      placeholder="Search by type, driver name or ID, violation ID…"
                      value="<%= search != null ? search : "" %>">
        </div>
        <button type="submit" class="btn btn-outline">Search</button>
        <% if (search != null && !search.isEmpty()) { %>
        <a href="<%= ctx %>/app/officer-violations" class="btn btn-outline">Clear</a>
        <% } %>
    </form>
    <button class="btn btn-primary" onclick="openModal('addViolationModal')">+ Record Violation</button>
</div>

<div class="card">
    <div class="table-wrap">
        <% if (violations == null || violations.isEmpty()) { %>
        <div class="empty-state">
            <div class="icon">⚠</div>
            <p>No violations found.</p>
        </div>
        <% } else { %>
        <table>
            <thead>
                <tr>
                    <th>Violation ID</th>
                    <th>Driver</th>
                    <th>Type</th>
                    <th>Date</th>
                    <th>Actions</th>
                </tr>
            </thead>
            <tbody>
                <% for (Violation v : violations) { %>
                <tr>
                    <td style="font-family:monospace;color:#4f46e5;font-weight:600">
                        <%= v.getViolationId() %>
                    </td>
                    <td><strong><%= v.getDriverName() != null ? v.getDriverName() : v.getDriverId() %></strong></td>
                    <td>
                        <span style="display:inline-flex;align-items:center;gap:6px;">
                            <span style="width:8px;height:8px;border-radius:50%;background:#ef4444;display:inline-block;flex-shrink:0;"></span>
                            <%= v.getViolationType() %>
                        </span>
                    </td>
                    <td style="color:#64748b"><%= v.getViolationDate() %></td>
                    <td style="display:flex;gap:8px;align-items:center;">
                        <button class="btn btn-sm btn-outline"
                                onclick="openEditModal(
                                    '<%= v.getViolationId() %>',
                                    '<%= v.getDriverId() %>',
                                    '<%= v.getViolationType() != null ? v.getViolationType().replace("'","\\'") : "" %>',
                                    '<%= v.getViolationDate() %>'
                                )">
                            ✏️ Edit
                        </button>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
        <% } %>
    </div>
    <div style="margin-top:14px;font-size:12px;color:#94a3b8;">
        <%= violations != null ? violations.size() : 0 %> record(s)
    </div>
</div>

<!-- ══════════════════════ ADD VIOLATION MODAL ══════════════════════ -->
<div class="modal-overlay" id="addViolationModal">
    <div class="modal">
        <button class="modal-close" onclick="closeModal('addViolationModal')">✕</button>
        <h2>➕ Record Violation</h2>
        <form method="post" action="<%= ctx %>/app/violations/add" onsubmit="return prepareSubmit('add')">

            <%-- Hidden input that actually carries violation_type to the servlet --%>
            <input type="hidden" name="violation_type" id="addViolationTypeHidden">

            <div class="form-group">
                <label>Violation ID</label>
                <input type="text" disabled value="Auto‑generated">
            </div>

            <div class="form-group">
                <label>Date <span style="color:#ef4444">*</span></label>
                <input type="date" name="violation_date" min="<%= today %>" max="<%= today %>" required>
            </div>

            <div class="form-group">
                <label>Driver <span style="color:#ef4444">*</span></label>
                <select name="driver_id" required>
                    <option value="">— Select driver —</option>
                    <% if (drivers != null) for (Driver d : drivers) { %>
                    <option value="<%= d.getDriverId() %>">
                        <%= d.getDriverId() %> — <%= d.getFullName() %>
                    </option>
                    <% } %>
                </select>
            </div>

            <div class="form-group">
                <label>Violation Type <span style="color:#ef4444">*</span></label>
                <%-- No name attribute — value is copied to hidden input on submit --%>
                <select id="addViolationType" onchange="toggleOtherField('add')">
                    <option value="">— Select type —</option>
                    <option value="Speeding">Speeding</option>
                    <option value="Running Red Light">Running Red Light</option>
                    <option value="Illegal Parking">Illegal Parking</option>
                    <option value="Driving Without Seatbelt">Driving Without Seatbelt</option>
                    <option value="Drunk Driving">Drunk Driving</option>
                    <option value="Using Phone While Driving">Using Phone While Driving</option>
                    <option value="Other">Other</option>
                </select>
            </div>

            <div id="addOtherDescription" style="display:none;">
                <div class="form-group">
                    <label>Custom Violation Description <span style="color:#ef4444">*</span></label>
                    <textarea id="addDescription" rows="4"
                              placeholder="Please describe the violation in detail…"></textarea>
                </div>
            </div>

            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;margin-top:4px;">
                Save Violation
            </button>
        </form>
    </div>
</div>

<!-- ══════════════════════ EDIT VIOLATION MODAL ══════════════════════ -->
<div class="modal-overlay" id="editViolationModal">
    <div class="modal">
        <button class="modal-close" onclick="closeModal('editViolationModal')">✕</button>
        <h2>✏️ Edit Violation</h2>
        <form method="post" action="<%= ctx %>/app/violations/update" onsubmit="return prepareSubmit('edit')">

            <input type="hidden" name="violation_id" id="editViolationId">
            <%-- Hidden input carries the final violation_type to the servlet --%>
            <input type="hidden" name="violation_type" id="editViolationTypeHidden">

            <div class="form-group">
                <label>Violation ID</label>
                <input type="text" id="editViolationIdDisplay" disabled>
            </div>

            <div class="form-group">
                <label>Date <span style="color:#ef4444">*</span></label>
                <input type="date" name="violation_date" id="editViolationDate"
                       min="<%= today %>" max="<%= today %>" required>
            </div>

            <div class="form-group">
                <label>Driver <span style="color:#ef4444">*</span></label>
                <select name="driver_id" id="editDriverId" required>
                    <option value="">— Select driver —</option>
                    <% if (drivers != null) for (Driver d : drivers) { %>
                    <option value="<%= d.getDriverId() %>">
                        <%= d.getDriverId() %> — <%= d.getFullName() %>
                    </option>
                    <% } %>
                </select>
            </div>

            <div class="form-group">
                <label>Violation Type <span style="color:#ef4444">*</span></label>
                <select id="editViolationType" onchange="toggleOtherField('edit')">
                    <option value="">— Select type —</option>
                    <option value="Speeding">Speeding</option>
                    <option value="Running Red Light">Running Red Light</option>
                    <option value="Illegal Parking">Illegal Parking</option>
                    <option value="Driving Without Seatbelt">Driving Without Seatbelt</option>
                    <option value="Drunk Driving">Drunk Driving</option>
                    <option value="Using Phone While Driving">Using Phone While Driving</option>
                    <option value="Other">Other</option>
                </select>
            </div>

            <div id="editOtherDescription" style="display:none;">
                <div class="form-group">
                    <label>Describe the Violation <span style="color:#ef4444">*</span></label>
                    <textarea name="description" id="editDescription" rows="4"
                              placeholder="Please describe the violation in detail…"></textarea>
                </div>
            </div>

            <div style="display:flex;gap:10px;margin-top:4px;">
                <button type="submit" class="btn btn-primary" style="flex:1;justify-content:center;">
                    💾 Save Changes
                </button>
                <button type="button" class="btn btn-danger"
                        onclick="closeModal('editViolationModal')"
                        style="justify-content:center;">
                    Cancel
                </button>
            </div>
        </form>
    </div>
</div>

<script>
/* ── Modal helpers ── */
function openModal(id) {
    document.getElementById(id).classList.add('open');
    if (id === 'addViolationModal') {
        document.getElementById('addViolationType').value = '';
        document.getElementById('addViolationTypeHidden').value = '';
        toggleOtherField('add');
    }
}

function closeModal(id) {
    document.getElementById(id).classList.remove('open');
}

/* Close on backdrop click */
document.querySelectorAll('.modal-overlay').forEach(function(overlay) {
    overlay.addEventListener('click', function(e) {
        if (e.target === overlay) closeModal(overlay.id);
    });
});

/* ── Open EDIT modal and pre-fill fields ── */
function openEditModal(violationId, driverId, violationType, violationDate) {
    document.getElementById('editViolationId').value        = violationId;
    document.getElementById('editViolationIdDisplay').value = violationId;
    document.getElementById('editViolationDate').value      = violationDate;

    var driverSel = document.getElementById('editDriverId');
    for (var i = 0; i < driverSel.options.length; i++) {
        if (driverSel.options[i].value === driverId) {
            driverSel.selectedIndex = i;
            break;
        }
    }

    var typeSel = document.getElementById('editViolationType');
    var matched = false;
    for (var j = 0; j < typeSel.options.length; j++) {
        if (typeSel.options[j].value === violationType) {
            typeSel.selectedIndex = j;
            matched = true;
            break;
        }
    }
    if (!matched && violationType !== '') {
        typeSel.value = 'Other';
        document.getElementById('editDescription').value = violationType;
    }
    toggleOtherField('edit');
    openModal('editViolationModal');
}

/* ── Show / hide "Other" textarea ── */
function toggleOtherField(prefix) {
    var sel   = document.getElementById(prefix + 'ViolationType');
    var div   = document.getElementById(prefix + 'OtherDescription');
    var field = document.getElementById(prefix + 'Description');
    if (sel.value === 'Other') {
        div.style.display = 'block';
        if (field) field.required = true;
    } else {
        div.style.display = 'none';
        if (field) field.required = false;
    }
}

/**
 * Called by onsubmit on both forms.
 * Writes the correct violation_type value into the hidden input before submit.
 * Returns false (cancels submit) if validation fails.
 */
function prepareSubmit(prefix) {
    var sel    = document.getElementById(prefix + 'ViolationType');
    var hidden = document.getElementById(prefix + 'ViolationTypeHidden');
    var field  = document.getElementById(prefix + 'Description');

    if (!sel || !hidden) return true; // safety fallback

    if (sel.value === '') {
        sel.style.borderColor = '#ef4444';
        sel.focus();
        return false; // violation type not chosen
    }

    if (sel.value === 'Other') {
        var customText = field ? field.value.trim() : '';
        if (customText === '') {
            if (field) {
                field.style.borderColor = '#ef4444';
                field.focus();
            }
            return false; // custom description required
        }
        hidden.value = customText; // send the custom text as violation_type
    } else {
        hidden.value = sel.value;  // send the selected standard type
    }

    return true; // allow form submit
}
</script>
