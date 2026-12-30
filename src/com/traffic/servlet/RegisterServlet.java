package com.traffic.servlet;

import com.traffic.dao.TrafficDAO;
import com.traffic.dao.UserDAO;
import com.traffic.model.Driver;
import com.traffic.model.User;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.SQLException;

@WebServlet(urlPatterns = {"/register", "/register/*"})
public class RegisterServlet extends HttpServlet {

    private final TrafficDAO trafficDAO = new TrafficDAO();
    private final UserDAO userDAO = new UserDAO();

    // ========================= GET =========================

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String pathInfo = req.getPathInfo();

        if (pathInfo == null || pathInfo.equals("/") || pathInfo.isEmpty()) {

            req.getRequestDispatcher("/register.jsp")
               .forward(req, resp);

        } else if (pathInfo.equals("/driver")) {

            req.getRequestDispatcher("/register-driver.jsp")
               .forward(req, resp);

        } else if (pathInfo.equals("/vehicle-owner")) {

            req.getRequestDispatcher("/register-vehicle-owner.jsp")
               .forward(req, resp);

        } else {

            resp.sendRedirect(req.getContextPath() + "/register");
        }
    }

    // ========================= POST =========================

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");

        String pathInfo = req.getPathInfo();

        if ("/driver".equals(pathInfo)) {

            handleDriverRegistration(req, resp);

        } else if ("/vehicle-owner".equals(pathInfo)) {

            handleDriverRegistration(req, resp);

        } else {

            resp.sendRedirect(req.getContextPath() + "/register");
        }
    }

    // ================= DRIVER REGISTRATION =================

    private void handleDriverRegistration(HttpServletRequest req,
                                          HttpServletResponse resp)
            throws ServletException, IOException {

        String firstName = trim(req.getParameter("first_name"));
        String lastName = trim(req.getParameter("last_name"));
        String dob = trim(req.getParameter("date_of_birth"));
        String phone = trim(req.getParameter("phone_number"));

        String licenceExpiry =
                trim(req.getParameter("license_expiry"));

        String licenceStatus =
                trim(req.getParameter("license_status"));

        String fullName = trim(req.getParameter("full_name"));
        String username = trim(req.getParameter("username"));

        String password = trim(req.getParameter("password"));
        String confirmPassword =
                trim(req.getParameter("confirm_password"));

        // ================= VALIDATION =================

        if (firstName.isEmpty() ||
            lastName.isEmpty() ||
            dob.isEmpty() ||
            phone.isEmpty() ||
            fullName.isEmpty() ||
            username.isEmpty() ||
            password.isEmpty() ||
            confirmPassword.isEmpty()) {

            showError(req, resp,
                    "/register-driver.jsp",
                    "All fields are required.");

            return;
        }

        if (!password.equals(confirmPassword)) {

            showError(req, resp,
                    "/register-driver.jsp",
                    "Passwords do not match.");

            return;
        }

        if (password.length() < 6) {

            showError(req, resp,
                    "/register-driver.jsp",
                    "Password must be at least 6 characters.");

            return;
        }

        try {

            // ================= CREATE DRIVER =================

            Driver d = new Driver();

            d.setFirstName(firstName);
            d.setLastName(lastName);
            d.setDateOfBirth(dob);
            d.setPhoneNumber(phone);

            d.setLicenceExpiryDate(licenceExpiry);
            d.setLicenceStatus(licenceStatus);

            trafficDAO.addDriver(d);

            // ================= GET DRIVER ID =================

            String driverId =
                    trafficDAO.getLatestDriverIdByPhone(phone);

            if (driverId == null || driverId.trim().isEmpty()) {

                showError(req, resp,
                        "/register-driver.jsp",
                        "Driver was created but driver ID could not be found.");

                return;
            }

            // ================= CREATE USER =================

            User user = new User();

            user.setFullName(fullName);
            user.setUsername(username);
            user.setRole("DRIVER");
            user.setDriverId(driverId);

            userDAO.addUser(user, password);

            // ================= SUCCESS =================

            resp.sendRedirect(
                    req.getContextPath()
                    + "/login?msg=Driver account created successfully"
            );

        } catch (SQLException e) {

            e.printStackTrace();

            showError(req, resp,
                    "/register-driver.jsp",
                    "Database error: " + e.getMessage());

        } catch (Exception e) {

            e.printStackTrace();

            showError(req, resp,
                    "/register-driver.jsp",
                    "Registration failed: " + e.getMessage());
        }
    }

    // ================= HELPERS =================

    private void showError(HttpServletRequest req,
                           HttpServletResponse resp,
                           String page,
                           String message)
            throws ServletException, IOException {

        req.setAttribute("error", message);

        req.getRequestDispatcher(page)
           .forward(req, resp);
    }

    private String trim(String s) {

        return s == null ? "" : s.trim();
    }
}