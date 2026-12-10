package com.tap.utility;

import java.util.Properties;
import java.util.Random;
import jakarta.mail.Authenticator;
import jakarta.mail.Message;
import jakarta.mail.PasswordAuthentication;
import jakarta.mail.Session;
import jakarta.mail.Transport;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

public class EmailUtil {

    // Enter your new project email and the 16-character App Password here
    private static final String SENDER_EMAIL = "vermaanehaa689@gmail.com"; 
    private static final String APP_PASSWORD = "erdkdchmblnhxxyj"; 

    public static String generateOTP() {
        Random random = new Random();
        int otp = 100000 + random.nextInt(900000);
        return String.valueOf(otp);
    }

    public static boolean sendOTPEmail(String recipientEmail, String otp, String purpose) {
        Properties props = new Properties();
        props.put("mail.smtp.auth", "true");
        props.put("mail.smtp.starttls.enable", "true");
        props.put("mail.smtp.host", "smtp.gmail.com");
        props.put("mail.smtp.port", "587");

        Session session = Session.getInstance(props, new Authenticator() {
            @Override
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SENDER_EMAIL, APP_PASSWORD);
            }
        });

        try {
            Message message = new MimeMessage(session);
            message.setFrom(new InternetAddress(SENDER_EMAIL, "FoodWalla Support"));
            message.setRecipients(Message.RecipientType.TO, InternetAddress.parse(recipientEmail));
            message.setSubject("FoodWalla Password Reset Code: " + otp);

            String htmlBody = "<div style='font-family: Arial, sans-serif; padding: 24px; color: #1e293b; max-width: 500px; border: 1px solid #e2e8f0; border-radius: 12px;'>"
                    + "<h2 style='color: #fc8019; margin-top: 0;'>FoodWalla</h2>"
                    + "<p>You requested a verification code for <strong>" + purpose + "</strong>.</p>"
                    + "<div style='background: #f8fafc; padding: 16px; text-align: center; border-radius: 8px; margin: 20px 0;'>"
                    + "<span style='font-size: 32px; font-weight: 800; letter-spacing: 6px; color: #0f8a65;'>" + otp + "</span>"
                    + "</div>"
                    + "<p style='color: #64748b; font-size: 0.85rem;'>This OTP is valid for 5 minutes. Do not share this code with anyone.</p>"
                    + "</div>";

            message.setContent(htmlBody, "text/html; charset=utf-8");
            Transport.send(message);
            return true;
        } catch (Exception e) {
            e.printStackTrace();
            return false;
        }
    }
    
    
//    public static void main(String[] args) {
//        // Send a test OTP to your personal email to check delivery
//        boolean success = sendOTPEmail("nehaverma01304@gmail.com", "123456", "System Verification");
//        if (success) {
//            System.out.println(">>> SUCCESS! Mail sent successfully.");
//        } else {
//            System.out.println(">>> FAILED to send email. Check console stack trace.");
//        }
//    }
}