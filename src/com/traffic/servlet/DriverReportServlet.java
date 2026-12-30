package com.traffic.servlet;

import com.traffic.dao.TrafficDAO;
import com.traffic.model.*;
import com.itextpdf.text.*;
import com.itextpdf.text.pdf.*;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;

/**
 * GET /app/report/pdf  →  streams a PDF report for the logged-in driver
 */
@WebServlet("/app/report/pdf")
public class DriverReportServlet extends HttpServlet {

    // ── Colours ─────────────────────────────────────────────────────
    private static final BaseColor NAVY      = new BaseColor(15,  23,  42);
    private static final BaseColor BLUE      = new BaseColor(37,  99,  235);
    private static final BaseColor LIGHT_BG  = new BaseColor(241, 245, 249);
    private static final BaseColor BORDER    = new BaseColor(226, 232, 240);
    private static final BaseColor GREEN     = new BaseColor(22,  163,  74);
    private static final BaseColor RED       = new BaseColor(220,  38,  38);
    private static final BaseColor AMBER     = new BaseColor(180, 135,  20);
    private static final BaseColor MUTED     = new BaseColor(100, 116, 139);
    private static final BaseColor WHITE     = BaseColor.WHITE;

    // ── Fonts ────────────────────────────────────────────────────────
    private Font titleFont()   { return new Font(Font.FontFamily.HELVETICA, 22, Font.BOLD,   WHITE); }
    private Font subFont()     { return new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, new BaseColor(219,234,254)); }
    private Font h2Font()      { return new Font(Font.FontFamily.HELVETICA, 14, Font.BOLD,   NAVY); }
    private Font labelFont()   { return new Font(Font.FontFamily.HELVETICA,  9, Font.BOLD,   MUTED); }
    private Font valueFont()   { return new Font(Font.FontFamily.HELVETICA, 11, Font.BOLD,   NAVY); }
    private Font bodyFont()    { return new Font(Font.FontFamily.HELVETICA, 10, Font.NORMAL, NAVY); }
    private Font tableHead()   { return new Font(Font.FontFamily.HELVETICA,  9, Font.BOLD,   WHITE); }
    private Font tableCell()   { return new Font(Font.FontFamily.HELVETICA,  9, Font.NORMAL, NAVY); }
    private Font footerFont()  { return new Font(Font.FontFamily.HELVETICA,  8, Font.NORMAL, MUTED); }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userId") == null) {
            resp.sendRedirect(req.getContextPath() + "/login");
            return;
        }

        String driverId = (String) session.getAttribute("driverId");
        String userName = (String) session.getAttribute("userName");

        if (driverId == null || driverId.isEmpty()) {
            resp.sendError(HttpServletResponse.SC_FORBIDDEN, "No driver profile linked to this account.");
            return;
        }

        TrafficDAO dao = new TrafficDAO();
        Driver        driver     = null;
        List<Violation> violations = null;
        List<Fine>      fines      = null;

        try {
            driver     = dao.getDriverById(driverId);
            violations = dao.getViolationsByDriver(driverId);
            fines      = dao.getFinesByDriver(driverId);
        } catch (Exception e) {
            resp.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "Error loading data: " + e.getMessage());
            return;
        }

        // ── Stream PDF ───────────────────────────────────────────────
        resp.setContentType("application/pdf");
        resp.setHeader("Content-Disposition",
            "inline; filename=\"driver-report-" + driverId + ".pdf\"");

        try {
            Document doc = new Document(PageSize.A4, 40, 40, 40, 60);
            PdfWriter writer = PdfWriter.getInstance(doc, resp.getOutputStream());

            // Page footer
            writer.setPageEvent(new FooterEvent(driverId));

            doc.open();
            buildReport(doc, driver, violations, fines, userName, driverId);
            doc.close();

        } catch (DocumentException e) {
            throw new IOException("PDF generation failed: " + e.getMessage(), e);
        }
    }

    // ── Build document content ───────────────────────────────────────
    private void buildReport(Document doc, Driver driver,
                             List<Violation> violations,
                             List<Fine> fines,
                             String userName, String driverId)
            throws DocumentException {

        String today = LocalDate.now().format(DateTimeFormatter.ofPattern("dd MMMM yyyy"));

        // ════ HEADER BANNER ═════════════════════════════════════════
        PdfPTable header = new PdfPTable(1);
        header.setWidthPercentage(100);

        PdfPCell hCell = new PdfPCell();
        hCell.setBackgroundColor(NAVY);
        hCell.setPadding(28);
        hCell.setBorder(Rectangle.NO_BORDER);

        Paragraph brandLine = new Paragraph("🚦  Traffic Department", titleFont());
        brandLine.setSpacingAfter(6);
        hCell.addElement(brandLine);
        hCell.addElement(new Paragraph("Driver Account Report  ·  Generated " + today, subFont()));

        header.addCell(hCell);
        header.setSpacingAfter(24);
        doc.add(header);

        // ════ STATS ROW ══════════════════════════════════════════════
        int violationCount = violations != null ? violations.size() : 0;
        int unpaidCount    = 0;
        double totalOwed   = 0;
        if (fines != null) {
            for (Fine f : fines) {
                if (!"PAID".equalsIgnoreCase(f.getPaymentStatus())) {
                    unpaidCount++;
                    totalOwed += f.getAmount();
                }
            }
        }

        PdfPTable stats = new PdfPTable(3);
        stats.setWidthPercentage(100);
        stats.setSpacingAfter(24);

        addStatCell(stats, "VIOLATIONS",  String.valueOf(violationCount), BLUE);
        addStatCell(stats, "UNPAID FINES", String.valueOf(unpaidCount),   RED);
        addStatCell(stats, "AMOUNT OWED",  "R " + String.format("%,.2f", totalOwed), AMBER);
        doc.add(stats);

        // ════ PERSONAL INFORMATION ═══════════════════════════════════
        if (driver != null) {
            doc.add(sectionTitle("Personal Information"));

            PdfPTable info = new PdfPTable(2);
            info.setWidthPercentage(100);
            info.setSpacingAfter(20);

            addInfoRow(info, "Full Name",
                driver.getFirstName() + " " + driver.getLastName());
            addInfoRow(info, "Driver ID",      driverId);
            addInfoRow(info, "Phone Number",   driver.getPhoneNumber());
            addInfoRow(info, "Date of Birth",  String.valueOf(driver.getDateOfBirth()));
            doc.add(info);

            // ── Licence ──
            doc.add(sectionTitle("Licence Information"));

            PdfPTable lic = new PdfPTable(3);
            lic.setWidthPercentage(100);
            lic.setSpacingAfter(20);

            String licStatus = driver.getLicenceStatus();
            BaseColor statusColor = GREEN;
            if ("Expired".equalsIgnoreCase(licStatus))   statusColor = RED;
            if ("Suspended".equalsIgnoreCase(licStatus)) statusColor = AMBER;

            addInfoCell(lic, "Licence Number",   driver.getLicenceNumber());
            addInfoCell(lic, "Issue Date",       String.valueOf(driver.getLicenceIssueDate()));
            addInfoCell(lic, "Expiry Date",      String.valueOf(driver.getLicenceExpiryDate()));
            doc.add(lic);

            // Status pill row
            PdfPTable statusRow = new PdfPTable(1);
            statusRow.setWidthPercentage(30);
            statusRow.setHorizontalAlignment(Element.ALIGN_LEFT);
            statusRow.setSpacingAfter(24);
            PdfPCell sc = new PdfPCell(new Phrase(licStatus.toUpperCase(),
                new Font(Font.FontFamily.HELVETICA, 10, Font.BOLD, WHITE)));
            sc.setBackgroundColor(statusColor);
            sc.setPadding(8);
            sc.setBorder(Rectangle.NO_BORDER);
            sc.setHorizontalAlignment(Element.ALIGN_CENTER);
            statusRow.addCell(sc);
            doc.add(statusRow);
        }

        // ════ VIOLATIONS TABLE ════════════════════════════════════════
        doc.add(sectionTitle("Traffic Violations"));

        if (violations == null || violations.isEmpty()) {
            doc.add(emptyNote("No violations recorded."));
        } else {
            PdfPTable vt = new PdfPTable(new float[]{1.5f, 3f, 2f});
            vt.setWidthPercentage(100);
            vt.setSpacingAfter(24);

            addTableHeader(vt, "Violation ID", "Type", "Date");

            boolean alt = false;
            for (Violation v : violations) {
                BaseColor bg = alt ? LIGHT_BG : WHITE;
                addTableRow(vt, bg,
                    v.getViolationId(),
                    v.getViolationType(),
                    String.valueOf(v.getViolationDate()));
                alt = !alt;
            }
            doc.add(vt);
        }

        // ════ FINES TABLE ════════════════════════════════════════════
        doc.add(sectionTitle("Fines & Payment Status"));

        if (fines == null || fines.isEmpty()) {
            doc.add(emptyNote("No fines on record."));
        } else {
            PdfPTable ft = new PdfPTable(new float[]{1.5f, 2f, 2f, 2f});
            ft.setWidthPercentage(100);
            ft.setSpacingAfter(24);

            addTableHeader(ft, "Fine ID", "Amount", "Status", "Due Date");

            boolean alt = false;
            for (Fine f : fines) {
                String status = f.getPaymentStatus();
                BaseColor bg  = alt ? LIGHT_BG : WHITE;

                BaseColor pillColor = GREEN;
                if ("UNPAID".equalsIgnoreCase(status))  pillColor = RED;
                if ("PENDING".equalsIgnoreCase(status)) pillColor = AMBER;

                // Fine ID
                PdfPCell c1 = styledCell(f.getFineId(), bg);
                // Amount
                PdfPCell c2 = styledCell("R " + String.format("%,.2f", f.getAmount()), bg);
                // Status pill
                PdfPCell c3 = new PdfPCell(new Phrase(status,
                    new Font(Font.FontFamily.HELVETICA, 8, Font.BOLD, WHITE)));
                c3.setBackgroundColor(pillColor);
                c3.setPadding(6);
                c3.setBorder(Rectangle.NO_BORDER);
                c3.setHorizontalAlignment(Element.ALIGN_CENTER);
                c3.setVerticalAlignment(Element.ALIGN_MIDDLE);
                // Due date
                PdfPCell c4 = styledCell(String.valueOf(f.getDueDate()), bg);

                ft.addCell(c1);
                ft.addCell(c2);
                ft.addCell(c3);
                ft.addCell(c4);

                alt = !alt;
            }
            doc.add(ft);
        }
    }

    // ── Helpers ──────────────────────────────────────────────────────

    private Paragraph sectionTitle(String text) {
        Paragraph p = new Paragraph(text, h2Font());
        p.setSpacingBefore(8);
        p.setSpacingAfter(12);
        return p;
    }

    private Paragraph emptyNote(String text) {
        Paragraph p = new Paragraph(text,
            new Font(Font.FontFamily.HELVETICA, 10, Font.ITALIC, MUTED));
        p.setSpacingAfter(20);
        return p;
    }

    private void addStatCell(PdfPTable t, String label, String value, BaseColor color) {
        PdfPCell cell = new PdfPCell();
        cell.setBackgroundColor(color);
        cell.setPadding(18);
        cell.setBorder(Rectangle.NO_BORDER);

        Paragraph lbl = new Paragraph(label,
            new Font(Font.FontFamily.HELVETICA, 8, Font.BOLD,
                new BaseColor(219, 234, 254)));
        lbl.setSpacingAfter(6);
        cell.addElement(lbl);
        cell.addElement(new Paragraph(value,
            new Font(Font.FontFamily.HELVETICA, 20, Font.BOLD, WHITE)));
        t.addCell(cell);
    }

    private void addInfoRow(PdfPTable t, String label, String value) {
        PdfPCell lc = new PdfPCell();
        lc.setBorderColor(BORDER);
        lc.setPadding(12);
        lc.addElement(new Paragraph(label, labelFont()));
        lc.addElement(new Paragraph(value != null ? value : "—", valueFont()));
        t.addCell(lc);
    }

    private void addInfoCell(PdfPTable t, String label, String value) {
        PdfPCell lc = new PdfPCell();
        lc.setBorderColor(BORDER);
        lc.setPadding(12);
        lc.addElement(new Paragraph(label, labelFont()));
        lc.addElement(new Paragraph(value != null ? value : "—", valueFont()));
        t.addCell(lc);
    }

    private void addTableHeader(PdfPTable t, String... cols) {
        for (String col : cols) {
            PdfPCell cell = new PdfPCell(new Phrase(col, tableHead()));
            cell.setBackgroundColor(NAVY);
            cell.setPadding(10);
            cell.setBorder(Rectangle.NO_BORDER);
            t.addCell(cell);
        }
    }

    private void addTableRow(PdfPTable t, BaseColor bg, String... vals) {
        for (String val : vals) {
            t.addCell(styledCell(val, bg));
        }
    }

    private PdfPCell styledCell(String text, BaseColor bg) {
        PdfPCell cell = new PdfPCell(new Phrase(text != null ? text : "—", tableCell()));
        cell.setBackgroundColor(bg);
        cell.setPadding(9);
        cell.setBorderColor(BORDER);
        cell.setVerticalAlignment(Element.ALIGN_MIDDLE);
        return cell;
    }

    // ── Footer event ─────────────────────────────────────────────────
    static class FooterEvent extends PdfPageEventHelper {
        private final String driverId;
        FooterEvent(String driverId) { this.driverId = driverId; }

        @Override
        public void onEndPage(PdfWriter writer, Document document) {
            PdfContentByte cb = writer.getDirectContent();
            Font f = new Font(Font.FontFamily.HELVETICA, 8, Font.NORMAL, MUTED);

            String left  = "Traffic Department  ·  Confidential";
            String right = "Driver: " + driverId + "  ·  Page " + writer.getPageNumber();

            ColumnText.showTextAligned(cb, Element.ALIGN_LEFT,
                new Phrase(left, f), document.left(), 30, 0);
            ColumnText.showTextAligned(cb, Element.ALIGN_RIGHT,
                new Phrase(right, f), document.right(), 30, 0);
        }
    }
}
