<%@page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8"%>
<%@page import="java.util.*"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="com.traffic.dao.TrafficDAO"%>
<%@page import="com.traffic.model.*"%>

<%!
    private static final long MILLIS_PER_DAY = 24L * 60 * 60 * 1000;

    private Date parseDateSafe(String s, Date fallback) {
        if (s == null || s.trim().length() < 10) return fallback;
        try {
            return new SimpleDateFormat("yyyy-MM-dd").parse(s.trim().substring(0, 10));
        } catch (Exception e) {
            return fallback;
        }
    }

    private long daysBetween(Date from, Date to) {
        return (to.getTime() - from.getTime()) / MILLIS_PER_DAY;
    }
%>

<%
String driverId = (String) session.getAttribute("driverId");

if(driverId == null || driverId.trim().isEmpty()){
%>

<h2>No Driver Logged In</h2>

<%
return;
}

TrafficDAO dao = new TrafficDAO();

Driver driver = null;
List<Vehicle> vehicles = new ArrayList<Vehicle>();
List<Fine> fines = new ArrayList<Fine>();
List<Violation> violations = new ArrayList<Violation>();

// Strip time component from today so day math is accurate
Calendar cal = Calendar.getInstance();
cal.set(Calendar.HOUR_OF_DAY, 0);
cal.set(Calendar.MINUTE, 0);
cal.set(Calendar.SECOND, 0);
cal.set(Calendar.MILLISECOND, 0);
Date today = cal.getTime();

double totalOwed        = 0;
int    unpaidCount      = 0;
int    enforcementCount = 0;

try{

    driver = dao.getDriverById(driverId);

    List<Vehicle> tempVehicles = dao.getVehiclesByDriver(driverId);
    if(tempVehicles != null) vehicles = tempVehicles;

    List<Fine> tempFines = dao.getFinesByDriver(driverId);
    if(tempFines != null){
        fines = tempFines;
        for(Fine f : fines){
            if("PAID".equalsIgnoreCase(f.getPaymentStatus())) continue;

            Date issueDate = parseDateSafe(f.getDueDate(), today);
            Calendar dc = Calendar.getInstance();
            dc.setTime(issueDate);
            dc.add(Calendar.DAY_OF_YEAR, 32);
            Date discountDeadline = dc.getTime();

            boolean inWindow      = !today.after(discountDeadline);
            boolean isEnforcement = !inWindow && "UNPAID".equalsIgnoreCase(f.getPaymentStatus());

            double effectiveAmount = inWindow ? f.getAmount() * 0.50 : f.getAmount();
            totalOwed += effectiveAmount;
            unpaidCount++;
            if(isEnforcement) enforcementCount++;
        }
    }

    List<Violation> tempViolations = dao.getViolationsByDriver(driverId);
    if(tempViolations != null) violations = tempViolations;

}catch(Exception ex){
%>

<h2>Database Error</h2>
<p><%= ex.getMessage() %></p>

<%
return;
}

String licStatus   = driver != null ? driver.getLicenceStatus() : "";
String statusClass = "valid";
if("Expired".equalsIgnoreCase(licStatus))   statusClass = "expired";
if("Suspended".equalsIgnoreCase(licStatus)) statusClass = "suspended";

SimpleDateFormat displayFmt = new SimpleDateFormat("dd MMM yyyy");
String reportDate = displayFmt.format(today);
%>

<!DOCTYPE html>
<html>
<head>

<meta charset="UTF-8">
<title>Driver Summary Report</title>

<style>

*, *::before, *::after { margin: 0; padding: 0; box-sizing: border-box; }

body {
    font-family: Arial, sans-serif;
    background: #f1f5f9;
    color: #0f172a;
    padding: 32px;
}

/* ── PRINT BUTTON ─── */
.print-btn {
    display: inline-flex;
    align-items: center;
    gap: 8px;
    padding: 12px 22px;
    background: linear-gradient(135deg, #2563eb, #7c3aed);
    color: white;
    border: none;
    border-radius: 10px;
    cursor: pointer;
    font-size: 14px;
    font-weight: 700;
    margin-bottom: 28px;
    text-decoration: none;
}

/* ── REPORT WRAPPER ─── */
.report {
    max-width: 860px;
    margin: 0 auto;
    background: white;
    border-radius: 20px;
    box-shadow: 0 4px 32px rgba(15,23,42,.10);
    overflow: hidden;
}

/* ── HEADER BANNER ─── */
.report-header {
    background: linear-gradient(135deg, #1e3a8a, #4f46e5);
    color: white;
    padding: 36px 40px 28px;
    display: flex;
    justify-content: space-between;
    align-items: flex-start;
    flex-wrap: wrap;
    gap: 20px;
}

.report-brand {
    display: flex;
    align-items: center;
    gap: 14px;
}

.report-brand-icon {
    width: 56px;
    height: 56px;
    border-radius: 16px;
    background: rgba(255,255,255,.15);
    display: flex;
    align-items: center;
    justify-content: center;
    font-size: 28px;
}

.report-brand h1 {
    font-size: 22px;
    font-weight: 800;
    line-height: 1.2;
}

.report-brand p {
    font-size: 12px;
    opacity: .75;
    margin-top: 2px;
}

.report-meta {
    text-align: right;
}

.report-meta .report-label {
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: .1em;
    opacity: .7;
    margin-bottom: 4px;
}

.report-meta .report-id {
    font-size: 20px;
    font-weight: 800;
}

.report-meta .report-date {
    font-size: 12px;
    opacity: .7;
    margin-top: 4px;
}

/* ── ALERT BANNERS ─── */
.banner {
    display: flex;
    align-items: flex-start;
    gap: 12px;
    padding: 14px 20px;
    font-size: 13px;
    font-weight: 600;
}

.banner-icon { font-size: 18px; flex-shrink: 0; margin-top: 1px; }

.banner-warning { background: #fff7ed; color: #92400e; border-bottom: 1px solid #fed7aa; }
.banner-danger  { background: #fff1f2; color: #881337; border-bottom: 1px solid #fecdd3; }

/* ── STATS ROW ─── */
.stats-row {
    display: flex;
    gap: 0;
    border-bottom: 1px solid #e2e8f0;
}

.stat-box {
    flex: 1;
    padding: 22px 24px;
    text-align: center;
    border-right: 1px solid #e2e8f0;
}

.stat-box:last-child { border-right: none; }

.stat-box .sb-label {
    font-size: 11px;
    text-transform: uppercase;
    letter-spacing: .08em;
    color: #64748b;
    font-weight: 700;
    margin-bottom: 6px;
}

.stat-box .sb-value {
    font-size: 30px;
    font-weight: 800;
    line-height: 1;
}

.stat-box .sb-desc {
    font-size: 11px;
    color: #94a3b8;
    margin-top: 4px;
}

.sb-blue   .sb-value { color: #2563eb; }
.sb-orange .sb-value { color: #f59e0b; }
.sb-red    .sb-value { color: #dc2626; }

/* ── SECTIONS ─── */
.section {
    padding: 28px 32px;
    border-bottom: 1px solid #f1f5f9;
}

.section:last-child { border-bottom: none; }

.section-title {
    display: flex;
    align-items: center;
    gap: 10px;
    margin-bottom: 18px;
}

.section-accent {
    width: 4px;
    height: 22px;
    border-radius: 3px;
    background: linear-gradient(180deg, #2563eb, #7c3aed);
    flex-shrink: 0;
}

.section-title h2 {
    font-size: 17px;
    font-weight: 800;
    color: #0f172a;
}

/* ── PROFILE GRID ─── */
.profile-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
    gap: 14px;
}

.info-card {
    background: #f8fafc;
    border: 1px solid #e2e8f0;
    border-radius: 12px;
    padding: 14px 16px;
}

.info-card label {
    display: block;
    font-size: 10px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: .08em;
    color: #94a3b8;
    margin-bottom: 6px;
}

.info-card span {
    font-size: 15px;
    font-weight: 700;
    color: #0f172a;
}

/* ── STATUS PILL ─── */
.status {
    display: inline-flex;
    align-items: center;
    gap: 6px;
    padding: 5px 12px;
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

.valid      { background: #dcfce7; color: #166534; }
.valid::before      { background: #16a34a; }
.expired    { background: #fee2e2; color: #991b1b; }
.expired::before    { background: #dc2626; }
.suspended  { background: #fef3c7; color: #92400e; }
.suspended::before  { background: #f59e0b; }

/* ── TABLES ─── */
table {
    width: 100%;
    border-collapse: collapse;
    font-size: 13px;
}

thead { background: #f8fafc; }

th {
    padding: 11px 14px;
    text-align: left;
    font-size: 10px;
    text-transform: uppercase;
    letter-spacing: .08em;
    color: #64748b;
    font-weight: 700;
    border-bottom: 2px solid #e2e8f0;
    white-space: nowrap;
}

td {
    padding: 13px 14px;
    border-top: 1px solid #f1f5f9;
    vertical-align: middle;
}

tbody tr:nth-child(even) { background: #fafbfc; }

/* ── FINE STATUS PILLS ─── */
.pill {
    display: inline-flex;
    align-items: center;
    gap: 5px;
    padding: 4px 10px;
    border-radius: 999px;
    font-size: 10px;
    font-weight: 700;
    text-transform: uppercase;
    letter-spacing: .05em;
}

.pill::before { content: ''; width: 5px; height: 5px; border-radius: 50%; }

.paid         { background: #dcfce7; color: #166534; }
.paid::before         { background: #16a34a; }
.unpaid       { background: #fee2e2; color: #991b1b; }
.unpaid::before       { background: #dc2626; }
.pending      { background: #fef3c7; color: #92400e; }
.pending::before      { background: #f59e0b; }
.enforcement  { background: #fef2f2; color: #991b1b; border: 1px solid #fca5a5; }
.enforcement::before  { background: #dc2626; }

.discount-badge {
    display: inline-flex;
    align-items: center;
    gap: 4px;
    background: #dcfce7;
    color: #166534;
    padding: 2px 8px;
    border-radius: 999px;
    font-size: 10px;
    font-weight: 700;
    text-transform: uppercase;
}

.enforcement-badge {
    display: inline-flex;
    align-items: center;
    gap: 4px;
    background: #fee2e2;
    color: #991b1b;
    padding: 2px 8px;
    border-radius: 999px;
    font-size: 10px;
    font-weight: 700;
    text-transform: uppercase;
}

.amount-original {
    text-decoration: line-through;
    color: #94a3b8;
    font-size: 11px;
    display: block;
}

.amount-discounted { color: #16a34a; font-weight: 800; }
.amount-full       { color: #dc2626; font-weight: 800; }
.amount-paid       { color: #16a34a; font-weight: 700; }

.deadline-row {
    font-size: 10px;
    color: #64748b;
    margin-top: 3px;
}

.deadline-urgent { color: #dc2626; font-weight: 700; }

/* ── DISCOUNT INFO BOX ─── */
.info-box {
    background: #eff6ff;
    border: 1px solid #bfdbfe;
    border-radius: 12px;
    padding: 12px 16px;
    margin-bottom: 16px;
    font-size: 12px;
    color: #1e40af;
    display: flex;
    gap: 10px;
    align-items: flex-start;
}

/* ── EMPTY STATE ─── */
.empty {
    text-align: center;
    padding: 36px 20px;
    color: #94a3b8;
    font-size: 13px;
}

/* ── FOOTER ─── */
.report-footer {
    background: #f8fafc;
    border-top: 1px solid #e2e8f0;
    padding: 18px 32px;
    display: flex;
    justify-content: space-between;
    align-items: center;
    flex-wrap: wrap;
    gap: 8px;
    font-size: 11px;
    color: #94a3b8;
}

/* ── PRINT ─── */
@media print {
    body { background: white; padding: 0; }
    .print-btn { display: none; }
    .report { box-shadow: none; border-radius: 0; }
}

</style>
</head>

<body>

<button class="print-btn" onclick="window.print()">🖨️ Download / Save PDF</button>

<div class="report">

    <!-- HEADER -->
    <div class="report-header">
        <div class="report-brand">
            <div class="report-brand-icon">🚦</div>
            <div>
                <h1>Traffic Department</h1>
                <p>Driver Summary Report</p>
            </div>
        </div>
        <div class="report-meta">
            <div class="report-label">Driver ID</div>
            <div class="report-id"><%= driverId %></div>
            <div class="report-date">Generated: <%= reportDate %></div>
        </div>
    </div>

    <!-- ALERT BANNERS -->
    <% if(unpaidCount > 0){ %>
    <div class="banner banner-warning">
        <span class="banner-icon">🔔</span>
        <span>
            You have <strong><%= unpaidCount %></strong>
            unpaid fine<%= unpaidCount > 1 ? "s" : "" %> totalling
            <strong>R <%= String.format("%,.2f", totalOwed) %></strong>
            (discounts applied where eligible). Please settle your balance to avoid further penalties.
        </span>
    </div>
    <% } %>

    <% if(enforcementCount > 0){ %>
    <div class="banner banner-danger">
        <span class="banner-icon">🚨</span>
        <div>
            <strong>Enforcement Order Warning —</strong>
            You have <strong><%= enforcementCount %></strong>
            fine<%= enforcementCount > 1 ? "s" : "" %> where the 32-day discount window has lapsed.
            The full amount is now due. Continued non-payment may result in an
            <strong>Enforcement Order</strong> being issued against you.
        </div>
    </div>
    <% } %>

    <!-- STATS ROW -->
    <div class="stats-row">
        <div class="stat-box sb-blue">
            <div class="sb-label">Violations</div>
            <div class="sb-value"><%= violations.size() %></div>
            <div class="sb-desc">Total recorded</div>
        </div>
        <div class="stat-box sb-orange">
            <div class="sb-label">Unpaid Fines</div>
            <div class="sb-value"><%= unpaidCount %></div>
            <div class="sb-desc">Awaiting payment</div>
        </div>
        <div class="stat-box sb-red">
            <div class="sb-label">Amount Owed</div>
            <div class="sb-value">R <%= String.format("%,.0f", totalOwed) %></div>
            <div class="sb-desc">Discounts applied</div>
        </div>
    </div>

    <!-- DRIVER PROFILE -->
    <% if(driver != null){ %>
    <div class="section">
        <div class="section-title">
            <div class="section-accent"></div>
            <h2>Driver Profile</h2>
        </div>

        <div class="profile-grid">
            <div class="info-card">
                <label>Full Name</label>
                <span><%= driver.getFirstName() %> <%= driver.getLastName() %></span>
            </div>
            <div class="info-card">
                <label>Driver ID</label>
                <span><%= driverId %></span>
            </div>
            <div class="info-card">
                <label>Phone Number</label>
                <span><%= driver.getPhoneNumber() %></span>
            </div>
        </div>
    </div>

    <!-- LICENCE INFO -->
    <div class="section">
        <div class="section-title">
            <div class="section-accent"></div>
            <h2>Licence Information</h2>
        </div>

        <div class="profile-grid">
            <div class="info-card">
                <label>Licence Number</label>
                <span><%= driver.getLicenceNumber() %></span>
            </div>
            <div class="info-card">
                <label>Expiry Date</label>
                <span><%= driver.getLicenceExpiryDate() %></span>
            </div>
            <div class="info-card">
                <label>Status</label>
                <span class="status <%= statusClass %>"><%= licStatus %></span>
            </div>
        </div>
    </div>
    <% } %>

    <!-- VEHICLES -->
    <div class="section">
        <div class="section-title">
            <div class="section-accent"></div>
            <h2>Registered Vehicles</h2>
        </div>

        <% if(vehicles.isEmpty()){ %>
        <div class="empty">No vehicles registered.</div>
        <% } else { %>
        <table>
            <thead>
                <tr>
                    <th>Vehicle ID</th>
                    <th>Vehicle Details</th>
                </tr>
            </thead>
            <tbody>
            <% for(Vehicle v : vehicles){ %>
                <tr>
                    <td><strong>#<%= v.getVehicleId() %></strong></td>
                    <td><%= v.toString() %></td>
                </tr>
            <% } %>
            </tbody>
        </table>
        <% } %>
    </div>

    <!-- VIOLATIONS -->
    <div class="section">
        <div class="section-title">
            <div class="section-accent"></div>
            <h2>Traffic Violations</h2>
        </div>

        <% if(violations.isEmpty()){ %>
        <div class="empty">✅ No violations on record — keep up the safe driving!</div>
        <% } else { %>
        <table>
            <thead>
                <tr>
                    <th>Violation ID</th>
                    <th>Violation Type</th>
                    <th>Date</th>
                    <th>Recorded By</th>
                </tr>
            </thead>
            <tbody>
            <% for(Violation v : violations){ %>
                <tr>
                    <td><strong>#<%= v.getViolationId() %></strong></td>
                    <td><%= v.getViolationType() %></td>
                    <td><%= v.getViolationDate() %></td>
                    <td>👮 <%= v.getOfficerName() != null ? v.getOfficerName() : "Unknown Officer" %></td>
                </tr>
            <% } %>
            </tbody>
        </table>
        <% } %>
    </div>

    <!-- FINES -->
    <div class="section">
        <div class="section-title">
            <div class="section-accent"></div>
            <h2>Fines</h2>
        </div>

        <% if(fines.isEmpty()){ %>
        <div class="empty">🎉 No fines on record — your account is in good standing.</div>
        <% } else { %>

        <div class="info-box">
            <span style="font-size:16px;flex-shrink:0;">ℹ️</span>
            <div>
                <strong>50% Early Payment Discount:</strong>
                Pay within <strong>32 days</strong> of receiving your infringement notice
                to qualify for a 50% discount. After this window the full amount is due,
                and continued non-payment may result in an <strong>Enforcement Order</strong>.
            </div>
        </div>

        <table>
            <thead>
                <tr>
                    <th>Fine ID</th>
                    <th>Original Amount</th>
                    <th>Amount Due</th>
                    <th>Discount Window</th>
                    <th>Status</th>
                </tr>
            </thead>
            <tbody>
            <% for(Fine f : fines){
                String fStatus = f.getPaymentStatus();

                Date issueDate = parseDateSafe(f.getDueDate(), today);
                Calendar fdc = Calendar.getInstance();
                fdc.setTime(issueDate);
                fdc.add(Calendar.DAY_OF_YEAR, 32);
                Date  discountDeadline = fdc.getTime();

                long    daysLeft      = daysBetween(today, discountDeadline);
                boolean inWindow      = daysLeft >= 0;
                boolean isPaid        = "PAID".equalsIgnoreCase(fStatus);
                boolean isEnforcement = !inWindow && !isPaid;

                double originalAmount  = f.getAmount();
                double effectiveAmount = (!isPaid && inWindow)
                                         ? originalAmount * 0.50
                                         : originalAmount;

                SimpleDateFormat ddlFmt = new SimpleDateFormat("dd MMM yyyy");
            %>
                <tr style="<%= isEnforcement ? "background:#fff1f2;" : "" %>">
                    <td><strong>#<%= f.getFineId() %></strong></td>

                    <!-- Original amount -->
                    <td>
                        <% if(!isPaid && inWindow){ %>
                            <span class="amount-original">R <%= String.format("%,.2f", originalAmount) %></span>
                        <% } else { %>
                            R <%= String.format("%,.2f", originalAmount) %>
                        <% } %>
                    </td>

                    <!-- Effective amount due -->
                    <td>
                        <% if(isPaid){ %>
                            <span class="amount-paid">R <%= String.format("%,.2f", originalAmount) %></span>
                        <% } else if(inWindow){ %>
                            <span class="amount-discounted">R <%= String.format("%,.2f", effectiveAmount) %></span>
                            <span class="discount-badge">50% off</span>
                        <% } else { %>
                            <span class="amount-full">R <%= String.format("%,.2f", originalAmount) %></span>
                        <% } %>
                    </td>

                    <!-- Discount window -->
                    <td>
                        <% if(isPaid){ %>
                            <span style="color:#94a3b8;font-size:12px;">—</span>
                        <% } else if(inWindow){ %>
                            <span class="discount-badge">✅ <%= daysLeft %> day<%= daysLeft != 1 ? "s" : "" %> left</span>
                            <div class="deadline-row">Deadline: <%= ddlFmt.format(discountDeadline) %></div>
                        <% } else { %>
                            <span class="enforcement-badge">🚨 Expired <%= Math.abs(daysLeft) %> day<%= Math.abs(daysLeft) != 1 ? "s" : "" %> ago</span>
                            <div class="deadline-row deadline-urgent">Full amount now due</div>
                        <% } %>
                    </td>

                    <!-- Status -->
                    <td>
                        <% if(isPaid){ %>
                            <span class="pill paid">Paid</span>
                        <% } else if(isEnforcement){ %>
                            <span class="pill enforcement">⚠️ Enforcement</span>
                        <% } else if("PENDING".equalsIgnoreCase(fStatus)){ %>
                            <span class="pill pending">Pending</span>
                        <% } else { %>
                            <span class="pill unpaid">Unpaid</span>
                        <% } %>
                    </td>
                </tr>
            <% } %>
            </tbody>
        </table>
        <% } %>
    </div>

    <!-- FOOTER -->
    <div class="report-footer">
        <span>Traffic Department — Driver Self-Service Portal</span>
        <span>Report generated on <%= reportDate %> · Driver ID: <%= driverId %></span>
    </div>

</div><!-- /.report -->

</body>
</html>
