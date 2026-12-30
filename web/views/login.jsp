<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctx   = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String msg   = request.getParameter("msg");
    String pre   = (String) request.getAttribute("username");
%>
<% if(msg != null && !msg.isEmpty()) { %>

    <div class="alert alert-success">
        ✅ <%= msg %>
    </div>

<% } %>
<!DOCTYPE html>
<html lang="en">
<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Traffic Department | Login</title>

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

/* ===== MAIN CARD ===== */

.login-wrapper{
    width:100%;
    max-width:1100px;
    min-height:680px;
    display:grid;
    grid-template-columns:1fr 1fr;
    background:var(--white);
    border-radius:30px;
    overflow:hidden;
    box-shadow:0 20px 60px rgba(0,0,0,0.08);
}

/* ===== LEFT PANEL ===== */

.left-side{
    background:
        linear-gradient(rgba(15,23,42,.82),rgba(15,23,42,.88)),
        url('https://images.unsplash.com/photo-1503376780353-7e6692767b70?q=80&w=1400&auto=format&fit=crop');
    background-size:cover;
    background-position:center;
    padding:60px;
    color:white;
    position:relative;
    display:flex;
    flex-direction:column;
    justify-content:space-between;
}

.overlay-logo{
    display:flex;
    align-items:center;
    gap:14px;
}

.logo-icon{
    width:55px;
    height:55px;
    border-radius:16px;
    background:rgba(255,255,255,0.12);
    backdrop-filter:blur(10px);
    display:flex;
    align-items:center;
    justify-content:center;
    font-size:26px;
}

.overlay-logo h1{
    font-size:28px;
    font-weight:700;
}

.overlay-logo span{
    color:#60a5fa;
}

.left-content{
    max-width:420px;
}

.left-content h2{
    font-size:48px;
    line-height:1.15;
    margin-bottom:20px;
}

.left-content p{
    color:#cbd5e1;
    line-height:1.8;
    font-size:16px;
}

.info-cards{
    display:flex;
    flex-direction:column;
    gap:16px;
    margin-top:40px;
}

.info-card{
    background:rgba(255,255,255,0.08);
    border:1px solid rgba(255,255,255,0.08);
    backdrop-filter:blur(12px);
    border-radius:18px;
    padding:18px;
    display:flex;
    gap:14px;
    align-items:flex-start;
}

.info-icon{
    width:50px;
    height:50px;
    border-radius:14px;
    background:rgba(59,130,246,.2);
    display:flex;
    align-items:center;
    justify-content:center;
    flex-shrink:0;
}

.info-card h3{
    margin-bottom:5px;
    font-size:16px;
}

.info-card p{
    font-size:13px;
    color:#cbd5e1;
    line-height:1.6;
}

/* ===== RIGHT PANEL ===== */

.right-side{
    padding:60px;
    display:flex;
    flex-direction:column;
    justify-content:center;
    position:relative;
}

.top-links{
    position:absolute;
    top:30px;
    right:30px;
    display:flex;
    gap:12px;
}

.top-links a{
    text-decoration:none;
    color:var(--muted);
    font-size:14px;
    font-weight:500;
    transition:.3s;
}

.top-links a:hover{
    color:var(--primary);
}

.login-header{
    margin-bottom:35px;
}

.login-header h2{
    font-size:40px;
    color:var(--secondary);
    margin-bottom:10px;
}

.login-header p{
    color:var(--muted);
    font-size:15px;
}

/* ===== ALERTS ===== */

.alert{
    padding:16px 18px;
    border-radius:14px;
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

.alert-success{
    background:#f0fdf4;
    color:var(--success);
    border:1px solid #bbf7d0;
}

/* ===== FORM ===== */

.form-group{
    margin-bottom:22px;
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
    height:58px;
    border-radius:16px;
    border:1px solid var(--border);
    background:#f8fafc;
    padding:0 55px;
    font-size:15px;
    transition:.3s;
    color:var(--text);
}

.input-box input:focus{
    outline:none;
    border-color:var(--primary);
    background:white;
    box-shadow:0 0 0 4px rgba(37,99,235,.1);
}

.toggle-password{
    position:absolute;
    right:18px;
    top:50%;
    transform:translateY(-50%);
    border:none;
    background:none;
    cursor:pointer;
    color:#94a3b8;
}

.toggle-password:hover{
    color:var(--primary);
}

.form-options{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:28px;
}

.remember{
    display:flex;
    align-items:center;
    gap:8px;
    color:var(--muted);
    font-size:14px;
}

.form-options a{
    color:var(--primary);
    text-decoration:none;
    font-size:14px;
    font-weight:600;
}

.form-options a:hover{
    text-decoration:underline;
}

/* ===== BUTTON ===== */

.login-btn{
    width:100%;
    height:58px;
    border:none;
    border-radius:16px;
    background:linear-gradient(135deg,var(--primary),var(--primary-light));
    color:white;
    font-size:16px;
    font-weight:700;
    cursor:pointer;
    transition:.3s;
    display:flex;
    align-items:center;
    justify-content:center;
    gap:10px;
    box-shadow:0 10px 25px rgba(37,99,235,.25);
}

.login-btn:hover{
    transform:translateY(-2px);
    opacity:.95;
}

/* ===== FOOTER TEXT ===== */

.bottom-text{
    margin-top:28px;
    text-align:center;
    color:var(--muted);
    font-size:14px;
}

.bottom-text a{
    color:var(--primary);
    text-decoration:none;
    font-weight:600;
}

.bottom-text a:hover{
    text-decoration:underline;
}

/* ===== MOBILE ===== */

@media(max-width:950px){

    .login-wrapper{
        grid-template-columns:1fr;
    }

    .left-side{
        display:none;
    }

    .right-side{
        padding:45px 28px;
    }
}

</style>

</head>

<body>

<div class="login-wrapper">

    <!-- LEFT SIDE -->

    <div class="left-side">

        <div class="overlay-logo">

            <div class="logo-icon">
                🚦
            </div>

            <h1>
                Traffic <span>Department</span>
            </h1>

        </div>

        <div class="left-content">

            <h2>
                Smarter Traffic Management Starts Here.
            </h2>

            <p>
                Securely manage drivers, traffic violations,
                vehicle records and reporting from one
                intelligent management platform.
            </p>

            <div class="info-cards">

                <div class="info-card">

                    <div class="info-icon">
                        <i data-lucide="shield-check"></i>
                    </div>

                    <div>
                        <h3>Secure Access</h3>

                        <p>
                            Role-based authentication for
                            authorized traffic department users.
                        </p>
                    </div>

                </div>

                <div class="info-card">

                    <div class="info-icon">
                        <i data-lucide="file-text"></i>
                    </div>

                    <div>
                        <h3>Traffic Violations</h3>

                        <p>
                            Capture and manage violations
                            with complete digital records.
                        </p>
                    </div>

                </div>

                <div class="info-card">

                    <div class="info-icon">
                        <i data-lucide="bar-chart-3"></i>
                    </div>

                    <div>
                        <h3>Advanced Reports</h3>

                        <p>
                            Generate system analytics and
                            reports in real-time.
                        </p>
                    </div>

                </div>

            </div>

        </div>

    </div>

    <!-- RIGHT SIDE -->

    <div class="right-side">

        <div class="top-links">
            <a href="<%= ctx %>/">Home</a>
            <a href="javascript:history.back()">Back</a>
        </div>

        <div class="login-header">

            <h2>Welcome Back</h2>

            <p>
                Sign in to continue to the traffic department dashboard.
            </p>

        </div>

        <% if (error != null && !error.isEmpty()) { %>

            <div class="alert alert-error">

                <i data-lucide="alert-circle"></i>

                <span><%= error %></span>

            </div>

        <% } %>

        <% if ("registered".equals(msg)) { %>

            <div class="alert alert-success">

                <i data-lucide="check-circle"></i>

                <span>
                    Account created successfully. Please sign in.
                </span>

            </div>

        <% } %>

        <% if ("logged_out".equals(msg)) { %>

            <div class="alert alert-success">

                <i data-lucide="check-circle"></i>

                <span>
                    You have been signed out successfully.
                </span>

            </div>

        <% } %>

        <!-- FORM -->

        <form method="post" action="<%= ctx %>/login">

            <div class="form-group">

                <label>Username</label>

                <div class="input-box">

                    <i data-lucide="user"></i>

                    <input
                        type="text"
                        name="username"
                        placeholder="Enter your username"
                        autocomplete="username"
                        value="<%= pre != null ? pre : "" %>"
                        required
                    >

                </div>

            </div>

            <div class="form-group">

                <label>Password</label>

                <div class="input-box">

                    <i data-lucide="lock"></i>

                    <input
                        type="password"
                        name="password"
                        id="passwordInput"
                        placeholder="Enter your password"
                        autocomplete="current-password"
                        required
                    >

                    <button type="button" class="toggle-password" id="togglePassword">

                        <i data-lucide="eye" id="eyeIcon"></i>

                    </button>

                </div>

            </div>

            <div class="form-options">

                <label class="remember">
                    <input type="checkbox">
                    Remember me
                </label>

             <a href="<%= ctx %>/forgot-password">Forgot Password?</a>
            </div>

            <button type="submit" class="login-btn">

                <i data-lucide="log-in"></i>

                Sign In

            </button>

        </form>

        <div class="bottom-text">

            Don’t have an account?

            <a href="<%= ctx %>/register/driver">
                Create Account
            </a>

        </div>

    </div>

</div>

<script>

lucide.createIcons();

const passwordInput = document.getElementById("passwordInput");
const togglePassword = document.getElementById("togglePassword");
const eyeIcon = document.getElementById("eyeIcon");

let visible = false;

togglePassword.addEventListener("click", function(){

    visible = !visible;

    passwordInput.type = visible ? "text" : "password";

    eyeIcon.setAttribute(
        "data-lucide",
        visible ? "eye-off" : "eye"
    );

    lucide.createIcons();
});

</script>

</body>
</html>