<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctx   = request.getContextPath();
    String error = (String) request.getAttribute("error");
%>
<!DOCTYPE html>
<html lang="en">
<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Traffic Department | Forgot Password</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.min.js"></script>

<style>

*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

:root{
    --primary:#2563eb;
    --primary-light:#3b82f6;
    --secondary:#0f172a;
    --background:#f1f5f9;
    --white:#ffffff;
    --text:#1e293b;
    --muted:#64748b;
    --border:#e2e8f0;
    --danger:#ef4444;
    --success:#16a34a;
}

body{
    min-height:100vh;
    background:linear-gradient(135deg,#eff6ff,#f8fafc);
    font-family:'Poppins',sans-serif;
    display:flex;
    justify-content:center;
    align-items:center;
    padding:30px;
    color:var(--text);
}

.card{
    width:100%;
    max-width:480px;
    background:var(--white);
    border-radius:30px;
    padding:50px 48px;
    box-shadow:0 20px 60px rgba(0,0,0,0.08);
}

.logo{
    display:flex;
    align-items:center;
    gap:12px;
    margin-bottom:36px;
}

.logo-icon{
    width:46px;
    height:46px;
    border-radius:14px;
    background:linear-gradient(135deg,var(--primary),var(--primary-light));
    display:flex;
    align-items:center;
    justify-content:center;
    font-size:22px;
}

.logo h1{
    font-size:20px;
    font-weight:700;
    color:var(--secondary);
}

.logo span{
    color:var(--primary);
}

.step-badge{
    display:inline-flex;
    align-items:center;
    gap:7px;
    background:#eff6ff;
    color:var(--primary);
    border-radius:20px;
    padding:6px 14px;
    font-size:13px;
    font-weight:600;
    margin-bottom:20px;
}

.card-header h2{
    font-size:28px;
    color:var(--secondary);
    margin-bottom:10px;
}

.card-header p{
    color:var(--muted);
    font-size:15px;
    line-height:1.7;
    margin-bottom:32px;
}

.alert{
    padding:14px 16px;
    border-radius:12px;
    margin-bottom:22px;
    display:flex;
    align-items:center;
    gap:10px;
    font-size:14px;
}

.alert-error{
    background:#fef2f2;
    color:var(--danger);
    border:1px solid #fecaca;
}

.form-group{
    margin-bottom:24px;
}

label{
    display:block;
    margin-bottom:8px;
    font-size:14px;
    font-weight:600;
    color:var(--secondary);
}

.input-box{
    position:relative;
}

.input-box i{
    position:absolute;
    left:18px;
    top:50%;
    transform:translateY(-50%);
    color:#94a3b8;
    width:18px;
    height:18px;
}

.input-box input{
    width:100%;
    height:56px;
    border-radius:14px;
    border:1px solid var(--border);
    background:#f8fafc;
    padding:0 20px 0 50px;
    font-size:15px;
    font-family:'Poppins',sans-serif;
    transition:.3s;
    color:var(--text);
}

.input-box input:focus{
    outline:none;
    border-color:var(--primary);
    background:white;
    box-shadow:0 0 0 4px rgba(37,99,235,.1);
}

.submit-btn{
    width:100%;
    height:56px;
    border:none;
    border-radius:14px;
    background:linear-gradient(135deg,var(--primary),var(--primary-light));
    color:white;
    font-size:16px;
    font-weight:700;
    font-family:'Poppins',sans-serif;
    cursor:pointer;
    transition:.3s;
    display:flex;
    align-items:center;
    justify-content:center;
    gap:10px;
    box-shadow:0 10px 25px rgba(37,99,235,.25);
    margin-bottom:24px;
}

.submit-btn:hover{
    transform:translateY(-2px);
    opacity:.95;
}

.back-link{
    text-align:center;
    color:var(--muted);
    font-size:14px;
}

.back-link a{
    color:var(--primary);
    text-decoration:none;
    font-weight:600;
}

.back-link a:hover{
    text-decoration:underline;
}

</style>

</head>

<body>

<div class="card">

    <div class="logo">
        <div class="logo-icon">🚦</div>
        <h1>Traffic <span>Department</span></h1>
    </div>

    <div class="step-badge">
        <i data-lucide="key-round" style="width:14px;height:14px;"></i>
        Step 1 of 3
    </div>

    <div class="card-header">
        <h2>Forgot Password?</h2>
        <p>Enter your username and we'll verify your identity using your security question.</p>
    </div>

    <% if (error != null && !error.isEmpty()) { %>
        <div class="alert alert-error">
            <i data-lucide="alert-circle"></i>
            <span><%= error %></span>
        </div>
    <% } %>

    <form method="post" action="<%= ctx %>/forgot-password/verify-user">

        <div class="form-group">
            <label>Username</label>
            <div class="input-box">
                <i data-lucide="user"></i>
                <input
                    type="text"
                    name="username"
                    placeholder="Enter your username"
                    autocomplete="username"
                    required
                >
            </div>
        </div>

        <button type="submit" class="submit-btn">
            <i data-lucide="arrow-right"></i>
            Continue
        </button>

    </form>

    <div class="back-link">
        Remembered your password?
        <a href="<%= ctx %>/login">Sign In</a>
    </div>

</div>

<script>lucide.createIcons();</script>

</body>
</html>
