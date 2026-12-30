package com.traffic.servlet;

import com.traffic.dao.UserDAO;
import com.traffic.model.User;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet("/login")
public class LoginServlet extends HttpServlet {

    private final UserDAO userDAO = new UserDAO();

    // ── GET /login → show login page ──────────────────────────────────
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession sess = req.getSession(false);

        // Handle logout FIRST
        if ("logout".equals(req.getParameter("action"))) {
            if (sess != null) sess.invalidate();
            resp.sendRedirect(req.getContextPath() + "/login?msg=logged_out");
            return;
        }

        // Already logged in → go to welcome
        if (sess != null && sess.getAttribute("userId") != null) {
            String role = (String) sess.getAttribute("userRole");
            if ("DRIVER".equalsIgnoreCase(role) || "VEHICLE_OWNER".equalsIgnoreCase(role)) {
                resp.sendRedirect(req.getContextPath() + "/app/user-dashboard");
            } else if ("OFFICER".equalsIgnoreCase(role)) {
                resp.sendRedirect(req.getContextPath() + "/app/officer-dashboard");
            } else {
                resp.sendRedirect(req.getContextPath() + "/app/welcome");
            }
            return;
        }

        req.getRequestDispatcher("/views/login.jsp").forward(req, resp);
    }

    // ── POST /login → authenticate ────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String username = req.getParameter("username");
        String password = req.getParameter("password");

        // Basic blank check
        if (username == null || username.trim().isEmpty() ||
            password == null || password.trim().isEmpty()) {
            req.setAttribute("error", "Username and password are required");
            req.getRequestDispatcher("/views/login.jsp").forward(req, resp);
            return;
        }

        try {
            User user = userDAO.authenticate(username.trim(), password);

            if (user == null) {
                req.setAttribute("error", "Invalid username or password");
                req.setAttribute("username", username); // re-fill the field
                req.getRequestDispatcher("/views/login.jsp").forward(req, resp);
                return;
            }

            // ── Valid login: create session ──────────────────────────
            HttpSession sess = req.getSession(true);
            sess.setAttribute("userId",   user.getUserId());
            sess.setAttribute("userRole", user.getRole());
            sess.setAttribute("userName", user.getFullName());
            sess.setAttribute("driverId", user.getDriverId()); // null for staff
            sess.setMaxInactiveInterval(60 * 60); // 1 hour

            // ── Redirect to welcome page ─────────────────────────────
            String role = user.getRole();
            if ("DRIVER".equalsIgnoreCase(role) || "VEHICLE_OWNER".equalsIgnoreCase(role)) {
                resp.sendRedirect(req.getContextPath() + "/app/user-dashboard");
            } else if ("OFFICER".equalsIgnoreCase(role)) {
                resp.sendRedirect(req.getContextPath() + "/app/officer-dashboard");
            } else {
                resp.sendRedirect(req.getContextPath() + "/app/welcome");
            }

        } catch (SQLException e) {
            req.setAttribute("error", "System error: " + e.getMessage());
            req.getRequestDispatcher("/views/login.jsp").forward(req, resp);
        }
    }
}
