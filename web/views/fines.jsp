<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.traffic.model.*, java.util.List" %>
<%
    List<Fine>      fines      = (List<Fine>)      request.getAttribute("fines");
    List<Violation> violations = (List<Violation>) request.getAttribute("violations");
    String msg    = request.getParameter("msg");
    String search = request.getParameter("search");
    String ctx    = request.getContextPath();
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
    max-width: 520px;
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

/* Form rows and groups inside modal */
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
}
.modal .form-group input:focus,
.modal .form-group select:focus {
    border-color: var(--accent, #2563eb);
    background: #fff;
}
.modal .form-group input:disabled {
    opacity: 0.5;
    cursor: not-allowed;
}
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

/* ── FIX: Search box background ── */
.search-box input {
    background: white !important;
    color: #333 !important;
    border: 1px solid #ddd !important;
    padding: 8px 12px;
    border-radius: 6px;
}
.search-box input::placeholder {
    color: #999 !important;
}
</style>

<div class="page-header">
    <h2>Fines</h2>
    <p>Track fines and payment statuses</p>
</div>

<% if (msg != null && !msg.isEmpty()) { %>
<div class="alert alert-success">✅ <%= msg %></div>
<% } %>

<div class="toolbar">
    <form method="get" action="<%= ctx %>/app/fines" style="display:flex;gap:8px;flex:1;">
        <div class="search-box" style="flex:1">
            🔍 <input type="text" name="search" placeholder="Search by fine ID, driver or status…"
                     value="<%= search != null ? search : "" %>">
        </div>
        <button type="submit" class="btn btn-outline">Search</button>
        <% if (search != null && !search.isEmpty()) { %>
        <a href="<%= ctx %>/app/fines" class="btn btn-outline">Clear</a>
        <% } %>
    </form>
    <!-- Fixed: button now shows a plus sign and text -->
    <button class="btn btn-primary" onclick="openModal('addFineModal')"></button>
</div>

<div class="card">
    <div class="table-wrap">
        <% if (fines == null || fines.isEmpty()) { %>
        <div class="empty-state"><div class="icon">💰</div><p>No fines found.</p></div>
        <% } else { %>
        <table>
            <thead>
                <tr>
                    <th>Fine ID</th>
                    <th>Driver</th>
                    <th>Date of Violation</th>
                    <th>Amount</th>
                    <th>Status</th>
                    <th>Action</th>
                </tr>
            </thead>
            <tbody>
                <% for (Fine f : fines) {
                    String badgeClass = "Paid".equalsIgnoreCase(f.getPaymentStatus())    ? "badge-paid"
                                      : "Unpaid".equalsIgnoreCase(f.getPaymentStatus()) ? "badge-unpaid"
                                      : "badge-pending";
                %>
                <tr>
                    <td style="font-family:monospace;color:var(--accent)"><%= f.getFineId() %></td>
                    <td>
                        <strong><%= f.getDriverName() %></strong><br>
                        <span style="font-size:12px;color:var(--text2)"><%= f.getViolationType() %></span>
                    </td>
                    <td style="color:var(--text2);font-size:13px"><%= f.getViolationDate() %></td>
                    <td style="font-weight:700;color:var(--accent)">R <%= String.format("%,.2f", f.getAmount()) %></td>
                    <td><span class="badge <%= badgeClass %>"><%= f.getPaymentStatus() %></span></td>
                    <td>
                        <button class="btn btn-sm btn-outline"
                                onclick="openStatusModal('<%= f.getFineId() %>','<%= f.getPaymentStatus() %>')">
                            Update
                        </button>
                    </td>
                </tr>
                <% } %>
            </tbody>
        </table>
        <% } %>
    </div>
    <div style="margin-top:12px;font-size:12px;color:var(--text2)">
        <%= fines != null ? fines.size() : 0 %> record(s)
    </div>
</div>

<!-- Add Fine Modal -->
<div class="modal-overlay" id="addFineModal">
    <div class="modal">
        <button class="modal-close" onclick="closeModal('addFineModal')">✕</button>
        <h2>Add Fine</h2>
        <form method="post" action="<%= ctx %>/app/fines/add">
            <div class="form-row">
                <div class="form-group">
                    <label>Fine ID</label>
                    <input type="text" name="fine_id" placeholder="e.g. F001" required>
                </div>
                <div class="form-group">
                    <label>Amount (ZAR)</label>
                    <input type="number" name="amount" step="0.01" min="0" placeholder="e.g. 1500.00" required>
                </div>
            </div>
            <div class="form-group">
                <label>Linked Violation</label>
                <select name="violation_id" required>
                    <option value="">— Select violation —</option>
                    <% if (violations != null) for (Violation v : violations) { %>
                    <option value="<%= v.getViolationId() %>">
                        <%= v.getViolationId() %> &mdash;
                        <%= v.getDriverName() != null ? v.getDriverName() : v.getDriverId() %>
                        (<%= v.getViolationType() %>)
                    </option>
                    <% } %>
                </select>
            </div>
            <div class="form-group">
                <label>Payment Status</label>
                <select name="payment_status" required>
                    <option value="Unpaid">Unpaid</option>
                    <option value="Paid">Paid</option>
                    <option value="Pending">Pending</option>
                </select>
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;">
                Save Fine
            </button>
        </form>
    </div>
</div>

<!-- Update Status Modal -->
<div class="modal-overlay" id="updateStatusModal">
    <div class="modal">
        <button class="modal-close" onclick="closeModal('updateStatusModal')">✕</button>
        <h2>Update Payment Status</h2>
        <form method="post" action="<%= ctx %>/app/fines/updateStatus">
            <input type="hidden" name="fine_id" id="statusFineId">
            <div class="form-group">
                <label>Fine ID</label>
                <input type="text" id="statusFineIdDisplay" disabled style="opacity:0.5">
            </div>
            <div class="form-group">
                <label>New Status</label>
                <select name="payment_status" id="statusSelect" required>
                    <option value="Unpaid">Unpaid</option>
                    <option value="Paid">Paid</option>
                    <option value="Pending">Pending</option>
                </select>
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;">
                Update Status
            </button>
        </form>
    </div>
</div>

<script>
    /* Open a modal by its ID */
    function openModal(id) {
        var overlay = document.getElementById(id);
        if (!overlay) { console.error('Modal not found: ' + id); return; }
        overlay.classList.add('is-open');
        document.body.style.overflow = 'hidden';
    }

    /* Close a modal by its ID */
    function closeModal(id) {
        var overlay = document.getElementById(id);
        if (!overlay) return;
        overlay.classList.remove('is-open');
        document.body.style.overflow = '';
    }

    /* Pre-populate and open the Update Status modal */
    function openStatusModal(fineId, currentStatus) {
        document.getElementById('statusFineId').value        = fineId;
        document.getElementById('statusFineIdDisplay').value = fineId;
        document.getElementById('statusSelect').value        = currentStatus;
        openModal('updateStatusModal');
    }

    /* Close modal when the dark backdrop is clicked */
    document.addEventListener('DOMContentLoaded', function () {
        document.querySelectorAll('.modal-overlay').forEach(function (overlay) {
            overlay.addEventListener('click', function (e) {
                if (e.target === overlay) {
                    closeModal(overlay.id);
                }
            });
        });
    });

    /* Close modal on Escape key */
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape') {
            document.querySelectorAll('.modal-overlay.is-open').forEach(function (overlay) {
                closeModal(overlay.id);
            });
        }
    });
</script>

<jsp:include page="footer.jsp"/>