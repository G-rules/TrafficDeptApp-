<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="java.util.*" %>

<%
    Map r = (Map) request.getAttribute("report");
    String ctx = request.getContextPath();

    if (r == null) {
        response.sendRedirect(ctx + "/app/reports");
        return;
    }

    List tv = (List) r.get("topViolations");
    if (tv == null) tv = new ArrayList();

    List to = (List) r.get("topOffenders");
    if (to == null) to = new ArrayList();

    int totalDrivers    = ((Integer) r.get("totalDrivers")).intValue();
    int totalVehicles   = ((Integer) r.get("totalVehicles")).intValue();
    int totalViolations = ((Integer) r.get("totalViolations")).intValue();
    int totalFines      = ((Integer) r.get("totalFines")).intValue();

    double totalFineAmount =
            ((Double) r.get("totalFineAmount")).doubleValue();

    int paid    = ((Integer) r.get("paidFines")).intValue();
    int unpaid  = ((Integer) r.get("unpaidFines")).intValue();
    int pending = ((Integer) r.get("pendingFines")).intValue();

    int paymentTotal = paid + unpaid + pending;

    int paidPct =
            paymentTotal > 0
            ? paid * 100 / paymentTotal
            : 0;

    int unpaidPct =
            paymentTotal > 0
            ? unpaid * 100 / paymentTotal
            : 0;

    int pendingPct =
            paymentTotal > 0
            ? pending * 100 / paymentTotal
            : 0;
%>

<jsp:include page="header.jsp"/>

<!-- PDF export libraries -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/html2canvas/1.4.1/html2canvas.min.js"></script>
<script src="https://cdnjs.cloudflare.com/ajax/libs/jspdf/2.5.1/jspdf.umd.min.js"></script>

<style>

/* ── PDF DOWNLOAD BUTTON ── */

.pdf-toolbar {
    display: flex;
    justify-content: flex-end;
    margin-bottom: 4px;
}

.btn-pdf {
    display: inline-flex;
    align-items: center;
    gap: 10px;
    background: linear-gradient(135deg, #4f46e5, #7c3aed);
    color: white;
    border: none;
    border-radius: 999px;
    padding: 14px 28px;
    font-size: 15px;
    font-weight: 700;
    cursor: pointer;
    box-shadow: 0 6px 24px rgba(79, 70, 229, .35);
    transition: .2s;
}

.btn-pdf:hover {
    transform: translateY(-2px);
    box-shadow: 0 10px 30px rgba(79, 70, 229, .45);
}

.btn-pdf:disabled {
    opacity: .65;
    cursor: not-allowed;
    transform: none;
}

.btn-pdf svg {
    flex-shrink: 0;
}

/* ── SPINNER ── */

@keyframes spin { to { transform: rotate(360deg); } }

.spinner {
    width: 18px;
    height: 18px;
    border: 3px solid rgba(255,255,255,.35);
    border-top-color: white;
    border-radius: 50%;
    animation: spin .7s linear infinite;
    display: none;
}

.btn-pdf.loading .spinner { display: block; }
.btn-pdf.loading .btn-icon { display: none; }

/* ── REST OF STYLES (unchanged) ── */

.report-wrapper{
    display:flex;
    flex-direction:column;
    gap:28px;
}

.hero{
    background:linear-gradient(135deg,#0f172a,#1e293b);
    border-radius:32px;
    padding:50px;
    color:white;
    position:relative;
    overflow:hidden;
}

.hero::before{
    content:'';
    position:absolute;
    width:380px;
    height:380px;
    border-radius:50%;
    background:rgba(255,255,255,.05);
    right:-120px;
    top:-120px;
}

.hero-content{
    position:relative;
    z-index:2;
}

.hero h1{
    font-size:52px;
    font-weight:800;
    margin-bottom:18px;
}

.hero p{
    color:#cbd5e1;
    max-width:760px;
    line-height:1.8;
    font-size:16px;
}

.overview-card{
    background:white;
    border-radius:30px;
    padding:35px;
    box-shadow:0 10px 35px rgba(0,0,0,.05);
}

.section-title{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:35px;
    flex-wrap:wrap;
    gap:10px;
}

.section-title h2{
    font-size:26px;
    font-weight:800;
    color:#0f172a;
}

.section-title span{
    color:#64748b;
    font-size:14px;
}

.big-bars{
    display:flex;
    align-items:flex-end;
    justify-content:space-between;
    gap:24px;
    min-height:380px;
}

.big-bar-item{
    flex:1;
    display:flex;
    flex-direction:column;
    align-items:center;
    gap:20px;
}

.big-bar{
    width:100%;
    max-width:120px;
    border-radius:26px 26px 10px 10px;
    position:relative;
    display:flex;
    align-items:flex-start;
    justify-content:center;
    color:white;
    font-size:34px;
    font-weight:800;
    padding-top:20px;
    transition:.3s;
}

.big-bar:hover{ transform:translateY(-8px); }

.bar-drivers   { background:linear-gradient(180deg,#3b82f6,#1d4ed8); }
.bar-vehicles  { background:linear-gradient(180deg,#22c55e,#15803d); }
.bar-violations{ background:linear-gradient(180deg,#f97316,#ea580c); }
.bar-fines     { background:linear-gradient(180deg,#ef4444,#b91c1c); }

.bar-label{ text-align:center; }
.bar-label h3{ font-size:17px; margin-bottom:6px; color:#0f172a; }
.bar-label p{ font-size:13px; color:#64748b; line-height:1.5; }

.grid-layout{
    display:grid;
    grid-template-columns:1fr 1fr;
    gap:24px;
}

@media(max-width:1000px){
    .grid-layout{ grid-template-columns:1fr; }
    .hero h1{ font-size:38px; }
    .big-bars{ gap:14px; }
    .big-bar{ max-width:80px; }
}

.card{
    background:white;
    border-radius:28px;
    padding:30px;
    box-shadow:0 10px 35px rgba(0,0,0,.05);
}

.revenue-modern{ background:linear-gradient(135deg,#ffffff,#f8fafc); }

.revenue-circle-area{
    display:flex;
    align-items:center;
    justify-content:space-between;
    gap:30px;
    flex-wrap:wrap;
}

.revenue-circle{
    width:280px;
    height:280px;
    border-radius:50%;
    background:conic-gradient(
        #22c55e 0% <%= paidPct %>%,
        #ef4444 <%= paidPct %>% <%= paidPct + unpaidPct %>%,
        #facc15 <%= paidPct + unpaidPct %>% 100%);
    display:flex;
    align-items:center;
    justify-content:center;
    position:relative;
    flex-shrink:0;
}

.revenue-circle::before{
    content:'';
    position:absolute;
    width:180px;
    height:180px;
    border-radius:50%;
    background:white;
}

.revenue-inner{
    position:relative;
    z-index:2;
    text-align:center;
}

.revenue-inner h3{ font-size:34px; font-weight:800; color:#0f172a; margin-bottom:8px; }
.revenue-inner p{ color:#64748b; font-size:14px; }

.revenue-side-stats{ flex:1; display:flex; flex-direction:column; gap:18px; }

.rev-stat{ border-radius:22px; padding:22px; }
.rev-stat h2{ font-size:38px; margin:14px 0 10px; }
.rev-stat p{ font-size:13px; line-height:1.6; }

.rev-top{ display:flex; align-items:center; gap:10px; font-weight:700; font-size:14px; }
.rev-dot{ width:12px; height:12px; border-radius:50%; }

.paid-stat   { background:#dcfce7; }
.paid-stat .rev-dot { background:#16a34a; }
.unpaid-stat { background:#fee2e2; }
.unpaid-stat .rev-dot { background:#dc2626; }
.pending-stat{ background:#fef9c3; }
.pending-stat .rev-dot { background:#ca8a04; }

.violations-modern{ background:linear-gradient(135deg,#ffffff,#f8fafc); }

.violation-cards-wrap{ display:flex; flex-direction:column; gap:18px; }

.violation-box{
    display:flex;
    justify-content:space-between;
    align-items:center;
    gap:20px;
    padding:20px;
    border-radius:22px;
    background:#f8fafc;
    border:1px solid #e2e8f0;
    transition:.25s;
}

.violation-box:hover{ transform:translateY(-4px); border-color:#6366f1; }

.vio-left{ display:flex; align-items:center; gap:16px; }

.vio-rank{
    width:48px;
    height:48px;
    border-radius:16px;
    background:linear-gradient(135deg,#6366f1,#8b5cf6);
    color:white;
    display:flex;
    align-items:center;
    justify-content:center;
    font-weight:800;
}

.vio-name{ font-size:16px; font-weight:700; color:#0f172a; margin-bottom:5px; }
.vio-sub{ color:#64748b; font-size:13px; }
.vio-right{ width:220px; }
.vio-number{ text-align:right; font-size:24px; font-weight:800; color:#4f46e5; margin-bottom:10px; }
.mini-meter{ height:10px; background:#e2e8f0; border-radius:999px; overflow:hidden; }
.mini-fill{ height:100%; border-radius:999px; background:linear-gradient(90deg,#6366f1,#8b5cf6); }

.offender-list{ display:flex; flex-direction:column; gap:18px; }

.offender{
    display:flex;
    align-items:center;
    justify-content:space-between;
    padding:18px;
    border-radius:18px;
    background:#f8fafc;
}

.offender-left{ display:flex; align-items:center; gap:14px; }

.avatar{
    width:52px;
    height:52px;
    border-radius:50%;
    background:linear-gradient(135deg,#4f46e5,#7c3aed);
    display:flex;
    align-items:center;
    justify-content:center;
    color:white;
    font-weight:800;
}

.offender-name{ font-weight:700; color:#0f172a; margin-bottom:5px; }
.offender-text{ color:#64748b; font-size:13px; }

.case-badge{
    background:#fee2e2;
    color:#dc2626;
    padding:10px 16px;
    border-radius:999px;
    font-size:12px;
    font-weight:700;
}

@media(max-width:768px){
    .revenue-circle-area{ flex-direction:column; }
    .violation-box{ flex-direction:column; align-items:flex-start; }
    .vio-right{ width:100%; }
}

/* Hide toolbar when printing / capturing */
@media print { .pdf-toolbar { display: none !important; } }

</style>

<div class="pdf-toolbar">
    <button class="btn-pdf" id="btnDownloadPdf" onclick="downloadReportPdf()">
        <svg class="btn-icon" xmlns="http://www.w3.org/2000/svg" width="18" height="18"
             viewBox="0 0 24 24" fill="none" stroke="currentColor"
             stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round">
            <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4"/>
            <polyline points="7 10 12 15 17 10"/>
            <line x1="12" y1="15" x2="12" y2="3"/>
        </svg>
        <div class="spinner"></div>
        Download PDF Report
    </button>
</div>

<div class="report-wrapper" id="reportContent">

    <!-- HERO -->
    <div class="hero">
        <div class="hero-content">
            <h1>Traffic Analytics Centre</h1>
            <p>
                Comprehensive reporting dashboard for monitoring
                traffic violations, driver activity, vehicle records,
                fine collections and department performance statistics.
            </p>
        </div>
    </div>

    <!-- OVERVIEW GRAPH -->
    <div class="overview-card">
        <div class="section-title">
            <h2>Department Overview</h2>
            <span>Live statistical comparison</span>
        </div>

        <%
            int maxMetric = totalDrivers;
            if(totalVehicles   > maxMetric) maxMetric = totalVehicles;
            if(totalViolations > maxMetric) maxMetric = totalViolations;
            if(totalFines      > maxMetric) maxMetric = totalFines;

            int driverHeight    = maxMetric == 0 ? 80 : totalDrivers    * 260 / maxMetric + 80;
            int vehicleHeight   = maxMetric == 0 ? 80 : totalVehicles   * 260 / maxMetric + 80;
            int violationHeight = maxMetric == 0 ? 80 : totalViolations * 260 / maxMetric + 80;
            int fineHeight      = maxMetric == 0 ? 80 : totalFines      * 260 / maxMetric + 80;
        %>

        <div class="big-bars">

            <div class="big-bar-item">
                <div class="big-bar bar-drivers" style="height:<%= driverHeight %>px">
                    <%= totalDrivers %>
                </div>
                <div class="bar-label">
                    <h3>Drivers</h3>
                    <p>Registered driver profiles</p>
                </div>
            </div>

            <div class="big-bar-item">
                <div class="big-bar bar-vehicles" style="height:<%= vehicleHeight %>px">
                    <%= totalVehicles %>
                </div>
                <div class="bar-label">
                    <h3>Vehicles</h3>
                    <p>Active monitored vehicles</p>
                </div>
            </div>

            <div class="big-bar-item">
                <div class="big-bar bar-violations" style="height:<%= violationHeight %>px">
                    <%= totalViolations %>
                </div>
                <div class="bar-label">
                    <h3>Violations</h3>
                    <p>Recorded traffic offences</p>
                </div>
            </div>

            <div class="big-bar-item">
                <div class="big-bar bar-fines" style="height:<%= fineHeight %>px">
                    <%= totalFines %>
                </div>
                <div class="bar-label">
                    <h3>Fines</h3>
                    <p>Processed fine records</p>
                </div>
            </div>

        </div>
    </div>

    <!-- GRID -->
    <div class="grid-layout">

        <!-- TOP VIOLATIONS -->
        <div class="card violations-modern">
            <div class="section-title">
                <h2>Top Violations</h2>
                <span>Violation distribution</span>
            </div>
            <div class="violation-cards-wrap">
                <%
                    int maxV = tv.isEmpty() ? 1
                        : ((Integer)((Map)tv.get(0)).get("count")).intValue();

                    for(int i = 0; i < tv.size(); i++){
                        Map row   = (Map) tv.get(i);
                        int count = ((Integer) row.get("count")).intValue();
                        int percent = maxV == 0 ? 0 : count * 100 / maxV;
                %>
                <div class="violation-box">
                    <div class="vio-left">
                        <div class="vio-rank">#<%= i + 1 %></div>
                        <div>
                            <div class="vio-name"><%= row.get("type") %></div>
                            <div class="vio-sub">Traffic offence category</div>
                        </div>
                    </div>
                    <div class="vio-right">
                        <div class="vio-number"><%= count %></div>
                        <div class="mini-meter">
                            <div class="mini-fill" style="width:<%= percent %>%"></div>
                        </div>
                    </div>
                </div>
                <% } %>
            </div>
        </div>

        <!-- REVENUE -->
        <div class="card revenue-modern">
            <div class="section-title">
                <h2>Revenue Collection</h2>
                <span>Financial overview</span>
            </div>
            <div class="revenue-circle-area">
                <div class="revenue-circle">
                    <div class="revenue-inner">
                        <h3>R <%= String.format("%,.0f", totalFineAmount) %></h3>
                        <p>Total Revenue</p>
                    </div>
                </div>
                <div class="revenue-side-stats">
                    <div class="rev-stat paid-stat">
                        <div class="rev-top"><span class="rev-dot"></span>Paid</div>
                        <h2><%= paid %></h2>
                        <p>Successfully processed fines</p>
                    </div>
                    <div class="rev-stat unpaid-stat">
                        <div class="rev-top"><span class="rev-dot"></span>Unpaid</div>
                        <h2><%= unpaid %></h2>
                        <p>Outstanding fine payments</p>
                    </div>
                    <div class="rev-stat pending-stat">
                        <div class="rev-top"><span class="rev-dot"></span>Pending</div>
                        <h2><%= pending %></h2>
                        <p>Awaiting processing</p>
                    </div>
                </div>
            </div>
        </div>

    </div>

    <!-- OFFENDERS -->
    <div class="card">
        <div class="section-title">
            <h2>Top Offenders</h2>
            <span>Driver activity</span>
        </div>
        <div class="offender-list">
            <%
                for(int i = 0; i < to.size(); i++){
                    Map row  = (Map) to.get(i);
                    String name = (String) row.get("name");
                    int count   = ((Integer) row.get("count")).intValue();

                    String initials = "";
                    String[] parts  = name.split(" ");
                    for(int j = 0; j < parts.length; j++){
                        if(!parts[j].isEmpty()) initials += parts[j].charAt(0);
                    }
                    if(initials.length() > 2) initials = initials.substring(0, 2);
            %>
            <div class="offender">
                <div class="offender-left">
                    <div class="avatar"><%= initials.toUpperCase() %></div>
                    <div>
                        <div class="offender-name"><%= name %></div>
                        <div class="offender-text">Repeated traffic offender</div>
                    </div>
                </div>
                <div class="case-badge"><%= count %> Case<%= count != 1 ? "s" : "" %></div>
            </div>
            <% } %>
        </div>
    </div>

</div><!-- /#reportContent -->

<script>
async function downloadReportPdf() {
    const btn = document.getElementById('btnDownloadPdf');
    btn.disabled = true;
    btn.classList.add('loading');
    btn.querySelector('.btn-icon') && (btn.querySelector('.btn-icon').style.display = 'none');

    try {
        const { jsPDF } = window.jspdf;

        const reportEl = document.getElementById('reportContent');

        // Capture the report at 2× resolution for crisp output
        const canvas = await html2canvas(reportEl, {
            scale: 2,
            useCORS: true,
            backgroundColor: '#f1f5f9',   // match page background
            logging: false
        });

        const imgData   = canvas.toDataURL('image/png');
        const imgWidth  = canvas.width;
        const imgHeight = canvas.height;

        // A4 in points (72dpi): 595.28 × 841.89
        const pdfW = 595.28;
        const pdfH = (imgHeight * pdfW) / imgWidth;   // keep aspect ratio

        const pdf = new jsPDF({
            orientation: pdfH > pdfW ? 'portrait' : 'landscape',
            unit: 'pt',
            format: [pdfW, pdfH]
        });

        pdf.addImage(imgData, 'PNG', 0, 0, pdfW, pdfH, '', 'FAST');

        // Build a timestamped filename
        const now  = new Date();
        const ts   = now.toISOString().slice(0, 10);   // e.g. 2025-07-01
        pdf.save('traffic-report-' + ts + '.pdf');

    } catch (err) {
        console.error('PDF export failed:', err);
        alert('Could not generate PDF. Please try again.');
    } finally {
        btn.disabled = false;
        btn.classList.remove('loading');
    }
}
</script>

<jsp:include page="footer.jsp"/>
