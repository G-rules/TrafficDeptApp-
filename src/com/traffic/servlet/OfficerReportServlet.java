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
import java.util.List;

/**
 * GET /app/officer/report?type=violations  → All violations in system
 * GET /app/officer/report?type=fines       → All fines in system
 * GET /app/officer/report?type=shift       → Full shift report (violations + fines)
 */
@WebServlet("/app/officer/report")
public class OfficerReportServlet extends HttpServlet {

    // ── Palette ──────────────────────────────────────────────────────
    private static final BaseColor NAVY     = new BaseColor(15,  23,  42);
    private static final BaseColor DARK     = new BaseColor(26,  29,  38);
    private static final BaseColor CYAN     = new BaseColor(0,  122, 255);
    private static final BaseColor CRIMSON  = new BaseColor(230,  57,  70);
    private static final BaseColor GOLD     = new BaseColor(244, 162,  97);
    private static final BaseColor EMERALD  = new BaseColor(42,  157, 143);
    private static final BaseColor LIGHT_BG = new BaseColor(248, 249, 252);
    private static final BaseColor BORDER   = new BaseColor(226, 232, 240);
    private static final BaseColor MUTED    = new BaseColor(100, 116, 139);
    private static final BaseColor WHITE    = BaseColor.WHITE;

    // ── Fonts ─────────────────────────────────────────────────────────
    private Font fTitle()  { return new Font(Font.FontFamily.HELVETICA, 20, Font.BOLD,   WHITE); }
    private Font fSub()    { return new Font(Font.FontFamily.HELVETICA,  9, Font.NORMAL, new BaseColor(219,234,254)); }
    private Font fMono()   { return new Font(Font.FontFamily.COURIER,    8, Font.NORMAL, new BaseColor(0,122,255)); }
    private Font fH2()     { return new Font(Font.FontFamily.HELVETICA, 13, Font.BOLD,   DARK); }
    private Font fTHead()  { return new Font(Font.FontFamily.HELVETICA,  9, Font.BOLD,   WHITE); }
    private Font fTCell()  { return new Font(Font.FontFamily.HELVETICA,  9, Font.NORMAL, DARK); }
    private Font fItalic() { return new Font(Font.FontFamily.HELVETICA, 10, Font.ITALIC, MUTED); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String role        = (String) session.getAttribute("userRole");
        String officerName = (String) session.getAttribute("userName");
        String officerId   = (String) session.getAttribute("userId");
        if (officerName == null) officerName = "Traffic Officer";
        if (officerId   == null) officerId   = "UNKNOWN";

        // Only OFFICER and ADMIN can access
        if (!"OFFICER".equalsIgnoreCase(role) && !"ADMIN".equalsIgnoreCase(role)) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        String type = req.getParameter("type");
        if (type == null) type = "shift";

        TrafficDAO dao = new TrafficDAO();
        resp.setContentType("application/pdf");

        String filename;
        switch (type) {
            case "violations": filename = "officer-violations-report.pdf"; break;
            case "fines":      filename = "officer-fines-report.pdf";      break;
            default:           filename = "officer-shift-report.pdf";
        }
        resp.setHeader("Content-Disposition", "inline; filename=\"" + filename + "\"");

        try {
            Document doc = new Document(PageSize.A4, 40, 40, 40, 60);
            PdfWriter writer = PdfWriter.getInstance(doc, resp.getOutputStream());
            writer.setPageEvent(new FooterEvent(officerName, officerId));
            doc.open();

            switch (type) {
                case "violations": buildViolationsReport(doc, dao, officerName, officerId); break;
                case "fines":      buildFinesReport(doc, dao, officerName, officerId);      break;
                default:           buildShiftReport(doc, dao, officerName, officerId);
            }

            doc.close();

        } catch (DocumentException e) {
            throw new IOException("PDF generation failed: " + e.getMessage(), e);
        } catch (Exception e) {
            throw new IOException("Data error: " + e.getMessage(), e);
        }
    }

    // ════════════════════════════════════════════════════════════════
    //  REPORT 1 — All Violations
    // ════════════════════════════════════════════════════════════════
    private void buildViolationsReport(Document doc, TrafficDAO dao,
                                       String officerName, String officerId)
            throws Exception {

        List<Violation> violations = dao.getAllViolations();
        addBanner(doc, "Violations Report",
                  "All recorded traffic violations  ·  " + today(), DARK);

        // Stats
        PdfPTable stats = new PdfPTable(2);
        stats.setWidthPercentage(60);
        stats.setHorizontalAlignment(Element.ALIGN_LEFT);
        stats.setSpacingAfter(20);
        addStatCell(stats, "TOTAL VIOLATIONS", String.valueOf(violations.size()), CYAN);
        addStatCell(stats, "REPORT DATE", today(), NAVY);
        doc.add(stats);

        doc.add(sectionTitle("Violation Records"));

        if (violations.isEmpty()) {
            doc.add(emptyNote("No violations on record."));
            return;
        }

        PdfPTable table = new PdfPTable(new float[]{1.5f, 1.5f, 3f, 3f, 2f});
        table.setWidthPercentage(100);
        addTableHeader(table, "Violation ID", "Driver ID", "Driver Name", "Type", "Date");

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
    }

    // ════════════════════════════════════════════════════════════════
    //  REPORT 2 — All Fines
    // ════════════════════════════════════════════════════════════════
    private void buildFinesReport(Document doc, TrafficDAO dao,
                                  String officerName, String officerId)
            throws Exception {

        List<Fine> fines = dao.getAllFines();
        addBanner(doc, "Fines Report",
                  "All issued fines and payment status  ·  " + today(), DARK);

        // Summary stats
        long paid    = fines.stream().filter(f -> "PAID".equalsIgnoreCase(f.getPaymentStatus())).count();
        long unpaid  = fines.stream().filter(f -> "UNPAID".equalsIgnoreCase(f.getPaymentStatus())).count();
        long pending = fines.stream().filter(f -> "PENDING".equalsIgnoreCase(f.getPaymentStatus())).count();
        double total = fines.stream().mapToDouble(Fine::getAmount).sum();

        PdfPTable stats = new PdfPTable(4);
        stats.setWidthPercentage(100);
        stats.setSpacingAfter(20);
        addStatCell(stats, "TOTAL FINES",   String.valueOf(fines.size()),              CYAN);
        addStatCell(stats, "PAID",          String.valueOf(paid),                      EMERALD);
        addStatCell(stats, "UNPAID",        String.valueOf(unpaid),                    CRIMSON);
        addStatCell(stats, "TOTAL AMOUNT",  "R " + String.format("%,.2f", total),      NAVY);
        doc.add(stats);

        doc.add(sectionTitle("Fine Records"));

        if (fines.isEmpty()) {
            doc.add(emptyNote("No fines on record."));
            return;
        }

        PdfPTable table = new PdfPTable(new float[]{1.5f, 2.5f, 2f, 2f, 2f, 2f});
        table.setWidthPercentage(100);
        addTableHeader(table, "Fine ID", "Driver", "Violation", "Amount", "Status", "Due Date");

        boolean alt = false;
        for (Fine f : fines) {
            BaseColor bg     = alt ? LIGHT_BG : WHITE;
            String status    = f.getPaymentStatus();
            BaseColor pillBg = EMERALD;
            if ("UNPAID".equalsIgnoreCase(status))  pillBg = CRIMSON;
            if ("PENDING".equalsIgnoreCase(status)) pillBg = GOLD;

            table.addCell(styledCell(f.getFineId(), bg));
            table.addCell(styledCell(nvl(f.getDriverName()), bg));
            table.addCell(styledCell(nvl(f.getViolationType()), bg));
            table.addCell(styledCell("R " + String.format("%,.2f", f.getAmount()), bg));
            table.addCell(pillCell(status, pillBg));
            table.addCell(styledCell(nvl(f.getDueDate()), bg));
            alt = !alt;
        }
        doc.add(table);
    }

    // ════════════════════════════════════════════════════════════════
    //  REPORT 3 — Full Shift Report
    // ════════════════════════════════════════════════════════════════
    private void buildShiftReport(Document doc, TrafficDAO dao,
                                  String officerName, String officerId)
            throws Exception {

        List<Violation> violations = dao.getAllViolations();
        List<Fine>      fines      = dao.getAllFines();

        long paid    = fines.stream().filter(f -> "PAID".equalsIgnoreCase(f.getPaymentStatus())).count();
        long unpaid  = fines.stream().filter(f -> "UNPAID".equalsIgnoreCase(f.getPaymentStatus())).count();
        long pending = fines.stream().filter(f -> "PENDING".equalsIgnoreCase(f.getPaymentStatus())).count();
        double totalAmount = fines.stream().mapToDouble(Fine::getAmount).sum();

        addBanner(doc, "Shift Report",
                  "Officer: " + officerName + "  ·  ID: " + officerId + "  ·  " + today(), DARK);

        // ── Officer info card ────────────────────────────────────────
        PdfPTable info = new PdfPTable(2);
        info.setWidthPercentage(100);
        info.setSpacingAfter(20);
        addInfoRow(info, "Officer Name", officerName);
        addInfoRow(info, "Officer ID",   officerId);
        addInfoRow(info, "Report Date",  today());
        addInfoRow(info, "Patrol Zone",  "Zone A-7");
        doc.add(info);

        // ── Stats overview ───────────────────────────────────────────
        doc.add(sectionTitle("Shift Overview"));
        PdfPTable statsTop = new PdfPTable(4);
        statsTop.setWidthPercentage(100);
        statsTop.setSpacingAfter(22);
        addStatCell(statsTop, "VIOLATIONS",   String.valueOf(violations.size()), CYAN);
        addStatCell(statsTop, "TOTAL FINES",  String.valueOf(fines.size()),      CRIMSON);
        addStatCell(statsTop, "AMOUNT ISSUED","R " + String.format("%,.2f", totalAmount), GOLD);
        addStatCell(statsTop, "PAID FINES",   String.valueOf(paid),              EMERALD);
        doc.add(statsTop);

        // ── Violations ───────────────────────────────────────────────
        doc.add(sectionTitle("Violations  (" + violations.size() + ")"));
        if (violations.isEmpty()) {
            doc.add(emptyNote("No violations recorded."));
        } else {
            PdfPTable vt = new PdfPTable(new float[]{1.5f, 1.5f, 3f, 3f, 2f});
            vt.setWidthPercentage(100);
            vt.setSpacingAfter(22);
            addTableHeader(vt, "Violation ID", "Driver ID", "Driver Name", "Type", "Date");
            boolean alt = false;
            for (Violation v : violations) {
                BaseColor bg = alt ? LIGHT_BG : WHITE;
                vt.addCell(styledCell(v.getViolationId(), bg));
                vt.addCell(styledCell(v.getDriverId(), bg));
                vt.addCell(styledCell(nvl(v.getDriverName()), bg));
                vt.addCell(styledCell(v.getViolationType(), bg));
                vt.addCell(styledCell(nvl(v.getViolationDate()), bg));
                alt = !alt;
            }
            doc.add(vt);
        }

        // ── Fines ────────────────────────────────────────────────────
        doc.add(sectionTitle("Fines  (" + fines.size() + ")"));
        if (fines.isEmpty()) {
            doc.add(emptyNote("No fines recorded."));
        } else {
            PdfPTable ft = new PdfPTable(new float[]{1.5f, 2.5f, 2f, 2f, 2f, 2f});
            ft.setWidthPercentage(100);
            ft.setSpacingAfter(22);
            addTableHeader(ft, "Fine ID", "Driver", "Violation", "Amount", "Status", "Due Date");
            boolean alt = false;
            for (Fine f : fines) {
                BaseColor bg  = alt ? LIGHT_BG : WHITE;
                String status = f.getPaymentStatus();
                BaseColor pillBg = EMERALD;
                if ("UNPAID".equalsIgnoreCase(status))  pillBg = CRIMSON;
                if ("PENDING".equalsIgnoreCase(status)) pillBg = GOLD;
                ft.addCell(styledCell(f.getFineId(), bg));
                ft.addCell(styledCell(nvl(f.getDriverName()), bg));
                ft.addCell(styledCell(nvl(f.getViolationType()), bg));
                ft.addCell(styledCell("R " + String.format("%,.2f", f.getAmount()), bg));
                ft.addCell(pillCell(status, pillBg));
                ft.addCell(styledCell(nvl(f.getDueDate()), bg));
                alt = !alt;
            }
            doc.add(ft);
        }

        // ── Fine payment summary ─────────────────────────────────────
        doc.add(sectionTitle("Payment Summary"));
        PdfPTable payStats = new PdfPTable(3);
        payStats.setWidthPercentage(100);
        payStats.setSpacingAfter(20);
        addStatCell(payStats, "PAID",    String.valueOf(paid),    EMERALD);
        addStatCell(payStats, "UNPAID",  String.valueOf(unpaid),  CRIMSON);
        addStatCell(payStats, "PENDING", String.valueOf(pending), GOLD);
        doc.add(payStats);
    }

    // ── Shared helpers ───────────────────────────────────────────────

    private void addBanner(Document doc, String title, String sub, BaseColor color)
            throws DocumentException {
        PdfPTable t = new PdfPTable(1);
        t.setWidthPercentage(100);
        PdfPCell cell = new PdfPCell();
        cell.setBackgroundColor(color);
        cell.setPadding(26);
        cell.setBorder(Rectangle.NO_BORDER);

        // Top mono label
        Paragraph mono = new Paragraph("// TRAFFIC DEPARTMENT  ·  OFFICER PORTAL", fMono());
        mono.setSpacingAfter(8);
        cell.addElement(mono);

        Paragraph p1 = new Paragraph("🚔  " + title, fTitle());
        p1.setSpacingAfter(6);
        cell.addElement(p1);
        cell.addElement(new Paragraph(sub, fSub()));
        t.addCell(cell);
        t.setSpacingAfter(22);
        doc.add(t);
    }

    private void addStatCell(PdfPTable t, String label, String value, BaseColor color) {
        PdfPCell cell = new PdfPCell();
        cell.setBackgroundColor(color);
        cell.setPadding(15);
        cell.setBorder(Rectangle.NO_BORDER);
        Paragraph lbl = new Paragraph(label,
            new Font(Font.FontFamily.HELVETICA, 8, Font.BOLD, new BaseColor(219,234,254)));
        lbl.setSpacingAfter(5);
        cell.addElement(lbl);
        cell.addElement(new Paragraph(value,
            new Font(Font.FontFamily.HELVETICA, 17, Font.BOLD, WHITE)));
        t.addCell(cell);
    }

    private void addInfoRow(PdfPTable t, String label, String value) {
        PdfPCell lc = new PdfPCell();
        lc.setBorderColor(BORDER);
        lc.setPadding(11);
        lc.addElement(new Paragraph(label,
            new Font(Font.FontFamily.HELVETICA, 9, Font.BOLD, MUTED)));
        lc.addElement(new Paragraph(value != null ? value : "—",
            new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD, DARK)));
        t.addCell(lc);
    }

    private void addTableHeader(PdfPTable t, String... cols) {
        for (String col : cols) {
            PdfPCell cell = new PdfPCell(new Phrase(col, fTHead()));
            cell.setBackgroundColor(DARK);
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
        p.setSpacingAfter(16);
        return p;
    }

    private String nvl(String s) { return s != null ? s : "—"; }
    private String today() {
        return LocalDate.now().format(DateTimeFormatter.ofPattern("dd MMMM yyyy"));
    }

    // ── Footer ───────────────────────────────────────────────────────
    static class FooterEvent extends PdfPageEventHelper {
        private final String officerName, officerId;
        FooterEvent(String name, String id) { this.officerName = name; this.officerId = id; }

        @Override
        public void onEndPage(PdfWriter writer, Document document) {
            PdfContentByte cb = writer.getDirectContent();
            Font f = new Font(Font.FontFamily.HELVETICA, 8, Font.NORMAL,
                new BaseColor(100, 116, 139));
            ColumnText.showTextAligned(cb, Element.ALIGN_LEFT,
                new Phrase("Traffic Dept  ·  Officer: " + officerName + "  ·  ID: " + officerId, f),
                document.left(), 30, 0);
            ColumnText.showTextAligned(cb, Element.ALIGN_RIGHT,
                new Phrase("Page " + writer.getPageNumber(), f),
                document.right(), 30, 0);
        }
    }
}
