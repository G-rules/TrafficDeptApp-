package com.traffic.servlet;

import com.traffic.dao.TrafficDAO;
import com.traffic.dao.UserDAO;
import com.traffic.model.*;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/app/*")
public class MainServlet extends HttpServlet {

    private final TrafficDAO dao     = new TrafficDAO();
    private final UserDAO    userDAO = new UserDAO();

    // ── Helper: get role from session ─────────────────────────────────
    private String role(HttpServletRequest req) {
        String r = (String) req.getSession().getAttribute("userRole");
        return r == null ? "" : r;
    }

    // ── Helper: get linked driverId from session (DRIVER role only) ───
    private String sessionDriverId(HttpServletRequest req) {
        return (String) req.getSession().getAttribute("driverId");
    }

    // ── NEW Helper: generate next Vehicle ID automatically ────────────
    private String getNextVehicleId() throws SQLException {
        // Get the last (highest) vehicle ID from the database
        String lastId = dao.getMaxVehicleId(); // we need to add this method in TrafficDAO
        if (lastId == null || lastId.isEmpty()) {
            return "V001";
        }
        // Extract numeric part (e.g., "V005" -> 5)
        int num = Integer.parseInt(lastId.substring(1));
        int nextNum = num + 1;
        return String.format("V%03d", nextNum);
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String path = req.getPathInfo() == null ? "/" : req.getPathInfo();
        String role = role(req);

        try {

            // ─── DASHBOARD ────────────────────────────────────────────
            if (path.equals("/") || path.equals("")) {
                req.setAttribute("report", dao.getReportSummary());
                req.getRequestDispatcher("/views/dashboard.jsp").forward(req, resp);
            }

            // ─── DRIVERS ─────────────────────────────────────────────
            else if (path.equals("/drivers")) {
                String search = req.getParameter("search");
                if (search != null && !search.trim().isEmpty()) {
                    search = search.trim();
                    Driver d = dao.searchDriverById(search);
                    if (d != null) {
                        List<Driver> list = new ArrayList<>();
                        list.add(d);
                        req.setAttribute("drivers", list);
                    } else {
                        req.setAttribute("drivers", dao.searchDrivers(search));
                    }
                } else {
                    req.setAttribute("drivers", dao.getAllDrivers());
                }
                req.getRequestDispatcher("/views/drivers.jsp").forward(req, resp);
            }

            // ─── VEHICLES ────────────────────────────────────────────
            else if (path.equals("/vehicles")) {
                String search = req.getParameter("search");
                if (search != null && !search.trim().isEmpty()) {
                    req.setAttribute("vehicles", dao.searchVehicles(search.trim()));
                } else {
                    req.setAttribute("vehicles", dao.getAllVehicles());
                }
                req.setAttribute("drivers", dao.getAllDrivers());
                req.getRequestDispatcher("/views/vehicles.jsp").forward(req, resp);
            }

            // ─── VIOLATIONS ──────────────────────────────────────────
            else if (path.equals("/violations")) {
                String search   = req.getParameter("search");
                String driverId = sessionDriverId(req);

                if ("DRIVER".equalsIgnoreCase(role) && driverId != null) {
                    req.setAttribute("violations", dao.getViolationsByDriver(driverId));
                } else if (search != null && !search.trim().isEmpty()) {
                    req.setAttribute("violations", dao.searchViolations(search.trim()));
                } else {
                    req.setAttribute("violations", dao.getAllViolations());
                }
                req.setAttribute("drivers", dao.getAllDrivers());
                req.getRequestDispatcher("/views/violations.jsp").forward(req, resp);
            }

            // ─── OFFICER VIOLATIONS ───────────────────────────────────
            else if (path.equals("/officer-violations")) {

                // Block non-officers
                if (!"OFFICER".equalsIgnoreCase(role)) {
                    resp.sendRedirect(req.getContextPath() + "/app/");
                    return;
                }

                String search = req.getParameter("search");
                String msg    = req.getParameter("msg");

                if (search != null && !search.trim().isEmpty()) {
                    req.setAttribute("violations", dao.searchViolations(search.trim()));
                } else {
                    req.setAttribute("violations", dao.getAllViolations());
                }

                req.setAttribute("drivers", dao.getAllDrivers());
                if (msg != null) req.setAttribute("msg", msg);
                req.getRequestDispatcher("/views/voilation_officer.jsp").forward(req, resp);
            }

            // ─── VIOLATIONS EDIT ─────────────────────────────────────
            else if (path.equals("/violations/edit")) {
                String id = req.getParameter("id");
                if (id == null || id.trim().isEmpty()) {
                    resp.sendRedirect(req.getContextPath() + "/app/violations");
                    return;
                }
                Violation v = dao.getViolationById(id.trim());
                if (v == null) {
                    req.setAttribute("error", "Violation not found");
                    req.getRequestDispatcher("/views/error.jsp").forward(req, resp);
                    return;
                }
                req.setAttribute("violation", v);
                req.setAttribute("violations", dao.getAllViolations());
                req.setAttribute("drivers", dao.getAllDrivers());
                // Route to the correct JSP based on role
                if ("OFFICER".equalsIgnoreCase(role)) {
                    req.getRequestDispatcher("/views/voilation_officer.jsp").forward(req, resp);
                } else {
                    req.getRequestDispatcher("/views/violations.jsp").forward(req, resp);
                }
            }

            // ─── FINES ───────────────────────────────────────────────
       else if (path.equals("/fines")) {
    String search   = req.getParameter("search");
    String driverId = sessionDriverId(req);

    if ("DRIVER".equalsIgnoreCase(role) && driverId != null) {
        req.setAttribute("fines", dao.getFinesByDriver(driverId));
    } else if (search != null && !search.trim().isEmpty()) {
        // ✅ Use searchFines() instead of findSingleFine()
        List<Fine> searchResults = dao.searchFines(search.trim());
        req.setAttribute("fines", searchResults);
    } else {
        req.setAttribute("fines", dao.getAllFines());
    }
    req.setAttribute("violations", dao.getAllViolations());
    req.getRequestDispatcher("/views/fines.jsp").forward(req, resp);
}

            // ─── REPORTS ─────────────────────────────────────────────
            else if (path.equals("/reports")) {
                req.setAttribute("report", dao.getReportSummary());
                req.getRequestDispatcher("/views/reports.jsp").forward(req, resp);
            }

            // ─── USER MANAGEMENT (Admin only) ────────────────────────
            else if (path.equals("/users")) {
                req.setAttribute("users",   userDAO.getAllUsers());
                req.setAttribute("drivers", dao.getAllDrivers());
                req.getRequestDispatcher("/views/admin-users.jsp").forward(req, resp);
            }

            else if (path.equals("/user-dashboard")) {
                req.getRequestDispatcher("/views/user-dashboard.jsp").forward(req, resp);
            }

            else if (path.equals("/officer-dashboard")) {
                req.getRequestDispatcher("/views/officer-dashboard.jsp").forward(req, resp);
            }

            else if (path.equals("/welcome")) {
                req.setAttribute("report", dao.getReportSummary());
                req.getRequestDispatcher("/views/welcome.jsp").forward(req, resp);
            }
            else if (path.equals("/register")) {
                req.getRequestDispatcher("/views/register.jsp").forward(req, resp);
            }

            // ─── DEFAULT ─────────────────────────────────────────────
            else {
                req.setAttribute("report", dao.getReportSummary());
                req.getRequestDispatcher("/views/dashboard.jsp").forward(req, resp);
            }

        } catch (IOException | SQLException | ServletException e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/views/error.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String path = req.getPathInfo() == null ? "/" : req.getPathInfo();
        String role = role(req);
        req.setCharacterEncoding("UTF-8");

        try {

            // ─── DRIVERS ─────────────────────────────────────────────
            if (path.equals("/drivers/add")) {
                Driver d = new Driver();
                d.setFirstName(req.getParameter("first_name"));
                d.setLastName(req.getParameter("last_name"));
                d.setDateOfBirth(req.getParameter("date_of_birth"));
                d.setPhoneNumber(req.getParameter("phone_number"));
                dao.addDriver(d);
                resp.sendRedirect(req.getContextPath() + "/app/drivers?msg=Driver added successfully");
            }

            else if (path.equals("/drivers/update")) {
                Driver d = new Driver();
                d.setDriverId(req.getParameter("driver_id"));
                d.setFirstName(req.getParameter("first_name"));
                d.setLastName(req.getParameter("last_name"));
                d.setDateOfBirth(req.getParameter("date_of_birth"));
                d.setPhoneNumber(req.getParameter("phone_number"));
                dao.updateDriver(d);
                resp.sendRedirect(req.getContextPath() + "/app/drivers?msg=Driver updated successfully");
            }

            else if (path.equals("/drivers/delete")) {
                dao.deleteDriver(req.getParameter("driver_id"));
                resp.sendRedirect(req.getContextPath() + "/app/drivers?msg=Driver deleted successfully");
            }

            // ─── VEHICLES ────────────────────────────────────────────
            else if (path.equals("/vehicles/add")) {
                Vehicle v = new Vehicle();
                // ✅ AUTO-GENERATE vehicle ID (no longer taken from request)
                String newId = getNextVehicleId();
                v.setVehicleId(newId);
                v.setPlateNumber(req.getParameter("plate_number"));
                v.setModel(req.getParameter("model"));
                v.setDriverId(req.getParameter("driver_id"));
                dao.addVehicle(v);
                resp.sendRedirect(req.getContextPath() + "/app/vehicles?msg=Vehicle added successfully (ID: " + newId + ")");
            }

            else if (path.equals("/vehicles/update")) {
                Vehicle v = new Vehicle();
                v.setVehicleId(req.getParameter("vehicle_id"));  // from hidden read-only field
                v.setPlateNumber(req.getParameter("plate_number"));
                v.setModel(req.getParameter("model"));
                v.setDriverId(req.getParameter("driver_id"));
                dao.updateVehicle(v);
                resp.sendRedirect(req.getContextPath() + "/app/vehicles?msg=Vehicle updated successfully");
            }

            else if (path.equals("/vehicles/delete")) {
                dao.deleteVehicle(req.getParameter("vehicle_id"));
                resp.sendRedirect(req.getContextPath() + "/app/vehicles?msg=Vehicle deleted successfully");
            }

            // ─── VIOLATIONS ──────────────────────────────────────────
            else if (path.equals("/violations/add")) {
                Violation v = new Violation();
                v.setDriverId(req.getParameter("driver_id"));
                v.setViolationType(req.getParameter("violation_type"));
                v.setViolationDate(req.getParameter("violation_date"));
                v.setDescription(req.getParameter("description"));

                HttpSession session = req.getSession(false);
                String officerName = null;

                if (session != null) {
                    officerName = (String) session.getAttribute("userName");
                    if (officerName == null || officerName.trim().isEmpty()) {
                        officerName = (String) session.getAttribute("username");
                    }
                    if (officerName == null || officerName.trim().isEmpty()) {
                        officerName = (String) session.getAttribute("fullName");
                    }
                    if (officerName == null || officerName.trim().isEmpty()) {
                        officerName = (String) session.getAttribute("name");
                    }
                }

                v.setOfficerName(officerName);
                dao.addViolation(v);

                if ("OFFICER".equalsIgnoreCase(role)) {
                    resp.sendRedirect(req.getContextPath() + "/app/officer-violations?msg=Violation recorded successfully");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/app/violations?msg=Violation recorded successfully");
                }
            }

            else if (path.equals("/violations/update")) {
                Violation v = new Violation();
                v.setViolationId(req.getParameter("violation_id"));
                v.setDriverId(req.getParameter("driver_id"));
                v.setViolationType(req.getParameter("violation_type"));
                v.setViolationDate(req.getParameter("violation_date"));
                v.setDescription(req.getParameter("description"));
                dao.updateViolation(v);

                if ("OFFICER".equalsIgnoreCase(role)) {
                    resp.sendRedirect(req.getContextPath() + "/app/officer-violations?msg=Violation updated successfully");
                } else {
                    resp.sendRedirect(req.getContextPath() + "/app/violations?msg=Violation updated successfully");
                }
            }

            // ─── FINES ───────────────────────────────────────────────
            else if (path.equals("/fines/add")) {
                Fine f = new Fine();
                f.setFineId(req.getParameter("fine_id"));
                f.setViolationId(req.getParameter("violation_id"));
                f.setAmount(Double.parseDouble(req.getParameter("amount")));
                f.setPaymentStatus(req.getParameter("payment_status"));
                dao.addFine(f);
                resp.sendRedirect(req.getContextPath() + "/app/fines?msg=Fine added successfully");
            }

            else if (path.equals("/fines/updateStatus")) {
                dao.updateFineStatus(
                    req.getParameter("fine_id"),
                    req.getParameter("payment_status")
                );
                resp.sendRedirect(req.getContextPath() + "/app/fines?msg=Status updated successfully");
            }

            // ─── USER MANAGEMENT ─────────────────────────────────────
            else if (path.equals("/users/add")) {
                User u = new User();
                u.setFullName(req.getParameter("full_name"));
                u.setUsername(req.getParameter("username"));
                
                String selectedRole = req.getParameter("role");
                u.setRole(selectedRole);
                
                // Only map driver profile reference if the user account is explicitly a DRIVER
                if ("DRIVER".equalsIgnoreCase(selectedRole)) {
                    String driverId = req.getParameter("driver_id");
                    u.setDriverId(driverId != null && !driverId.isBlank() ? driverId : null);
                } else {
                    u.setDriverId(null);
                }

                userDAO.addUser(u, req.getParameter("password"));
                resp.sendRedirect(req.getContextPath() + "/app/users?msg=User created successfully");
            }

            else if (path.equals("/users/update")) {
                User u = new User();
                u.setUserId(req.getParameter("user_id"));
                u.setFullName(req.getParameter("full_name"));
                u.setUsername(req.getParameter("username"));
                
                String selectedRole = req.getParameter("role");
                u.setRole(selectedRole);
                
                // Ensure profile cross-references are safely cleared out if role shifts away from DRIVER
                if ("DRIVER".equalsIgnoreCase(selectedRole)) {
                    String driverId = req.getParameter("driver_id");
                    u.setDriverId(driverId != null && !driverId.isBlank() ? driverId : null);
                } else {
                    u.setDriverId(null);
                }

                u.setActive(Boolean.parseBoolean(req.getParameter("active")));
                userDAO.updateUser(u);
                resp.sendRedirect(req.getContextPath() + "/app/users?msg=User updated successfully");
            }

            else if (path.equals("/users/password")) {
                userDAO.changePassword(
                    req.getParameter("user_id"),
                    req.getParameter("new_password")
                );
                resp.sendRedirect(req.getContextPath() + "/app/users?msg=Password changed successfully");
            }

            else if (path.equals("/users/toggle")) {
                boolean active = Boolean.parseBoolean(req.getParameter("active"));
                userDAO.setActive(req.getParameter("user_id"), active);
                resp.sendRedirect(req.getContextPath() + "/app/users?msg=User status updated");
            }

            // ─── DEFAULT ─────────────────────────────────────────────
            else {
                resp.sendRedirect(req.getContextPath() + "/app/");
            }

        } catch (Exception e) {
            req.setAttribute("error", e.getMessage());
            req.getRequestDispatcher("/views/error.jsp").forward(req, resp);
        }
    }
}