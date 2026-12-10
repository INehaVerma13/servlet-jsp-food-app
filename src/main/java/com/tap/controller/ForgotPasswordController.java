package com.tap.controller;

import java.io.IOException;
import com.tap.dao.UserDao;
import com.tap.daoImpl.UserDaoImpl;
import com.tap.model.User;
import com.tap.utility.EmailUtil;
import com.tap.utility.PasswordUtil; // 1. Added import for BCrypt hashing

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/forgot-password")
public class ForgotPasswordController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        req.getRequestDispatcher("forgotPassword.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String action = req.getParameter("action");
        HttpSession session = req.getSession();
        UserDao userDao = new UserDaoImpl();

        if ("sendOtp".equals(action)) {
            String email = req.getParameter("email");
            if (email != null) email = email.trim();

            User user = userDao.getUserByEmail(email);
            if (user == null) {
                req.setAttribute("error", "No user found with this email address.");
                req.getRequestDispatcher("forgotPassword.jsp").forward(req, resp);
                return;
            }

            String otp = EmailUtil.generateOTP();
            session.setAttribute("resetOtp", otp);
            session.setAttribute("resetEmail", email);
            session.setAttribute("otpExpiry", System.currentTimeMillis() + (5 * 60 * 1000)); // 5 min expiry

            boolean sent = EmailUtil.sendOTPEmail(email, otp, "Password Reset");
            if (sent) {
                req.setAttribute("step", "verifyOtp");
                req.setAttribute("message", "A 6-digit OTP has been sent to " + email);
            } else {
                req.setAttribute("error", "Failed to send email. Check internet connection or credentials.");
            }
            req.getRequestDispatcher("forgotPassword.jsp").forward(req, resp);

        } else if ("verifyAndReset".equals(action)) {
            String enteredOtp = req.getParameter("otp");
            String newPassword = req.getParameter("newPassword");
            String confirmPassword = req.getParameter("confirmPassword");

            String sessionOtp = (String) session.getAttribute("resetOtp");
            String sessionEmail = (String) session.getAttribute("resetEmail");
            Long expiry = (Long) session.getAttribute("otpExpiry");

            if (sessionOtp == null || expiry == null || System.currentTimeMillis() > expiry) {
                req.setAttribute("error", "OTP has expired. Please request a new one.");
                req.setAttribute("step", "sendOtp");
                req.getRequestDispatcher("forgotPassword.jsp").forward(req, resp);
                return;
            }

            if (!sessionOtp.equals(enteredOtp != null ? enteredOtp.trim() : "")) {
                req.setAttribute("error", "Invalid OTP entered. Please try again.");
                req.setAttribute("step", "verifyOtp");
                req.getRequestDispatcher("forgotPassword.jsp").forward(req, resp);
                return;
            }

            if (newPassword == null || !newPassword.equals(confirmPassword)) {
                req.setAttribute("error", "Passwords do not match.");
                req.setAttribute("step", "verifyOtp");
                req.getRequestDispatcher("forgotPassword.jsp").forward(req, resp);
                return;
            }

            // 2. Hash the new password before updating database
            String hashedPassword = PasswordUtil.hashPassword(newPassword);

            // 3. Save the encrypted hash
            int updated = userDao.updatePassword(sessionEmail, hashedPassword);

            if (updated > 0) {
                // Clear session attributes
                session.removeAttribute("resetOtp");
                session.removeAttribute("resetEmail");
                session.removeAttribute("otpExpiry");

                resp.sendRedirect(req.getContextPath() + "/login?msg=passwordResetSuccess");
            } else {
                req.setAttribute("error", "Could not update password. Please try again.");
                req.setAttribute("step", "verifyOtp");
                req.getRequestDispatcher("forgotPassword.jsp").forward(req, resp);
            }
        }
    }
}