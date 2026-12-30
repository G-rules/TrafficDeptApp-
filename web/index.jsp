<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8"/>
<meta name="viewport" content="width=device-width, initial-scale=1.0"/>
<title>Traffic Department Management System</title>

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
    --background:#f4f7fb;
    --white:#ffffff;
    --text:#1e293b;
    --muted:#64748b;
    --border:#e2e8f0;
    --success:#16a34a;
    --red:#ef4444;
    --amber:#f59e0b;
    --green:#22c55e;
}

body{
    font-family:'Poppins',sans-serif;
    background:var(--background);
    color:var(--text);
    overflow-x:hidden;
}

/* ===== BACKGROUND ===== */
/* 
    The hero section uses a rich layered background:
    1. A subtle aerial road/city photo from Unsplash (free, no attribution needed in UI)
    2. A blue-tinted gradient overlay for readability
    3. A fine dot-grid pattern for depth
    We use CSS background stacking — no external images required
    beyond the Unsplash URL below. Swap it with your own image if needed.
*/

.hero-bg{
    position:absolute;
    inset:0;
    background:
        /* dot grid overlay */
        radial-gradient(circle, rgba(37,99,235,0.12) 1px, transparent 1px),
        /* blue gradient vignette */
        linear-gradient(135deg,
            rgba(15,23,42,0.82) 0%,
            rgba(37,99,235,0.55) 50%,
            rgba(15,23,42,0.70) 100%),
        /* aerial city/road photo */
        url('https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=1600&auto=format&fit=crop&q=80') center/cover no-repeat;
    background-size: 28px 28px, 100% 100%, cover;
    z-index:0;
}

/* animated shimmer across the bg */
.hero-bg::after{
    content:'';
    position:absolute;
    inset:0;
    background:linear-gradient(
        120deg,
        transparent 0%,
        rgba(255,255,255,0.04) 40%,
        transparent 80%
    );
    animation:shimmer 8s linear infinite;
}

@keyframes shimmer{
    0%{transform:translateX(-100%);}
    100%{transform:translateX(100%);}
}

/* ===== NAVBAR ===== */

.navbar{
    width:100%;
    background:rgba(255,255,255,0.97);
    padding:18px 60px;
    display:flex;
    justify-content:space-between;
    align-items:center;
    box-shadow:0 2px 15px rgba(0,0,0,0.06);
    position:sticky;
    top:0;
    z-index:1000;
    backdrop-filter:blur(10px);
}

.logo{
    display:flex;
    align-items:center;
    gap:14px;
}

/* ===== ANIMATED TRAFFIC LIGHT LOGO ===== */

.logo-box{
    width:50px;
    height:50px;
    border-radius:12px;
    background:linear-gradient(135deg,#1e293b,#334155);
    display:flex;
    align-items:center;
    justify-content:center;
    position:relative;
    overflow:hidden;
    box-shadow:0 4px 12px rgba(0,0,0,0.25);
}

/* The traffic light SVG housing */
.tl-housing{
    width:26px;
    height:40px;
    background:#111827;
    border-radius:5px;
    display:flex;
    flex-direction:column;
    align-items:center;
    justify-content:space-evenly;
    padding:3px 0;
    position:relative;
    box-shadow:inset 0 0 0 1px rgba(255,255,255,0.1);
}

.tl-light{
    width:10px;
    height:10px;
    border-radius:50%;
    transition:box-shadow 0.3s;
}

.tl-red{
    background:#7f1d1d;
    animation:tlRed 6s infinite;
}

.tl-amber{
    background:#78350f;
    animation:tlAmber 6s infinite;
}

.tl-green{
    background:#14532d;
    animation:tlGreen 6s infinite;
}

/* 6s cycle: red 2s → amber 1s → green 2s → amber 1s → repeat */
@keyframes tlRed{
    0%,33%   { background:var(--red);   box-shadow:0 0 8px 3px rgba(239,68,68,0.8); }
    34%,100% { background:#7f1d1d;       box-shadow:none; }
}

@keyframes tlAmber{
    0%,33%   { background:#78350f;       box-shadow:none; }
    34%,49%  { background:var(--amber);  box-shadow:0 0 8px 3px rgba(245,158,11,0.8); }
    50%,82%  { background:#78350f;       box-shadow:none; }
    83%,100% { background:var(--amber);  box-shadow:0 0 8px 3px rgba(245,158,11,0.8); }
}

@keyframes tlGreen{
    0%,49%   { background:#14532d;       box-shadow:none; }
    50%,82%  { background:var(--green);  box-shadow:0 0 8px 3px rgba(34,197,94,0.8); }
    83%,100% { background:#14532d;       box-shadow:none; }
}

.logo h2{
    font-size:22px;
    color:var(--secondary);
}

.logo span{
    color:var(--primary);
}

.nav-links{
    display:flex;
    align-items:center;
    gap:30px;
}

.nav-links a{
    text-decoration:none;
    color:var(--muted);
    font-weight:500;
    transition:.3s;
}

.nav-links a:hover{
    color:var(--primary);
}

.login-btn{
    background:var(--primary);
    color:white !important;
    padding:12px 24px;
    border-radius:10px;
    transition:.3s;
}

.login-btn:hover{
    background:var(--primary-light);
    transform:translateY(-2px);
}

/* ===== HERO SECTION ===== */

.hero{
    min-height:88vh;
    display:flex;
    align-items:center;
    justify-content:space-between;
    padding:70px 80px;
    gap:60px;
    position:relative;
    overflow:hidden;
}

/* all hero text sits above the bg */
.hero-left,
.hero-right{
    position:relative;
    z-index:1;
}

.hero-left{
    flex:1;
}

.hero-badge{
    display:inline-block;
    background:rgba(219,234,254,0.20);
    color:#bfdbfe;
    border:1px solid rgba(191,219,254,0.35);
    padding:10px 18px;
    border-radius:30px;
    font-size:14px;
    font-weight:600;
    margin-bottom:25px;
    backdrop-filter:blur(6px);
}

.hero-title{
    font-size:68px;
    line-height:1.1;
    color:#ffffff;
    margin-bottom:25px;
    font-weight:700;
    text-shadow:0 2px 20px rgba(0,0,0,0.3);
}

.hero-title span{
    color:#93c5fd;
}

.hero-text{
    color:#cbd5e1;
    font-size:18px;
    line-height:1.8;
    margin-bottom:35px;
    max-width:650px;
    text-shadow:0 1px 6px rgba(0,0,0,0.4);
}

.hero-buttons{
    display:flex;
    gap:18px;
    flex-wrap:wrap;
}

.primary-btn{
    background:var(--primary);
    color:white;
    padding:15px 30px;
    border-radius:12px;
    text-decoration:none;
    font-weight:600;
    transition:.3s;
    box-shadow:0 8px 24px rgba(37,99,235,0.45);
}

.primary-btn:hover{
    background:var(--primary-light);
    transform:translateY(-3px);
    box-shadow:0 12px 32px rgba(37,99,235,0.55);
}

.secondary-btn{
    background:rgba(255,255,255,0.12);
    border:1px solid rgba(255,255,255,0.30);
    color:#ffffff;
    padding:15px 30px;
    border-radius:12px;
    text-decoration:none;
    font-weight:600;
    transition:.3s;
    backdrop-filter:blur(6px);
}

.secondary-btn:hover{
    background:rgba(255,255,255,0.20);
    border-color:rgba(255,255,255,0.55);
}

/* ===== HERO RIGHT ===== */

.hero-right{
    flex:1;
    display:flex;
    justify-content:center;
}

.dashboard-card{
    width:100%;
    max-width:520px;
    background:rgba(255,255,255,0.97);
    border-radius:28px;
    padding:30px;
    box-shadow:0 24px 60px rgba(0,0,0,0.25);
    backdrop-filter:blur(12px);
}

.dashboard-header{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:25px;
}

.dashboard-header h3{
    font-size:24px;
}

.live{
    background:#dcfce7;
    color:var(--success);
    padding:8px 14px;
    border-radius:20px;
    font-size:13px;
    font-weight:600;
}

.live::before{
    display:inline-block;
    content:'●';
    margin-right:5px;
    animation:pulse 1.4s ease-in-out infinite;
}

@keyframes pulse{
    0%,100%{opacity:1;}
    50%{opacity:0.3;}
}

.stat-grid{
    display:grid;
    grid-template-columns:repeat(2,1fr);
    gap:18px;
    margin-bottom:25px;
}

.stat-box{
    background:#f8fafc;
    border:1px solid var(--border);
    border-radius:18px;
    padding:22px;
}

.stat-box h4{
    color:var(--muted);
    margin-bottom:10px;
    font-size:14px;
}

.stat-box p{
    font-size:32px;
    font-weight:700;
    color:var(--secondary);
}

.quick-actions{
    margin-top:10px;
}

.quick-actions h4{
    margin-bottom:16px;
}

.action-list{
    display:flex;
    flex-direction:column;
    gap:14px;
}

.action-item{
    display:flex;
    justify-content:space-between;
    align-items:center;
    padding:16px 18px;
    border-radius:14px;
    background:#f8fafc;
    border:1px solid var(--border);
}

.action-item span{
    font-weight:500;
}

.action-item button{
    border:none;
    background:var(--primary);
    color:white;
    padding:8px 16px;
    border-radius:8px;
    cursor:pointer;
    transition:.2s;
}

.action-item button:hover{
    background:var(--primary-light);
    transform:translateY(-1px);
}

/* ===== FEATURES ===== */

.features{
    padding:80px 60px;
    background:var(--background);
}

.section-title{
    text-align:center;
    margin-bottom:50px;
}

.section-title h2{
    font-size:42px;
    margin-bottom:14px;
    color:var(--secondary);
}

.section-title p{
    color:var(--muted);
    font-size:17px;
}

.feature-grid{
    display:grid;
    grid-template-columns:repeat(auto-fit,minmax(240px,1fr));
    gap:25px;
}

.feature-card{
    background:white;
    border-radius:22px;
    padding:35px 28px;
    box-shadow:0 10px 30px rgba(0,0,0,0.05);
    transition:.3s;
    border:1px solid transparent;
}

.feature-card:hover{
    transform:translateY(-8px);
    border-color:#bfdbfe;
}

.feature-icon{
    width:70px;
    height:70px;
    border-radius:18px;
    background:#dbeafe;
    display:flex;
    align-items:center;
    justify-content:center;
    font-size:30px;
    margin-bottom:22px;
}

.feature-card h3{
    margin-bottom:12px;
    color:var(--secondary);
}

.feature-card p{
    color:var(--muted);
    line-height:1.7;
}

/* ===== FOOTER ===== */

footer{
    background:var(--secondary);
    color:#cbd5e1;
    text-align:center;
    padding:30px;
    margin-top:0;
}

/* ===== FLOATING TRAFFIC LIGHT HERO ICON ===== */

/* A larger decorative traffic light that floats bottom-left of the hero */
.hero-tl-deco{
    position:absolute;
    bottom:-30px;
    left:40px;
    z-index:1;
    opacity:0.18;
    pointer-events:none;
}

.hero-tl-pole{
    width:8px;
    height:80px;
    background:#475569;
    margin:0 auto;
    border-radius:4px;
}

.hero-tl-head{
    width:50px;
    height:130px;
    background:#1e293b;
    border-radius:12px;
    margin:0 auto;
    display:flex;
    flex-direction:column;
    align-items:center;
    justify-content:space-evenly;
    padding:10px 0;
    box-shadow:0 0 0 3px #334155;
}

.hero-tl-light{
    width:28px;
    height:28px;
    border-radius:50%;
}

.hero-tl-r{ background:var(--red);   animation:tlRed 6s infinite; }
.hero-tl-a{ background:var(--amber); animation:tlAmber 6s infinite; }
.hero-tl-g{ background:var(--green); animation:tlGreen 6s infinite; }

/* ===== RESPONSIVE ===== */

@media(max-width:1100px){

    .hero{
        flex-direction:column;
        padding:60px 30px;
    }

    .hero-title{
        font-size:52px;
    }

    .navbar{
        padding:18px 25px;
    }
}

@media(max-width:768px){

    .nav-links{
        display:none;
    }

    .hero-title{
        font-size:42px;
    }

    .features{
        padding:60px 25px;
    }

    .hero{
        padding:40px 20px;
    }

    .hero-tl-deco{
        display:none;
    }
}

</style>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">

<style>
.footer-section{
    margin-top:60px;
    background:linear-gradient(135deg,#0f172a,#1e293b);
    color:white;
    border-radius:30px 30px 0 0;
    padding:50px 30px 30px;
    text-align:center;
    box-shadow:0 -10px 30px rgba(0,0,0,.15);
}
.footer-title{font-size:28px;font-weight:800;margin-bottom:10px;}
.footer-sub{color:#cbd5e1;margin-bottom:30px;}
.social-icons{display:flex;justify-content:center;gap:20px;flex-wrap:wrap;margin-bottom:35px;}
.social-btn{
    width:65px;height:65px;border-radius:50%;
    display:flex;align-items:center;justify-content:center;
    font-size:28px;color:white;text-decoration:none;
    transition:.35s;box-shadow:0 10px 25px rgba(0,0,0,.2);
}
.social-btn:hover{
    transform:translateY(-8px) scale(1.08);
    box-shadow:0 15px 35px rgba(0,0,0,.3);
}
.instagram{background:linear-gradient(135deg,#f58529,#dd2a7b,#8134af,#515bd4);}
.youtube{background:#ff0000;}
.facebook{background:#1877f2;}
.footer-info{
    display:grid;
    grid-template-columns:repeat(auto-fit,minmax(250px,1fr));
    gap:20px;margin-top:30px;text-align:left;
}
.footer-card{
    background:rgba(255,255,255,.08);
    padding:20px;border-radius:18px;
}
.footer-card h4{margin-bottom:10px;color:#93c5fd;}
.footer-bottom{
    margin-top:35px;padding-top:20px;
    border-top:1px solid rgba(255,255,255,.15);
    color:#94a3b8;font-size:14px;
}
</style>


<style>
/* ===== ADVANCED ANIMATIONS ===== */

@keyframes fadeInUp{
    from{opacity:0;transform:translateY(40px);}
    to{opacity:1;transform:translateY(0);}
}

@keyframes floating{
    0%{transform:translateY(0px);}
    50%{transform:translateY(-10px);}
    100%{transform:translateY(0px);}
}

@keyframes glowPulse{
    0%{box-shadow:0 0 0 rgba(37,99,235,0);}
    50%{box-shadow:0 0 35px rgba(37,99,235,.35);}
    100%{box-shadow:0 0 0 rgba(37,99,235,0);}
}

.footer-section{
    animation:fadeInUp 1s ease;
}

.footer-title{
    animation:floating 4s ease-in-out infinite;
}

.social-btn{
    animation:floating 3s ease-in-out infinite;
}

.social-btn:nth-child(2){
    animation-delay:.5s;
}

.social-btn:nth-child(3){
    animation-delay:1s;
}

.footer-card{
    transition:all .4s ease;
}

.footer-card:hover{
    transform:translateY(-12px) scale(1.03);
    animation:glowPulse 2s infinite;
}

.social-btn:hover{
    rotate:8deg;
}

body::after{
    content:'';
    position:fixed;
    width:300px;
    height:300px;
    background:rgba(96,165,250,.15);
    border-radius:50%;
    filter:blur(120px);
    top:10%;
    right:-100px;
    pointer-events:none;
    animation:floating 8s ease-in-out infinite;
}
</style>

</head>

<body>

<!-- ===== NAVBAR ===== -->

<nav class="navbar">

    <div class="logo">

        <!-- DYNAMIC ANIMATED TRAFFIC LIGHT ICON -->
        <div class="logo-box">
            <div class="tl-housing">
                <div class="tl-light tl-red"></div>
                <div class="tl-light tl-amber"></div>
                <div class="tl-light tl-green"></div>
            </div>
        </div>

        <h2>
            Traffic <span>Department</span>
        </h2>
    </div>

    <div class="nav-links">
        <a href="#"></a>
        <a href="#"></a>
        <a href="#"></a>
        <a href="#"></a>
        <a href="#"></a>

        <a href="<%= ctx %>/login" class="login-btn">
            Sign In
        </a>
    </div>

</nav>

<!-- ===== HERO ===== -->

<section class="hero">

    <!-- LAYERED BACKGROUND -->
    <div class="hero-bg"></div>

    <!-- DECORATIVE LARGE TRAFFIC LIGHT (bottom-left) -->
    <div class="hero-tl-deco">
        <div class="hero-tl-head">
            <div class="hero-tl-light hero-tl-r"></div>
            <div class="hero-tl-light hero-tl-a"></div>
            <div class="hero-tl-light hero-tl-g"></div>
        </div>
        <div class="hero-tl-pole"></div>
    </div>

    <div class="hero-left">

        <div class="hero-badge">
            Smart Traffic Management Platform
        </div>

        <h1 class="hero-title">
            Modern Traffic <br/>
            Management <span>Made Simple.</span>
        </h1>

        <p class="hero-text">
            Manage drivers, vehicles, traffic violations, fines, and reports
            using a secure and intelligent traffic department management system
            designed for modern road administration.
        </p>

        <div class="hero-buttons">

            <a href="<%= ctx %>/login" class="primary-btn">
                Access System
            </a>

            <a href="#features" class="secondary-btn">
                Explore Features
            </a>

        </div>

    </div>

    <!-- RIGHT SIDE CARD -->

    <div class="hero-right">

        <div class="dashboard-card">

            <div class="dashboard-header">
                <h3>System Overview</h3>

                <div class="live">
                    System Online
                </div>
            </div>

            <div class="stat-grid">

                <div class="stat-box">
                    <h4>Registered Drivers</h4>
                    <p>...</p>
                </div>

                <div class="stat-box">
                    <h4>Vehicles</h4>
                    <p>...</p>
                </div>

                <div class="stat-box">
                    <h4>Violations</h4>
                    <p>...</p>
                </div>

                <div class="stat-box">
                    <h4>Reports</h4>
                    <p>...</p>
                </div>

            </div>

            <div class="quick-actions">

                <h4>Features</h4>

                <div class="action-list">

                    <div class="action-item">
                        <span>Register New Driver</span>
                      
                    </div>

                    <div class="action-item">
                        <span>Generate Report</span>
                        
                    </div>

                </div>

            </div>

        </div>

    </div>

</section>

<!-- ===== FEATURES ===== -->

<section class="features" id="features">

    <div class="section-title">

        <h2>System Features</h2>

        <p>
            Everything needed for efficient traffic department management
        </p>

    </div>

    <div class="feature-grid">

        <div class="feature-card">
            <div class="feature-icon">🪪</div>

            <h3>Driver Management</h3>

            <p>
                Register and manage all drivers with complete details
                and licence information.
            </p>
        </div>

        <div class="feature-card">
            <div class="feature-icon">🚘</div>

            <h3>Vehicle Tracking</h3>

            <p>
                Track vehicle ownership, registrations and plate details
                from one central system.
            </p>
        </div>

        <div class="feature-card">
            <div class="feature-icon">⚠️</div>

            <h3>Violation Records</h3>

            <p>
                Capture and manage traffic offences with accurate
                historical records.
            </p>
        </div>

        <div class="feature-card">
            <div class="feature-icon">📊</div>

            <h3>Reports & Analytics</h3>

            <p>
                Generate smart reports and insights for traffic
                administration and management.
            </p>
        </div>

    </div>

</section>

<!-- ===== FOOTER ===== -->

<footer>
    © 2026 Traffic Department Management System. All rights reserved.
</footer>


<footer class="footer-section">
    <div class="footer-title">🚦 Traffic Department</div>
    <div class="footer-sub">Stay connected and informed through our official channels</div>

    <div class="social-icons">
        <a href="https://www.instagram.com/dotransport/?hl=en" target="_blank" class="social-btn instagram">
            <i class="fab fa-instagram"></i>
        </a>

        <a href="https://youtube.com/@rtmctraffic?feature=shared" target="_blank" class="social-btn youtube">
            <i class="fab fa-youtube"></i>
        </a>

        <a href="https://www.facebook.com/rtmc.co.za/" target="_blank" class="social-btn facebook">
            <i class="fab fa-facebook-f"></i>
        </a>
    </div>

    <div class="footer-info">
        <div class="footer-card">
            <h4>📞 Call Centre</h4>
            <p>0861 400 800</p>
            <small>General support, crash reporting and fraud reporting.</small>
        </div>

        <div class="footer-card">
            <h4>🚗 NaTIS Support</h4>
            <p>0861 762 847</p>
            <small>Vehicle registration and licence support.</small>
        </div>

        <div class="footer-card">
            <h4>✉ Email Support</h4>
          <p><a href="mailto:onlinesupport@rtmc.co.za" style="color: inherit; text-decoration: none;">onlinesupport@rtmc.co.za</a></p>
            <small>Online services and technical assistance.</small>
        </div>
    </div>

    <div class="footer-bottom">
        © 2026 Traffic Department Portal | Road Safety Starts Here
    </div>
</footer>

</body>
</html>
