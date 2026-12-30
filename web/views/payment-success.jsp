<%-- 
    Document   : payment-success
    Created on : 28 Apr 2026, 15:20:08
    Author     : malul
--%>

<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>Payment Successful</title>
    <meta http-equiv="refresh" content="4;url=${pageContext.request.contextPath}/app/user-dashboard">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        body {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 100vh;
            margin: 0;
            background: #f0f4f8;
            font-family: Arial, sans-serif;
        }
        .card {
            background: white;
            border-radius: 12px;
            padding: 48px 56px;
            text-align: center;
            box-shadow: 0 4px 24px rgba(0,0,0,0.10);
            max-width: 420px;
            width: 100%;
        }
        .checkmark {
            font-size: 72px;
            line-height: 1;
            margin-bottom: 16px;
        }
        h2 {
            color: #2e7d32;
            font-size: 28px;
            margin: 0 0 10px 0;
        }
        p {
            color: #555;
            font-size: 15px;
            margin: 0 0 8px 0;
        }
        .fine-id {
            color: #888;
            font-size: 13px;
            margin-bottom: 28px;
        }
        .progress-bar {
            width: 100%;
            height: 4px;
            background: #e0e0e0;
            border-radius: 2px;
            overflow: hidden;
            margin-bottom: 20px;
        }
        .progress-fill {
            height: 100%;
            background: #2e7d32;
            border-radius: 2px;
            animation: fillBar 4s linear forwards;
        }
        @keyframes fillBar {
            from { width: 0%; }
            to   { width: 100%; }
        }
        .btn {
            display: inline-block;
            padding: 11px 32px;
            background: #2e7d32;
            color: white;
            border-radius: 6px;
            text-decoration: none;
            font-size: 15px;
            transition: background 0.2s;
        }
        .btn:hover { background: #1b5e20; }
        .redirect-note {
            color: #aaa;
            font-size: 12px;
            margin-top: 14px;
        }
    </style>
</head>
<body>
    <div class="card">
        <div class="checkmark">✅</div>
        <h2>Payment Successful!</h2>
        <p>Your fine has been marked as <strong>PAID</strong>.</p>
        <p class="fine-id">Fine ID: ${fineId}</p>

        <div class="progress-bar">
            <div class="progress-fill"></div>
        </div>

        <a href="${pageContext.request.contextPath}/app/user-dashboard" class="btn">
            Go to Dashboard
        </a>
        <p class="redirect-note">Redirecting automatically in 4 seconds…</p>
    </div>
</body>
</html>
