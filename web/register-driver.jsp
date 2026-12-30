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

.input-box i.field-icon{
    position:absolute;
    left:14px;
    top:50%;
    transform:translateY(-50%);
    width:18px;
    height:18px;
    color:#9ca3af;
    pointer-events:none;
    transition: color .2s;
}

.input-box input,
.input-box select{
    width:100%;
    height:52px;

    border-radius:14px;
    border:1.5px solid #d1d5db;

    padding-left:48px;
    padding-right:42px;

    font-size:15px;
    font-family:inherit;

    transition: border-color .2s, box-shadow .2s;
    background:white;
}

.input-box input:focus,
.input-box select:focus{
    outline:none;
    border-color:#f59e0b;
    box-shadow:0 0 0 4px rgba(245,158,11,.15);
}

/* Validation states */

.form-group.is-valid .input-box input,
.form-group.is-valid .input-box select {
    border-color: #22c55e;
    background: #f0fdf4;
}

.form-group.is-valid .input-box i.field-icon {
    color: #22c55e;
}

.form-group.is-invalid .input-box input,
.form-group.is-invalid .input-box select {
    border-color: #ef4444;
    background: #fef2f2;
    box-shadow: 0 0 0 4px rgba(239,68,68,.10);
}

.form-group.is-invalid .input-box i.field-icon {
    color: #ef4444;
}

/* Status icon inside input (right side) */

.status-icon {
    position: absolute;
    right: 14px;
    top: 50%;
    transform: translateY(-50%);
    width: 18px;
    height: 18px;
    display: none;
    pointer-events: none;
}

.form-group.is-valid .status-icon {
    display: block;
    color: #22c55e;
}

.form-group.is-invalid .status-icon {
    display: block;
    color: #ef4444;
}

/* Inline field error message */

.field-error {
    font-size: 12px;
    font-weight: 600;
    color: #ef4444;
    display: none;
    align-items: center;
    gap: 5px;
    margin-top: 2px;
    animation: slideDown .18s ease;
}

.field-error::before {
    content: '⚠';
    font-size: 12px;
}

.form-group.is-invalid .field-error {
    display: flex;
}

.field-hint {
    font-size: 12px;
    color: #22c55e;
    font-weight: 600;
    display: none;
    align-items: center;
    gap: 5px;
    margin-top: 2px;
    animation: slideDown .18s ease;
}

.field-hint::before {
    content: '✓';
}

.form-group.is-valid .field-hint {
    display: flex;
}

@keyframes slideDown {
    from { opacity:0; transform: translateY(-4px); }
    to   { opacity:1; transform: translateY(0); }
}

/* Password strength bar */

.strength-bar-wrap {
    display: none;
    flex-direction: column;
    gap: 5px;
    margin-top: 4px;
}

.strength-bar-wrap.visible {
    display: flex;
}

.strength-bar-track {
    height: 5px;
    border-radius: 99px;
    background: #e5e7eb;
    overflow: hidden;
}

.strength-bar-fill {
    height: 100%;
    border-radius: 99px;
    width: 0%;
    transition: width .3s, background .3s;
}

.strength-label {
    font-size: 11px;
    font-weight: 700;
    letter-spacing: .05em;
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

.submit-btn:disabled {
    opacity: .5;
    cursor: not-allowed;
    transform: none;
    box-shadow: none;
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

        <form method="post" action="<%= ctx %>/register/driver" id="regForm" novalidate>

            <!-- PERSONAL -->

            <div class="section-title">
                Personal Information
            </div>

            <div class="form-grid">

                <!-- First Name -->
                <div class="form-group" id="grp-first_name">
                    <label for="first_name">First Name</label>
                    <div class="input-box">
                        <i data-lucide="user" class="field-icon"></i>
                        <input type="text" id="first_name" name="first_name"
                               placeholder="Enter first name" autocomplete="given-name" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-first_name">Please enter your first name.</span>
                    <span class="field-hint" id="ok-first_name">Looks good!</span>
                </div>

                <!-- Last Name -->
                <div class="form-group" id="grp-last_name">
                    <label for="last_name">Last Name</label>
                    <div class="input-box">
                        <i data-lucide="user" class="field-icon"></i>
                        <input type="text" id="last_name" name="last_name"
                               placeholder="Enter last name" autocomplete="family-name" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-last_name">Please enter your last name.</span>
                    <span class="field-hint" id="ok-last_name">Looks good!</span>
                </div>

                <!-- Date of Birth -->
                <div class="form-group" id="grp-date_of_birth">
                    <label for="date_of_birth">Date of Birth</label>
                    <div class="input-box">
                        <i data-lucide="calendar" class="field-icon"></i>
                        <input type="date" id="date_of_birth" name="date_of_birth" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-date_of_birth">Must be 18+ years old.</span>
                    <span class="field-hint" id="ok-date_of_birth">Age verified ✓</span>
                </div>

                <!-- Phone Number -->
                <div class="form-group" id="grp-phone_number">
                    <label for="phone_number">Phone Number</label>
                    <div class="input-box">
                        <i data-lucide="phone" class="field-icon"></i>
                        <input type="text" id="phone_number" name="phone_number"
                               placeholder="0821234567" autocomplete="tel" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-phone_number">Enter a valid 10-digit SA number (e.g. 0821234567).</span>
                    <span class="field-hint" id="ok-phone_number">Valid number!</span>
                </div>

                <!-- License Expiry -->
                <div class="form-group" id="grp-license_expiry">
                    <label for="license_expiry">License Expiry</label>
                    <div class="input-box">
                        <i data-lucide="calendar-clock" class="field-icon"></i>
                        <input type="date" id="license_expiry" name="license_expiry" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-license_expiry">Expiry date must be today or in the future.</span>
                    <span class="field-hint" id="ok-license_expiry">Expiry date valid.</span>
                </div>

                <!-- License Status -->
                <div class="form-group" id="grp-license_status">
                    <label for="license_status">License Status</label>
                    <div class="input-box">
                        <i data-lucide="badge-check" class="field-icon"></i>
                        <select id="license_status" name="license_status" required>
                            <option value="">Select Status</option>
                            <option value="ACTIVE">Active</option>
                            <option value="SUSPENDED">Suspended</option>
                            <option value="EXPIRED">Expired</option>
                        </select>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-license_status">Please select a license status.</span>
                    <span class="field-hint" id="ok-license_status">Status selected.</span>
                </div>

            </div>

            <!-- ACCOUNT -->

            <div class="section-title">
                Account Credentials
            </div>

            <div class="form-grid">

                <!-- Full Name -->
                <div class="form-group full" id="grp-full_name">
                    <label for="full_name">Full Display Name</label>
                    <div class="input-box">
                        <i data-lucide="id-card" class="field-icon"></i>
                        <input type="text" id="full_name" name="full_name"
                               placeholder="e.g. Thabo Nkosi" autocomplete="name" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-full_name">Please enter your full display name.</span>
                    <span class="field-hint" id="ok-full_name">Looks good!</span>
                </div>

                <!-- Username -->
                <div class="form-group full" id="grp-username">
                    <label for="username">Username</label>
                    <div class="input-box">
                        <i data-lucide="at-sign" class="field-icon"></i>
                        <input type="text" id="username" name="username"
                               placeholder="Choose a username" autocomplete="username" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-username">Username must be 3–20 characters, letters/numbers/underscores only.</span>
                    <span class="field-hint" id="ok-username">Username available!</span>
                </div>

                <!-- Password -->
                <div class="form-group" id="grp-password">
                    <label for="password">Password</label>
                    <div class="input-box">
                        <i data-lucide="lock" class="field-icon"></i>
                        <input type="password" id="password" name="password"
                               placeholder="Minimum 6 characters" autocomplete="new-password" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <!-- Strength bar -->
                    <div class="strength-bar-wrap" id="strength-wrap">
                        <div class="strength-bar-track">
                            <div class="strength-bar-fill" id="strength-fill"></div>
                        </div>
                        <span class="strength-label" id="strength-label"></span>
                    </div>
                    <span class="field-error" id="err-password">Password must be at least 6 characters.</span>
                    <span class="field-hint" id="ok-password">Strong password!</span>
                </div>

                <!-- Confirm Password -->
                <div class="form-group" id="grp-confirm_password">
                    <label for="confirm_password">Confirm Password</label>
                    <div class="input-box">
                        <i data-lucide="lock" class="field-icon"></i>
                        <input type="password" id="confirm_password" name="confirm_password"
                               placeholder="Repeat password" autocomplete="new-password" required>
                        <svg class="status-icon" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.5"><polyline points="20 6 9 17 4 12"/></svg>
                    </div>
                    <span class="field-error" id="err-confirm_password">Passwords do not match.</span>
                    <span class="field-hint" id="ok-confirm_password">Passwords match!</span>
                </div>

            </div>

            <input type="hidden" name="role" value="DRIVER">

            <button type="submit" class="submit-btn" id="submitBtn">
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

<!-- ===================== REAL-TIME VALIDATION ===================== -->
<script>
(function () {

    /* ── helpers ── */
    function grp(name)   { return document.getElementById('grp-' + name); }
    function err(name)   { return document.getElementById('err-' + name); }
    function ok(name)    { return document.getElementById('ok-'  + name); }

    function setValid(name, hint) {
        var g = grp(name);
        g.classList.remove('is-invalid');
        g.classList.add('is-valid');
        if (hint) ok(name).textContent = '✓ ' + hint;
    }

    function setInvalid(name, msg) {
        var g = grp(name);
        g.classList.remove('is-valid');
        g.classList.add('is-invalid');
        if (msg) err(name).textContent = '⚠ ' + msg;
    }

    function clearState(name) {
        var g = grp(name);
        g.classList.remove('is-valid', 'is-invalid');
    }

    /* ── age check ── */
    function isAtLeast18(dateStr) {
        if (!dateStr) return false;
        var dob   = new Date(dateStr);
        var today = new Date();
        var age18 = new Date(dob.getFullYear() + 18, dob.getMonth(), dob.getDate());
        return today >= age18;
    }

    /* ── phone (SA 10-digit) ── */
    function validPhone(v) {
        return /^0[6-8][0-9]{8}$/.test(v.replace(/\s/g,''));
    }

    /* ── username ── */
    function validUsername(v) {
        return /^[a-zA-Z0-9_]{3,20}$/.test(v);
    }

    /* ── password strength ── */
    function passwordStrength(v) {
        var score = 0;
        if (v.length >= 6)  score++;
        if (v.length >= 10) score++;
        if (/[A-Z]/.test(v)) score++;
        if (/[0-9]/.test(v)) score++;
        if (/[^A-Za-z0-9]/.test(v)) score++;
        return score; // 0–5
    }

    /* ══════════════ VALIDATORS ══════════════ */

    function validateFirstName() {
        var v = document.getElementById('first_name').value.trim();
        if (!v)               setInvalid('first_name', 'First name is required.');
        else if (v.length < 2) setInvalid('first_name', 'Name must be at least 2 characters.');
        else                   setValid('first_name', 'Looks good!');
    }

    function validateLastName() {
        var v = document.getElementById('last_name').value.trim();
        if (!v)               setInvalid('last_name', 'Last name is required.');
        else if (v.length < 2) setInvalid('last_name', 'Name must be at least 2 characters.');
        else                   setValid('last_name', 'Looks good!');
    }

    function validateDOB() {
        var v = document.getElementById('date_of_birth').value;
        if (!v) {
            setInvalid('date_of_birth', 'Date of birth is required.');
        } else if (!isAtLeast18(v)) {
            setInvalid('date_of_birth', 'Must be 18+ years old.');
        } else {
            setValid('date_of_birth', 'Age verified ✓');
        }
    }

    function validatePhone() {
        var v = document.getElementById('phone_number').value.trim();
        if (!v) {
            setInvalid('phone_number', 'Phone number is required.');
        } else if (!validPhone(v)) {
            setInvalid('phone_number', 'Enter a valid 10-digit SA number (e.g. 0821234567).');
        } else {
            setValid('phone_number', 'Valid number!');
        }
    }

    function validateLicenseExpiry() {
        var v = document.getElementById('license_expiry').value;
        if (!v) {
            setInvalid('license_expiry', 'License expiry date is required.');
            return;
        }
        var expiry = new Date(v);
        var today  = new Date(); today.setHours(0,0,0,0);
        if (expiry < today) {
            setInvalid('license_expiry', 'Expiry date must be today or in the future.');
        } else {
            setValid('license_expiry', 'Expiry date valid.');
        }
    }

    function validateLicenseStatus() {
        var v = document.getElementById('license_status').value;
        if (!v) setInvalid('license_status', 'Please select a license status.');
        else    setValid('license_status', 'Status selected.');
    }

    function validateFullName() {
        var v = document.getElementById('full_name').value.trim();
        if (!v)               setInvalid('full_name', 'Full display name is required.');
        else if (v.length < 3) setInvalid('full_name', 'Must be at least 3 characters.');
        else                   setValid('full_name', 'Looks good!');
    }

    function validateUsername() {
        var v = document.getElementById('username').value.trim();
        if (!v) {
            setInvalid('username', 'Username is required.');
        } else if (!validUsername(v)) {
            setInvalid('username', '3–20 chars, letters / numbers / underscores only.');
        } else {
            setValid('username', 'Username available!');
        }
    }

    function validatePassword() {
        var v = document.getElementById('password').value;
        var wrap  = document.getElementById('strength-wrap');
        var fill  = document.getElementById('strength-fill');
        var label = document.getElementById('strength-label');

        if (v.length > 0) {
            wrap.classList.add('visible');
            var score = passwordStrength(v);
            var pct   = (score / 5) * 100;
            var colors = ['#ef4444','#f97316','#f59e0b','#84cc16','#22c55e'];
            var labels = ['Very Weak','Weak','Fair','Strong','Very Strong'];
            fill.style.width      = pct + '%';
            fill.style.background = colors[score - 1] || '#ef4444';
            label.textContent     = labels[score - 1] || 'Very Weak';
            label.style.color     = colors[score - 1] || '#ef4444';
        } else {
            wrap.classList.remove('visible');
        }

        if (!v) {
            setInvalid('password', 'Password is required.');
        } else if (v.length < 6) {
            setInvalid('password', 'Password must be at least 6 characters.');
        } else {
            setValid('password', 'Strong password!');
        }

        /* re-validate confirm if already touched */
        var confirm = document.getElementById('confirm_password');
        if (confirm.value) validateConfirmPassword();
    }

    function validateConfirmPassword() {
        var pw  = document.getElementById('password').value;
        var cpw = document.getElementById('confirm_password').value;
        if (!cpw) {
            setInvalid('confirm_password', 'Please confirm your password.');
        } else if (pw !== cpw) {
            setInvalid('confirm_password', 'Passwords do not match.');
        } else {
            setValid('confirm_password', 'Passwords match!');
        }
    }

    /* ══════════════ EVENT BINDINGS ══════════════ */

    function bind(id, fn, events) {
        var el = document.getElementById(id);
        if (!el) return;
        (events || ['blur','input']).forEach(function(evt) {
            el.addEventListener(evt, fn);
        });
    }

    /* Text fields: validate on blur (leave) AND on input (as typing) */
    bind('first_name',        validateFirstName);
    bind('last_name',         validateLastName);
    bind('phone_number',      validatePhone);
    bind('full_name',         validateFullName);
    bind('username',          validateUsername);

    /* Date / select: validate immediately on change */
    bind('date_of_birth',     validateDOB,            ['change','blur']);
    bind('license_expiry',    validateLicenseExpiry,  ['change','blur']);
    bind('license_status',    validateLicenseStatus,  ['change','blur']);

    /* Password: show strength bar on every keystroke */
    bind('password',          validatePassword,       ['input','blur']);
    bind('confirm_password',  validateConfirmPassword,['input','blur']);

    /* ══════════════ SUBMIT GUARD ══════════════ */

    document.getElementById('regForm').addEventListener('submit', function(e) {
        /* Run all validators to surface any untouched fields */
        validateFirstName();
        validateLastName();
        validateDOB();
        validatePhone();
        validateLicenseExpiry();
        validateLicenseStatus();
        validateFullName();
        validateUsername();
        validatePassword();
        validateConfirmPassword();

        /* Block submission if any field is still invalid */
        if (document.querySelector('.form-group.is-invalid')) {
            e.preventDefault();
            /* Scroll to the first invalid field */
            var first = document.querySelector('.form-group.is-invalid input, .form-group.is-invalid select');
            if (first) first.scrollIntoView({ behavior: 'smooth', block: 'center' });
        }
    });

})();
</script>


<script>
document.addEventListener("DOMContentLoaded", function() {
    const expiryField = document.getElementById("license_expiry");

    const today = new Date();
    const maxDate = new Date();
    maxDate.setFullYear(today.getFullYear() + 5);

    expiryField.min = today.toISOString().split("T")[0];
    expiryField.max = maxDate.toISOString().split("T")[0];

    expiryField.addEventListener("change", function() {
        if (this.value > this.max) {
            alert("License expiry date cannot be more than 5 years from today.");
            this.value = "";
        }
    });
});
</script>

</body>
</html>