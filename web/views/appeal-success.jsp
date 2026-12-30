<%-- 
    Document   : appeal-success
    Created on : 01 Jun 2026, 15:57:56
    Author     : malul
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String fineId = (String) request.getAttribute("fineId");
    String reason = (String) request.getAttribute("reason");

    if(fineId == null){
        fineId = "N/A";
    }

    if(reason == null){
        reason = "Not Specified";
    }

    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Appeal Submitted Successfully</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

<style>

*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

body{

    font-family:'Poppins',sans-serif;

    min-height:100vh;

    display:flex;
    justify-content:center;
    align-items:center;

    background:
    linear-gradient(
        135deg,
        #2563eb,
        #4f46e5
    );

    padding:30px;
}

.success-card{

    width:100%;
    max-width:750px;

    background:white;

    border-radius:32px;

    padding:50px;

    text-align:center;

    box-shadow:
        0 25px 70px rgba(0,0,0,.15);
}

.success-icon{

    width:120px;
    height:120px;

    margin:0 auto 25px;

    border-radius:50%;

    background:#dcfce7;

    display:flex;
    align-items:center;
    justify-content:center;

    font-size:60px;
}

.title{

    font-size:38px;
    font-weight:800;

    color:#0f172a;

    margin-bottom:12px;
}

.subtitle{

    color:#64748b;

    line-height:1.8;

    margin-bottom:35px;
}

.details{

    background:#f8fafc;

    border:1px solid #e2e8f0;

    border-radius:22px;

    padding:30px;

    text-align:left;

    margin-bottom:30px;
}

.row{

    display:flex;
    justify-content:space-between;

    padding:15px 0;

    border-bottom:1px solid #e2e8f0;
}

.row:last-child{
    border-bottom:none;
}

.label{

    font-weight:600;
    color:#64748b;
}

.value{

    font-weight:700;
    color:#0f172a;
}

.status{

    color:#d97706;
}

.info-box{

    background:#eff6ff;

    border:1px solid #bfdbfe;

    border-radius:18px;

    padding:20px;

    text-align:left;

    line-height:1.8;

    color:#1e40af;

    margin-bottom:35px;
}

.btn-row{

    display:flex;
    gap:15px;

    justify-content:center;

    flex-wrap:wrap;
}

.btn{

    text-decoration:none;

    padding:15px 25px;

    border-radius:16px;

    font-weight:700;

    transition:.3s;
}

.primary{

    background:
    linear-gradient(
        135deg,
        #2563eb,
        #4f46e5
    );

    color:white;
}

.secondary{

    background:#f1f5f9;

    color:#0f172a;
}

.btn:hover{

    transform:translateY(-2px);
}

.footer-note{

    margin-top:25px;

    color:#94a3b8;

    font-size:13px;
}

</style>

</head>

<body>

<div class="success-card">

    <div class="success-icon">
        ✅
    </div>

    <h1 class="title">
        Appeal Submitted Successfully
    </h1>

    <p class="subtitle">
        Your appeal request has been received and is now awaiting review
        by the Traffic Department Appeals Unit.
    </p>

    <div class="details">

        <div class="row">
            <span class="label">Fine Reference</span>
            <span class="value"><%= fineId %></span>
        </div>

        <div class="row">
            <span class="label">Appeal Reason</span>
            <span class="value"><%= reason %></span>
        </div>

        <div class="row">
            <span class="label">Current Status</span>
            <span class="value status">PENDING REVIEW</span>
        </div>

        <div class="row">
            <span class="label">Estimated Processing Time</span>
            <span class="value">7 Business Days</span>
        </div>

    </div>

    <div class="info-box">

        <strong>What happens next?</strong><br><br>

        • Your appeal will be reviewed by an authorised officer.<br>
        • Additional supporting information may be requested.<br>
        • You will be contacted using the phone number supplied.<br>
        • The outcome of your appeal will be communicated once the review is complete.

    </div>

    <div class="btn-row">

        <a href="<%= ctx %>/app/user-dashboard"
           class="btn primary">
            Go To Dashboard
        </a>

        <a href="<%= ctx %>/"
           class="btn secondary">
            Return Home
        </a>

    </div>

    <div class="footer-note">
        Traffic Department Management System
    </div>

</div>

</body>
</html>
