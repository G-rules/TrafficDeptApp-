package com.traffic.servlet;

import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.io.PrintWriter;
import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.CopyOnWriteArrayList;

/**
 * PanicServlet — two endpoints on the same URL:
 *
 *  POST /app/panic   — officer fires panic; alert is stored in the shared
 *                      in-memory list and returned as JSON to the caller.
 *
 *  GET  /app/panic   — polling endpoint used by every dashboard to fetch
 *                      new alerts since a given timestamp (SSE-lite).
 *                      Returns JSON array of alert objects.
 */
@WebServlet("/app/panic")
public class PanicServlet extends HttpServlet {

    // ── In-memory alert store (survives within one Tomcat session) ──────
    // Each entry: { id, officerId, officerName, lat, lon, address, timestamp }
    private static final List<Map<String,String>> ALERTS =
            new CopyOnWriteArrayList<>();

    // ── POST: officer triggers panic ─────────────────────────────────────
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        req.setCharacterEncoding("UTF-8");
        res.setContentType("application/json;charset=UTF-8");
        res.setHeader("Access-Control-Allow-Origin", "*");

        String officerId   = (String) req.getSession().getAttribute("userId");
        String officerName = (String) req.getSession().getAttribute("userName");
        if (officerId   == null) officerId   = req.getParameter("officerId");
        if (officerName == null) officerName = req.getParameter("officerName");
        if (officerName == null) officerName = "Unknown Officer";

        String lat     = req.getParameter("lat");
        String lon     = req.getParameter("lon");
        String address = req.getParameter("address");
        if (address == null || address.isEmpty()) address = "Location unavailable";

        // Build alert map
        Map<String,String> alert = new LinkedHashMap<>();
        alert.put("id",          UUID.randomUUID().toString());
        alert.put("officerId",   officerId   != null ? officerId   : "N/A");
        alert.put("officerName", officerName);
        alert.put("lat",         lat  != null ? lat  : "");
        alert.put("lon",         lon  != null ? lon  : "");
        alert.put("address",     address);
        alert.put("timestamp",   String.valueOf(System.currentTimeMillis()));
        alert.put("timeFormatted",
                  new SimpleDateFormat("HH:mm:ss dd/MM/yyyy").format(new Date()));

        ALERTS.add(0, alert);          // newest first
        if (ALERTS.size() > 50) ALERTS.remove(ALERTS.size()-1); // cap at 50

        PrintWriter out = res.getWriter();
        out.print("{\"status\":\"ok\",\"alert\":" + toJson(alert) + "}");
    }

    // ── GET: poll for alerts newer than ?since=<epoch-millis> ────────────
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse res)
            throws ServletException, IOException {

        res.setContentType("application/json;charset=UTF-8");
        res.setHeader("Cache-Control", "no-store");
        res.setHeader("Access-Control-Allow-Origin", "*");

        long since = 0;
        String sinceParam = req.getParameter("since");
        if (sinceParam != null) {
            try { since = Long.parseLong(sinceParam); } catch (NumberFormatException ignored) {}
        }

        final long threshold = since;
        StringBuilder sb = new StringBuilder("[");
        boolean first = true;
        for (Map<String,String> a : ALERTS) {
            long ts = Long.parseLong(a.get("timestamp"));
            if (ts > threshold) {
                if (!first) sb.append(",");
                sb.append(toJson(a));
                first = false;
            }
        }
        sb.append("]");
        res.getWriter().print(sb.toString());
    }

    // ── tiny JSON serialiser — avoids pulling in a JSON lib ─────────────
    private String toJson(Map<String,String> map) {
        StringBuilder sb = new StringBuilder("{");
        boolean first = true;
        for (Map.Entry<String,String> e : map.entrySet()) {
            if (!first) sb.append(",");
            sb.append("\"").append(e.getKey()).append("\":\"")
              .append(e.getValue()
                       .replace("\\","\\\\")
                       .replace("\"","\\\"")
                       .replace("\n","\\n"))
              .append("\"");
            first = false;
        }
        return sb.append("}").toString();
    }
}
