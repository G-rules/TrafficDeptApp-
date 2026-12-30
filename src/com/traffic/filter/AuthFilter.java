package com.traffic.filter;

import javax.servlet.*;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.*;
import java.io.IOException;

@WebFilter("/app/*")
public class AuthFilter implements Filter {

    // Paths that specific roles are completely forbidden from
    private static final String[] ADMIN_ONLY = {
        "/users", "/users/add", "/users/edit", "/users/update",
        "/users/toggle", "/users/password"
    };
    private static final String[] REPORTS_ALLOWED = { "ADMIN", "MANAGER" };
    private static final String[] WRITE_VIOLATIONS = { "ADMIN", "OFFICER" };
    private static final String[] WRITE_FINES      = { "ADMIN", "OFFICER" };

    @Override
    public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest  req  = (HttpServletRequest)  request;
        HttpServletResponse resp = (HttpServletResponse) response;
        HttpSession         sess = req.getSession(false);

        String ctx      = req.getContextPath();
        String pathInfo = req.getPathInfo() == null ? "/" : req.getPathInfo();
        String method   = req.getMethod();

        // ── 1. Not logged in → redirect to login ────────────────────────
        if (sess == null || sess.getAttribute("userId") == null) {
            resp.sendRedirect(ctx + "/login");
            return;
        }

        String role = (String) sess.getAttribute("userRole");

        // ── 2. Admin-only pages ──────────────────────────────────────────
        for (String p : ADMIN_ONLY) {
            if (pathInfo.startsWith(p) && !"ADMIN".equalsIgnoreCase(role)) {
                resp.sendRedirect(ctx + "/app/?error=access_denied");
                return;
            }
        }

        // ── 3. Reports: Admin and Manager only ──────────────────────────
        if (pathInfo.equals("/reports") && !containsIgnoreCase(REPORTS_ALLOWED, role)) {
            resp.sendRedirect(ctx + "/app/?error=access_denied");
            return;
        }

        // ── 4. Write operations: block MANAGER and DRIVER ───────────────
        if ("POST".equalsIgnoreCase(method)) {

            // Violations add/update → ADMIN and OFFICER only
            if ((pathInfo.equals("/violations/add") || pathInfo.equals("/violations/update"))
                    && !containsIgnoreCase(WRITE_VIOLATIONS, role)) {
                resp.sendRedirect(ctx + "/app/violations?error=access_denied");
                return;
            }

            // Fines add/updateStatus → ADMIN and OFFICER only
            if ((pathInfo.equals("/fines/add") || pathInfo.equals("/fines/updateStatus"))
                    && !containsIgnoreCase(WRITE_FINES, role)) {
                resp.sendRedirect(ctx + "/app/fines?error=access_denied");
                return;
            }

            // Drivers add/update/delete → ADMIN only
            if ((pathInfo.equals("/drivers/add") || pathInfo.equals("/drivers/update")
                    || pathInfo.equals("/drivers/delete")) && !"ADMIN".equalsIgnoreCase(role)) {
                resp.sendRedirect(ctx + "/app/drivers?error=access_denied");
                return;
            }

            // Vehicles add/update/delete → ADMIN only
            if ((pathInfo.equals("/vehicles/add") || pathInfo.equals("/vehicles/update")
                    || pathInfo.equals("/vehicles/delete")) && !"ADMIN".equalsIgnoreCase(role)) {
                resp.sendRedirect(ctx + "/app/vehicles?error=access_denied");
                return;
            }
        }

        // ── 5. Passed all checks → continue ─────────────────────────────
        chain.doFilter(request, response);
    }

    private boolean containsIgnoreCase(String[] arr, String value) {
        if (value == null) return false;
        for (String s : arr) {
            if (s.equalsIgnoreCase(value)) return true;
        }
        return false;
    }

    @Override public void init(FilterConfig f) {}
    @Override public void destroy() {}
}
