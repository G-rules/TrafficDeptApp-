package com.traffic.servlet;

import com.traffic.dao.UserDAO;
import com.traffic.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;

@WebServlet(urlPatterns = {
    "/forgot-password",
    "/forgot-password/verify-user",
    "/forgot-password/verify-answer",
    "/forgot-password/verify-identity",
    "/forgot-password/reset"
})
public class ForgotPasswordServlet extends HttpServlet {

    private UserDAO userDAO;

    @Override
    public void init() throws ServletException {
        userDAO = new UserDAO();
    }

    // ── GET /forgot-password → Step 1 ───────────────────────────────
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        req.getRequestDispatcher("/views/forgotPassword.jsp").forward(req, resp);
    }

    // ── POST – route by path ─────────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        switch (req.getServletPath()) {
            case "/forgot-password/verify-user":
                handleVerifyUser(req, resp);     break;
            case "/forgot-password/verify-answer":
                handleVerifyAnswer(req, resp);   break;
            case "/forgot-password/verify-identity":
                handleVerifyIdentity(req, resp); break;
            case "/forgot-password/reset":
                handleReset(req, resp);          break;
            default:
                resp.sendRedirect(req.getContextPath() + "/forgot-password");
        }
    }

    // ── Step 1 → look up username ────────────────────────────────────
    private void handleVerifyUser(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String username = req.getParameter("username");

        if (username == null || username.trim().isEmpty()) {
            req.setAttribute("error", "Please enter your username.");
            req.getRequestDispatcher("/views/forgotPassword.jsp").forward(req, resp);
            return;
        }

        username = username.trim();
        User user = userDAO.findByUsername(username);

        if (user == null) {
            req.setAttribute("error", "No account found with that username.");
            req.getRequestDispatcher("/views/forgotPassword.jsp").forward(req, resp);
            return;
        }

        // Store username in session for all subsequent steps
        HttpSession session = req.getSession();
        session.setAttribute("fp_username", username);

        boolean hasSecurityQuestion =
            user.getSecurityQuestion() != null && !user.getSecurityQuestion().trim().isEmpty();

        if (hasSecurityQuestion) {
            // Normal flow → security question
            req.setAttribute("username",         username);
            req.setAttribute("securityQuestion", user.getSecurityQuestion());
            req.getRequestDispatcher("/views/securityQuestion.jsp").forward(req, resp);
        } else {
            // Fallback flow → identity verification
            boolean isDriver = user.getDriverId() != null && !user.getDriverId().trim().isEmpty();
            session.setAttribute("fp_fallback", Boolean.TRUE);
            req.setAttribute("username", username);
            req.setAttribute("isDriver", isDriver);
            req.getRequestDispatcher("/views/verifyIdentity.jsp").forward(req, resp);
        }
    }

    // ── Step 2a → verify security answer (normal flow) ──────────────
    private void handleVerifyAnswer(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session      = req.getSession(false);
        String sessionUsername   = session != null ? (String) session.getAttribute("fp_username") : null;

        if (sessionUsername == null) {
            resp.sendRedirect(req.getContextPath() + "/forgot-password");
            return;
        }

        String answer = req.getParameter("securityAnswer");

        if (answer == null || answer.trim().isEmpty()) {
            reloadSecurityQuestion(req, resp, sessionUsername, "Please enter your answer.");
            return;
        }

        User user = userDAO.findByUsername(sessionUsername);

        if (user == null) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/forgot-password");
            return;
        }

        if (!user.getSecurityAnswer().trim().equalsIgnoreCase(answer.trim())) {
            reloadSecurityQuestion(req, resp, sessionUsername, "Incorrect answer. Please try again.");
            return;
        }

        session.setAttribute("fp_verified", Boolean.TRUE);
        req.setAttribute("username", sessionUsername);
        req.getRequestDispatcher("/views/resetPassword.jsp").forward(req, resp);
    }

    // ── Step 2b → verify identity (fallback flow) ───────────────────
    private void handleVerifyIdentity(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session    = req.getSession(false);
        String sessionUsername = session != null ? (String) session.getAttribute("fp_username") : null;
        Boolean fallback       = session != null ? (Boolean) session.getAttribute("fp_fallback") : null;

        if (sessionUsername == null || !Boolean.TRUE.equals(fallback)) {
            resp.sendRedirect(req.getContextPath() + "/forgot-password");
            return;
        }

        String fullName    = req.getParameter("fullName");
        String dateOfBirth = req.getParameter("dateOfBirth"); // may be null for staff

        if (fullName == null || fullName.trim().isEmpty()) {
            reloadIdentityForm(req, resp, sessionUsername, "Please enter your full name.");
            return;
        }

        User user = userDAO.findByUsername(sessionUsername);

        if (user == null) {
            session.invalidate();
            resp.sendRedirect(req.getContextPath() + "/forgot-password");
            return;
        }

        // Check full name (case-insensitive)
        boolean nameMatch = user.getFullName().trim().equalsIgnoreCase(fullName.trim());

        if (!nameMatch) {
            reloadIdentityForm(req, resp, sessionUsername, "The details you entered do not match our records.");
            return;
        }

        // If driver, also check date of birth
        boolean isDriver = user.getDriverId() != null && !user.getDriverId().trim().isEmpty();

        if (isDriver) {
            if (dateOfBirth == null || dateOfBirth.trim().isEmpty()) {
                reloadIdentityForm(req, resp, sessionUsername, "Please enter your date of birth.");
                return;
            }
            boolean dobMatch = userDAO.verifyDriverDob(user.getDriverId(), dateOfBirth.trim());
            if (!dobMatch) {
                reloadIdentityForm(req, resp, sessionUsername, "The details you entered do not match our records.");
                return;
            }
        }

        // Identity verified
        session.setAttribute("fp_verified", Boolean.TRUE);
        req.setAttribute("username", sessionUsername);
        req.getRequestDispatcher("/views/resetPassword.jsp").forward(req, resp);
    }

    // ── Step 3 → save new password ───────────────────────────────────
    private void handleReset(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session     = req.getSession(false);
        String  sessionUsername = session != null ? (String)  session.getAttribute("fp_username") : null;
        Boolean verified        = session != null ? (Boolean) session.getAttribute("fp_verified") : null;

        if (sessionUsername == null || !Boolean.TRUE.equals(verified)) {
            resp.sendRedirect(req.getContextPath() + "/forgot-password");
            return;
        }

        String newPassword     = req.getParameter("newPassword");
        String confirmPassword = req.getParameter("confirmPassword");

        if (newPassword == null || newPassword.isEmpty()) {
            req.setAttribute("username", sessionUsername);
            req.setAttribute("error", "Password cannot be empty.");
            req.getRequestDispatcher("/views/resetPassword.jsp").forward(req, resp);
            return;
        }

        if (newPassword.length() < 6) {
            req.setAttribute("username", sessionUsername);
            req.setAttribute("error", "Password must be at least 6 characters.");
            req.getRequestDispatcher("/views/resetPassword.jsp").forward(req, resp);
            return;
        }

        if (!newPassword.equals(confirmPassword)) {
            req.setAttribute("username", sessionUsername);
            req.setAttribute("error", "Passwords do not match.");
            req.getRequestDispatcher("/views/resetPassword.jsp").forward(req, resp);
            return;
        }

        boolean updated = userDAO.updatePassword(sessionUsername, newPassword);

        if (!updated) {
            req.setAttribute("username", sessionUsername);
            req.setAttribute("error", "Something went wrong. Please try again.");
            req.getRequestDispatcher("/views/resetPassword.jsp").forward(req, resp);
            return;
        }

        session.removeAttribute("fp_username");
        session.removeAttribute("fp_verified");
        session.removeAttribute("fp_fallback");

        resp.sendRedirect(req.getContextPath() + "/login?msg=password_reset");
    }

    // ── Helpers ──────────────────────────────────────────────────────
    private void reloadSecurityQuestion(HttpServletRequest req, HttpServletResponse resp,
                                        String username, String errorMsg)
            throws ServletException, IOException {
        User user = userDAO.findByUsername(username);
        req.setAttribute("error",            errorMsg);
        req.setAttribute("username",         username);
        req.setAttribute("securityQuestion", user != null ? user.getSecurityQuestion() : "");
        req.getRequestDispatcher("/views/securityQuestion.jsp").forward(req, resp);
    }

    private void reloadIdentityForm(HttpServletRequest req, HttpServletResponse resp,
                                    String username, String errorMsg)
            throws ServletException, IOException {
        User user = userDAO.findByUsername(username);
        boolean isDriver = user != null && user.getDriverId() != null
                           && !user.getDriverId().trim().isEmpty();
        req.setAttribute("error",    errorMsg);
        req.setAttribute("username", username);
        req.setAttribute("isDriver", isDriver);
        req.getRequestDispatcher("/views/verifyIdentity.jsp").forward(req, resp);
    }
}