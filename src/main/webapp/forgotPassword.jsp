
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Forgot Password - FoodWalla</title>
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<style>
    body {
        margin: 0;
        padding: 0;
        background-color: #f1f2f6;
        font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
        display: flex;
        justify-content: center;
        align-items: center;
        min-height: 100vh;
    }
    .auth-card {
        background: #ffffff;
        width: 100%;
        max-width: 420px;
        padding: 36px 32px;
        border-radius: 16px;
        box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
        box-sizing: border-box;
    }
    .auth-brand {
        font-size: 1.6rem;
        font-weight: 900;
        color: #fc8019;
        margin-bottom: 8px;
        text-align: center;
    }
    .auth-title {
        font-size: 1.25rem;
        font-weight: 800;
        color: #020617;
        margin: 0 0 8px 0;
        text-align: center;
    }
    .auth-subtitle {
        font-size: 0.88rem;
        color: #64748b;
        margin: 0 0 24px 0;
        text-align: center;
        line-height: 1.4;
    }
    .input-group {
        margin-bottom: 18px;
    }
    .input-group label {
        display: block;
        font-size: 0.85rem;
        font-weight: 700;
        color: #282c3f;
        margin-bottom: 6px;
    }
    .input-group input {
        width: 100%;
        padding: 12px 14px;
        border: 1px solid #d4d5d9;
        border-radius: 8px;
        font-size: 0.95rem;
        box-sizing: border-box;
        outline: none;
    }
    .input-group input:focus {
        border-color: #fc8019;
    }
    .btn-auth {
        width: 100%;
        background: #fc8019;
        color: #ffffff;
        border: none;
        padding: 13px;
        border-radius: 8px;
        font-size: 1rem;
        font-weight: 800;
        cursor: pointer;
        transition: background-color 0.15s ease;
    }
    .btn-auth:hover {
        background: #e67210;
    }
    .alert-msg {
        padding: 10px 14px;
        border-radius: 8px;
        font-size: 0.88rem;
        margin-bottom: 18px;
    }
    .alert-error {
        background: #fef2f2;
        color: #b91c1c;
        border: 1px solid #fecaca;
    }
    .alert-success {
        background: #f0fdf4;
        color: #15803d;
        border: 1px solid #bbf7d0;
    }
    .back-link {
        display: block;
        text-align: center;
        margin-top: 20px;
        font-size: 0.88rem;
        color: #fc8019;
        text-decoration: none;
        font-weight: 700;
    }
    .back-link:hover {
        text-decoration: underline;
    }
</style>
</head>
<body>

<div class="auth-card">
    <div class="auth-brand">FoodWalla</div>

    <%
    String step = (String) request.getAttribute("step");
    String error = (String) request.getAttribute("error");
    String message = (String) request.getAttribute("message");
    %>

    <% if (error != null) { %>
        <div class="alert-msg alert-error"><%= error %></div>
    <% } %>

    <% if (message != null) { %>
        <div class="alert-msg alert-success"><%= message %></div>
    <% } %>

    <% if (!"verifyOtp".equals(step)) { %>
        <!-- Step 1: Request OTP -->
        <h2 class="auth-title">Forgot Password?</h2>
        <p class="auth-subtitle">Enter your registered email address and we'll send you an OTP.</p>

        <form action="forgot-password" method="post">
            <input type="hidden" name="action" value="sendOtp">
            <div class="input-group">
                <label for="email">Email Address</label>
                <input type="email" id="email" name="email" placeholder="e.g. name@example.com" required>
            </div>
            <button type="submit" class="btn-auth">SEND OTP</button>
        </form>
    <% } else { %>
        <!-- Step 2: Verify OTP & New Password -->
        <h2 class="auth-title">Reset Password</h2>
        <p class="auth-subtitle">Enter the 6-digit OTP sent to your email and set your new password.</p>

        <form action="forgot-password" method="post">
            <input type="hidden" name="action" value="verifyAndReset">
            
            <div class="input-group">
                <label for="otp">Enter 6-Digit OTP</label>
                <input type="text" id="otp" name="otp" maxlength="6" placeholder="123456" required style="letter-spacing: 4px; font-weight: bold; text-align: center;">
            </div>

            <div class="input-group">
                <label for="newPassword">New Password</label>
                <input type="password" id="newPassword" name="newPassword" placeholder="Minimum 6 characters" required>
            </div>

            <div class="input-group">
                <label for="confirmPassword">Confirm Password</label>
                <input type="password" id="confirmPassword" name="confirmPassword" placeholder="Re-enter password" required>
            </div>

            <button type="submit" class="btn-auth">UPDATE PASSWORD</button>
        </form>
    <% } %>

    <a href="login" class="back-link">&larr; Back to Login</a>
</div>

</body>
</html>