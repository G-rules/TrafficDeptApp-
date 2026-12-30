<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.traffic.model.User, java.util.Map" %>

<%
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");

    if(userName == null) userName = "User";
    if(userRole == null) userRole = "";

    String ctx = request.getContextPath();

    Map<String,Object> report = (Map<String,Object>) request.getAttribute("report");
    int totalVehicles   = report != null && report.get("totalVehicles")   != null ? ((Number) report.get("totalVehicles")).intValue()   : 0;
    int totalDrivers    = report != null && report.get("totalDrivers")    != null ? ((Number) report.get("totalDrivers")).intValue()    : 0;
    int totalViolations = report != null && report.get("totalViolations") != null ? ((Number) report.get("totalViolations")).intValue() : 0;
    int totalFines      = report != null && report.get("totalFines")      != null ? ((Number) report.get("totalFines")).intValue()      : 0;
%>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>

<title>Welcome | Traffic Department</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet"/>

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
    --success:#16a34a;
}

body{
    background:var(--background);
    font-family:'Poppins',sans-serif;
    color:var(--text);
    overflow-x:hidden;
}

/* ===== NAVBAR ===== */

.navbar{
    width:100%;
    padding:18px 50px;
    background:white;
    display:flex;
    align-items:center;
    justify-content:space-between;
    box-shadow:0 2px 15px rgba(0,0,0,0.05);
    position:sticky;
    top:0;
    z-index:1000;
}

.logo{
    display:flex;
    align-items:center;
    gap:14px;
}

.logo-icon{
    width:52px;
    height:52px;
    border-radius:14px;
    background:linear-gradient(135deg,var(--primary),#60a5fa);
    display:flex;
    align-items:center;
    justify-content:center;
    color:white;
    font-size:24px;
}

.logo h2{
    font-size:24px;
    color:var(--secondary);
}

.logo span{
    color:var(--primary);
}

.nav-actions{
    display:flex;
    align-items:center;
    gap:14px;
}

.role-badge{
    background:#dbeafe;
    color:var(--primary);
    padding:10px 16px;
    border-radius:30px;
    font-size:13px;
    font-weight:600;
}

.nav-btn{
    text-decoration:none;
    padding:12px 20px;
    border-radius:12px;
    font-size:14px;
    font-weight:600;
    transition:.3s;
}

.dashboard-btn{
    background:var(--primary);
    color:white;
}

.dashboard-btn:hover{
    background:var(--primary-light);
    transform:translateY(-2px);
}

.logout-btn{
    border:1px solid var(--border);
    color:var(--text);
    background:white;
}

.logout-btn:hover{
    border-color:var(--primary);
    color:var(--primary);
}

/* ===== HERO ===== */

.hero{
    padding:70px 60px 30px;
}

.hero-container{
    background:linear-gradient(135deg,#2563eb,#1d4ed8);
    border-radius:30px;
    padding:70px;
    color:white;
    display:flex;
    justify-content:space-between;
    align-items:center;
    gap:40px;
    overflow:hidden;
    position:relative;
}

.hero-container::before{
    content:'';
    position:absolute;
    width:350px;
    height:350px;
    border-radius:50%;
    background:rgba(255,255,255,0.08);
    top:-120px;
    right:-80px;
}

.hero-left{
    position:relative;
    z-index:2;
}

.welcome-text{
    background:rgba(255,255,255,0.12);
    display:inline-block;
    padding:10px 18px;
    border-radius:30px;
    font-size:13px;
    margin-bottom:25px;
}

.hero-title{
    font-size:58px;
    line-height:1.1;
    margin-bottom:20px;
    font-weight:700;
}

.hero-title span{
    color:#bfdbfe;
}

.hero-desc{
    max-width:620px;
    line-height:1.8;
    color:#dbeafe;
    margin-bottom:35px;
    font-size:16px;
}

.hero-buttons{
    display:flex;
    gap:16px;
    flex-wrap:wrap;
}

.hero-btn{
    padding:15px 28px;
    border-radius:14px;
    text-decoration:none;
    font-weight:600;
    transition:.3s;
}

.hero-primary{
    background:white;
    color:var(--primary);
}

.hero-primary:hover{
    transform:translateY(-2px);
}

.hero-secondary{
    border:1px solid rgba(255,255,255,0.25);
    color:white;
}

.hero-secondary:hover{
    background:rgba(255,255,255,0.08);
}

.hero-card{
    width:320px;
    background:white;
    border-radius:24px;
    padding:28px;
    color:var(--text);
    box-shadow:0 15px 40px rgba(0,0,0,0.12);
    position:relative;
    z-index:2;
}

.hero-card h3{
    margin-bottom:22px;
    color:var(--secondary);
}

.status-item{
    display:flex;
    justify-content:space-between;
    margin-bottom:18px;
    padding-bottom:14px;
    border-bottom:1px solid var(--border);
}

.status-item:last-child{
    border-bottom:none;
    margin-bottom:0;
}

.status-item span{
    color:var(--muted);
}

.status-item strong{
    color:var(--secondary);
}

/* ===== STATS ===== */

.stats{
    padding:20px 60px 60px;
    display:grid;
    grid-template-columns:repeat(auto-fit,minmax(220px,1fr));
    gap:22px;
}

.stat-card{
    background:white;
    border-radius:24px;
    padding:30px;
    box-shadow:0 10px 30px rgba(0,0,0,0.04);
}

.stat-top{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:18px;
}

.stat-icon{
    width:58px;
    height:58px;
    border-radius:18px;
    background:#dbeafe;
    display:flex;
    align-items:center;
    justify-content:center;
    font-size:28px;
}

.stat-card h2{
    font-size:40px;
    margin-bottom:6px;
    color:var(--secondary);
}

.stat-card p{
    color:var(--muted);
    font-size:14px;
}

/* ===== QUICK ACCESS ===== */

.quick-section{
    padding:0 60px 80px;
}

.section-header{
    margin-bottom:30px;
}

.section-header h2{
    font-size:38px;
    color:var(--secondary);
    margin-bottom:10px;
}

.section-header p{
    color:var(--muted);
}

.cards-grid{
    display:grid;
    grid-template-columns:repeat(auto-fit,minmax(250px,1fr));
    gap:25px;
}

.quick-card{
    background:white;
    border-radius:26px;
    padding:32px;
    text-decoration:none;
    color:var(--text);
    transition:.35s;
    box-shadow:0 10px 30px rgba(0,0,0,0.04);
    border:1px solid transparent;
}

.quick-card:hover{
    transform:translateY(-8px);
    border-color:#bfdbfe;
}

.quick-icon{
    width:70px;
    height:70px;
    border-radius:20px;
    background:#dbeafe;
    display:flex;
    align-items:center;
    justify-content:center;
    font-size:34px;
    margin-bottom:24px;
}

.quick-card h3{
    margin-bottom:12px;
    color:var(--secondary);
}

.quick-card p{
    color:var(--muted);
    line-height:1.7;
    margin-bottom:18px;
}

.quick-link{
    color:var(--primary);
    font-weight:600;
}

/* ===== FOOTER ===== */

.footer{
    background:var(--secondary);
    color:#cbd5e1;
    text-align:center;
    padding:30px;
}

/* ===== MOBILE ===== */

@media(max-width:980px){

    .hero-container{
        flex-direction:column;
        align-items:flex-start;
    }

    .hero-card{
        width:100%;
    }
}

@media(max-width:768px){

    .navbar{
        padding:18px 22px;
        flex-direction:column;
        gap:20px;
    }

    .hero{
        padding:30px 20px;
    }

    .hero-container{
        padding:40px 28px;
    }

    .hero-title{
        font-size:40px;
    }

    .stats,
    .quick-section{
        padding-left:20px;
        padding-right:20px;
    }
}

</style>

</head>

<body>

<!-- ===== NAVBAR ===== -->

<nav class="navbar">

    <div class="logo">

        <div class="logo-icon">
            🚦
        </div>

        <h2>
            Traffic <span>Department</span>
        </h2>

    </div>

    <div class="nav-actions">

        <div class="role-badge">
            <%= userRole %>
        </div>

        <a href="<%= ctx %>/app/dashboard" class="nav-btn dashboard-btn">
            Dashboard
        </a>

        <a href="<%= ctx %>/login?action=logout" class="nav-btn logout-btn">
            Logout
        </a>

    </div>

</nav>

<!-- ===== HERO ===== -->

<section class="hero">

    <div class="hero-container">

        <div class="hero-left">

            <div class="welcome-text">
                Welcome Back
            </div>

            <h1 class="hero-title">

                Hello,
                <br/>

                <span><%= userName %></span>

            </h1>

            <p class="hero-desc">

                Manage drivers, traffic violations, vehicles and reports
                from one modern centralized traffic department system.

            </p>

            <div class="hero-buttons">

                <a href="<%= ctx %>/app/dashboard"
                   class="hero-btn hero-primary">

                    Open Dashboard

                </a>

                <a href="<%= ctx %>/app/violations"
                   class="hero-btn hero-secondary">

                    View Violations

                </a>

            </div>

        </div>

        <!-- RIGHT STATUS CARD -->

        <div class="hero-card">

            <h3>System Status</h3>

            <div class="status-item">
                <span>User Role</span>
                <strong><%= userRole %></strong>
            </div>

            <div class="status-item">
                <span>Current Time</span>
                <strong id="clock">--:--</strong>
            </div>

            <div class="status-item">
                <span>Today's Date</span>
                <strong id="date">---</strong>
            </div>

            <div class="status-item">
                <span>System Status</span>
                <strong style="color:#16a34a;">Online</strong>
            </div>

        </div>

    </div>

</section>

<!-- ===== STATS ===== -->

<section class="stats">

    <div class="stat-card">

        <div class="stat-top">

            <div class="stat-icon">
                🚗
            </div>

        </div>

        <h2><%= totalVehicles %></h2>

        <p>Registered Vehicles</p>

    </div>

    <div class="stat-card">

        <div class="stat-top">

            <div class="stat-icon">
                🪪
            </div>

        </div>

        <h2><%= totalDrivers %></h2>

        <p>Registered Drivers</p>

    </div>

    <div class="stat-card">

        <div class="stat-top">

            <div class="stat-icon">
                ⚠️
            </div>

        </div>

        <h2><%= totalViolations %></h2>

        <p>Traffic Violations</p>

    </div>

    <div class="stat-card">

        <div class="stat-top">

            <div class="stat-icon">
                📊
            </div>

        </div>

        <h2><%= totalFines %></h2>

        <p>Total Fines Issued</p>

    </div>

</section>

<!-- ===== QUICK ACCESS ===== -->

<section class="quick-section">

    <div class="section-header">

        <h2>Quick Access</h2>

        <p>
            Navigate quickly through the traffic department system
        </p>

    </div>

    <div class="cards-grid">

        <a href="<%= ctx %>/app/drivers" class="quick-card">

            <div class="quick-icon">
                🪪
            </div>

            <h3>Drivers</h3>

            <p>
                Manage registered drivers and licence information.
            </p>

            <div class="quick-link">
                Open Module →
            </div>

        </a>

        <a href="<%= ctx %>/app/vehicles" class="quick-card">

            <div class="quick-icon">
                🚘
            </div>

            <h3>Vehicles</h3>

            <p>
                View vehicle records and ownership information.
            </p>

            <div class="quick-link">
                Open Module →
            </div>

        </a>

        <a href="<%= ctx %>/app/violations" class="quick-card">

            <div class="quick-icon">
                ⚠️
            </div>

            <h3>Violations</h3>

            <p>
                Track and manage all traffic violation records.
            </p>

            <div class="quick-link">
                Open Module →
            </div>

        </a>

        <a href="<%= ctx %>/app/fines" class="quick-card">

            <div class="quick-icon">
                💳
            </div>

            <h3>Fines</h3>

            <p>
                Manage issued fines and payment statuses.
            </p>

            <div class="quick-link">
                Open Module →
            </div>

        </a>

        <% if ("ADMIN".equalsIgnoreCase(userRole)
            || "MANAGER".equalsIgnoreCase(userRole)) { %>

        <a href="<%= ctx %>/app/reports" class="quick-card">

            <div class="quick-icon">
                📈
            </div>

            <h3>Reports</h3>

            <p>
                Generate and monitor system analytics reports.
            </p>

            <div class="quick-link">
                Open Module →
            </div>

        </a>

        <% } %>

        <% if ("ADMIN".equalsIgnoreCase(userRole)) { %>

        <a href="<%= ctx %>/app/users" class="quick-card">

            <div class="quick-icon">
                👥
            </div>

            <h3>Users</h3>

            <p>
                Manage system users, permissions and access.
            </p>

            <div class="quick-link">
                Open Module →
            </div>

        </a>

        <% } %>

    </div>

</section>

<!-- ===== FOOTER ===== -->

<div class="footer">

    © 2026 Traffic Department Management System

</div>

<script>

function updateClock(){

    const now = new Date();

    document.getElementById("clock").innerHTML =
        now.toLocaleTimeString([],{
            hour:'2-digit',
            minute:'2-digit'
        });

    document.getElementById("date").innerHTML =
        now.toLocaleDateString([],{
            weekday:'short',
            month:'short',
            day:'numeric'
        });
}

updateClock();

setInterval(updateClock,1000);

</script>

</body>
</html>