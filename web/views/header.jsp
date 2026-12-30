<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<%
    String ctx = request.getContextPath();

    String path =
            request.getServletPath()
            + (request.getPathInfo() != null
            ? request.getPathInfo()
            : "");

    String activePage =
            path.startsWith("/app/drivers")    ? "drivers"
          : path.startsWith("/app/vehicles")   ? "vehicles"
          : path.startsWith("/app/violations") ? "violations"
          : path.startsWith("/app/fines")      ? "fines"
          : path.startsWith("/app/reports")    ? "reports"
          : path.startsWith("/app/users")      ? "users"
          : "dashboard";

    String sessionRole =
            (String) session.getAttribute("userRole");

    String sessionName =
            (String) session.getAttribute("userName");

    if(sessionRole == null){
        sessionRole = "";
    }

    if(sessionName == null || sessionName.trim().isEmpty()){
        sessionName = "User";
    }

    boolean isAdmin =
            "ADMIN".equalsIgnoreCase(sessionRole);

    boolean isManager =
            "MANAGER".equalsIgnoreCase(sessionRole);

    boolean isDriver =
            "DRIVER".equalsIgnoreCase(sessionRole);

    String roleBadge =
            isAdmin ? "Admin"
          : isManager ? "Manager"
          : isDriver ? "Driver"
          : "Officer";

    String[] names =
            sessionName.trim().split("\\s+");

    String initials = "";

    for(String n : names){

        if(!n.isEmpty()){

            initials +=
                    Character.toUpperCase(n.charAt(0));
        }
    }

    if(initials.length() > 2){
        initials = initials.substring(0,2);
    }

    String pageTitle =
            activePage.substring(0,1).toUpperCase()
          + activePage.substring(1);
%>

<!DOCTYPE html>

<html lang="en" data-theme="dark">

<head>

<meta charset="UTF-8">

<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>
    Traffic Department - <%= pageTitle %>
</title>

<link rel="preconnect"
      href="https://fonts.googleapis.com">

<link rel="preconnect"
      href="https://fonts.gstatic.com"
      crossorigin>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap"
      rel="stylesheet">

<link rel="stylesheet"
      href="<%= ctx %>/css/style.css">

<%-- ── AI Chatbot context meta tags ── --%>
<meta name="td-role"      content="<%= sessionRole %>">
<meta name="td-user"      content="<%= sessionName %>">
<meta name="td-driver-id" content="">

<style>

:root,
[data-theme="dark"]{

    --bg:#0f172a;
    --surface:#111827;
    --card:#ffffff;
    --border:#e5e7eb;

    --primary:#4f46e5;
    --primary2:#6366f1;

    --text:#111827;
    --muted:#64748b;

    --sidebar:#cbd5e1;

    --danger:#ef4444;
}

[data-theme="light"]{

    --bg:#f1f5f9;
    --surface:#ffffff;
    --card:#ffffff;
    --border:#dbe2ea;

    --primary:#4f46e5;
    --primary2:#6366f1;

    --text:#0f172a;
    --muted:#64748b;

    --sidebar:#334155;

    --danger:#dc2626;
}

*{
    margin:0;
    padding:0;
    box-sizing:border-box;

    transition:
        background-color .25s ease,
        color .25s ease,
        border-color .25s ease;
}

body{
    font-family:'Poppins',sans-serif;
    background:var(--bg);
    display:flex;
    min-height:100vh;
}

/* SIDEBAR */

.sidebar{

    width:280px;

    background:
        linear-gradient(
            180deg,
            #0f172a,
            #111827
        );

    position:fixed;

    left:0;
    top:0;

    height:100vh;

    padding:28px 20px;

    overflow-y:auto;

    border-right:
        1px solid rgba(255,255,255,.06);
}

.logo-wrap{
    display:flex;
    align-items:center;
    gap:14px;
    margin-bottom:40px;
}

.logo-icon{

    width:56px;
    height:56px;

    border-radius:18px;

    background:
        linear-gradient(
            135deg,
            var(--primary),
            var(--primary2)
        );

    display:flex;
    align-items:center;
    justify-content:center;

    color:white;

    font-size:26px;

    box-shadow:
        0 10px 25px
        rgba(79,70,229,.35);
}

.logo-text h1{
    color:white;
    font-size:24px;
    font-weight:800;
}

.logo-text span{
    color:#60a5fa;
}

.logo-text p{
    color:#94a3b8;
    font-size:13px;
    margin-top:2px;
}

.nav-section{
    margin-bottom:28px;
}

.nav-label{

    color:#64748b;

    font-size:11px;

    text-transform:uppercase;

    letter-spacing:1.5px;

    margin-bottom:14px;

    padding-left:12px;
}

.nav-item{

    display:flex;
    align-items:center;
    gap:14px;

    padding:14px 16px;

    border-radius:16px;

    text-decoration:none;

    color:var(--sidebar);

    margin-bottom:8px;

    font-size:15px;
    font-weight:500;
}

.nav-item:hover{

    background:
        rgba(255,255,255,.06);

    transform:translateX(4px);
}

.nav-item.active{

    background:
        linear-gradient(
            135deg,
            var(--primary),
            var(--primary2)
        );

    color:white;

    box-shadow:
        0 10px 25px
        rgba(79,70,229,.35);
}

/* MAIN */

.main{
    margin-left:280px;
    flex:1;
    background:#f1f5f9;
    min-height:100vh;
}

/* TOPBAR */

.topbar{

    background:white;

    padding:22px 32px;

    display:flex;
    justify-content:space-between;
    align-items:center;

    border-bottom:1px solid var(--border);

    position:sticky;
    top:0;

    z-index:100;
}

.topbar-title{

    font-size:28px;
    font-weight:800;

    color:#0f172a;
}

.topbar-actions{
    display:flex;
    align-items:center;
    gap:14px;
}

.nav-btn,
.theme-btn{

    border:none;

    background:#eef2ff;

    color:var(--primary);

    padding:12px 18px;

    border-radius:14px;

    cursor:pointer;

    text-decoration:none;

    font-size:13px;
    font-weight:600;
}

.nav-btn:hover,
.theme-btn:hover{

    background:var(--primary);

    color:white;
}

/* USER CHIP */

.user-chip{

    background:white;

    border:1px solid var(--border);

    border-radius:18px;

    padding:8px 14px;

    display:flex;
    align-items:center;
    gap:12px;

    position:relative;

    cursor:pointer;
}

.user-avatar{

    width:42px;
    height:42px;

    border-radius:50%;

    background:
        linear-gradient(
            135deg,
            var(--primary),
            var(--primary2)
        );

    display:flex;
    align-items:center;
    justify-content:center;

    color:white;

    font-weight:700;
}

.user-name{
    font-size:14px;
    font-weight:600;
}

.user-role{
    font-size:11px;
    color:var(--muted);
}

/* ⚠️ FIX: top: 100% attaches the dropdown directly below the chip, no hover gap */

.user-dropdown{

    display:none;

    position:absolute;

    top:100%;            /* <--- Changed from 70px to 100% */
    right:0;

    width:180px;

    background:white;

    border-radius:16px;

    overflow:hidden;

    box-shadow:
        0 15px 40px
        rgba(0,0,0,.12);
}

.user-chip:hover .user-dropdown{
    display:block;
}

.user-dropdown a{

    display:block;

    padding:14px 18px;

    text-decoration:none;

    color:#111827;
}

.user-dropdown a:hover{
    background:#f8fafc;
}

.logout-link{
    color:var(--danger)!important;
}

/* CONTENT */

.content{
    padding:32px;
}

@media(max-width:1000px){

    .sidebar{
        width:90px;
        padding:20px 12px;
    }

    .logo-text,
    .nav-label,
    .nav-item span:last-child{
        display:none;
    }

    .main{
        margin-left:90px;
    }

    .nav-item{
        justify-content:center;
    }
}

@media(max-width:768px){

    .topbar{
        flex-direction:column;
        align-items:flex-start;
        gap:16px;
    }

    .content{
        padding:18px;
    }
}

</style>

<script>

(function(){

    const savedTheme =
            localStorage.getItem("tdms_theme")
            || "dark";

    document.documentElement
            .setAttribute("data-theme",savedTheme);

})();

function toggleTheme(){

    const html =
            document.documentElement;

    const current =
            html.getAttribute("data-theme");

    const next =
            current === "dark"
            ? "light"
            : "dark";

    html.setAttribute("data-theme",next);

    localStorage
        .setItem("tdms_theme",next);
}

</script>

</head>

<body>

<aside class="sidebar">

    <div class="logo-wrap">

        <div class="logo-icon">
            🚦
        </div>

        <div class="logo-text">

            <h1>
                Traffic
                <span>Department</span>
            </h1>

            <p>
                Management System
            </p>

        </div>

    </div>

    <nav>

        <div class="nav-section">

            <div class="nav-label">
                Main
            </div>

            <a href="<%= ctx %>/app/"
               class="nav-item <%= "dashboard".equals(activePage) ? "active" : "" %>">

                <span>🏠</span>
                <span>Dashboard</span>

            </a>

        </div>

    </nav>

</aside>

<div class="main">

<div class="topbar">

    <div class="topbar-title">
        <%= pageTitle %>
    </div>

    <div class="topbar-actions">

        <button class="theme-btn"
                onclick="toggleTheme()">

            Hello.

        </button>

        <div class="user-chip">

            <div class="user-avatar">
                <%= initials %>
            </div>

            <div>

                <div class="user-name">
                    <%= sessionName %>
                </div>

                <div class="user-role">
                    <%= roleBadge %>
                </div>

            </div>

            <div class="user-dropdown">

               
      <a href="<%= ctx %>/login?action=logout" class="nav-btn logout-btn">
             ↳ Sign Out
        </a>

            </div>

        </div>

    </div>

</div>

<div class="content">

<%-- ── AI Chatbot Widget ── --%><script>window.TD_CTX = '<%= ctx %>';</script>
<script src="<%= ctx %>/js/ai-chatbot-widget.js"></script>