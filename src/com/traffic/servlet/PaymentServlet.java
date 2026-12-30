package com.traffic.servlet;

import com.traffic.util.DBConnection;
import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.sql.Connection;
import java.sql.PreparedStatement;

@WebServlet("/PaymentServlet")
public class PaymentServlet extends HttpServlet {

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        String fineId = request.getParameter("fineId");
        Connection conn = null;
        PreparedStatement ps = null;

        try {
            conn = DBConnection.getConnection();
            String sql = "UPDATE fine SET payment_status='PAID' WHERE fine_id=?";
            ps = conn.prepareStatement(sql);
            ps.setString(1, fineId);
            int updated = ps.executeUpdate();

            if (updated > 0) {
                // Show success message then redirect to user-dashboard
                request.setAttribute("paymentSuccess", true);
                request.setAttribute("fineId", fineId);
                request.getRequestDispatcher("/views/payment-success.jsp").forward(request, response);
            } else {
                response.sendRedirect(request.getContextPath() + "/payFine.jsp?id=" + fineId + "&error=true");
            }

        } catch (Exception e) {
            e.printStackTrace();
            response.sendRedirect(request.getContextPath() + "/payFine.jsp?id=" + fineId + "&error=db");
        } finally {
            try { if (ps != null) ps.close(); } catch (Exception ex) {}
            try { if (conn != null) conn.close(); } catch (Exception ex) {}
        }
    }
}