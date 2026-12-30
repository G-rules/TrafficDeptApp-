<%-- ═══════════════════════════════════════════════════════════
     ADMIN PDF REPORT BUTTONS
     Paste this block into dashboard.jsp, e.g. inside .hero-actions
     or as a new panel below the quick-links section.
     ═══════════════════════════════════════════════════════════ --%>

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

<!-- ═══ ADMIN PDF REPORTS PANEL ═══════════════════════════════ -->
<div class="report-panel">

    <h2> PDF Reports</h2>
    <p>Generate and download official department reports as PDF files.</p>

    <div class="report-btn-grid">

        <%-- Button 1: All Drivers --%>
        <a href="<%= request.getContextPath() %>/app/admin/report?type=drivers"
           target="_blank" class="rpt-btn rpt-drivers">
            <div class="rpt-icon">�</div>
            <div class="rpt-text">
                Driver Registry
                <small>All drivers + licence status</small>
            </div>
        </a>

        <%-- Button 2: Violation filter — opens inline selector --%>
        <div class="violation-selector">
            <div class="rpt-icon" style="font-size:24px;">⚠️</div>
            <label>By Violation:</label>
            <select id="vtypeSelect">
                <option value=""> All Types </option>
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
