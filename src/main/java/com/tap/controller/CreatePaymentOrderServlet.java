package com.tap.controller;

import java.io.IOException;
import org.json.JSONObject;

import com.razorpay.Order;
import com.razorpay.RazorpayClient;
import com.razorpay.RazorpayException;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/createPaymentOrder")
public class CreatePaymentOrderServlet extends HttpServlet {

    // Paste your downloaded Test Keys here
    private static final String KEY_ID = "rzp_test_Trp22CSE28cQgR";
    private static final String KEY_SECRET = "81DVA6i7XTNEsiG0ExeUj3qR";

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.setContentType("application/json");
        resp.setCharacterEncoding("UTF-8");

        String amountStr = req.getParameter("amount");
        double amount = 0.0;

        if (amountStr != null && !amountStr.trim().isEmpty()) {
            try {
                amount = Double.parseDouble(amountStr.trim());
            } catch (NumberFormatException e) {
                amount = 0.0;
            }
        }

        try {
            RazorpayClient razorpay = new RazorpayClient(KEY_ID, KEY_SECRET);

            // Razorpay processes amounts in subunits/paise (₹1 = 100 paise)
            JSONObject orderRequest = new JSONObject();
            orderRequest.put("amount", (int) Math.round(amount * 100));
            orderRequest.put("currency", "INR");
            orderRequest.put("receipt", "rcpt_" + System.currentTimeMillis());

            Order order = razorpay.orders.create(orderRequest);

            JSONObject responseJson = new JSONObject(); 
         // Option A: Convert explicitly using toString() or Integer cast
            responseJson.put("razorpayOrderId", (String) order.get("id"));
            responseJson.put("amount", (Integer) order.get("amount"));
            responseJson.put("keyId", KEY_ID);

            resp.getWriter().write(responseJson.toString());

        } catch (RazorpayException e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\": \"" + e.getMessage() + "\"}");
        }
    }
}