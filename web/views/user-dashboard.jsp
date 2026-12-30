<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.traffic.dao.TrafficDAO, com.traffic.model.*, java.util.*, java.text.SimpleDateFormat" %>

<%!
    private static final long MILLIS_PER_DAY = 24L * 60 * 60 * 1000;

    /** Parse a yyyy-MM-dd string into a Date. Returns fallback on any error. */
    private Date parseDateSafe(String s, Date fallback) {
        if (s == null || s.trim().length() < 10) return fallback;
        try {
            return new SimpleDateFormat("yyyy-MM-dd").parse(s.trim().substring(0, 10));
        } catch (Exception e) {
            return fallback;
        }
    }

    /** Days between two dates (positive = future, negative = past). */
    private long daysBetween(Date from, Date to) {
        long diff = to.getTime() - from.getTime();
        return diff / MILLIS_PER_DAY;
    }
%>

<%
    String ctx      = request.getContextPath();
    String userName = (String) session.getAttribute("userName");
    String userRole = (String) session.getAttribute("userRole");
    String driverId = (String) session.getAttribute("driverId");

    if (userName == null) userName = "User";
    if (userRole == null) userRole = "";

    TrafficDAO dao = new TrafficDAO();

    List<Violation> violations = null;
    List<Fine>      fines      = null;
    Driver          driver     = null;

    String dbError = null;

    double totalOwed        = 0;
    int    unpaidCount      = 0;
    int    enforcementCount = 0;

    // Strip time component from today so day math is accurate
    Calendar cal = Calendar.getInstance();
    cal.set(Calendar.HOUR_OF_DAY, 0);
    cal.set(Calendar.MINUTE, 0);
    cal.set(Calendar.SECOND, 0);
    cal.set(Calendar.MILLISECOND, 0);
    Date today = cal.getTime();

    try {
        if (driverId != null && !driverId.isEmpty()) {
            violations = dao.getViolationsByDriver(driverId);
            fines      = dao.getFinesByDriver(driverId);
            driver     = dao.getDriverById(driverId);

            if (fines != null) {
                for (Fine f : fines) {
                    if ("PAID".equalsIgnoreCase(f.getPaymentStatus())) continue;

                   // due_date IS the discount deadline (set to violation_date + 32 days in TrafficDAO)
Date discountDeadline = parseDateSafe(f.getDueDate(), today);

                    boolean inWindow      = !today.after(discountDeadline);
                    boolean isEnforcement = !inWindow
                                           && "UNPAID".equalsIgnoreCase(f.getPaymentStatus());

                    double effectiveAmount = inWindow
                                            ? f.getAmount() * 0.50
                                            : f.getAmount();

                    totalOwed += effectiveAmount;
                    unpaidCount++;
                    if (isEnforcement) enforcementCount++;
                }
            }
        }
    } catch (Exception e) {
        dbError = e.getMessage();
    }

    int violationCount = violations != null ? violations.size() : 0;
    boolean isOwner = "VEHICLE_OWNER".equalsIgnoreCase(userRole);
%>

<!DOCTYPE html>
<html lang="en">
<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<%-- ── AI Chatbot context meta tags ── --%>
<meta name="td-role"      content="<%= userRole %>">
<meta name="td-user"      content="<%= userName %>">
<meta name="td-driver-id" content="<%= driverId != null ? driverId : "" %>">
<title>Driver Dashboard</title>

<link href="https://fonts.googleapis.com/css2?family=Poppins:wght@300;400;500;600;700;800&display=swap" rel="stylesheet"/>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css"/>
<script src="https://unpkg.com/lucide@latest/dist/umd/lucide.min.js"></script>

<style>

/* ── SOCIAL ICONS ───────────────────────────────── */
.social-bar {
    display: flex;
    justify-content: center;
    align-items: center;
    gap: 18px;
    padding: 28px 0 10px;
    animation: fadeUp 1s ease both;
}

.social-bar p {
    font-size: 12px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: .1em;
    color: #94a3b8;
    margin-right: 6px;
}

@keyframes socialPop {
    0%   { transform: scale(0) rotate(-30deg); opacity: 0; }
    70%  { transform: scale(1.15) rotate(5deg); opacity: 1; }
    100% { transform: scale(1) rotate(0deg); }
}

@keyframes floatBob {
    0%, 100% { transform: translateY(0); }
    50%       { transform: translateY(-6px); }
}

@keyframes ripple {
    0%   { box-shadow: 0 0 0 0 rgba(255,255,255,.45); }
    100% { box-shadow: 0 0 0 14px rgba(255,255,255,0); }
}

.social-btn {
    display: inline-flex;
    align-items: center;
    justify-content: center;
    width: 52px;
    height: 52px;
    border-radius: 16px;
    font-size: 22px;
    color: white;
    text-decoration: none;
    position: relative;
    transition: transform .3s cubic-bezier(.34,1.56,.64,1), box-shadow .3s;
    animation: socialPop .6s cubic-bezier(.34,1.56,.64,1) both;
}

.social-btn:nth-child(2) { animation-delay: .1s; }
.social-btn:nth-child(3) { animation-delay: .2s; }
.social-btn:nth-child(4) { animation-delay: .3s; }

.social-btn:hover {
    transform: translateY(-6px) scale(1.12);
    animation: floatBob 1.6s ease-in-out infinite;
}

.social-btn:active {
    transform: scale(.94);
}

/* Ripple on hover */
.social-btn::after {
    content: '';
    position: absolute;
    inset: 0;
    border-radius: inherit;
    pointer-events: none;
}
.social-btn:hover::after {
    animation: ripple .7s ease-out forwards;
}

/* Brand colours */
.social-btn.instagram {
    background: linear-gradient(135deg, #f09433 0%, #e6683c 25%, #dc2743 50%, #cc2366 75%, #bc1888 100%);
    box-shadow: 0 6px 20px rgba(220,39,67,.38);
}
.social-btn.youtube {
    background: #ff0000;
    box-shadow: 0 6px 20px rgba(255,0,0,.35);
}
.social-btn.facebook {
    background: #1877f2;
    box-shadow: 0 6px 20px rgba(24,119,242,.35);
}

.social-btn.instagram:hover { box-shadow: 0 10px 30px rgba(220,39,67,.55); }
.social-btn.youtube:hover   { box-shadow: 0 10px 30px rgba(255,0,0,.5); }
.social-btn.facebook:hover  { box-shadow: 0 10px 30px rgba(24,119,242,.5); }

/* Tooltip */
.social-btn .tooltip {
    position: absolute;
    bottom: calc(100% + 10px);
    left: 50%;
    transform: translateX(-50%) scale(.85);
    background: #0f172a;
    color: white;
    font-size: 11px;
    font-weight: 700;
    padding: 5px 10px;
    border-radius: 8px;
    white-space: nowrap;
    pointer-events: none;
    opacity: 0;
    transition: opacity .2s, transform .2s;
}
.social-btn .tooltip::after {
    content: '';
    position: absolute;
    top: 100%; left: 50%;
    transform: translateX(-50%);
    border: 5px solid transparent;
    border-top-color: #0f172a;
}
.social-btn:hover .tooltip {
    opacity: 1;
    transform: translateX(-50%) scale(1);
}

/* ── RESET ─────────────────────────────────────── */
*, *::before, *::after {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
}

/* ── BASE ───────────────────────────────────────── */
body {
    font-family: 'Poppins', sans-serif;
    background: #f1f5f9;
    color: #0f172a;
    min-height: 100vh;
}

/* ── BACKGROUND ─────────────────────────────────── */
body::before {
    content: '';
    position: fixed;
    inset: 0;
    background:
        linear-gradient(rgba(255,255,255,.92), rgba(255,255,255,.92)),
        url('https://images.unsplash.com/photo-1502877338535-766e1452684a?q=80&w=1600&auto=format&fit=crop');
    background-size: cover;
    background-position: center;
    z-index: -2;
}

.glow {
    position: fixed;
    border-radius: 50%;
    filter: blur(120px);
    z-index: -1;
    opacity: .16;
    pointer-events: none;
}
.glow1 { width: 420px; height: 420px; background: #60a5fa; top: -120px; right: -100px; }
.glow2 { width: 350px; height: 350px; background: #c084fc; bottom: -100px; left: -80px; }

/* ── ANIMATIONS ─────────────────────────────────── */
@keyframes fadeUp {
    from { opacity: 0; transform: translateY(22px); }
    to   { opacity: 1; transform: translateY(0); }
}
@keyframes pulseGlow {
    0%,100% { box-shadow: 0 0 0 rgba(37,99,235,0); }
    50%      { box-shadow: 0 0 40px rgba(37,99,235,.16); }
}

/* ── LAYOUT ─────────────────────────────────────── */
.dashboard {
    max-width: 1280px;
    margin: auto;
    padding: 24px;
}

/* ── TOPBAR ─────────────────────────────────────── */
.topbar {
    background: rgba(255,255,255,.96);
    border: 1px solid rgba(255,255,255,.7);
    backdrop-filter: blur(14px);
    border-radius: 24px;
    padding: 16px 24px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 16px;
    margin-bottom: 24px;
    box-shadow: 0 4px 24px rgba(15,23,42,.07);
    animation: fadeUp .5s ease both;
}

.brand {
    display: flex;
    align-items: center;
    gap: 14px;
}

.brand-icon {
    width: 52px;
    height: 52px;
    border-radius: 16px;
    background: linear-gradient(135deg, #2563eb, #7c3aed);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 24px;
    color: white;
    flex-shrink: 0;
}

.brand h2 {
    font-size: 20px;
    font-weight: 800;
    line-height: 1.2;
}

.brand p {
    color: #64748b;
    font-size: 12px;
    font-weight: 500;
}

.top-right {
    display: flex;
    align-items: center;
    gap: 10px;
    flex-wrap: wrap;
}

.clock {
    background: #eff6ff;
    color: #2563eb;
    padding: 8px 16px;
    border-radius: 999px;
    font-size: 13px;
    font-weight: 700;
    letter-spacing: .04em;
}

.role {
    background: #fef3c7;
    color: #92400e;
    padding: 8px 14px;
    border-radius: 999px;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: .06em;
}

.logout-btn {
    text-decoration: none;
    background: #dc2626;
    color: white;
    padding: 10px 18px;
    border-radius: 12px;
    font-size: 13px;
    font-weight: 700;
    transition: transform .2s, box-shadow .2s;
}
.logout-btn:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 18px rgba(220,38,38,.35);
}

/* ── HERO ───────────────────────────────────────── */
.hero {
    border-radius: 28px;
    overflow: hidden;
    position: relative;
    margin-bottom: 24px;
    background:
        linear-gradient(rgba(15,23,42,.72), rgba(15,23,42,.72)),
        url('https://images.unsplash.com/photo-1449824913935-59a10b8d2000?q=80&w=1600&auto=format&fit=crop');
    background-size: cover;
    background-position: center;
    animation: fadeUp .6s ease both, pulseGlow 6s infinite;
}

.hero-inner {
    padding: 48px 52px;
    display: flex;
    align-items: flex-end;
    justify-content: space-between;
    gap: 24px;
    flex-wrap: wrap;
}

.hero-left { flex: 1; min-width: 260px; }

.hero-sub {
    letter-spacing: .18em;
    text-transform: uppercase;
    font-size: 11px;
    color: #93c5fd;
    font-weight: 600;
    margin-bottom: 12px;
}

.hero h1 {
    font-size: 44px;
    line-height: 1.1;
    color: white;
    margin-bottom: 14px;
    font-weight: 800;
}

.hero h1 span { color: #60a5fa; }

.hero-desc {
    color: #bfdbfe;
    line-height: 1.75;
    font-size: 14px;
    max-width: 540px;
}

.hero-badge {
    background: rgba(255,255,255,.1);
    border: 1px solid rgba(255,255,255,.2);
    backdrop-filter: blur(8px);
    border-radius: 16px;
    padding: 18px 24px;
    color: white;
    text-align: center;
    flex-shrink: 0;
}

.hero-badge .hb-label {
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: .1em;
    color: #93c5fd;
    font-weight: 600;
    margin-bottom: 6px;
}

.hero-badge .hb-name {
    font-size: 22px;
    font-weight: 800;
}

/* ── ALERTS ─────────────────────────────────────── */
.alert {
    background: #fee2e2;
    color: #991b1b;
    border-left: 5px solid #dc2626;
    padding: 16px 20px;
    border-radius: 16px;
    margin-bottom: 20px;
    font-weight: 600;
    font-size: 14px;
    display: flex;
    align-items: center;
    gap: 10px;
    animation: fadeUp .5s ease both;
}

.alert-icon { font-size: 20px; flex-shrink: 0; }

/* ── STATS GRID ─────────────────────────────────── */
.stats-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(260px, 1fr));
    gap: 20px;
    margin-bottom: 24px;
}

.stat-card {
    background: white;
    border-radius: 24px;
    padding: 26px 28px;
    position: relative;
    overflow: hidden;
    box-shadow: 0 4px 20px rgba(15,23,42,.06);
    transition: transform .3s, box-shadow .3s;
    animation: fadeUp .7s ease both;
}

.stat-card:hover {
    transform: translateY(-8px);
    box-shadow: 0 16px 40px rgba(15,23,42,.12);
}

/* Decorative circle */
.stat-card::before {
    content: '';
    position: absolute;
    width: 160px;
    height: 160px;
    border-radius: 50%;
    top: -70px;
    right: -70px;
    opacity: .07;
}
.blue::before  { background: #2563eb; }
.orange::before { background: #f59e0b; }
.red::before   { background: #dc2626; }

/* Bottom accent bar */
.stat-card::after {
    content: '';
    position: absolute;
    bottom: 0; left: 0; right: 0;
    height: 4px;
    border-radius: 0 0 24px 24px;
}
.blue::after   { background: linear-gradient(90deg, #2563eb, #7c3aed); }
.orange::after { background: linear-gradient(90deg, #f59e0b, #f97316); }
.red::after    { background: linear-gradient(90deg, #dc2626, #e879f9); }

.stat-top {
    display: flex;
    justify-content: space-between;
    align-items: center;
    margin-bottom: 16px;
}

.stat-label {
    color: #64748b;
    font-size: 12px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: .08em;
}

.stat-icon {
    width: 52px;
    height: 52px;
    border-radius: 14px;
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 22px;
}
.blue .stat-icon   { background: #dbeafe; }
.orange .stat-icon { background: #fef3c7; }
.red .stat-icon    { background: #fee2e2; }

.stat-value {
    font-size: 44px;
    font-weight: 800;
    line-height: 1;
    margin-bottom: 10px;
}

.stat-desc {
    color: #64748b;
    line-height: 1.65;
    font-size: 13px;
}

/* ── PANELS ─────────────────────────────────────── */
.panel {
    background: rgba(255,255,255,.88);
    backdrop-filter: blur(18px);
    border: 1px solid rgba(255,255,255,.7);
    border-radius: 24px;
    padding: 28px 30px;
    margin-bottom: 24px;
    box-shadow: 0 4px 20px rgba(15,23,42,.05);
    animation: fadeUp .8s ease both;
}

.panel-header {
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 8px;
    margin-bottom: 24px;
    padding-bottom: 16px;
    border-bottom: 2px solid #f1f5f9;
}

.panel-title-wrap {
    display: flex;
    align-items: center;
    gap: 12px;
}

.panel-accent {
    width: 5px;
    height: 28px;
    border-radius: 4px;
    background: linear-gradient(180deg, #2563eb, #7c3aed);
    flex-shrink: 0;
}

.panel-title {
    font-size: 20px;
    font-weight: 800;
}

.panel-sub {
    color: #94a3b8;
    font-size: 12px;
    font-weight: 600;
    text-transform: uppercase;
    letter-spacing: .07em;
}

/* ── PROFILE ────────────────────────────────────── */
.profile {
    display: flex;
    align-items: center;
    gap: 22px;
    flex-wrap: wrap;
}

.avatar {
    width: 80px;
    height: 80px;
    border-radius: 20px;
    background: linear-gradient(135deg, #2563eb, #7c3aed);
    display: flex;
    align-items: center;
    justify-content: center;
    color: white;
    font-size: 32px;
    font-weight: 800;
    flex-shrink: 0;
}

.profile-info h3 {
    font-size: 24px;
    font-weight: 800;
    margin-bottom: 6px;
}

.profile-info .profile-phone {
    color: #64748b;
    font-size: 14px;
    margin-bottom: 12px;
}

.profile-meta {
    display: flex;
    align-items: center;
    gap: 10px;
    flex-wrap: wrap;
}

.driver-tag {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    background: #eff6ff;
    color: #2563eb;
    padding: 7px 14px;
    border-radius: 999px;
    font-size: 12px;
    font-weight: 700;
}

/* ── LICENCE ────────────────────────────────────── */
.licence-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
    gap: 16px;
}

.licence-card {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 18px;
    padding: 20px 22px;
    transition: border-color .2s;
}
.licence-card:hover { border-color: #93c5fd; }

.licence-card label {
    display: block;
    margin-bottom: 8px;
    color: #94a3b8;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: .08em;
}

.licence-card span {
    font-size: 17px;
    font-weight: 700;
}

.status {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 6px 14px;
    border-radius: 999px;
    font-size: 12px;
    font-weight: 700;
}
.status::before {
    content: '';
    width: 7px;
    height: 7px;
    border-radius: 50%;
}
.valid    { background: #dcfce7; color: #166534; }
.valid::before    { background: #16a34a; }
.expired  { background: #fee2e2; color: #991b1b; }
.expired::before  { background: #dc2626; }
.suspended { background: #fef3c7; color: #92400e; }
.suspended::before { background: #f59e0b; }

/* ── TABLE ──────────────────────────────────────── */
.table-wrap {
    overflow-x: auto;
    border-radius: 16px;
    border: 1px solid #e2e8f0;
}

table {
    width: 100%;
    border-collapse: collapse;
}

thead {
    background: #f8fafc;
    position: sticky;
    top: 0;
}

th {
    padding: 14px 18px;
    text-align: left;
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: .08em;
    color: #64748b;
    font-weight: 700;
    border-bottom: 2px solid #e2e8f0;
    white-space: nowrap;
}

td {
    padding: 16px 18px;
    border-top: 1px solid #f1f5f9;
    font-size: 14px;
    vertical-align: middle;
}

tbody tr:nth-child(even) { background: #fafbfc; }
tbody tr:hover { background: #eff6ff; transition: background .2s; }

/* ── PILLS ──────────────────────────────────────── */
.pill {
    display: inline-flex;
    align-items: center;
    gap: 5px;
    padding: 5px 12px;
    border-radius: 999px;
    font-size: 11px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: .05em;
}
.pill::before {
    content: '';
    width: 6px;
    height: 6px;
    border-radius: 50%;
}
.paid    { background: #dcfce7; color: #166534; }
.paid::before    { background: #16a34a; }
.unpaid  { background: #fee2e2; color: #991b1b; }
.unpaid::before  { background: #dc2626; }
.pending { background: #fef3c7; color: #92400e; }
.pending::before { background: #f59e0b; }

/* ── BUTTONS ────────────────────────────────────── */
.actions {
    display: flex;
    gap: 8px;
    flex-wrap: wrap;
    align-items: center;
}

.pay-btn, .appeal-btn {
    text-decoration: none;
    padding: 8px 16px;
    border-radius: 10px;
    font-size: 12px;
    font-weight: 700;
    transition: transform .2s, box-shadow .2s;
    white-space: nowrap;
}

.pay-btn {
    background: #16a34a;
    color: white;
}
.pay-btn:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 16px rgba(22,163,74,.35);
}

.appeal-btn {
    background: #fff7ed;
    color: #b45309;
    border: 1px solid #f59e0b;
}
.appeal-btn:hover {
    transform: translateY(-2px);
    box-shadow: 0 6px 16px rgba(245,158,11,.25);
}

.completed-label {
    font-size: 13px;
    color: #94a3b8;
    font-weight: 500;
}

/* ── EMPTY STATE ────────────────────────────────── */
.empty {
    text-align: center;
    padding: 56px 20px;
    color: #94a3b8;
}

.empty-icon {
    font-size: 48px;
    margin-bottom: 12px;
    display: block;
}

.empty p {
    font-size: 15px;
    font-weight: 600;
}

.empty small {
    font-size: 13px;
    margin-top: 4px;
    display: block;
}

/* ── SUPPORT ────────────────────────────────────── */
.support-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(240px, 1fr));
    gap: 16px;
}

.support-card {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 20px;
    padding: 24px;
    text-align: center;
    transition: transform .3s, box-shadow .3s, border-color .3s;
}

.support-card:hover {
    transform: translateY(-6px);
    box-shadow: 0 12px 28px rgba(15,23,42,.08);
    border-color: #93c5fd;
}

.support-icon {
    font-size: 36px;
    margin-bottom: 12px;
    display: block;
}

.support-card h4 {
    font-size: 15px;
    font-weight: 700;
    margin-bottom: 6px;
}

.support-card .contact-value {
    font-size: 14px;
    font-weight: 700;
    color: #2563eb;
    margin-bottom: 6px;
}

.support-card small {
    font-size: 12px;
    color: #94a3b8;
    line-height: 1.6;
}

.enforcement { background: #fef2f2; color: #991b1b; border: 2px solid #fca5a5; }
.enforcement::before { background: #dc2626; }

.discount-badge {
    display: inline-flex; align-items: center; gap: 5px;
    background: #dcfce7; color: #166534;
    padding: 3px 10px; border-radius: 999px;
    font-size: 10px; font-weight: 700; text-transform: uppercase;
    letter-spacing: .05em;
}

.enforcement-badge {
    display: inline-flex; align-items: center; gap: 5px;
    background: #fee2e2; color: #991b1b;
    padding: 3px 10px; border-radius: 999px;
    font-size: 10px; font-weight: 700; text-transform: uppercase;
    letter-spacing: .05em;
}

.deadline-row {
    font-size: 11px; color: #64748b; margin-top: 4px; line-height: 1.5;
}

.deadline-urgent { color: #dc2626; font-weight: 700; }

.amount-original {
    text-decoration: line-through; color: #94a3b8;
    font-size: 11px; display: block;
}

.amount-discounted { color: #16a34a; font-weight: 800; }
.amount-full       { color: #dc2626; font-weight: 800; }

/* Enforcement order alert banner */
.alert-enforcement {
    background: #fff1f2;
    color: #881337;
    border-left: 5px solid #e11d48;
    padding: 16px 20px;
    border-radius: 16px;
    margin-bottom: 20px;
    font-weight: 600;
    font-size: 14px;
    display: flex;
    align-items: flex-start;
    gap: 12px;
    animation: fadeUp .5s ease both;
}

/* green stat card variant */
.green::before  { background: #16a34a; }
.green::after   { background: linear-gradient(90deg, #16a34a, #059669); }
.green .stat-icon { background: #dcfce7; }


@media print {
    .topbar, .hero, .actions, .logout-btn,
    .clock, .pay-btn, .appeal-btn { display: none !important; }
    body { background: white !important; }
}

/* ── RESPONSIVE ─────────────────────────────────── */
@media (max-width: 768px) {
    .dashboard { padding: 16px; }

    .hero-inner { padding: 32px 28px; }
    .hero h1 { font-size: 32px; }
    .hero-badge { display: none; }

    .topbar { flex-direction: column; align-items: flex-start; }

    .stat-value { font-size: 38px; }

    .panel { padding: 22px 18px; }
}

@media (max-width: 480px) {
    .hero h1 { font-size: 26px; }
    .brand h2 { font-size: 17px; }
}


/* ===== MODERN ANIMATIONS ===== */
.dashboard{animation:fadeUp 1s ease;}
@keyframes fadeUp{from{opacity:0;transform:translateY(30px)}to{opacity:1;transform:translateY(0)}}

.hero{animation:heroFloat 6s ease-in-out infinite;}
@keyframes heroFloat{0%,100%{transform:translateY(0)}50%{transform:translateY(-8px)}}

.stat-card{transition:transform .4s ease,box-shadow .4s ease !important;}
.stat-card:hover{transform:translateY(-12px) scale(1.03);box-shadow:0 25px 50px rgba(37,99,235,.15)!important;}

.panel{position:relative;overflow:hidden;}
.panel:before{content:'';position:absolute;top:0;left:-100%;width:100%;height:3px;background:linear-gradient(90deg,transparent,#2563eb,#7c3aed,transparent);animation:borderFlow 5s linear infinite;}
@keyframes borderFlow{from{left:-100%}to{left:100%}}

tbody tr{animation:slideIn .6s ease forwards;opacity:0}
tbody tr:nth-child(1){animation-delay:.1s}
tbody tr:nth-child(2){animation-delay:.2s}
tbody tr:nth-child(3){animation-delay:.3s}
tbody tr:nth-child(4){animation-delay:.4s}
tbody tr:nth-child(5){animation-delay:.5s}
@keyframes slideIn{from{opacity:0;transform:translateX(-30px)}to{opacity:1;transform:translateX(0)}}

.pay-btn,.appeal-btn,.logout-btn{position:relative;overflow:hidden}
.pay-btn:before,.appeal-btn:before,.logout-btn:before{content:'';position:absolute;top:0;left:-120%;width:100%;height:100%;background:linear-gradient(120deg,transparent,rgba(255,255,255,.45),transparent);transition:.7s}
.pay-btn:hover:before,.appeal-btn:hover:before,.logout-btn:hover:before{left:120%}

.glow{animation:glowMove 10s ease-in-out infinite}
@keyframes glowMove{0%,100%{transform:scale(1)}50%{transform:scale(1.25)}}

.hero h1{animation:textReveal 1.2s ease}
@keyframes textReveal{from{opacity:0;transform:translateY(40px)}to{opacity:1;transform:translateY(0)}}

</style>
</head>

<body>

<div class="glow glow1"></div>
<div class="glow glow2"></div>

<div class="dashboard">

    <!-- TOPBAR -->
    <div class="topbar">
        <div class="brand">
            <div class="brand-icon">🚦</div>
            <div>
                <h2>Traffic Department</h2>
                <p>Driver Self-Service Portal</p>
            </div>
        </div>

        <div class="top-right">
            <div class="clock" id="clock">--:--</div>
            <div class="role"><%= isOwner ? "Vehicle Owner" : "Driver" %></div>
            <a href="<%= ctx %>/login?action=logout" class="logout-btn">Sign Out</a>
        </div>
    </div>

    <!-- HERO -->
    <div class="hero">
        <div class="hero-inner">
            <div class="hero-left">
                <div class="hero-sub">Driver Monitoring Dashboard</div>
                <h1>Welcome back, <span><%= userName %></span></h1>
                <p class="hero-desc">
                    View your licence information, traffic violations, fines,
                    payment status and appeals — all in one place.
                </p>
            </div>
            <div class="hero-badge">
                <div class="hb-label">Signed in as</div>
                <div class="hb-name"><%= userName %></div>
            </div>
        </div>
    </div>

    <!-- ALERTS -->
    <% if (dbError != null) { %>
    <div class="alert">
        <span class="alert-icon">⚠️</span>
        <span>Database Error: <%= dbError %></span>
    </div>
    <% } %>

    <% if (unpaidCount > 0) { %>
    <div class="alert">
        <span class="alert-icon">🔔</span>
        <span>
            You have <strong><%= unpaidCount %></strong>
            unpaid fine<%= unpaidCount > 1 ? "s" : "" %> totalling
            <strong>R <%= String.format("%,.2f", totalOwed) %></strong>
            (discounts applied where eligible).
            Please settle your balance to avoid further penalties.
        </span>
    </div>
    <% } %>

    <% if (enforcementCount > 0) { %>
    <div class="alert-enforcement">
        <span class="alert-icon" style="font-size:22px;flex-shrink:0;">🚨</span>
        <div>
            <strong>Enforcement Order Warning</strong><br>
            You have <strong><%= enforcementCount %></strong>
            fine<%= enforcementCount > 1 ? "s" : "" %> where the 32-day discount
            window has lapsed. The full amount is now due. Continued non-payment
            will result in a formal <strong>Enforcement Order</strong> being issued
            against you.
        </div>
    </div>
    <% } %>

    <!-- STATS -->
    <div class="stats-grid">

        <div class="stat-card blue">
            <div class="stat-top">
                <div class="stat-label">Violations</div>
                <div class="stat-icon">⚠️</div>
            </div>
            <div class="stat-value"><%= violationCount %></div>
            <div class="stat-desc">Total traffic violations recorded under your account.</div>
        </div>

        <div class="stat-card orange">
            <div class="stat-top">
                <div class="stat-label">Unpaid Fines</div>
                <div class="stat-icon">💳</div>
            </div>
            <div class="stat-value"><%= unpaidCount %></div>
            <div class="stat-desc">Outstanding fine records awaiting payment.</div>
        </div>

        <div class="stat-card red">
            <div class="stat-top">
                <div class="stat-label">Amount Owed</div>
                <div class="stat-icon">💰</div>
            </div>
            <div class="stat-value">R <%= String.format("%,.0f", totalOwed) %></div>
            <div class="stat-desc">Current unpaid balance associated with your profile.</div>
        </div>

    </div>

    <!-- PROFILE -->
    <% if (driver != null) { %>
    <div class="panel">
        <div class="panel-header">
            <div class="panel-title-wrap">
                <div class="panel-accent"></div>
                <div class="panel-title">Driver Profile</div>
            </div>
            <div class="panel-sub">Personal Information</div>
        </div>

        <div class="profile">
            <div class="avatar"><%= isOwner ? "🚗" : "🪪" %></div>
            <div class="profile-info">
                <h3><%= driver.getFirstName() %> <%= driver.getLastName() %></h3>
                <p class="profile-phone">📱 <%= driver.getPhoneNumber() %></p>
                <div class="profile-meta">
                    <span class="driver-tag">🪪 Driver ID: <%= driverId %></span>
                    <a href="<%= ctx %>/views/driverSummary.jsp" target="_blank"
                       style="text-decoration:none; background:#2563eb; color:white;
                              padding:10px 18px; border-radius:12px; font-size:13px;
                              font-weight:700; display:inline-flex; align-items:center; gap:8px;
                              transition:transform .2s,box-shadow .2s;"
                       onmouseover="this.style.transform='translateY(-2px)';this.style.boxShadow='0 6px 18px rgba(37,99,235,.35)'"
                       onmouseout="this.style.transform='';this.style.boxShadow=''">
                        🖨️ Print Report
                    </a>
                </div>
            </div>
        </div>
    </div>
    <% } %>

    <!-- LICENCE -->
    <% if (driver != null) {
        String licStatus = driver.getLicenceStatus();
        String statusClass = "valid";
        if ("Expired".equalsIgnoreCase(licStatus))   statusClass = "expired";
        if ("Suspended".equalsIgnoreCase(licStatus)) statusClass = "suspended";
    %>
    <div class="panel">
        <div class="panel-header">
            <div class="panel-title-wrap">
                <div class="panel-accent"></div>
                <div class="panel-title">Licence Information</div>
            </div>
            <div class="panel-sub">Licence Details</div>
        </div>

        <div class="licence-grid">
            <div class="licence-card">
                <label>Licence Number</label>
                <span><%= driver.getLicenceNumber() %></span>
            </div>
            <div class="licence-card">
                <label>Expiry Date</label>
                <span><%= driver.getLicenceExpiryDate() %></span>
            </div>
            <div class="licence-card">
                <label>Status</label>
                <span class="status <%= statusClass %>"><%= licStatus %></span>
            </div>
        </div>
    </div>
    <% } %>

    <!-- VIOLATIONS -->
    <div class="panel">
        <div class="panel-header">
            <div class="panel-title-wrap">
                <div class="panel-accent"></div>
                <div class="panel-title">My Violations</div>
            </div>
            <div class="panel-sub">Recorded Offences</div>
        </div>

        <% if (violations == null || violations.isEmpty()) { %>
        <div class="empty">
            <span class="empty-icon">✅</span>
            <p>No violations on record</p>
            <small>Keep up the safe driving!</small>
        </div>
        <% } else { %>
        <div class="table-wrap">
            <table>
               <thead>
    <tr>
        <th>ID</th>
        <th>Violation Type</th>
        <th>Date</th>
        <th>Recorded By</th>
    </tr>
</thead>
<tbody>
    <% for (Violation v : violations) { %>
    <tr>
        <td><strong>#<%= v.getViolationId() %></strong></td>
        <td><%= v.getViolationType() %></td>
        <td><%= v.getViolationDate() %></td>
        <td>
            👮 <%= v.getOfficerName() != null ? v.getOfficerName() : "Unknown Officer" %>
        </td>
    </tr>
    <% } %>
</tbody>
            </table>
        </div>
        <% } %>
    </div>

    <!-- FINES -->
    <div class="panel">
        <div class="panel-header">
            <div class="panel-title-wrap">
                <div class="panel-accent"></div>
                <div class="panel-title">My Fines</div>
            </div>
            <div class="panel-sub">Fine Management</div>
        </div>

        <% if (fines == null || fines.isEmpty()) { %>
        <div class="empty">
            <span class="empty-icon">🎉</span>
            <p>No fines on record</p>
            <small>Your account is in good standing.</small>
        </div>
        <% } else { %>

        <%-- Discount policy info banner --%>
        <div style="background:#eff6ff;border:1px solid #bfdbfe;border-radius:14px;
                    padding:14px 18px;margin-bottom:18px;font-size:13px;color:#1e40af;
                    display:flex;gap:10px;align-items:flex-start;">
            <span style="font-size:18px;flex-shrink:0;">ℹ️</span>
            <div>
                <strong>50% Early Payment Discount:</strong>
                Pay within <strong>32 days</strong> of receiving your infringement notice
                to qualify for a 50% discount. After this window the full amount is due,
                and continued non-payment may result in an <strong>Enforcement Order</strong>.
            </div>
        </div>

        <div class="table-wrap">
            <table>
                <thead>
                    <tr>
                        <th>Fine ID</th>
                        <th>Original Amount</th>
                        <th>Amount Due</th>
                        <th>Discount Window</th>
                        <th>Status</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% for (Fine f : fines) {
                        String status = f.getPaymentStatus();

                     // due_date IS the discount deadline (set to violation_date + 32 days in TrafficDAO)
Date discountDeadline = parseDateSafe(f.getDueDate(), today);
                        long    daysLeft       = daysBetween(today, discountDeadline);
                        boolean inWindow       = daysLeft >= 0;
                        boolean isPaid         = "PAID".equalsIgnoreCase(status);
                        boolean isEnforcement  = !inWindow && !isPaid;

                        double originalAmount  = f.getAmount();
                        double effectiveAmount = (!isPaid && inWindow)
                                                 ? originalAmount * 0.50
                                                 : originalAmount;
                    %>
                    <tr style="<%= isEnforcement ? "background:#fff1f2;" : "" %>">
                        <td><strong>#<%= f.getFineId() %></strong></td>

                        <%-- Original amount --%>
                        <td>
                            <% if (!isPaid && inWindow) { %>
                                <span class="amount-original">R <%= String.format("%,.2f", originalAmount) %></span>
                            <% } else { %>
                                R <%= String.format("%,.2f", originalAmount) %>
                            <% } %>
                        </td>

                        <%-- Effective amount due --%>
                        <td>
                            <% if (isPaid) { %>
                                <span style="color:#16a34a;font-weight:700;">R <%= String.format("%,.2f", originalAmount) %></span>
                            <% } else if (inWindow) { %>
                                <span class="amount-discounted">R <%= String.format("%,.2f", effectiveAmount) %></span>
                                <span class="discount-badge">50% off</span>
                            <% } else { %>
                                <span class="amount-full">R <%= String.format("%,.2f", originalAmount) %></span>
                            <% } %>
                        </td>

                        <%-- Discount window countdown --%>
                        <td>
                            <% if (isPaid) { %>
                                <span style="color:#94a3b8;font-size:12px;">—</span>
                            <% } else if (inWindow) { %>
                                <span class="discount-badge">✅ <%= daysLeft %> day<%= daysLeft != 1 ? "s" : "" %> left</span>
                                <div class="deadline-row">Deadline: <%= discountDeadline %></div>
                            <% } else { %>
                                <span class="enforcement-badge">🚨 Expired <%= Math.abs(daysLeft) %> day<%= Math.abs(daysLeft) != 1 ? "s" : "" %> ago</span>
                                <div class="deadline-row deadline-urgent">Full amount now due</div>
                            <% } %>
                        </td>

                        <%-- Status pill --%>
                        <td>
                            <% if (isPaid) { %>
                                <span class="pill paid">Paid</span>
                            <% } else if (isEnforcement) { %>
                                <span class="pill enforcement">⚠️ Enforcement</span>
                            <% } else if ("PENDING".equalsIgnoreCase(status)) { %>
                                <span class="pill pending">Pending</span>
                            <% } else { %>
                                <span class="pill unpaid">Unpaid</span>
                            <% } %>
                        </td>

                        <%-- Actions --%>
                        <td>
                            <% if (isPaid || "PENDING".equalsIgnoreCase(status)) { %>
                                <span class="completed-label">✓ <%= isPaid ? "Paid" : "Under Review" %></span>
                            <% } else { %>
                            <div class="actions">
                                <a href="<%= ctx %>/payFine.jsp?id=<%= f.getFineId() %>"
                                   class="pay-btn"
                                   style="<%= isEnforcement ? "background:#dc2626;" : "" %>">
                                    <%= isEnforcement ? "⚠️ Pay Now (Full)" : "💳 Pay Now (50% off)" %>
                                </a>
                                <% if (!isEnforcement) { %>
                                <a href="<%= ctx %>/appealFine.jsp?id=<%= f.getFineId() %>" class="appeal-btn">Appeal</a>
                                <% } %>
                            </div>
                            <% } %>
                        </td>
                    </tr>
                    <% } %>
                </tbody>
            </table>
        </div>
        <% } %>
    </div>

    <!-- SUPPORT -->
    <div class="panel">
        <div class="panel-header">
            <div class="panel-title-wrap">
                <div class="panel-accent"></div>
                <div class="panel-title">Support &amp; Inquiries</div>
            </div>
            <div class="panel-sub">Official RTMC Contact Information</div>
        </div>

        <div class="support-grid">
            <div class="support-card">
                <span class="support-icon">📞</span>
                <h4>Call Center</h4>
                <p class="contact-value">0861 400 800</p>
                <small>General support, road crash reporting, or fraud reporting</small>
            </div>
            <div class="support-card">
                <span class="support-icon">🚗</span>
                <h4>NaTIS Support</h4>
                <p class="contact-value">0861 762 847</p>
                <small>Vehicle and licensing assistance</small>
            </div>
            <div class="support-card">
                <span class="support-icon">✉️</span>
                <h4>Email Support</h4>
               <p><a href="mailto:onlinesupport@rtmc.co.za" style="color: inherit; text-decoration: none;">onlinesupport@rtmc.co.za</a></p>
                <small>Online services and account support</small>
            </div>
        </div>
    </div>

    <!-- SOCIAL ICONS -->
    <div class="social-bar">
        <p>Follow Us</p>
        <a href="https://www.instagram.com/dotransport/?hl=en" target="_blank" class="social-btn instagram" aria-label="Instagram">
            <i class="fab fa-instagram"></i>
            <span class="tooltip">@dotransport</span>
        </a>
        <a href="https://youtube.com/@rtmctraffic?feature=shared" target="_blank" class="social-btn youtube" aria-label="YouTube">
            <i class="fab fa-youtube"></i>
            <span class="tooltip">RTMC Traffic</span>
        </a>
        <a href="https://www.facebook.com/rtmc.co.za/" target="_blank" class="social-btn facebook" aria-label="Facebook">
            <i class="fab fa-facebook-f"></i>
            <span class="tooltip">rtmc.co.za</span>
        </a>
    </div>

</div><!-- /.dashboard -->

<script>
// Live clock
function updateClock() {
    document.getElementById('clock').textContent =
        new Date().toLocaleTimeString([], { hour: '2-digit', minute: '2-digit' });
}
updateClock();
setInterval(updateClock, 1000);

// Lucide icons
lucide.createIcons();

// Stat counter animation
document.querySelectorAll('.stat-value').forEach(el => {
    const raw = el.textContent.trim();
    const hasR = raw.startsWith('R');
    const num = parseInt(raw.replace(/[^\d]/g, ''), 10);
    if (!num) return;

    let count = 0;
    const step = Math.max(1, Math.ceil(num / 60));
    const timer = setInterval(() => {
        count = Math.min(count + step, num);
        el.textContent = hasR
            ? 'R ' + count.toLocaleString()
            : count.toString();
        if (count >= num) clearInterval(timer);
    }, 18);
});
</script>


<script>
document.addEventListener('DOMContentLoaded',function(){
document.querySelectorAll('.stat-value').forEach(function(counter){
let raw=counter.innerText.replace(/[^\d]/g,'');
if(!raw)return;
let target=parseInt(raw);
let current=0;
let step=Math.max(1,Math.ceil(target/50));
function animate(){
current+=step;
if(current<target){
counter.innerHTML=counter.innerHTML.replace(/\d+/,current);
requestAnimationFrame(animate);
}else{
counter.innerHTML=counter.innerHTML.replace(/\d+/,target);
}
}
animate();
});
});
</script>

<%-- ── AI Chatbot Widget ── --%>
<script>window.TD_CTX = '<%= ctx %>';</script>
<script src="<%= ctx %>/js/ai-chatbot-widget.js"></script>

</body>
</html>
