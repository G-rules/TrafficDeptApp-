<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.traffic.dao.TrafficDAO,java.util.*" %>

<%
    TrafficDAO dao = new TrafficDAO();

    Map r = null;
    String dbError = null;

    try{
        r = dao.getReportSummary();
    }catch(Exception e){
        dbError = e.getMessage();
    }

    List tv = new ArrayList();

    if(r != null && r.get("topViolations") != null){
        tv = (List) r.get("topViolations");
    }

    int totalDrivers = 0;
    int totalVehicles = 0;
    int totalViolations = 0;
    int totalFines = 0;

    double totalFineAmount = 0;

    int paid = 0;
    int unpaid = 0;
    int pending = 0;

    if(r != null){

        totalDrivers =
            ((Integer)r.get("totalDrivers")).intValue();

        totalVehicles =
            ((Integer)r.get("totalVehicles")).intValue();

        totalViolations =
            ((Integer)r.get("totalViolations")).intValue();

        totalFines =
            ((Integer)r.get("totalFines")).intValue();

        totalFineAmount =
            ((Double)r.get("totalFineAmount")).doubleValue();

        paid =
            ((Integer)r.get("paidFines")).intValue();

        unpaid =
            ((Integer)r.get("unpaidFines")).intValue();

        pending =
            ((Integer)r.get("pendingFines")).intValue();
    }

    int maxStat =
        Math.max(
            Math.max(totalDrivers,totalVehicles),
            Math.max(totalViolations,totalFines)
        );

    if(maxStat == 0){
        maxStat = 1;
    }

    int driverHeight =
        (totalDrivers * 100) / maxStat;

    int vehicleHeight =
        (totalVehicles * 100) / maxStat;

    int violationHeight =
        (totalViolations * 100) / maxStat;

    int fineHeight =
        (totalFines * 100) / maxStat;

    int paymentTotal = paid + unpaid + pending;

    int paidPct =
        paymentTotal == 0
        ? 0
        : (paid * 100 / paymentTotal);

    int unpaidPct =
        paymentTotal == 0
        ? 0
        : (unpaid * 100 / paymentTotal);

    int pendingPct =
        paymentTotal == 0
        ? 0
        : (pending * 100 / paymentTotal);
%>

<jsp:include page="header.jsp"/>

<style>

.dashboard-shell{
    display:flex;
    flex-direction:column;
    gap:28px;
}

/* HERO */

.hero-section{
    position:relative;
    overflow:hidden;
    border-radius:34px;
    min-height:360px;
    padding:50px;
    color:white;

    background:
        linear-gradient(
            rgba(15,23,42,.82),
            rgba(15,23,42,.82)
        ),
        url('https://images.unsplash.com/photo-1502877338535-766e1452684a?q=80&w=1800&auto=format&fit=crop');

    background-size:cover;
    background-position:center;
}

.hero-grid{
    display:grid;
    grid-template-columns:1.1fr .9fr;
    gap:30px;
    align-items:center;
}

@media(max-width:980px){

    .hero-grid{
        grid-template-columns:1fr;
    }
}

.hero-title{
    font-size:60px;
    line-height:1;
    font-weight:900;
    margin-bottom:22px;
}

.hero-title span{
    color:#60a5fa;
}

.hero-text{
    font-size:16px;
    line-height:1.8;
    color:#cbd5e1;
    max-width:650px;
    margin-bottom:28px;
}

.hero-actions{
    display:flex;
    flex-wrap:wrap;
    gap:16px;
}

.hero-btn{
    text-decoration:none;
    padding:15px 28px;
    border-radius:18px;
    font-weight:700;
    transition:.25s;
}

.primary-btn{
    background:#2563eb;
    color:white;
}

.secondary-btn{
    background:rgba(255,255,255,.12);
    color:white;
    border:1px solid rgba(255,255,255,.15);
}

.hero-btn:hover{
    transform:translateY(-4px);
}

/* STATUS */

.status-panel{
    background:rgba(255,255,255,.08);
    border:1px solid rgba(255,255,255,.12);
    backdrop-filter:blur(10px);
    border-radius:28px;
    padding:28px;
}

.status-title{
    font-size:20px;
    font-weight:800;
    margin-bottom:24px;
}

.status-row{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:18px;
}

.status-pill{
    background:rgba(34,197,94,.15);
    color:#4ade80;
    padding:8px 14px;
    border-radius:999px;
    font-size:12px;
    font-weight:700;
}

/* GRAPH SECTION */

.graph-section{
    background:white;
    border-radius:32px;
    padding:34px;
    box-shadow:0 10px 30px rgba(15,23,42,.05);
}

.section-head{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:30px;
    flex-wrap:wrap;
    gap:12px;
}

.section-head h2{
    font-size:28px;
    font-weight:900;
    color:#0f172a;
}

.section-head p{
    color:#64748b;
}

/* BAR CHART */

.big-chart{
    height:420px;
    display:flex;
    align-items:flex-end;
    justify-content:space-around;
    gap:24px;
    padding-top:20px;
}

.chart-item{
    flex:1;
    display:flex;
    flex-direction:column;
    align-items:center;
}

.chart-bar{
    width:100%;
    max-width:110px;
    border-radius:24px 24px 0 0;
    position:relative;
    transition:.3s;
    display:flex;
    align-items:flex-start;
    justify-content:center;
    padding-top:18px;
    color:white;
    font-weight:800;
    font-size:18px;
}

.chart-bar:hover{
    transform:translateY(-6px);
}

.driver-bar{
    height:<%= driverHeight + 120 %>px;
    background:linear-gradient(180deg,#3b82f6,#1d4ed8);
}

.vehicle-bar{
    height:<%= vehicleHeight + 120 %>px;
    background:linear-gradient(180deg,#10b981,#047857);
}

.violation-bar{
    height:<%= violationHeight + 120 %>px;
    background:linear-gradient(180deg,#f97316,#ea580c);
}

.fine-bar{
    height:<%= fineHeight + 120 %>px;
    background:linear-gradient(180deg,#ef4444,#b91c1c);
}

.chart-label{
    margin-top:18px;
    text-align:center;
}

.chart-label h4{
    font-size:16px;
    font-weight:800;
    margin-bottom:6px;
}

.chart-label p{
    color:#64748b;
    font-size:14px;
}

/* CONTENT GRID */

.content-grid{
    display:grid;
    grid-template-columns:1fr 1fr;
    gap:24px;
}

@media(max-width:1000px){

    .content-grid{
        grid-template-columns:1fr;
    }
}

/* CARDS */

.content-card{
    background:white;
    border-radius:32px;
    padding:32px;
    box-shadow:0 10px 30px rgba(15,23,42,.05);
}

/* REVENUE RING */

.revenue-ring-wrap{
    display:flex;
    justify-content:center;
    margin:20px 0 28px;
}

.revenue-ring{
    width:260px;
    height:260px;
    border-radius:50%;

    background:
        conic-gradient(
            #22c55e 0% <%= paidPct %>%,
            #ef4444 <%= paidPct %>% <%= paidPct + unpaidPct %>%,
            #facc15 <%= paidPct + unpaidPct %>% 100%);

    display:flex;
    align-items:center;
    justify-content:center;
}

.revenue-ring::before{
    content:'';
    width:170px;
    height:170px;
    background:white;
    border-radius:50%;
}

.revenue-center{
    position:absolute;
    text-align:center;
}

.revenue-amount{
    font-size:32px;
    font-weight:900;
    color:#0f172a;
}

.revenue-text{
    color:#64748b;
    font-size:13px;
}

/* LEGEND */

.legend-list{
    display:flex;
    flex-direction:column;
    gap:16px;
}

.legend-row{
    display:flex;
    justify-content:space-between;
    align-items:center;
}

.legend-left{
    display:flex;
    align-items:center;
    gap:12px;
}

.legend-dot{
    width:14px;
    height:14px;
    border-radius:50%;
}

/* VIOLATIONS CARDS */

.violation-stack{
    display:flex;
    flex-direction:column;
    gap:18px;
}

.violation-card{
    border-radius:24px;
    padding:22px;
    color:white;
    position:relative;
    overflow:hidden;
}

.violation-card:nth-child(1){
    background:linear-gradient(135deg,#7c3aed,#5b21b6);
}

.violation-card:nth-child(2){
    background:linear-gradient(135deg,#2563eb,#1d4ed8);
}

.violation-card:nth-child(3){
    background:linear-gradient(135deg,#ea580c,#c2410c);
}

.violation-card:nth-child(4){
    background:linear-gradient(135deg,#dc2626,#991b1b);
}

.violation-rank{
    font-size:12px;
    opacity:.8;
    margin-bottom:12px;
}

.violation-name{
    font-size:20px;
    font-weight:800;
    margin-bottom:8px;
}

.violation-count{
    font-size:34px;
    font-weight:900;
}

/* QUICK LINKS */

.quick-links{
    background:white;
    border-radius:32px;
    padding:34px;
    box-shadow:0 10px 30px rgba(15,23,42,.05);
}

.quick-grid{
    display:grid;
    grid-template-columns:repeat(auto-fit,minmax(230px,1fr));
    gap:20px;
}

.quick-link{
    text-decoration:none;
    color:#111827;
    background:#f8fafc;
    border:1px solid #e2e8f0;
    border-radius:26px;
    padding:28px;
    transition:.25s;
}

.quick-link:hover{
    transform:translateY(-6px);
    border-color:#2563eb;
}

.quick-icon{
    font-size:36px;
    margin-bottom:18px;
}

.quick-name{
    font-size:18px;
    font-weight:800;
    margin-bottom:10px;
}

.quick-desc{
    color:#64748b;
    line-height:1.7;
}

/* ERROR */

.error-box{
    background:#dc2626;
    color:white;
    padding:26px;
    border-radius:24px;
    font-weight:700;
}

</style>

<div class="dashboard-shell">

<% if(dbError != null){ %>

<div class="error-box">
    DATABASE ERROR:
    <%= dbError %>
</div>

<% } else { %>

<!-- HERO -->

<div class="hero-section">

    <div class="hero-grid">

        <div>

            <div class="hero-title">
                Smart Traffic
                <span>Command Center</span>
            </div>

            <div class="hero-text">
                Intelligent monitoring platform for traffic violations,
                fine collection analytics, vehicle management,
                and department reporting.
            </div>

            <div class="hero-actions">

                <a href="<%= request.getContextPath() %>/app/reports"
                   class="hero-btn primary-btn">
                    Open Reports
                </a>

                <a href="<%= request.getContextPath() %>/app/violations"
                   class="hero-btn secondary-btn">
                    Manage Violations
                </a>

                <a href="<%= request.getContextPath() %>/app/welcome"
                   class="hero-btn secondary-btn">
                    🏠 Welcome Page
                </a>

            </div>

        </div>

        <div class="status-panel">

            <div class="status-title">
                Live Department Status
            </div>

            <div class="status-row">
                <span>Database</span>
                <div class="status-pill">ONLINE</div>
            </div>

            <div class="status-row">
                <span>Monitoring</span>
                <div class="status-pill">ACTIVE</div>
            </div>

            <div class="status-row">
                <span>Fine Processing</span>
                <div class="status-pill">RUNNING</div>
            </div>

            <div class="status-row">
                <span>Reports</span>
                <div class="status-pill">AVAILABLE</div>
            </div>

        </div>

    </div>

</div>

<!-- BIG ANALYTICS GRAPH -->

<div class="graph-section">

    <div class="section-head">

        <div>
            <h2>Department Overview</h2>
            <p>System-wide operational statistics</p>
        </div>

    </div>

    <div class="big-chart">

        <div class="chart-item">

            <div class="chart-bar driver-bar">
                <%= totalDrivers %>
            </div>

            <div class="chart-label">
                <h4>Drivers</h4>
                <p>Registered profiles</p>
            </div>

        </div>

        <div class="chart-item">

            <div class="chart-bar vehicle-bar">
                <%= totalVehicles %>
            </div>

            <div class="chart-label">
                <h4>Vehicles</h4>
                <p>Tracked vehicles</p>
            </div>

        </div>

        <div class="chart-item">

            <div class="chart-bar violation-bar">
                <%= totalViolations %>
            </div>

            <div class="chart-label">
                <h4>Violations</h4>
                <p>Recorded offences</p>
            </div>

        </div>

        <div class="chart-item">

            <div class="chart-bar fine-bar">
                <%= totalFines %>
            </div>

            <div class="chart-label">
                <h4>Fines</h4>
                <p>Generated fines</p>
            </div>

        </div>

    </div>

</div>

<!-- CONTENT -->

<div class="content-grid">

    <!-- REVENUE -->

    <div class="content-card">

        <div class="section-head">

            <div>
                <h2>Revenue Collection</h2>
                <p>Fine payment distribution</p>
            </div>

        </div>

        <div class="revenue-ring-wrap">

            <div style="position:relative;">

                <div class="revenue-ring"></div>

                <div class="revenue-center">

                    <div class="revenue-amount">
                        R <%= String.format("%,.0f",totalFineAmount) %>
                    </div>

                    <div class="revenue-text">
                        Total Revenue
                    </div>

                </div>

            </div>

        </div>

        <div class="legend-list">

            <div class="legend-row">

                <div class="legend-left">

                    <div class="legend-dot"
                         style="background:#22c55e"></div>

                    Paid Fines

                </div>

                <strong><%= paid %></strong>

            </div>

            <div class="legend-row">

                <div class="legend-left">

                    <div class="legend-dot"
                         style="background:#ef4444"></div>

                    Unpaid Fines

                </div>

                <strong><%= unpaid %></strong>

            </div>

            <div class="legend-row">

                <div class="legend-left">

                    <div class="legend-dot"
                         style="background:#facc15"></div>

                    Pending Fines

                </div>

                <strong><%= pending %></strong>

            </div>

        </div>

    </div>

    <!-- VIOLATIONS -->

    <div class="content-card">

        <div class="section-head">

            <div>
                <h2>Top Violations</h2>
                <p>Most common traffic offences</p>
            </div>

        </div>

        <div class="violation-stack">

            <%
                for(int i=0;i<tv.size();i++){

                    Map row = (Map) tv.get(i);

                    int cnt =
                        ((Integer)row.get("count")).intValue();
            %>

            <div class="violation-card">

                <div class="violation-rank">
                    TOP <%= i + 1 %>
                </div>

                <div class="violation-name">
                    <%= row.get("type") %>
                </div>

                <div class="violation-count">
                    <%= cnt %>
                </div>

            </div>

            <% } %>

        </div>

    </div>

</div>

<!-- QUICK LINKS -->

<div class="quick-links">

    <div class="section-head">

        <div>
            <h2>Department Navigation</h2>
            <p>Quick access to system modules</p>
        </div>
        
        <%-- âââââââââââââââââââââââââââââââââââââââââââââââââââââââââââ
     ADMIN PDF REPORT BUTTONS
     Paste this block into dashboard.jsp, e.g. inside .hero-actions
     or as a new panel below the quick-links section.
     âââââââââââââââââââââââââââââââââââââââââââââââââââââââââââ --%>

<style>
.report-panel {
    background: white;
    border-radius: 32px;
    padding: 34px;
    box-shadow: 0 10px 30px rgba(15,23,42,.05);
}
.report-panel h2 {
    font-size: 26px;
    font-weight: 900;
    color: #0f172a;
    margin-bottom: 8px;
}
.report-panel p {
    color: #64748b;
    margin-bottom: 28px;
}
.report-btn-grid {
    display: grid;
    grid-template-columns: repeat(auto-fit, minmax(220px, 1fr));
    gap: 18px;
}
.rpt-btn {
    display: flex;
    align-items: center;
    gap: 14px;
    text-decoration: none;
    padding: 22px 24px;
    border-radius: 22px;
    font-weight: 700;
    font-size: 14px;
    transition: .25s;
    color: white;
}
.rpt-btn:hover {
    transform: translateY(-4px);
    box-shadow: 0 12px 28px rgba(0,0,0,.18);
}
.rpt-icon {
    font-size: 28px;
    flex-shrink: 0;
}
.rpt-text small {
    display: block;
    font-weight: 400;
    font-size: 12px;
    opacity: .85;
    margin-top: 3px;
}
/* Colours per report type */
.rpt-drivers   { background: linear-gradient(135deg, #2563eb, #1d4ed8); }
.rpt-violation { background: linear-gradient(135deg, #f97316, #ea580c); }
.rpt-summary   { background: linear-gradient(135deg, #7c3aed, #5b21b6); }

/* Violation type selector card */
.violation-selector {
    background: #fff7ed;
    border: 1px solid #fed7aa;
    border-radius: 22px;
    padding: 22px 24px;
    display: flex;
    align-items: center;
    gap: 14px;
    flex-wrap: wrap;
}
.violation-selector label {
    font-weight: 700;
    font-size: 14px;
    color: #9a3412;
    white-space: nowrap;
}
.violation-selector select {
    flex: 1;
    min-width: 180px;
    height: 42px;
    border: 1px solid #fed7aa;
    border-radius: 12px;
    padding: 0 14px;
    font-size: 14px;
    font-family: inherit;
    background: white;
    color: #0f172a;
}
.violation-selector select:focus {
    outline: none;
    border-color: #f97316;
    box-shadow: 0 0 0 3px rgba(249,115,22,.15);
}
.vio-go-btn {
    height: 42px;
    padding: 0 20px;
    border: none;
    border-radius: 12px;
    background: #ea580c;
    color: white;
    font-weight: 700;
    font-size: 14px;
    font-family: inherit;
    cursor: pointer;
    transition: .25s;
    white-space: nowrap;
}
.vio-go-btn:hover {
    background: #c2410c;
    transform: translateY(-2px);
}
</style>

<!-- âââ ADMIN PDF REPORTS PANEL âââââââââââââââââââââââââââââââ -->
<div class="report-panel">

    <h2>PDF Reports</h2>
    <p>Generate and download official department reports as PDF files.</p>

    <div class="report-btn-grid">

        <%-- Button 1: All Drivers --%>
        <a href="<%= request.getContextPath() %>/app/admin/report?type=drivers"
           target="_blank" class="rpt-btn rpt-drivers">
            <div class="rpt-icon">®</div>
            <div class="rpt-text">
                Driver Registry
                <small>All drivers + licence status</small>
            </div>
        </a>

        <%-- Button 2: Violation filter â opens inline selector --%>
        <div class="violation-selector">
            <div class="rpt-icon" style="font-size:24px;"></div>
            <label>By Violation:</label>
            <select id="vtypeSelect">
                <option value="">All Types</option>
                <option value="Speeding">Speeding</option>
                <option value="Running Red Light">Running Red Light</option>
                <option value="Illegal Parking">Illegal Parking</option>
                <option value="Driving Without Seatbelt">Driving Without Seatbelt</option>
                <option value="Drunk Driving">Drunk Driving</option>
                <option value="Using Phone While Driving">Using Phone While Driving</option>
            </select>
            <button class="vio-go-btn" onclick="openViolationReport()">
                Download PDF
            </button>
        </div>

        <%-- Button 3: Full Summary --%>
        <a href="<%= request.getContextPath() %>/app/admin/report?type=summary"
           target="_blank" class="rpt-btn rpt-summary">
            <div class="rpt-icon"></div>
            <div class="rpt-text">
                Full Summary Report
                <small>Stats + violations + offenders + drivers</small>
            </div>
        </a>

    </div>
</div>

<script>
function openViolationReport() {
    const ctx  = '<%= request.getContextPath() %>';
    const vtype = document.getElementById('vtypeSelect').value;
    const url   = ctx + '/app/admin/report?type=violation'
                + (vtype ? '&vtype=' + encodeURIComponent(vtype) : '');
    window.open(url, '_blank');
}
</script>


    </div>

    <div class="quick-grid">

        <a href="<%= request.getContextPath() %>/app/drivers"
           class="quick-link">

            <div class="quick-icon">👮</div>

            <div class="quick-name">
                Drivers
            </div>

            <div class="quick-desc">
                Manage registered driver profiles and records.
            </div>

        </a>

        <a href="<%= request.getContextPath() %>/app/vehicles"
           class="quick-link">

            <div class="quick-icon">🚘</div>

            <div class="quick-name">
                Vehicles
            </div>

            <div class="quick-desc">
                Monitor vehicle registrations and ownership.
            </div>

        </a>

        <a href="<%= request.getContextPath() %>/app/violations"
           class="quick-link">

            <div class="quick-icon">⚠️</div>

            <div class="quick-name">
                Violations
            </div>

            <div class="quick-desc">
                Track and manage traffic offences.
            </div>

        </a>

        <a href="<%= request.getContextPath() %>/app/fines"
           class="quick-link">

            <div class="quick-icon">💳</div>

            <div class="quick-name">
                Fines
            </div>

            <div class="quick-desc">
                Monitor fine payments and balances.
            </div>

        </a>

        <a href="<%= request.getContextPath() %>/app/reports"
           class="quick-link">

            <div class="quick-icon">📊</div>

            <div class="quick-name">
                Reports
            </div>

            <div class="quick-desc">
                Generate analytics and department reports.
            </div>

        </a>

    </div>

</div>

<% } %>

</div>

<jsp:include page="footer.jsp"/>