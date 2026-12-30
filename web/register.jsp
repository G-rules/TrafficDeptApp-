<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctx = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String msg = request.getParameter("msg");
%>

<!DOCTYPE html>
<html lang="en">
<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Traffic Dept — Driver Registration</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<script src="https://unpkg.com/lucide@latest"></script>

<style>

*{
    margin:0;
    padding:0;
    box-sizing:border-box;
}

:root{
    --bg:#ffffff;
    --surface:#ffffff;
    --border:#e5e7eb;
    --text:#111827;
    --muted:#6b7280;

    --accent:#f59e0b;
    --accent-light:#fff7ed;

    --green:#22c55e;
    --red:#ef4444;

    --shadow:0 10px 35px rgba(0,0,0,.08);
}

body{
    font-family:'Poppins',sans-serif;
    background:#f8fafc;
    color:var(--text);
    min-height:100vh;
    padding:90px 20px 40px;
}

/* NAVBAR */

.navbar{
    position:fixed;
    top:0;
    left:0;
    right:0;
    z-index:999;
    height:70px;

    background:#ffffff;
    border-bottom:1px solid #e5e7eb;

    display:flex;
    align-items:center;
    justify-content:space-between;

    padding:0 24px;
}

.nav-left{
    display:flex;
    align-items:center;
    gap:10px;
}

.nav-btn{
    padding:10px 18px;
    border-radius:999px;
    border:none;
    cursor:pointer;
    text-decoration:none;

    font-size:14px;
    font-weight:600;

    transition:.2s;
}

.back-btn{
    background:#fff7ed;
    color:#f59e0b;
    border:1px solid #fed7aa;
}

.back-btn:hover{
    background:#ffedd5;
}

.home-btn{
    background:#f0fdf4;
    color:#22c55e;
    border:1px solid #bbf7d0;
}

.home-btn:hover{
    background:#dcfce7;
}

/* PAGE */

.page{
    width:100%;
    max-width:1100px;
    margin:auto;

    display:grid;
    grid-template-columns:420px 1fr;
    gap:30px;
}

/* LEFT PANEL */

.left-panel{
    background:linear-gradient(135deg,#f59e0b,#f97316);
    border-radius:28px;
    padding:40px;
    color:white;
    position:relative;
    overflow:hidden;
    min-height:820px;
}

.left-panel::before{
    content:'';
    position:absolute;
    width:320px;
    height:320px;
    border-radius:50%;
    background:rgba(255,255,255,.08);
    top:-100px;
    right:-100px;
}

.brand{
    position:relative;
    z-index:2;
}

.logo{
    width:70px;
    height:70px;
    border-radius:18px;
    background:rgba(255,255,255,.15);

    display:flex;
    align-items:center;
    justify-content:center;

    margin-bottom:25px;
}

.logo i{
    width:34px;
    height:34px;
}

.brand h1{
    font-size:38px;
    font-weight:700;
    line-height:1.1;
    margin-bottom:16px;
}

.brand p{
    line-height:1.8;
    color:rgba(255,255,255,.9);
}

.feature-list{
    margin-top:45px;
    display:flex;
    flex-direction:column;
    gap:18px;
}

.feature{
    background:rgba(255,255,255,.12);
    border:1px solid rgba(255,255,255,.15);
    border-radius:18px;
    padding:18px;

    display:flex;
    align-items:flex-start;
    gap:14px;
}

.feature i{
    width:22px;
    height:22px;
    flex-shrink:0;
}

.feature h4{
    font-size:15px;
    margin-bottom:5px;
}

.feature p{
    font-size:13px;
    opacity:.9;
    line-height:1.6;
}

/* FORM */

.form-card{
    background:#ffffff;
    border-radius:28px;
    padding:40px;
    border:1px solid var(--border);
    box-shadow:var(--shadow);
}

.top-badge{
    display:inline-flex;
    align-items:center;
    gap:8px;

    background:#fff7ed;
    color:#f59e0b;

    border:1px solid #fed7aa;

    padding:8px 16px;
    border-radius:999px;

    font-size:12px;
    font-weight:700;
    letter-spacing:.08em;

    margin-bottom:20px;
}

.form-title{
    font-size:34px;
    font-weight:700;
    margin-bottom:8px;
}

.form-subtitle{
    color:var(--muted);
    line-height:1.7;
    margin-bottom:30px;
}

/* ALERTS */

.alert{
    padding:15px 18px;
    border-radius:14px;
    margin-bottom:22px;
    font-size:14px;
}

.alert-error{
    background:#fef2f2;
    border:1px solid #fecaca;
    color:#dc2626;
}

.alert-success{
    background:#f0fdf4;
    border:1px solid #bbf7d0;
    color:#16a34a;
}

/* FORM */

.section-title{
    font-size:13px;
    font-weight:700;
    letter-spacing:.08em;
    text-transform:uppercase;
    color:#9ca3af;
    margin-bottom:20px;
    margin-top:35px;
}

.form-grid{
    display:grid;
    grid-template-columns:1fr 1fr;
    gap:20px;
}

.full{
    grid-column:1/-1;
}

.form-group{
    display:flex;
    flex-direction:column;
    gap:8px;
}

.form-group label{
    font-size:13px;
    font-weight:600;
    color:#374151;
}

.input-box{
    position:relative;
}

.input-box i{
    position:absolute;
    left:14px;
    top:50%;
    transform:translateY(-50%);
    width:18px;
    height:18px;
    color:#9ca3af;
}

.input-box input,
.input-box select{
    width:100%;
    height:52px;

    border-radius:14px;
    border:1px solid #d1d5db;

    padding-left:48px;
    padding-right:16px;

    font-size:15px;
    font-family:inherit;

    transition:.2s;
    background:white;
}

.input-box input:focus,
.input-box select:focus{
    outline:none;
    border-color:#f59e0b;
    box-shadow:0 0 0 4px rgba(245,158,11,.15);
}

/* BUTTON */

.submit-btn{
    width:100%;
    height:58px;

    border:none;
    border-radius:16px;

    background:linear-gradient(135deg,#f59e0b,#f97316);
    color:white;

    font-size:16px;
    font-weight:700;

    margin-top:35px;

    cursor:pointer;
    transition:.2s;

    display:flex;
    align-items:center;
    justify-content:center;
    gap:10px;
}

.submit-btn:hover{
    transform:translateY(-2px);
    box-shadow:0 12px 25px rgba(245,158,11,.25);
}

/* LINKS */

.bottom-links{
    margin-top:28px;

    display:flex;
    justify-content:space-between;
    gap:20px;

    flex-wrap:wrap;
}

.bottom-links a{
    color:#f59e0b;
    text-decoration:none;
    font-size:14px;
    font-weight:600;
}

.bottom-links a:hover{
    text-decoration:underline;
}

/* RESPONSIVE */

@media(max-width:950px){

    .page{
        grid-template-columns:1fr;
    }

    .left-panel{
        min-height:auto;
    }

}

@media(max-width:640px){

    .form-grid{
        grid-template-columns:1fr;
    }

    .form-card,
    .left-panel{
        padding:28px;
    }

    .form-title{
        font-size:28px;
    }

}

</style>
</head>

<body>

<!-- NAVBAR -->

<div class="navbar">

    <div class="nav-left">

        <button onclick="history.back()" class="nav-btn back-btn">
            ← Back
        </button>

        <a href="<%= ctx %>/" class="nav-btn home-btn">
            Home
        </a>

    </div>

</div>

<!-- PAGE -->

<div class="page">

    <!-- LEFT PANEL -->

    <div class="left-panel">

        <div class="brand">

            <div class="logo">
                <i data-lucide="shield"></i>
            </div>

            <h1>Traffic Department Registration</h1>

            <p>
                Register your driver account to access traffic fines,
                violation history, payment services and road safety updates.
            </p>

            <div class="feature-list">

                <div class="feature">
                    <i data-lucide="file-warning"></i>
                    <div>
                        <h4>View Violations</h4>
                        <p>Track all traffic offences linked to your profile.</p>
                    </div>
                </div>

                <div class="feature">
                    <i data-lucide="credit-card"></i>
                    <div>
                        <h4>Pay Fines Online</h4>
                        <p>Securely pay outstanding fines anytime.</p>
                    </div>
                </div>

                <div class="feature">
                    <i data-lucide="badge-check"></i>
                    <div>
                        <h4>Verified Driver Profile</h4>
                        <p>Maintain updated records and licence details.</p>
                    </div>
                </div>

                <div class="feature">
                    <i data-lucide="bell-ring"></i>
                    <div>
                        <h4>Traffic Notifications</h4>
                        <p>Receive alerts about penalties and renewals.</p>
                    </div>
                </div>

            </div>

        </div>

    </div>

    <!-- FORM -->

    <div class="form-card">

        <div class="top-badge">
            🚗 DRIVER ACCOUNT
        </div>

        <h1 class="form-title">
            Create Your Account
        </h1>

        <p class="form-subtitle">
            Complete the registration form below to access the Traffic Department portal.
        </p>

        <% if(error != null && !error.isEmpty()) { %>

            <div class="alert alert-error">
                ⚠ <%= error %>
            </div>

        <% } %>

        <% if(msg != null && !msg.isEmpty()) { %>

            <div class="alert alert-success">
                ✅ <%= msg %>
            </div>

        <% } %>

        <form method="post" action="<%= ctx %>/register/driver">

            <!-- PERSONAL -->

            <div class="section-title">
                Personal Information
            </div>

            <div class="form-grid">

                <div class="form-group">

                    <label>First Name</label>

                    <div class="input-box">
                        <i data-lucide="user"></i>
                        <input type="text"
                               name="first_name"
                               placeholder="Enter first name"
                               required>
                    </div>

                </div>

                <div class="form-group">

                    <label>Last Name</label>

                    <div class="input-box">
                        <i data-lucide="user"></i>
                        <input type="text"
                               name="last_name"
                               placeholder="Enter last name"
                               required>
                    </div>

                </div>

                <div class="form-group">

                    <label>Date of Birth</label>

                    <div class="input-box">
                        <i data-lucide="calendar"></i>
                        <input type="date"
                               name="date_of_birth"
                               required>
                    </div>

                </div>

                <div class="form-group">

                    <label>Phone Number</label>

                    <div class="input-box">
                        <i data-lucide="phone"></i>
                        <input type="text"
                               name="phone_number"
                               placeholder="0821234567"
                               required>
                    </div>

                </div>

                <div class="form-group">

                    <label>License Expiry</label>

                    <div class="input-box">
                        <i data-lucide="calendar-clock"></i>
                        <input type="date"
                               name="license_expiry"
                               required>
                    </div>

                </div>

                <div class="form-group">

                    <label>License Status</label>

                    <div class="input-box">
                        <i data-lucide="badge-check"></i>

                        <select name="license_status" required>

                            <option value="">Select Status</option>
                            <option value="ACTIVE">Active</option>
                            <option value="SUSPENDED">Suspended</option>
                            <option value="EXPIRED">Expired</option>

                        </select>

                    </div>

                </div>

            </div>

            <!-- ACCOUNT -->

            <div class="section-title">
                Account Credentials
            </div>

            <div class="form-grid">

                <div class="form-group full">

                    <label>Full Display Name</label>

                    <div class="input-box">
                        <i data-lucide="id-card"></i>
                        <input type="text"
                               name="full_name"
                               placeholder="e.g. Thabo Nkosi"
                               required>
                    </div>

                </div>

                <div class="form-group full">

                    <label>Username</label>

                    <div class="input-box">
                        <i data-lucide="at-sign"></i>
                        <input type="text"
                               name="username"
                               placeholder="Choose username"
                               required>
                    </div>

                </div>

                <div class="form-group">

                    <label>Password</label>

                    <div class="input-box">
                        <i data-lucide="lock"></i>
                        <input type="password"
                               name="password"
                               placeholder="Minimum 6 characters"
                               required>
                    </div>

                </div>

                <div class="form-group">

                    <label>Confirm Password</label>

                    <div class="input-box">
                        <i data-lucide="lock"></i>
                        <input type="password"
                               name="confirm_password"
                               placeholder="Repeat password"
                               required>
                    </div>

                </div>

            </div>

            <input type="hidden" name="role" value="DRIVER">

            <button type="submit" class="submit-btn">
                <i data-lucide="user-plus"></i>
                Create Driver Account
            </button>

        </form>

        <div class="bottom-links">

            <a href="<%= ctx %>/register">
                ← Back to Register Options
            </a>

            <a href="<%= ctx %>/login">
                Already have an account?
            </a>

        </div>

    </div>

</div>

<script>
    lucide.createIcons();
</script>

</body>
</html>