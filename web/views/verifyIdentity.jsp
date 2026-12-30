<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctx      = request.getContextPath();
    String error    = (String) request.getAttribute("error");
    String username = (String) request.getAttribute("username");
    Boolean isDriver = (Boolean) request.getAttribute("isDriver");
    if (isDriver == null) isDriver = false;
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Traffic Department | Verify Identity</title>
<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.min.js"></script>
<style>
*{ margin:0; padding:0; box-sizing:border-box; }
:root{
    --primary:#2563eb; --primary-light:#3b82f6;
    --secondary:#0f172a; --white:#ffffff;
    --text:#1e293b; --muted:#64748b;
    --border:#e2e8f0; --danger:#ef4444;
}
body{
    min-height:100vh;
    background:linear-gradient(135deg,#eff6ff,#f8fafc);
    font-family:'Poppins',sans-serif;
    display:flex; justify-content:center; align-items:center;
    padding:30px; color:var(--text);
}
.card{
    width:100%; max-width:480px;
    background:var(--white); border-radius:30px;
    padding:50px 48px;
    box-shadow:0 20px 60px rgba(0,0,0,0.08);
}
.logo{ display:flex; align-items:center; gap:12px; margin-bottom:36px; }
.logo-icon{
    width:46px; height:46px; border-radius:14px;
    background:linear-gradient(135deg,var(--primary),var(--primary-light));
    display:flex; align-items:center; justify-content:center; font-size:22px;
}
.logo h1{ font-size:20px; font-weight:700; color:var(--secondary); }
.logo span{ color:var(--primary); }

.step-badge{
    display:inline-flex; align-items:center; gap:7px;
    background:#eff6ff; color:var(--primary);
    border-radius:20px; padding:6px 14px;
    font-size:13px; font-weight:600; margin-bottom:20px;
}
.card-header h2{ font-size:28px; color:var(--secondary); margin-bottom:10px; }
.card-header p{ color:var(--muted); font-size:15px; line-height:1.7; margin-bottom:32px; }

.info-box{
    background:#f0f9ff; border:1px solid #bae6fd;
    border-radius:16px; padding:16px 18px;
    margin-bottom:24px; display:flex; gap:12px; align-items:flex-start;
}
.info-box .i-icon{
    width:34px; height:34px; border-radius:10px;
    background:#0ea5e9; display:flex; align-items:center;
    justify-content:center; flex-shrink:0; color:white;
}
.info-box p{ font-size:13px; color:#0369a1; line-height:1.6; }

.alert{
    padding:14px 16px; border-radius:12px; margin-bottom:22px;
    display:flex; align-items:center; gap:10px; font-size:14px;
    background:#fef2f2; color:var(--danger); border:1px solid #fecaca;
}
.form-group{ margin-bottom:22px; }
label{ display:block; margin-bottom:8px; font-size:14px; font-weight:600; color:var(--secondary); }
.input-box{ position:relative; }
.input-box i{
    position:absolute; left:18px; top:50%;
    transform:translateY(-50%); color:#94a3b8; width:18px; height:18px;
}
.input-box input{
    width:100%; height:56px; border-radius:14px;
    border:1px solid var(--border); background:#f8fafc;
    padding:0 20px 0 50px; font-size:15px;
    font-family:'Poppins',sans-serif; transition:.3s; color:var(--text);
}
.input-box input:focus{
    outline:none; border-color:var(--primary);
    background:white; box-shadow:0 0 0 4px rgba(37,99,235,.1);
}
.submit-btn{
    width:100%; height:56px; border:none; border-radius:14px;
    background:linear-gradient(135deg,var(--primary),var(--primary-light));
    color:white; font-size:16px; font-weight:700;
    font-family:'Poppins',sans-serif; cursor:pointer; transition:.3s;
    display:flex; align-items:center; justify-content:center; gap:10px;
    box-shadow:0 10px 25px rgba(37,99,235,.25);
    margin-top:8px; margin-bottom:24px;
}
.submit-btn:hover{ transform:translateY(-2px); opacity:.95; }
.back-link{ text-align:center; color:var(--muted); font-size:14px; }
.back-link a{ color:var(--primary); text-decoration:none; font-weight:600; }
.back-link a:hover{ text-decoration:underline; }
</style>
</head>
<body>
<div class="card">

    <div class="logo">
        <div class="logo-icon">🚦</div>
        <h1>Traffic <span>Department</span></h1>
    </div>

    <div class="step-badge">
        <i data-lucide="user-check" style="width:14px;height:14px;"></i>
        Step 2 of 3 &mdash; Identity Verification
    </div>

    <div class="card-header">
        <h2>Verify Your Identity</h2>
        <p>
            <% if (isDriver) { %>
                Please confirm your full name and date of birth to continue.
            <% } else { %>
                Please confirm your full name to continue.
            <% } %>
        </p>
    </div>

    <div class="info-box">
        <div class="i-icon">
            <i data-lucide="info" style="width:16px;height:16px;"></i>
        </div>
        <p>This information must match what is registered on your account.</p>
    </div>

    <% if (error != null && !error.isEmpty()) { %>
        <div class="alert">
            <i data-lucide="alert-circle"></i>
            <span><%= error %></span>
        </div>
    <% } %>

    <form method="post" action="<%= ctx %>/forgot-password/verify-identity">

        <input type="hidden" name="username" value="<%= username != null ? username : "" %>">

        <div class="form-group">
            <label>Full Name</label>
            <div class="input-box">
                <i data-lucide="user"></i>
                <input
                    type="text"
                    name="fullName"
                    placeholder="Enter your full name"
                    autocomplete="name"
                    required
                >
            </div>
        </div>

        <% if (isDriver) { %>
        <div class="form-group">
            <label>Date of Birth</label>
            <div class="input-box">
                <i data-lucide="calendar"></i>
                <input
                    type="date"
                    name="dateOfBirth"
                    required
                >
            </div>
        </div>
        <% } %>

        <button type="submit" class="submit-btn">
            <i data-lucide="arrow-right"></i>
            Verify Identity
        </button>

    </form>

    <div class="back-link">
        <a href="<%= ctx %>/forgot-password">← Back</a>
    </div>

</div>
<script>lucide.createIcons();</script>
</body>
</html>
