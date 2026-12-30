<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.traffic.model.*, java.util.List" %>
<%
    List<Vehicle> vehicles = (List<Vehicle>) request.getAttribute("vehicles");
    List<Driver> drivers   = (List<Driver>)  request.getAttribute("drivers");
    String msg = request.getParameter("msg");
    String search = request.getParameter("search");
    String ctx = request.getContextPath();
%>

<style>
    /* Force light backgrounds in modals and search */
    .modal {
        background: white !important;
        color: #333 !important;
    }
    .modal input,
    .modal select,
    .modal textarea {
        background: white !important;
        color: #333 !important;
        border: 1px solid #ccc !important;
    }
    .modal label {
        color: #555 !important;
    }
    .search-box input {
        background: white !important;
        color: #333 !important;
        border: 1px solid #ddd !important;
        padding: 8px 12px;
        border-radius: 6px;
    }
    /* Optional: table text readability */
    .table-wrap td,
    .table-wrap th {
        color: #333 !important;
    }
    .btn-outline {
        background: white !important;
    }
</style>

<jsp:include page="header.jsp"/>

<div class="page-header">
    <h2>Vehicles</h2>
    <p>Registered vehicles and their owners</p>
</div>

<% if (msg != null && !msg.isEmpty()) { %>
<div class="alert alert-success">✅ <%= msg %></div>
<% } %>

<div class="toolbar">

    <form method="get"
          action="<%= ctx %>/app/vehicles"
          style="display:flex;gap:8px;flex:1;">

        <div class="search-box" style="flex:1">
            🔍
            <input type="text"
                   name="search"
                   placeholder="Search by plate, model or driver…"
                   value="<%= search != null ? search : "" %>">
        </div>

        <button type="submit"
                class="btn btn-outline">
            Search
        </button>

        <% if (search != null && !search.isEmpty()) { %>
        <a href="<%= ctx %>/app/vehicles"
           class="btn btn-outline">
            Clear
        </a>
        <% } %>

    </form>

    <button class="btn btn-primary"
            onclick="openModal('addVehicleModal')">
        + Add Vehicle
    </button>

</div>

<div class="card">

    <div class="table-wrap">

        <% if (vehicles == null || vehicles.isEmpty()) { %>

        <div class="empty-state">
            <div class="icon">🚗</div>
            <p>No vehicles found.</p>
        </div>

        <% } else { %>

        <table>

            <thead>
                <tr>
                    <th>Vehicle ID</th>
                    <th>Plate Number</th>
                    <th>Model</th>
                    <th>Driver</th>
                    <th>Actions</th>
                </tr>
            </thead>

            <tbody>

                <% for (Vehicle v : vehicles) { %>

                <tr>

                    <td style="font-family:monospace;color:var(--accent)">
                        <%= v.getVehicleId() %>
                    </td>

                    <td>
                        <strong>
                            <%= v.getPlateNumber() %>
                        </strong>
                    </td>

                    <td>
                        <%= v.getModel() %>
                    </td>

                    <td style="color:var(--text2)">
                        <%= v.getDriverName() != null
                            ? v.getDriverName()
                            : v.getDriverId() %>
                    </td>

                    <td style="display:flex;gap:6px">

                        <!-- EDIT BUTTON -->
                        <button class="btn btn-outline"
                            onclick="openEditVehicle(
                                '<%= v.getVehicleId() %>',
                                '<%= v.getPlateNumber() %>',
                                '<%= v.getModel() %>',
                                '<%= v.getDriverId() %>'
                            )">
                            Edit
                        </button>

                        <!-- DELETE BUTTON -->
                        <form method="post"
                              action="<%= ctx %>/app/vehicles/delete"
                              onsubmit="return confirm('Delete this vehicle?');">
                            <input type="hidden"
                                   name="vehicle_id"
                                   value="<%= v.getVehicleId() %>">
                            <button type="submit"
                                    class="btn btn-danger">
                                Delete
                            </button>
                        </form>

                    </td>

                </tr>

                <% } %>

            </tbody>

        </table>

        <% } %>

    </div>

    <div style="margin-top:12px;font-size:12px;color:var(--text2)">
        <%= vehicles != null ? vehicles.size() : 0 %> record(s)
    </div>

</div>

<!-- ========== ADD VEHICLE MODAL (No manual ID) ========== -->
<div class="modal-overlay" id="addVehicleModal">
    <div class="modal">
        <button class="modal-close" onclick="closeModal('addVehicleModal')">✕</button>
        <h2>Add New Vehicle</h2>
        <form method="post" action="<%= ctx %>/app/vehicles/add">

            <!-- Vehicle ID is auto-generated by the backend - no input field -->
            <div class="form-row">
                <div class="form-group">
                    <label>Plate Number</label>
                    <input type="text" name="plate_number" placeholder="e.g. ABC123-GP" required>
                </div>
                <div class="form-group">
                    <label>Model</label>
                    <input type="text" name="model" placeholder="e.g. Toyota Hilux" required>
                </div>
            </div>

            <div class="form-group">
                <label>Assign to Driver</label>
                <select name="driver_id" required>
                    <option value="">— Select driver —</option>
                    <% if (drivers != null)
                       for (Driver d : drivers) { %>
                    <option value="<%= d.getDriverId() %>">
                        <%= d.getDriverId() %> — <%= d.getFullName() %>
                    </option>
                    <% } %>
                </select>
            </div>

            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;">
                Save Vehicle
            </button>
        </form>
    </div>
</div>

<!-- ========== EDIT VEHICLE MODAL ========== -->
<div class="modal-overlay" id="editVehicleModal">
    <div class="modal">
        <button class="modal-close" onclick="closeModal('editVehicleModal')">✕</button>
        <h2>Edit Vehicle</h2>
        <form method="post" action="<%= ctx %>/app/vehicles/update">

            <div class="form-row">
                <div class="form-group">
                    <label>Vehicle ID</label>
                    <input type="text" id="edit_vehicle_id" name="vehicle_id" readonly>
                </div>
                <div class="form-group">
                    <label>Plate Number</label>
                    <input type="text" id="edit_plate_number" name="plate_number" required>
                </div>
            </div>

            <div class="form-group">
                <label>Model</label>
                <input type="text" id="edit_model" name="model" required>
            </div>

            <div class="form-group">
                <label>Assign to Driver</label>
                <select id="edit_driver_id" name="driver_id" required>
                    <option value="">— Select driver —</option>
                    <% if (drivers != null)
                       for (Driver d : drivers) { %>
                    <option value="<%= d.getDriverId() %>">
                        <%= d.getDriverId() %> — <%= d.getFullName() %>
                    </option>
                    <% } %>
                </select>
            </div>

            <button type="submit" class="btn btn-primary" style="width:100%;justify-content:center;">
                Update Vehicle
            </button>
        </form>
    </div>
</div>

<script>
    function openModal(modalId) {
        document.getElementById(modalId).style.display = "flex";
    }
    function closeModal(modalId) {
        document.getElementById(modalId).style.display = "none";
    }
    function openEditVehicle(id, plate, model, driverId) {
        document.getElementById("edit_vehicle_id").value = id;
        document.getElementById("edit_plate_number").value = plate;
        document.getElementById("edit_model").value = model;
        document.getElementById("edit_driver_id").value = driverId;
        openModal("editVehicleModal");
    }
</script>

<jsp:include page="footer.jsp"/>