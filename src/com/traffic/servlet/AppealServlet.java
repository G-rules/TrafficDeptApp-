package com.traffic.servlet;

import com.traffic.dao.TrafficDAO;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;

@WebServlet("/AppealServlet")
public class AppealServlet extends HttpServlet {

    private final TrafficDAO dao = new TrafficDAO();

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String fineId = request.getParameter("fineId");
        String reason = request.getParameter("reason");
        String phone = request.getParameter("phone");
        String description = request.getParameter("description");

        System.out.println("===== APPEAL SUBMISSION =====");
        System.out.println("Fine ID: " + fineId);
        System.out.println("Reason: " + reason);
        System.out.println("Phone: " + phone);

        // Validate Fine ID
        if (fineId == null
                || fineId.trim().isEmpty()
                || "N/A".equalsIgnoreCase(fineId.trim())) {

            redirect(response,
                    request.getContextPath(),
                    "",
                    "Invalid fine ID.");
            return;
        }

        // Validate Reason
        if (reason == null || reason.trim().isEmpty()) {
            redirect(response,
                    request.getContextPath(),
                    fineId,
                    "Please select an appeal reason.");
            return;
        }

        // Validate Phone
        if (phone == null
                || !phone.trim().matches("^[0-9]{7,15}$")) {

            redirect(response,
                    request.getContextPath(),
                    fineId,
                    "Please enter a valid contact number.");
            return;
        }

        // Validate Description
        if (description == null
                || description.trim().length() < 20) {

            redirect(response,
                    request.getContextPath(),
                    fineId,
                    "Description must contain at least 20 characters.");
            return;
        }

        try {

            dao.updateFineStatus(
                    fineId.trim(),
                    "PENDING"
            );

            request.setAttribute("fineId", fineId);
            request.setAttribute("reason", reason);
            request.setAttribute("appealSuccess", true);

            request.getRequestDispatcher(
                    "/views/appeal-success.jsp")
                    .forward(request, response);

        } catch (Exception e) {

            e.printStackTrace();

            redirect(response,
                    request.getContextPath(),
                    fineId,
                    "Database Error: " + e.getMessage());
        }
    }

    private void redirect(HttpServletResponse response,
                          String contextPath,
                          String fineId,
                          String message)
            throws IOException {

        String error =
                URLEncoder.encode(message, "UTF-8");

        response.sendRedirect(
                contextPath
                        + "/appealFine.jsp?id="
                        + fineId
                        + "&error="
                        + error
        );
    }

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws IOException {

        response.sendRedirect(
                request.getContextPath()
                        + "/appealFine.jsp"
        );
    }
}