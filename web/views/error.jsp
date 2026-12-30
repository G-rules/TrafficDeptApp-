<%@ page contentType="text/html;charset=UTF-8" language="java" isErrorPage="true" %>
<%
    String errMsg = (String) request.getAttribute("error");
    if (errMsg == null && exception != null) errMsg = exception.getMessage();
    if (errMsg == null) errMsg = "Wantshwara boi.";
%>
<jsp:include page="header.jsp"/>

<div style="display:flex;flex-direction:column;align-items:center;justify-content:center;min-height:60vh;text-align:center;">
    <div style="font-size:64px;margin-bottom:16px;">⚠️</div>
    <h2 style="font-family:'Syne',sans-serif;font-size:24px;margin-bottom:8px;">Matla thata</h2>
    <p style="color:var(--text2);font-size:14px;max-width:480px;line-height:1.6;margin-bottom:24px;"><%= errMsg %></p>
    <div style="display:flex;gap:12px;">
        <a href="javascript:history.back()" class="btn btn-outline">← Go Back</a>
        <a href="<%= request.getContextPath() %>/app/" class="btn btn-primary">Go to Dashboard</a>
    </div>
    <div style="margin-top:32px;padding:16px 24px;background:var(--navy3);border:1px solid var(--border);border-radius:8px;max-width:600px;text-align:left;">
        <div style="font-size:12px;color:var(--text2);margin-bottom:8px;font-weight:600;text-transform:uppercase;letter-spacing:0.5px;">Troubleshooting tip</div>
        <div style="font-size:13px;color:var(--text2);line-height:1.7">
            If this is a database connection error, check that:<br>
            • MySQL is running on the host defined in <code style="background:rgba(255,255,255,0.05);padding:1px 5px;border-radius:3px">DBConnection.java</code><br>
            • The firewall allows port <strong>3306</strong> from this machine<br>
            • The username/password are correct<br>
            • <code style="background:rgba(255,255,255,0.05);padding:1px 5px;border-radius:3px">mysql-connector-j.jar</code> is in <code style="background:rgba(255,255,255,0.05);padding:1px 5px;border-radius:3px">WEB-INF/lib/</code>
        </div>
    </div>
</div>

<jsp:include page="footer.jsp"/>
