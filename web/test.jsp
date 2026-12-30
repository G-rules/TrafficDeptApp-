<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.sql.*,com.traffic.dao.TrafficDAO,java.util.*" %>
<%
    try {
        TrafficDAO dao = new TrafficDAO();
        Map<String,Object> r = dao.getReportSummary();
        out.println("<h2 style='color:green'>✅ Report Summary Loaded!</h2>");
        out.println("<ul>");
        for (Map.Entry<String,Object> e : r.entrySet()) {
            out.println("<li>" + e.getKey() + " = " + e.getValue() + "</li>");
        }
        out.println("</ul>");
    } catch (Exception e) {
        out.println("<h2 style='color:red'>❌ Error: " + e.getMessage() + "</h2>");
        out.println("<p>" + e.getClass().getName() + "</p>");
    }
%>
