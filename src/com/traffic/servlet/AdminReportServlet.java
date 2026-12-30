package com.traffic.servlet;

import com.traffic.dao.TrafficDAO;
import com.traffic.model.*;
import com.itextpdf.text.BaseColor;
import com.itextpdf.text.Document;
import com.itextpdf.text.DocumentException;
import com.itextpdf.text.Element;
import com.itextpdf.text.Font;
import com.itextpdf.text.PageSize;
import com.itextpdf.text.Paragraph;
import com.itextpdf.text.Phrase;
import com.itextpdf.text.Rectangle;
import com.itextpdf.text.pdf.ColumnText;
import com.itextpdf.text.pdf.PdfContentByte;
import com.itextpdf.text.pdf.PdfPageEventHelper;
import com.itextpdf.text.pdf.PdfPCell;
import com.itextpdf.text.pdf.PdfPTable;
import com.itextpdf.text.pdf.PdfWriter;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.*;

/**
 * GET /app/admin/report?type=drivers          → All drivers + licence status
 * GET /app/admin/report?type=violation&vtype= → Drivers by violation type
 * GET /app/admin/report?type=summary          → Full system summary
 */
@WebServlet("/app/admin/report")
public class AdminReportServlet extends HttpServlet {

    // ── Palette ──────────────────────────────────────────────────────
    private static final BaseColor NAVY     = new BaseColor(15,  23,  42);
    private static final BaseColor BLUE     = new BaseColor(37,  99, 235);
    private static final BaseColor LIGHT_BG = new BaseColor(241, 245, 249);
    private static final BaseColor BORDER   = new BaseColor(226, 232, 240);
    private static final BaseColor GREEN    = new BaseColor(22,  163,  74);
    private static final BaseColor RED      = new BaseColor(220,  38,  38);
    private static final BaseColor AMBER    = new BaseColor(180, 135,  20);
    private static final BaseColor PURPLE   = new BaseColor(109,  40, 217);
    private static final BaseColor MUTED    = new BaseColor(100, 116, 139);
    private static final BaseColor WHITE    = BaseColor.WHITE;

    // ── Fonts ─────────────────────────────────────────────────────────
    private Font fTitle()  { return new Font(Font.FontFamily.HELVETICA, 22, Font.BOLD,   WHITE); }
    private Font fSub()    { return new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, new BaseColor(219,234,254)); }
    private Font fH2()     { return new Font(Font.FontFamily.HELVETICA, 14, Font.BOLD,   NAVY); }
    private Font fLabel()  { return new Font(Font.FontFamily.HELVETICA,  9, Font.BOLD,   MUTED); }
    private Font fValue()  { return new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD,   NAVY); }
    private Font fTHead()  { return new Font(Font.FontFamily.HELVETICA,  9, Font.BOLD,   WHITE); }
    private Font fTCell()  { return new Font(Font.FontFamily.HELVETICA,  9, Font.NORMAL, NAVY); }
    private Font fFooter() { return new Font(Font.FontFamily.HELVETICA,  8, Font.NORMAL, MUTED); }
    private Font fItalic() { return new Font(Font.FontFamily.HELVETICA, 10, Font.ITALIC, MUTED); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        // Auth check
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }
        String role = (String) session.getAttribute("userRole");
        if (!"ADMIN".equalsIgnoreCase(role) && !"MANAGER".equalsIgnoreCase(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String type   = req.getParameter("type");
        String vtype  = req.getParameter("vtype"); // for violation filter
        if (type == null) type = "summary";

        TrafficDAO dao = new TrafficDAO();
        resp.setContentType("application/pdf");

        try {
            Document doc = new Document(PageSize.A4, 40, 40, 40, 60);

            String filename;
            switch (type) {
                case "drivers":   filename = "admin-drivers-report.pdf";   break;
                case "violation": filename = "admin-violation-report.pdf"; break;
                default:          filename = "admin-summary-report.pdf";
            }
            resp.setHeader("Content-Disposition", "inline; filename=\"" + filename + "\"");

            PdfWriter writer = PdfWriter.getInstance(doc, resp.getOutputStream());
            writer.setPageEvent(new FooterEvent(role));
            doc.open();

            switch (type) {
                case "drivers":
                    buildDriversReport(doc, dao);
                    break;
                case "violation":
                    buildViolationReport(doc, dao, vtype);
                    break;
                default:
                    buildSummaryReport(doc, dao);
            }

            doc.close();

        } catch (DocumentException e) {
            throw new IOException("PDF generation failed: " + e.getMessage(), e);
        } catch (Exception e) {
            throw new IOException("Data error: " + e.getMessage(), e);
        }
    }

    // ════════════════════════════════════════════════════════════════
    //  REPORT 1 — All Drivers + Licence Status
    // ════════════════════════════════════════════════════════════════
    private void buildDriversReport(Document doc, TrafficDAO dao)
            throws Exception {

        List<Driver> drivers = dao.getAllDrivers();
        String today = today();

        // Header
        addBanner(doc, "Driver Registry Report",
                  "All registered drivers and licence information  ·  " + today, NAVY);

        // Stats row
        long valid     = drivers.stream().filter(d -> "Valid".equalsIgnoreCase(d.getLicenceStatus())).count();
        long expired   = drivers.stream().filter(d -> "Expired".equalsIgnoreCase(d.getLicenceStatus())).count();
        long suspended = drivers.stream().filter(d -> "Suspended".equalsIgnoreCase(d.getLicenceStatus())).count();

        PdfPTable stats = new PdfPTable(3);
        stats.setWidthPercentage(100);
        stats.setSpacingAfter(22);
        addStatCell(stats, "VALID LICENCES",     String.valueOf(valid),     GREEN);
        addStatCell(stats, "EXPIRED LICENCES",   String.valueOf(expired),   RED);
        addStatCell(stats, "SUSPENDED LICENCES", String.valueOf(suspended), AMBER);
        doc.add(stats);

        doc.add(sectionTitle("Driver Records  (" + drivers.size() + " total)"));

        // Table
        PdfPTable table = new PdfPTable(new float[]{1.2f, 2.5f, 2f, 2f, 2f, 1.8f});
        table.setWidthPercentage(100);
        addTableHeader(table, "Driver ID", "Full Name", "Phone", "Licence No.", "Expiry Date", "Status");

        boolean alt = false;
        for (Driver d : drivers) {
            BaseColor bg = alt ? LIGHT_BG : WHITE;

            String licStatus = d.getLicenceStatus() != null ? d.getLicenceStatus() : "—";
            BaseColor pillBg = GREEN;
            if ("Expired".equalsIgnoreCase(licStatus))   pillBg = RED;
            if ("Suspended".equalsIgnoreCase(licStatus)) pillBg = AMBER;

            table.addCell(styledCell(d.getDriverId(), bg));
            table.addCell(styledCell(d.getFirstName() + " " + d.getLastName(), bg));
            table.addCell(styledCell(d.getPhoneNumber(), bg));
            table.addCell(styledCell(nvl(d.getLicenceNumber()), bg));
            table.addCell(styledCell(nvl(d.getLicenceExpiryDateStr()), bg));
            table.addCell(pillCell(licStatus, pillBg));
            alt = !alt;
        }
        doc.add(table);
    }

    // ════════════════════════════════════════════════════════════════
    //  REPORT 2 — Drivers by Violation Type
    // ════════════════════════════════════════════════════════════════
    private void buildViolationReport(Document doc, TrafficDAO dao, String vtype)
            throws Exception {

        String today = today();
        String heading = vtype != null && !vtype.isEmpty()
                ? "Violation Report: " + vtype
                : "All Violations Report";

        addBanner(doc, heading,
                  "Drivers with recorded violations  ·  " + today, PURPLE);

        // Get all violations, optionally filtered
        List<Violation> violations = dao.getAllViolations();
        if (vtype != null && !vtype.isEmpty()) {
            List<Violation> filtered = new ArrayList<>();
            for (Violation v : violations)
                if (vtype.equalsIgnoreCase(v.getViolationType())) filtered.add(v);
            violations = filtered;
        }

        // Stat
        PdfPTable stats = new PdfPTable(2);
        stats.setWidthPercentage(60);
        stats.setHorizontalAlignment(Element.ALIGN_LEFT);
        stats.setSpacingAfter(22);
        addStatCell(stats, "MATCHING VIOLATIONS", String.valueOf(violations.size()), PURPLE);
        addStatCell(stats, "FILTER",
                vtype != null && !vtype.isEmpty() ? vtype.toUpperCase() : "ALL TYPES", NAVY);
        doc.add(stats);

        if (violations.isEmpty()) {
            doc.add(emptyNote("No violations found" +
                    (vtype != null && !vtype.isEmpty() ? " for type: " + vtype : "") + "."));
            return;
        }

        doc.add(sectionTitle("Violation Records"));

        PdfPTable table = new PdfPTable(new float[]{1.5f, 1.5f, 3f, 3f, 2f});
        table.setWidthPercentage(100);
        addTableHeader(table, "Violation ID", "Driver ID", "Driver Name", "Violation Type", "Date");

        boolean alt = false;
        for (Violation v : violations) {
            BaseColor bg = alt ? LIGHT_BG : WHITE;
            table.addCell(styledCell(v.getViolationId(), bg));
            table.addCell(styledCell(v.getDriverId(), bg));
            table.addCell(styledCell(nvl(v.getDriverName()), bg));
            table.addCell(styledCell(v.getViolationType(), bg));
            table.addCell(styledCell(nvl(v.getViolationDate()), bg));
            alt = !alt;
        }
        doc.add(table);

        // Fines section
        doc.add(sectionTitle("Associated Fines"));

        List<Fine> allFines = dao.getAllFines();
        // Filter fines whose violation_type matches
        List<Fine> matchedFines = new ArrayList<>();
        Set<String> violationIds = new HashSet<>();
        for (Violation v : violations) violationIds.add(v.getViolationId());
        for (Fine f : allFines)
            if (violationIds.contains(f.getViolationId())) matchedFines.add(f);

        if (matchedFines.isEmpty()) {
            doc.add(emptyNote("No fines associated with these violations."));
        } else {
            PdfPTable ft = new PdfPTable(new float[]{1.5f, 2f, 2f, 2f, 2f});
            ft.setWidthPercentage(100);
            addTableHeader(ft, "Fine ID", "Driver", "Amount", "Status", "Due Date");

            boolean altF = false;
            for (Fine f : matchedFines) {
                BaseColor bg = altF ? LIGHT_BG : WHITE;
                String status = f.getPaymentStatus();
                BaseColor pillBg = GREEN;
                if ("UNPAID".equalsIgnoreCase(status))  pillBg = RED;
                if ("PENDING".equalsIgnoreCase(status)) pillBg = AMBER;

                ft.addCell(styledCell(f.getFineId(), bg));
                ft.addCell(styledCell(nvl(f.getDriverName()), bg));
                ft.addCell(styledCell("R " + String.format("%,.2f", f.getAmount()), bg));
                ft.addCell(pillCell(status, pillBg));
                ft.addCell(styledCell(nvl(f.getDueDate()), bg));
                altF = !altF;
            }
            doc.add(ft);
        }
    }

    // ════════════════════════════════════════════════════════════════
    //  REPORT 3 — Full System Summary
    // ════════════════════════════════════════════════════════════════
    private void buildSummaryReport(Document doc, TrafficDAO dao)
            throws Exception {

        String today = today();
        Map<String, Object> r = dao.getReportSummary();

        addBanner(doc, "Department Summary Report",
                  "Complete system overview  ·  " + today, BLUE);

        int totalDrivers    = (Integer) r.get("totalDrivers");
        int totalVehicles   = (Integer) r.get("totalVehicles");
        int totalViolations = (Integer) r.get("totalViolations");
        int totalFines      = (Integer) r.get("totalFines");
        double totalAmount  = (Double)  r.get("totalFineAmount");
        int paid            = (Integer) r.get("paidFines");
        int unpaid          = (Integer) r.get("unpaidFines");
        int pending         = (Integer) r.get("pendingFines");

        // ── Stats grid ──────────────────────────────────────────────
        doc.add(sectionTitle("System Overview"));
        PdfPTable statsTop = new PdfPTable(4);
        statsTop.setWidthPercentage(100);
        statsTop.setSpacingAfter(22);
        addStatCell(statsTop, "DRIVERS",    String.valueOf(totalDrivers),    BLUE);
        addStatCell(statsTop, "VEHICLES",   String.valueOf(totalVehicles),   GREEN);
        addStatCell(statsTop, "VIOLATIONS", String.valueOf(totalViolations), AMBER);
        addStatCell(statsTop, "FINES",      String.valueOf(totalFines),      RED);
        doc.add(statsTop);

        // ── Revenue ─────────────────────────────────────────────────
        doc.add(sectionTitle("Revenue & Fine Collection"));
        PdfPTable revenue = new PdfPTable(4);
        revenue.setWidthPercentage(100);
        revenue.setSpacingAfter(22);
        addStatCell(revenue, "TOTAL REVENUE",  "R " + String.format("%,.2f", totalAmount), NAVY);
        addStatCell(revenue, "PAID",           String.valueOf(paid),    GREEN);
        addStatCell(revenue, "UNPAID",         String.valueOf(unpaid),  RED);
        addStatCell(revenue, "PENDING",        String.valueOf(pending), AMBER);
        doc.add(revenue);

        // ── Top violations ──────────────────────────────────────────
        doc.add(sectionTitle("Top Violation Types"));
        List<Map<String, Object>> tv = (List<Map<String, Object>>) r.get("topViolations");
        if (tv == null || tv.isEmpty()) {
            doc.add(emptyNote("No violation data available."));
        } else {
            PdfPTable vt = new PdfPTable(new float[]{1f, 4f, 2f});
            vt.setWidthPercentage(100);
            vt.setSpacingAfter(22);
            addTableHeader(vt, "Rank", "Violation Type", "Count");
            boolean alt = false;
            for (int i = 0; i < tv.size(); i++) {
                Map<String, Object> row = tv.get(i);
                BaseColor bg = alt ? LIGHT_BG : WHITE;
                vt.addCell(styledCell("#" + (i + 1), bg));
                vt.addCell(styledCell((String) row.get("type"), bg));
                vt.addCell(styledCell(String.valueOf(row.get("count")), bg));
                alt = !alt;
            }
            doc.add(vt);
        }

        // ── Top offenders ────────────────────────────────────────────
        doc.add(sectionTitle("Top Offenders"));
        List<Map<String, Object>> to = (List<Map<String, Object>>) r.get("topOffenders");
        if (to == null || to.isEmpty()) {
            doc.add(emptyNote("No offender data available."));
        } else {
            PdfPTable ot = new PdfPTable(new float[]{1f, 4f, 2f});
            ot.setWidthPercentage(100);
            ot.setSpacingAfter(22);
            addTableHeader(ot, "Rank", "Driver Name", "Violations");
            boolean alt = false;
            for (int i = 0; i < to.size(); i++) {
                Map<String, Object> row = to.get(i);
                BaseColor bg = alt ? LIGHT_BG : WHITE;
                ot.addCell(styledCell("#" + (i + 1), bg));
                ot.addCell(styledCell((String) row.get("name"), bg));
                ot.addCell(styledCell(String.valueOf(row.get("count")), bg));
                alt = !alt;
            }
            doc.add(ot);
        }

        // ── All drivers summary ─────────────────────────────────────
        doc.add(sectionTitle("Driver Registry Snapshot"));
        List<Driver> drivers = dao.getAllDrivers();
        PdfPTable dt = new PdfPTable(new float[]{1.5f, 3f, 2.5f, 2f});
        dt.setWidthPercentage(100);
        dt.setSpacingAfter(22);
        addTableHeader(dt, "Driver ID", "Full Name", "Licence No.", "Status");
        boolean altD = false;
        for (Driver d : drivers) {
            BaseColor bg = altD ? LIGHT_BG : WHITE;
            String licStatus = d.getLicenceStatus() != null ? d.getLicenceStatus() : "—";
            BaseColor pillBg = GREEN;
            if ("Expired".equalsIgnoreCase(licStatus))   pillBg = RED;
            if ("Suspended".equalsIgnoreCase(licStatus)) pillBg = AMBER;
            dt.addCell(styledCell(d.getDriverId(), bg));
            dt.addCell(styledCell(d.getFirstName() + " " + d.getLastName(), bg));
            dt.addCell(styledCell(nvl(d.getLicenceNumber()), bg));
            dt.addCell(pillCell(licStatus, pillBg));
            altD = !altD;
        }
        doc.add(dt);
    }

    // ── Shared helpers ───────────────────────────────────────────────

    private void addBanner(Document doc, String title, String sub, BaseColor color)
            throws DocumentException {
        PdfPTable t = new PdfPTable(1);
        t.setWidthPercentage(100);
        PdfPCell cell = new PdfPCell();
        cell.setBackgroundColor(color);
        cell.setPadding(28);
        cell.setBorder(Rectangle.NO_BORDER);
        Paragraph p1 = new Paragraph("🚦  Traffic Department  ·  " + title, fTitle());
        p1.setSpacingAfter(6);
        cell.addElement(p1);
        cell.addElement(new Paragraph(sub, fSub()));
        t.addCell(cell);
        t.setSpacingAfter(24);
        doc.add(t);
    }

    private void addStatCell(PdfPTable t, String label, String value, BaseColor color) {
        PdfPCell cell = new PdfPCell();
        cell.setBackgroundColor(color);
        cell.setPadding(16);
        cell.setBorder(Rectangle.NO_BORDER);
        Paragraph lbl = new Paragraph(label,
            new Font(Font.FontFamily.HELVETICA, 8, Font.BOLD, new BaseColor(219, 234, 254)));
        lbl.setSpacingAfter(6);
        cell.addElement(lbl);
        cell.addElement(new Paragraph(value,
            new Font(Font.FontFamily.HELVETICA, 18, Font.BOLD, WHITE)));
        t.addCell(cell);
    }

    private void addTableHeader(PdfPTable t, String... cols) {
        for (String col : cols) {
            PdfPCell cell = new PdfPCell(new Phrase(col, fTHead()));
            cell.setBackgroundColor(NAVY);
            cell.setPadding(10);
            cell.setBorder(Rectangle.NO_BORDER);
            t.addCell(cell);
        }
    }

    private PdfPCell styledCell(String text, BaseColor bg) {
        PdfPCell cell = new PdfPCell(new Phrase(text != null ? text : "—", fTCell()));
        cell.setBackgroundColor(bg);
        cell.setPadding(9);
        cell.setBorderColor(BORDER);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        return cell;
    }

    private PdfPCell pillCell(String text, BaseColor color) {
        PdfPCell cell = new PdfPCell(
            new Phrase(text != null ? text.toUpperCase() : "—",
                new Font(Font.FontFamily.HELVETICA, 8, Font.BOLD, WHITE)));
        cell.setBackgroundColor(color);
        cell.setPadding(7);
        cell.setBorder(Rectangle.NO_BORDER);
        cell.setHorizontalAlignment(Element.ALIGN_CENTER);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        return cell;
    }

    private Paragraph sectionTitle(String text) {
        Paragraph p = new Paragraph(text, fH2());
        p.setSpacingBefore(12);
        p.setSpacingAfter(10);
        return p;
    }

    private Paragraph emptyNote(String text) {
        Paragraph p = new Paragraph(text, fItalic());
        p.setSpacingAfter(20);
        return p;
    }

    private String nvl(String s) { return s != null ? s : "—"; }

    private String today() {
        return LocalDate.now().format(DateTimeFormatter.ofPattern("dd MMMM yyyy"));
    }

    // ── Footer ───────────────────────────────────────────────────────
    static class FooterEvent extends PdfPageEventHelper {
        private final String role;
        FooterEvent(String role) { this.role = role; }

        @Override
        public void onEndPage(PdfWriter writer, Document document) {
            PdfContentByte cb = writer.getDirectContent();
            Font f = new Font(Font.FontFamily.HELVETICA, 8, Font.NORMAL,
                new BaseColor(100, 116, 139));
            ColumnText.showTextAligned(cb, Element.ALIGN_LEFT,
                new Phrase("Traffic Department  ·  Confidential  ·  Generated by " + role, f),
                document.left(), 30, 0);
            ColumnText.showTextAligned(cb, Element.ALIGN_RIGHT,
                new Phrase("Page " + writer.getPageNumber(), f),
                document.right(), 30, 0);
        }
    }
}