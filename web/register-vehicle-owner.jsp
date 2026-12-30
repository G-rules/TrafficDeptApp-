<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctx   = request.getContextPath();
    String error = (String) request.getAttribute("error");
    String msg   = request.getParameter("msg");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Traffic Dept — Vehicle Owner Registration</title>
    <link href="https://fonts.googleapis.com/css2?family=Bebas+Neue&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet"/>
    <script src="https://unpkg.com/lucide@latest/dist/umd/lucide.min.js"></script>
    <style>
        *, *::before, *::after { box-sizing:border-box; margin:0; padding:0; }
        :root { --bg:#0a0c10; --surface:#111318; --border:#1e2128; --accent:#22c55e; --accent2:#ef4444; --text:#e8eaf0; --muted:#6b7280; --green:#22c55e; }
        body { min-height:100vh; background:var(--bg); color:var(--text); font-family:'DM Sans',sans-serif; display:flex; align-items:center; justify-content:center; padding:2rem 1rem; }
        body::before { content:''; position:fixed; inset:0; background-image:linear-gradient(rgba(34,197,94,.04) 1px,transparent 1px),linear-gradient(90deg,rgba(34,197,94,.04) 1px,transparent 1px); background-size:60px 60px; pointer-events:none; z-index:0; }
        .orb { position:fixed; border-radius:50%; filter:blur(130px); pointer-events:none; z-index:0; }
        .orb-1 { width:500px; height:500px; background:#22c55e; opacity:.08; top:-200px; right:-100px; }
        .orb-2 { width:400px; height:400px; background:#3b82f6; opacity:.07; bottom:-100px; left:-80px; }
        .wrap { position:relative; z-index:1; width:100%; max-width:520px; animation:fadeUp .6s ease both; }
        @keyframes fadeUp { from{opacity:0;transform:translateY(24px);} to{opacity:1;transform:translateY(0);} }
        .logo { display:flex; align-items:center; gap:.7rem; font-family:'Bebas Neue',sans-serif; font-size:1.5rem; letter-spacing:.08em; margin-bottom:1.5rem; }
        .logo em { color:#f59e0b; font-style:normal; }
        .tl { display:flex; flex-direction:column; gap:3px; padding:5px; background:#1a1c22; border-radius:6px; border:1px solid var(--border); }
        .tl-dot { width:8px; height:8px; border-radius:50%; }
        .tl-r{background:#ef4444;box-shadow:0 0 6px #ef4444;}
        .tl-y{background:#f59e0b;box-shadow:0 0 6px #f59e0b;}
        .tl-g{background:#22c55e;box-shadow:0 0 6px #22c55e;}
        .card { background:var(--surface); border:1px solid var(--border); border-radius:18px; padding:2.5rem 2rem; box-shadow:0 12px 40px rgba(0,0,0,.35); }
        .card-header { margin-bottom:1.8rem; }
        .card-header h1 { font-family:'Bebas Neue',sans-serif; font-size:1.8rem; letter-spacing:.05em; margin-bottom:.3rem; }
        .card-header h1 em { color:var(--accent); font-style:normal; }
        .card-header p { color:var(--muted); font-size:.85rem; }
        .divider { height:1px; background:var(--border); margin:1.5rem 0; }
        .section-label { font-size:.7rem; letter-spacing:.18em; text-transform:uppercase; color:var(--muted); margin-bottom:1rem; font-weight:600; }
        .form-grid { display:grid; grid-template-columns:1fr 1fr; gap:1rem; }
        .form-grid .full { grid-column:1/-1; }
        .form-group { display:flex; flex-direction:column; gap:.4rem; }
        label { font-size:.75rem; font-weight:600; text-transform:uppercase; letter-spacing:.08em; color:var(--muted); }
        .input-wrap { position:relative; display:flex; align-items:center; }
        .input-wrap i[data-lucide] { position:absolute; left:12px; width:15px; height:15px; color:var(--muted); pointer-events:none; }
        input, select { width:100%; padding:10px 12px 10px 36px; border-radius:9px; border:1px solid var(--border); background:rgba(255,255,255,.03); color:var(--text); font-size:.9rem; font-family:'DM Sans',sans-serif; transition:border-color .2s,box-shadow .2s; }
        input:focus, select:focus { outline:none; border-color:var(--accent); box-shadow:0 0 0 3px rgba(34,197,94,.12); }
        select { padding-left:36px; }
        .alert { border-radius:9px; padding:10px 14px; font-size:.85rem; margin-bottom:1.2rem; display:flex; align-items:center; gap:.5rem; }
        .alert-error { background:rgba(239,68,68,.1); border:1px solid var(--accent2); color:var(--accent2); }
        .alert-success { background:rgba(34,197,94,.1); border:1px solid var(--green); color:var(--green); }
        .submit-btn { width:100%; padding:13px; border-radius:10px; background:var(--accent); color:#000; font-weight:700; font-size:1rem; border:none; cursor:pointer; display:flex; align-items:center; justify-content:center; gap:.5rem; transition:opacity .2s,transform .15s,box-shadow .2s; box-shadow:0 0 24px rgba(34,197,94,.25); margin-top:1.5rem; }
        .submit-btn:hover { opacity:.88; transform:translateY(-2px); box-shadow:0 0 36px rgba(34,197,94,.4); }
        .bottom-links { margin-top:1.2rem; display:flex; justify-content:space-between; font-size:.82rem; color:var(--muted); }
        .bottom-links a { color:#f59e0b; text-decoration:none; font-weight:500; }
        .bottom-links a:hover { text-decoration:underline; }
        .badge { display:inline-flex; align-items:center; gap:.3rem; background:rgba(34,197,94,.1); border:1px solid rgba(34,197,94,.25); color:var(--accent); font-size:.7rem; padding:.25rem .7rem; border-radius:20px; text-transform:uppercase; letter-spacing:.12em; margin-bottom:1.5rem; }
        .note { background:rgba(34,197,94,.06); border:1px solid rgba(34,197,94,.15); border-radius:9px; padding:10px 14px; font-size:.8rem; color:var(--muted); margin-bottom:1rem; }
        .note strong { color:var(--accent); }
    </style>
</head>
<body>
    <!-- ══ SYSTEM-WIDE NAV BAR ══ -->
    <div id="sys-nav" style="
        position:fixed; top:0; left:0; right:0; z-index:9999;
        display:flex; align-items:center; justify-content:space-between;
        padding:8px 20px;
        background:rgba(10,12,16,0.92);
        backdrop-filter:blur(12px);
        border-bottom:1px solid rgba(245,158,11,0.2);
        font-family:'DM Sans',Arial,sans-serif;
        font-size:13px;
        transition: background 0.3s, border-color 0.3s;
    ">
        <!-- Left: Back + Home -->
        <div style="display:flex;gap:8px;">
            <button onclick="history.back()" style="
                display:inline-flex; align-items:center; gap:5px;
                padding:6px 14px; border-radius:20px;
                border:1px solid rgba(245,158,11,0.35);
                background:rgba(245,158,11,0.08);
                color:#f59e0b; font-size:13px; font-weight:600;
                cursor:pointer; font-family:inherit;
                transition:all 0.2s;
            " onmouseover="this.style.background='rgba(245,158,11,0.2)'"
               onmouseout="this.style.background='rgba(245,158,11,0.08)'">
                &#8592; Back
            </button>
            <a href="<%= ctx %>/" style="
                display:inline-flex; align-items:center; gap:5px;
                padding:6px 14px; border-radius:20px;
                border:1px solid rgba(34,197,94,0.35);
                background:rgba(34,197,94,0.08);
                color:#22c55e; font-size:13px; font-weight:600;
                text-decoration:none; font-family:inherit;
                transition:all 0.2s;
            " onmouseover="this.style.background='rgba(34,197,94,0.2)'"
               onmouseout="this.style.background='rgba(34,197,94,0.08)'">
                &#8962; Home
            </a>
        </div>

        <!-- Right: Theme toggle -->
        <button id="sysThemeBtn" onclick="sysToggleTheme()" style="
            display:inline-flex; align-items:center; gap:6px;
            padding:6px 16px; border-radius:20px;
            border:1px solid rgba(255,255,255,0.15);
            background:rgba(255,255,255,0.06);
            color:#e2e8f0; font-size:12px; font-weight:600;
            cursor:pointer; font-family:inherit;
            transition:all 0.2s;
        " onmouseover="this.style.borderColor='rgba(245,158,11,0.5)';this.style.color='#f59e0b'"
           onmouseout="this.style.borderColor='rgba(255,255,255,0.15)';this.style.color='#e2e8f0'">
            &#9788; Light
        </button>
    </div>
    <!-- ══ END SYS NAV ══ -->

    <script>
    (function(){
        var THEMES = ['dark','light','yellow'];
        var KEY = 'tdms_theme';

        function applyTheme(t) {
            localStorage.setItem(KEY, t);
            var nav = document.getElementById('sys-nav');
            var btn = document.getElementById('sysThemeBtn');
            if (t === 'light') {
                document.body.style.background = '#e8eaed';
                document.body.style.color = '#111827';
                if(nav){ nav.style.background='rgba(232,234,237,0.95)'; nav.style.borderBottomColor='rgba(0,0,0,0.15)'; }
                if(btn){ btn.textContent='🌞 Yellow'; btn.style.color='#374151'; }
            } else if (t === 'yellow') {
                document.body.style.background = '#ffffff';
                document.body.style.color = '#14532d';
                if(nav){ nav.style.background='rgba(240,253,244,0.97)'; nav.style.borderBottomColor='rgba(22,163,74,0.4)'; }
                if(btn){ btn.innerHTML='&#9790; Dark'; btn.style.color='#15803d'; }
            } else {
                document.body.style.background = '';
                document.body.style.color = '';
                if(nav){ nav.style.background='rgba(10,12,16,0.92)'; nav.style.borderBottomColor='rgba(245,158,11,0.2)'; }
                if(btn){ btn.innerHTML='&#9788; Light'; btn.style.color='#e2e8f0'; }
            }
            // also update html data-theme for header.jsp based pages
            document.documentElement.setAttribute('data-theme', t);
        }

        window.sysToggleTheme = function() {
            var now = localStorage.getItem(KEY) || 'dark';
            var idx = THEMES.indexOf(now);
            applyTheme(THEMES[(idx+1) % THEMES.length]);
        };

        // Apply on load
        var saved = localStorage.getItem(KEY) || 'dark';
        applyTheme(saved);

        // Push body down so nav doesn't overlap content
        document.addEventListener('DOMContentLoaded', function(){
            var first = document.body.firstElementChild;
            if(first && !document.getElementById('sys-nav-spacer')){
                var sp = document.createElement('div');
                sp.id = 'sys-nav-spacer';
                sp.style.height = '48px';
                document.body.insertBefore(sp, first);
            }
        });
    })();
    </script>

    <div class="orb orb-1"></div>
    <div class="orb orb-2"></div>
    <div class="wrap">
        <div class="logo">
            <div class="tl"><div class="tl-dot tl-r"></div><div class="tl-dot tl-y"></div><div class="tl-dot tl-g"></div></div>
            Traffic <em>&nbsp;Dept</em>
        </div>
        <div class="card">
            <div class="card-header">
                <div class="badge">🚗 Vehicle Owner Account</div>
                <h1>Vehicle Owner <em>Registration</em></h1>
                <p>Create your vehicle owner account to manage your vehicles and associated records.</p>
            </div>

            <% if (error != null && !error.isEmpty()) { %>
            <div class="alert alert-error"><i data-lucide="alert-triangle"></i><%= error %></div>
            <% } %>
            <% if (msg != null && !msg.isEmpty()) { %>
            <div class="alert alert-success"><i data-lucide="check-circle"></i><%= msg %></div>
            <% } %>

            <div class="note">
                <strong>Note:</strong> As a vehicle owner, you will be registered as a driver in the system and can link vehicles to your profile after logging in.
            </div>

            <form method="post" action="<%= ctx %>/register/vehicle-owner">
                <div class="section-label">Personal Information</div>
                <div class="form-grid">
                    <div class="form-group">
                        <label>First Name</label>
                        <div class="input-wrap">
                            <i data-lucide="user"></i>
                            <input type="text" name="first_name" placeholder="e.g. Sipho" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Last Name</label>
                        <div class="input-wrap">
                            <i data-lucide="user"></i>
                            <input type="text" name="last_name" placeholder="e.g. Dlamini" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Date of Birth</label>
                        <div class="input-wrap">
                            <i data-lucide="calendar"></i>
                            <input type="date" name="date_of_birth" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Phone Number</label>
                        <div class="input-wrap">
                            <i data-lucide="phone"></i>
                            <input type="text" name="phone_number" placeholder="e.g. 0831234567" required>
                        </div>
                    </div>
                </div>

                <div class="divider"></div>
                <div class="section-label">Account Credentials</div>
                <div class="form-grid">
                    <div class="form-group full">
                        <label>Full Name (Display)</label>
                        <div class="input-wrap">
                            <i data-lucide="id-card"></i>
                            <input type="text" name="full_name" placeholder="e.g. Sipho Dlamini" required>
                        </div>
                    </div>
                    <div class="form-group full">
                        <label>Username</label>
                        <div class="input-wrap">
                            <i data-lucide="at-sign"></i>
                            <input type="text" name="username" placeholder="Choose a username" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Password</label>
                        <div class="input-wrap">
                            <i data-lucide="lock"></i>
                            <input type="password" name="password" placeholder="Min 6 characters" required>
                        </div>
                    </div>
                    <div class="form-group">
                        <label>Confirm Password</label>
                        <div class="input-wrap">
                            <i data-lucide="lock"></i>
                            <input type="password" name="confirm_password" placeholder="Repeat password" required>
                        </div>
                    </div>
                </div>

                <input type="hidden" name="role" value="VEHICLE_OWNER">
                <button type="submit" class="submit-btn">
                    <i data-lucide="car"></i> Create Vehicle Owner Account
                </button>
            </form>

            <div class="bottom-links">
                <a href="<%= ctx %>/register">&larr; Back to Register Options</a>
                <a href="<%= ctx %>/login">Already have an account?</a>
            </div>
        </div>
    </div>
    <script>lucide.createIcons();</script>
</body>
</html>
