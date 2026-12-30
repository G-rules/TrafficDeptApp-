<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%
    String ctx      = request.getContextPath();
    String error    = (String) request.getAttribute("error");
    String username = (String) request.getAttribute("username");
%>
<!DOCTYPE html>
<html lang="en">
<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Traffic Department | Reset Password</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700&display=swap" rel="stylesheet">
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.min.js"></script>

<style>

*{ margin:0; padding:0; box-sizing:border-box; }

:root{
    --primary:#2563eb;
    --primary-light:#3b82f6;
    --secondary:#0f172a;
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

.logo h1{ font-size:20px; font-weight:700; color:var(--secondary); }
.logo span{ color:var(--primary); }

.step-badge{
    display:inline-flex;
    align-items:center;
    gap:7px;
    background:#f0fdf4;
    color:var(--success);
    border-radius:20px;
    padding:6px 14px;
    font-size:13px;
    font-weight:600;
    margin-bottom:20px;
}

.card-header h2{ font-size:28px; color:var(--secondary); margin-bottom:10px; }
.card-header p{ color:var(--muted); font-size:15px; line-height:1.7; margin-bottom:32px; }

.alert{
    padding:14px 16px;
    border-radius:12px;
    margin-bottom:22px;
    display:flex;
    align-items:center;
    gap:10px;
    font-size:14px;
    background:#fef2f2;
    color:var(--danger);
    border:1px solid #fecaca;
}

.form-group{ margin-bottom:22px; }

label{
    display:block;
    margin-bottom:8px;
    font-size:14px;
    font-weight:600;
    color:var(--secondary);
}

.input-box{ position:relative; }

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
    padding:0 52px;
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

.toggle-password:hover{ color:var(--primary); }

/* password strength */
.strength-bar{
    margin-top:10px;
    height:5px;
    border-radius:10px;
    background:var(--border);
    overflow:hidden;
}

.strength-fill{
    height:100%;
    border-radius:10px;
    transition:.4s;
    width:0%;
}

.strength-label{
    font-size:12px;
    margin-top:6px;
    color:var(--muted);
}

/* mismatch hint */
.hint{
    font-size:12px;
    margin-top:6px;
    display:none;
}

.hint.error{ color:var(--danger); }
.hint.ok{ color:var(--success); }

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
    margin-top:28px;
    margin-bottom:24px;
}

.submit-btn:hover{ transform:translateY(-2px); opacity:.95; }
.submit-btn:disabled{ opacity:.5; cursor:not-allowed; transform:none; }

.back-link{
    text-align:center;
    color:var(--muted);
    font-size:14px;
}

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
        <i data-lucide="lock-open" style="width:14px;height:14px;"></i>
        Step 3 of 3
    </div>

    <div class="card-header">
        <h2>Reset Password</h2>
        <p>Choose a strong new password for your account.</p>
    </div>

    <% if (error != null && !error.isEmpty()) { %>
        <div class="alert">
            <i data-lucide="alert-circle"></i>
            <span><%= error %></span>
        </div>
    <% } %>

    <form method="post" action="<%= ctx %>/forgot-password/reset" id="resetForm">

        <input type="hidden" name="username" value="<%= username != null ? username : "" %>">

        <div class="form-group">
            <label>New Password</label>
            <div class="input-box">
                <i data-lucide="lock"></i>
                <input
                    type="password"
                    name="newPassword"
                    id="newPassword"
                    placeholder="Enter new password"
                    autocomplete="new-password"
                    required
                >
                <button type="button" class="toggle-password" id="toggleNew">
                    <i data-lucide="eye" id="eyeNew"></i>
                </button>
            </div>
            <div class="strength-bar">
                <div class="strength-fill" id="strengthFill"></div>
            </div>
            <div class="strength-label" id="strengthLabel">Enter a password</div>
        </div>

        <div class="form-group">
            <label>Confirm Password</label>
            <div class="input-box">
                <i data-lucide="lock"></i>
                <input
                    type="password"
                    name="confirmPassword"
                    id="confirmPassword"
                    placeholder="Confirm new password"
                    autocomplete="new-password"
                    required
                >
                <button type="button" class="toggle-password" id="toggleConfirm">
                    <i data-lucide="eye" id="eyeConfirm"></i>
                </button>
            </div>
            <div class="hint" id="matchHint"></div>
        </div>

        <button type="submit" class="submit-btn" id="submitBtn" disabled>
            <i data-lucide="check"></i>
            Reset Password
        </button>

    </form>

    <div class="back-link">
        <a href="<%= ctx %>/login">← Back to Login</a>
    </div>

</div>

<script>

lucide.createIcons();

// ---- toggle helpers ----

function toggleVis(inputId, iconId, btnId){
    const input = document.getElementById(inputId);
    const icon  = document.getElementById(iconId);
    let vis = false;
    document.getElementById(btnId).addEventListener('click', function(){
        vis = !vis;
        input.type = vis ? 'text' : 'password';
        icon.setAttribute('data-lucide', vis ? 'eye-off' : 'eye');
        lucide.createIcons();
    });
}

toggleVis('newPassword',     'eyeNew',     'toggleNew');
toggleVis('confirmPassword', 'eyeConfirm', 'toggleConfirm');

// ---- strength meter ----

const fill   = document.getElementById('strengthFill');
const label  = document.getElementById('strengthLabel');

function calcStrength(pw){
    let score = 0;
    if(pw.length >= 8)  score++;
    if(pw.length >= 12) score++;
    if(/[A-Z]/.test(pw)) score++;
    if(/[0-9]/.test(pw)) score++;
    if(/[^A-Za-z0-9]/.test(pw)) score++;
    return score;
}

const colors = ['#ef4444','#f97316','#eab308','#22c55e','#16a34a'];
const labels = ['Very Weak','Weak','Fair','Strong','Very Strong'];

document.getElementById('newPassword').addEventListener('input', validate);
document.getElementById('confirmPassword').addEventListener('input', validate);

function validate(){
    const pw  = document.getElementById('newPassword').value;
    const cpw = document.getElementById('confirmPassword').value;

    // strength
    if(pw.length === 0){
        fill.style.width = '0%';
        label.textContent = 'Enter a password';
    } else {
        const s = calcStrength(pw);
        fill.style.width = ((s / 5) * 100) + '%';
        fill.style.background = colors[s - 1] || colors[0];
        label.textContent = labels[s - 1] || labels[0];
        label.style.color = colors[s - 1] || colors[0];
    }

    // match hint
    const hint = document.getElementById('matchHint');
    const btn  = document.getElementById('submitBtn');

    if(cpw.length === 0){
        hint.style.display = 'none';
        btn.disabled = true;
    } else if(pw === cpw){
        hint.textContent = '✓ Passwords match';
        hint.className = 'hint ok';
        hint.style.display = 'block';
        btn.disabled = (pw.length < 6);
    } else {
        hint.textContent = '✗ Passwords do not match';
        hint.className = 'hint error';
        hint.style.display = 'block';
        btn.disabled = true;
    }
}

// ---- prevent submit if mismatch ----

document.getElementById('resetForm').addEventListener('submit', function(e){
    const pw  = document.getElementById('newPassword').value;
    const cpw = document.getElementById('confirmPassword').value;
    if(pw !== cpw){
        e.preventDefault();
    }
});

</script>

</body>
</html>
