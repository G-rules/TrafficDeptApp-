<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.traffic.model.*, java.util.List" %>
<%
    List<User>   users   = (List<User>)   request.getAttribute("users");
    List<Driver> drivers = (List<Driver>) request.getAttribute("drivers");
    String msg = request.getParameter("msg");
    String ctx = request.getContextPath();
    String[] roles = {"ADMIN","OFFICER","DRIVER"};
%>
<jsp:include page="header.jsp"/>

<style>
    /* Fix for the dark select dropdown options visibility */
    select.form-control, 
    .form-group select {
        background-color: #1e2230 !important;
        color: #ffffff !important;
        border: 1px solid #3f4761 !important;
        border-radius: 8px;
        padding: 12px;
        width: 100%;
        font-size: 14px;
        appearance: none;
        -webkit-appearance: none;
        background-image: url("data:image/svg+xml;utf8,<svg xmlns='http://www.w3.org/2000/svg' width='10' height='10' fill='%23ffffff'><polygon points='0,0 10,0 5,5'/></svg>");
        background-repeat: no-repeat;
        background-position: right 12px center;
    }

    select.form-control option,
    .form-group select option {
        background-color: #161925 !important;
        color: #ffffff !important;
        padding: 12px;
        font-size: 14px;
    }

    select.form-control option:hover,
    .form-group select option:hover {
        background-color: #2b3147 !important;
    }
    
    /* Layout & Component Styling to match screenshots */
    .admin-container {
        display: flex;
        min-height: 100vh;
        background-color: #f8f9fd;
    }
    
    .admin-main {
        flex: 1;
        padding: 30px;
    }

    .top-bar {
        display: flex;
        justify-content: space-between;
        align-items: center;
        margin-bottom: 30px;
    }

    .dashboard-title {
        font-size: 28px;
        font-weight: 800;
        color: #161925;
        font-family: 'Inter', sans-serif;
    }

    .btn-add-user {
        background-color: #e67e22;
        color: white;
        border: none;
        padding: 12px 24px;
        border-radius: 8px;
        font-weight: 600;
        cursor: pointer;
        transition: background 0.2s;
    }

    .btn-add-user:hover {
        background-color: #d35400;
    }

    .users-table-card {
        background: white;
        border-radius: 12px;
        box-shadow: 0 4px 20px rgba(0,0,0,0.02);
        padding: 24px;
        border: 1px solid #edf2f7;
    }

    .users-table {
        width: 100%;
        border-collapse: collapse;
        text-align: left;
    }

    .users-table th {
        color: #a0aec0;
        font-size: 11px;
        text-transform: uppercase;
        letter-spacing: 0.5px;
        padding: 16px;
        border-bottom: 1px solid #edf2f7;
    }

    .users-table td {
        padding: 16px;
        border-bottom: 1px solid #edf2f7;
        color: #2d3748;
        font-size: 14px;
    }

    .user-id-col {
        color: #e67e22;
        font-weight: 600;
        font-family: monospace;
    }

    .role-badge {
        font-size: 11px;
        font-weight: 700;
        padding: 4px 8px;
        border-radius: 4px;
        text-transform: uppercase;
    }

    .role-admin { color: #e53e3e; }
    .role-driver { color: #38a169; }
    .role-manager { color: #319795; }
    .role-officer { color: #3182ce; }

    .status-badge {
        font-size: 11px;
        font-weight: 700;
        padding: 4px 8px;
        border-radius: 4px;
        background-color: #ebf8ff;
        color: #2b6cb0;
    }
    
    .status-inactive {
        background-color: #fff5f5;
        color: #c53030;
    }

    .action-buttons {
        display: flex;
        gap: 8px;
    }

    .btn-action {
        background: white;
        border: 1px solid #e2e8f0;
        padding: 6px 12px;
        border-radius: 6px;
        font-size: 12px;
        color: #4a5568;
        cursor: pointer;
        display: inline-flex;
        align-items: center;
        gap: 4px;
    }

    .btn-action:hover {
        background: #f7fafc;
        border-color: #cbd5e0;
    }

    /* Modal Framework Override */
    .modal-overlay {
        position: fixed;
        top: 0; left: 0; right: 0; bottom: 0;
        background: rgba(10, 12, 18, 0.7);
        display: none;
        justify-content: center;
        align-items: center;
        z-index: 1000;
        backdrop-filter: blur(4px);
    }

    .modal-box {
        background: #161925;
        border: 1px solid #2b3147;
        border-radius: 16px;
        width: 100%;
        max-width: 480px;
        padding: 32px;
        position: relative;
        box-shadow: 0 20px 40px rgba(0,0,0,0.4);
    }

    .modal-close-btn {
        position: absolute;
        top: 20px; right: 20px;
        background: none; border: none;
        color: #a0aec0; font-size: 20px;
        cursor: pointer;
    }

    .modal-box h2 {
        color: white;
        margin-bottom: 24px;
        font-size: 22px;
        font-weight: 700;
    }

    .form-group {
        margin-bottom: 20px;
    }

    .form-group label {
        display: block;
        color: #a0aec0;
        font-size: 12px;
        font-weight: 600;
        text-transform: uppercase;
        margin-bottom: 8px;
        letter-spacing: 0.5px;
    }

    .form-group input {
        width: 100%;
        background: #1e2230;
        border: 1px solid #3f4761;
        border-radius: 8px;
        padding: 12px;
        color: white;
        font-size: 14px;
        box-sizing: border-box;
    }

    .form-group input:focus, .form-group select:focus {
        outline: none;
        border-color: #e67e22;
    }

    .btn-submit {
        background: #e67e22;
        color: white;
        border: none;
        width: 100%;
        padding: 14px;
        border-radius: 8px;
        font-weight: 600;
        font-size: 15px;
        cursor: pointer;
        margin-top: 10px;
    }

    .btn-submit:hover {
        background: #d35400;
    }
</style>

<div class="top-bar">
    <div class="dashboard-title">Dashboard</div>
    <button class="btn-add-user" onclick="openModal('addUserModal')">+ Add User</button>
</div>

<% if (msg != null && !msg.isEmpty()) { %>
<div style="background: #edf7ed; color: #1e4620; padding: 12px 16px; border-radius: 8px; margin-bottom: 20px; font-size: 14px; font-weight: 500;">
    ✅ <%= msg %>
</div>
<% } %>

<div class="users-table-card">
    <table class="users-table">
        <thead>
            <tr>
                <th>User ID</th>
                <th>Full Name</th>
                <th>Username</th>
                <th>Role</th>
                <th>Linked Driver</th>
                <th>Status</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <% if (users == null || users.isEmpty()) { %>
            <tr>
                <td colspan="7" style="text-align: center; color: #a0aec0; padding: 40px;">No registered user accounts found.</td>
            </tr>
            <% } else { %>
                <% for (User u : users) { %>
                <tr>
                    <td class="user-id-col"><%= u.getUserId() %></td>
                    <td style="font-weight: 700; color: #161925;"><%= u.getFullName() %></td>
                    <td style="color: #718096;"><%= u.getUsername() %></td>
                    <td>
                        <span class="role-badge role-<%= u.getRole().toLowerCase() %>">
                            <%= u.getRole() %>
                        </span>
                    </td>
                    <td style="color: #4a5568; font-weight: 500;">
                        <%= u.getDriverId() != null ? u.getDriverId() : "—" %>
                    </td>
                    <td>
                        <span class="status-badge <%= u.isActive() ? "" : "status-inactive" %>">
                            <%= u.isActive() ? "ACTIVE" : "INACTIVE" %>
                        </span>
                    </td>
                    <td>
                        <div class="action-buttons">
                            <button class="btn-action" 
                                onclick="openEditModal('<%= u.getUserId() %>', '<%= u.getUsername() %>', '<%= u.getFullName() %>', '<%= u.getRole() %>', '<%= u.getDriverId() != null ? u.getDriverId() : "" %>', '<%= u.isActive() %>')">
                                ✏️ Edit
                            </button>
                            <button class="btn-action" onclick="openPwModal('<%= u.getUserId() %>', '<%= u.getFullName() %>')">
                                🔒 Password
                            </button>
                            <form method="post" action="<%= ctx %>/app/users/toggle" style="display:inline">
                                <input type="hidden" name="user_id" value="<%= u.getUserId() %>">
                                <input type="hidden" name="active" value="<%= !u.isActive() %>">
                                <button type="submit" class="btn-action" style="color: <%= u.isActive() ? "#e53e3e" : "#38a169" %>">
                                    <%= u.isActive() ? "Deactivate" : "Activate" %>
                                </button>
                            </form>
                        </div>
                    </td>
                </tr>
                <% } %>
            <% } %>
        </tbody>
    </table>
</div>

<div class="modal-overlay" id="addUserModal">
    <div class="modal-box">
        <button class="modal-close-btn" onclick="closeModal('addUserModal')">✕</button>
        <h2>Add User</h2>
        <form method="post" action="<%= ctx %>/app/users/add">
            <div class="form-group">
                <label>Full Name *</label>
                <input type="text" name="full_name" placeholder="Mangwane" required>
            </div>
            <div class="form-group">
                <label>Username *</label>
                <input type="text" name="username" placeholder="admin" required>
            </div>
            <div class="form-group">
                <label>Password * (Min 6 Characters)</label>
                <input type="password" name="password" placeholder="••••••••" required minlength="6">
            </div>
            <div class="form-group">
                <label>Role *</label>
                <select name="role" id="add-role" required onchange="toggleDriverSelect(this, 'add')">
                    <option value="">— Select role —</option>
                    <% for (String r : roles) { %>
                    <option value="<%= r %>"><%= r %></option>
                    <% } %>
                </select>
            </div>
            <div class="form-group" id="add-driver-container" style="display:none;">
                <label>Link to Driver Profile *</label>
                <select name="driver_id" id="add-driver-id">
                    <option value="">— Select driver profile —</option>
                    <% if (drivers != null) { %>
                        <% for (Driver d : drivers) { %>
                        <option value="<%= d.getDriverId() %>">
                            <%= d.getDriverId() %> — <%= d.getFirstName() %> <%= d.getLastName() %>
                        </option>
                        <% } %>
                    <% } %>
                </select>
            </div>
            <button type="submit" class="btn-submit">Create User</button>
        </form>
    </div>
</div>

<div class="modal-overlay" id="editUserModal">
    <div class="modal-box">
        <button class="modal-close-btn" onclick="closeModal('editUserModal')">✕</button>
        <h2>Edit User</h2>
        <form method="post" action="<%= ctx %>/app/users/update">
            <input type="hidden" name="user_id" id="edit-user-id">
            <div class="form-group">
                <label>Full Name *</label>
                <input type="text" name="full_name" id="edit-full-name" required>
            </div>
            <div class="form-group">
                <label>Username *</label>
                <input type="text" name="username" id="edit-username" required>
            </div>
            <div class="form-group">
                <label>Role *</label>
                <select name="role" id="edit-role" required onchange="toggleDriverSelect(this, 'edit')">
                    <% for (String r : roles) { %>
                    <option value="<%= r %>"><%= r %></option>
                    <% } %>
                </select>
            </div>
            <div class="form-group" id="edit-driver-container">
                <label>Linked Driver Profile</label>
                <select name="driver_id" id="edit-driver-id">
                    <option value="">— None (Admin / Management) —</option>
                    <% if (drivers != null) { %>
                        <% for (Driver d : drivers) { %>
                        <option value="<%= d.getDriverId() %>">
                            <%= d.getDriverId() %> — <%= d.getFirstName() %> <%= d.getLastName() %>
                        </option>
                        <% } %>
                    <% } %>
                </select>
            </div>
            <div class="form-group">
                <label>Account Status</label>
                <select name="active" id="edit-active">
                    <option value="true">Active</option>
                    <option value="false">Inactive</option>
                </select>
            </div>
            <button type="submit" class="btn-submit">Update User</button>
        </form>
    </div>
</div>

<div class="modal-overlay" id="pwModal">
    <div class="modal-box">
        <button class="modal-close-btn" onclick="closeModal('pwModal')">✕</button>
        <h2>Change Password</h2>
        <p id="pw-target-label" style="color: #a0aec0; font-size: 13px; margin-bottom: 20px;"></p>
        <form method="post" action="<%= ctx %>/app/users/password">
            <input type="hidden" name="user_id" id="pw-user-id">
            <div class="form-group">
                <label>New Password * (Min 6 Characters)</label>
                <input type="password" name="new_password" placeholder="••••••••" required minlength="6">
            </div>
            <button type="submit" class="btn-submit">Update Password</button>
        </form>
    </div>
</div>

<script>
function openModal(id) {
    const modal = document.getElementById(id);
    if (modal) modal.style.display = 'flex';
}

function closeModal(id) {
    const modal = document.getElementById(id);
    if (modal) modal.style.display = 'none';
}

function toggleDriverSelect(selectElement, prefix) {
    const container = document.getElementById(prefix + '-driver-container');
    const driverSelect = document.getElementById(prefix + '-driver-id');
    
    if (container && driverSelect) {
        if (selectElement.value === 'DRIVER') {
            container.style.display = 'block';
            driverSelect.setAttribute('required', 'required');
        } else {
            container.style.display = 'none';
            driverSelect.removeAttribute('required');
            driverSelect.value = ""; 
        }
    }
}

function openEditModal(id, username, fullName, role, driverId, active) {
    document.getElementById('edit-user-id').value = id;
    document.getElementById('edit-username').value = username;
    document.getElementById('edit-full-name').value = fullName;
    document.getElementById('edit-role').value = role;
    document.getElementById('edit-active').value = active;

    const driverSelect = document.getElementById('edit-driver-id');
    driverSelect.selectedIndex = 0;
    for (let i = 0; i < driverSelect.options.length; i++) {
        if (driverSelect.options[i].value === driverId) {
            driverSelect.selectedIndex = i;
            break;
        }
    }

    toggleDriverSelect(document.getElementById('edit-role'), 'edit');
    openModal('editUserModal');
}

function openPwModal(id, fullName) {
    document.getElementById('pw-user-id').value = id;
    document.getElementById('pw-target-label').textContent = "Updating password credential path for user: " + fullName;
    openModal('pwModal');
}

document.addEventListener("DOMContentLoaded", function() {
    const editRole = document.getElementById('edit-role');
    if (editRole) toggleDriverSelect(editRole, 'edit');
    
    const addRole = document.getElementById('add-role');
    if (addRole) toggleDriverSelect(addRole, 'add');
});
</script>

<jsp:include page="footer.jsp"/>