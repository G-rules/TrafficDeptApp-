package com.traffic.servlet;

import javax.servlet.http.*;
import javax.servlet.*;
import javax.json.*;
import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import javax.net.ssl.*;

public class AIProxyServlet extends HttpServlet {

    private static final String DEEPSEEK_URL = "https://api.deepseek.com/v1/chat/completions";
    private String apiKey;

    @Override
    public void init() throws ServletException {
        // Your DeepSeek API key
        apiKey = "sk-19b4a2cfbaf24f67864c7232a57abb93";

        // ⚠️ DEVELOPMENT ONLY: Disable SSL certificate validation
        disableSSLVerification();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        setCorsHeaders(resp);
        resp.setStatus(200);
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        // Session check (unchanged)
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("userName") == null) {
            resp.getWriter().write("{\"content\":[{\"type\":\"text\",\"text\":\"Not logged in\"}]}");
            return;
        }

        // STEP 1: Parse request body
        String systemPrompt;
        JsonArray messages;
        try {
            JsonObject body;
            try (JsonReader reader = Json.createReader(req.getReader())) {
                body = reader.readObject();
            }
            systemPrompt = body.getString("system", "");
            messages = body.getJsonArray("messages");
        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"content\":[{\"type\":\"text\",\"text\":\"STEP1 FAIL: " + e.getMessage() + "\"}]}");
            return;
        }

        // STEP 2: Build DeepSeek request
        JsonObject deepSeekReq;
        try {
            deepSeekReq = buildDeepSeekRequest(systemPrompt, messages);
        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"content\":[{\"type\":\"text\",\"text\":\"STEP2 FAIL: " + e.getMessage() + "\"}]}");
            return;
        }

        // STEP 3: Send request to DeepSeek
        String rawResponse;
        int httpStatus;
        try {
            URL url = new URL(DEEPSEEK_URL);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setDoOutput(true);
            conn.setConnectTimeout(15000);
            conn.setReadTimeout(15000);
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setRequestProperty("Authorization", "Bearer " + apiKey);

            byte[] payload = deepSeekReq.toString().getBytes(StandardCharsets.UTF_8);
            conn.setRequestProperty("Content-Length", String.valueOf(payload.length));

            try (OutputStream os = conn.getOutputStream()) {
                os.write(payload);
                os.flush();
            }

            httpStatus = conn.getResponseCode();
            InputStream is = (httpStatus >= 400) ? conn.getErrorStream() : conn.getInputStream();

            StringBuilder sb = new StringBuilder();
            try (BufferedReader br = new BufferedReader(new InputStreamReader(is, StandardCharsets.UTF_8))) {
                String line;
                while ((line = br.readLine()) != null) sb.append(line);
            }
            rawResponse = sb.toString();
            System.out.println("DEEPSEEK STATUS: " + httpStatus);
            System.out.println("DEEPSEEK RAW: " + rawResponse);

        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"content\":[{\"type\":\"text\",\"text\":\"STEP3 FAIL: " + e.getMessage() + "\"}]}");
            return;
        }

        // STEP 4: Parse DeepSeek response
    // STEP 4: Parse DeepSeek response
String responseText;
try {
    if (httpStatus == 402) {
        responseText = "The AI service is temporarily unavailable. Please contact support.";
    } else if (httpStatus >= 400) {
        responseText = "DeepSeek error " + httpStatus + ": " + rawResponse;
    } else {
        JsonObject deepSeekResp = Json.createReader(new StringReader(rawResponse)).readObject();
        responseText = deepSeekResp
            .getJsonArray("choices")
            .getJsonObject(0)
            .getJsonObject("message")
            .getString("content");
    }
} catch (Exception e) {
    e.printStackTrace();
    responseText = "STEP4 FAIL: " + e.getMessage() + " | RAW: " + rawResponse;
}

        // Return the same format as before
        JsonObject result = Json.createObjectBuilder()
            .add("content", Json.createArrayBuilder()
                .add(Json.createObjectBuilder()
                    .add("type", "text")
                    .add("text", responseText)))
            .build();

        resp.getWriter().write(result.toString());
    }

    /**
     * Builds a JSON request compatible with DeepSeek's chat completions API.
     */
    private JsonObject buildDeepSeekRequest(String systemPrompt, JsonArray messages) {
        JsonObjectBuilder builder = Json.createObjectBuilder();

        // Model selection (deepseek-chat works for now; consider deepseek-v4-flash in the future)
        builder.add("model", "deepseek-chat");

        // Build messages array
        JsonArrayBuilder msgBuilder = Json.createArrayBuilder();

        if (systemPrompt != null && !systemPrompt.isEmpty()) {
            msgBuilder.add(Json.createObjectBuilder()
                .add("role", "system")
                .add("content", systemPrompt));
        }

        for (JsonValue val : messages) {
            JsonObject msg = (JsonObject) val;
            String role = msg.getString("role");
            String content = msg.getString("content");
            msgBuilder.add(Json.createObjectBuilder()
                .add("role", role)
                .add("content", content));
        }

        builder.add("messages", msgBuilder);
        builder.add("max_tokens", 512);
        builder.add("temperature", 0.7);

        return builder.build();
    }

    /**
     * ⚠️ DEVELOPMENT ONLY: Disables SSL certificate verification.
     * Do NOT use this in production.
     */
    private void disableSSLVerification() {
        try {
            TrustManager[] trustAllCerts = new TrustManager[]{
                new X509TrustManager() {
                    public java.security.cert.X509Certificate[] getAcceptedIssuers() { return null; }
                    public void checkClientTrusted(java.security.cert.X509Certificate[] certs, String authType) {}
                    public void checkServerTrusted(java.security.cert.X509Certificate[] certs, String authType) {}
                }
            };

            SSLContext sc = SSLContext.getInstance("TLS");
            sc.init(null, trustAllCerts, new java.security.SecureRandom());
            HttpsURLConnection.setDefaultSSLSocketFactory(sc.getSocketFactory());

            HostnameVerifier allHostsValid = (hostname, session) -> true;
            HttpsURLConnection.setDefaultHostnameVerifier(allHostsValid);
        } catch (Exception e) {
            e.printStackTrace();
        }
    }

    private void setCorsHeaders(HttpServletResponse resp) {
        resp.setHeader("Access-Control-Allow-Origin", "*");
        resp.setHeader("Access-Control-Allow-Methods", "POST, OPTIONS");
        resp.setHeader("Access-Control-Allow-Headers", "Content-Type");
    }

    @Override
    protected void doOptions(HttpServletRequest req, HttpServletResponse resp) {
        setCorsHeaders(resp);
        resp.setStatus(HttpServletResponse.SC_OK);
    }
}