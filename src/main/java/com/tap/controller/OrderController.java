package com.tap.controller;

import java.io.IOException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.Collection;
import java.util.List;

import org.json.JSONObject;
import com.razorpay.Utils;

import com.tap.dao.OrderDao;
import com.tap.dao.OrderItemDao;
import com.tap.dao.RestaurantDao;
import com.tap.daoImpl.OrderDaoImpl;
import com.tap.daoImpl.OrderItemImpl;
import com.tap.daoImpl.RestaurantDaoImpl;
import com.tap.model.Cart;
import com.tap.model.CartItem;
import com.tap.model.OrderItem;
import com.tap.model.Orders;
import com.tap.model.Restaurant;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/order")
public class OrderController extends HttpServlet {

    private static final String RAZORPAY_KEY_SECRET = "81DVA6i7XTNEsiG0ExeUj3qR";

    private OrderDao orderDao;
    private OrderItemDao orderItemDao;
    private RestaurantDao restaurantDao;

    @Override
    public void init() throws ServletException {
        orderDao = new OrderDaoImpl();
        orderItemDao = new OrderItemImpl();
        restaurantDao = new RestaurantDaoImpl();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();

        // 1. Guard check: User authentication
        User user = (User) session.getAttribute("user");
        if (user == null) {
            req.setAttribute("error", "Please login to complete your order.");
            req.getRequestDispatcher("login.jsp").forward(req, resp);
            return;
        }

        // 2. Guard check: Active cart with items
        Cart cart = (Cart) session.getAttribute("cart");
        if (cart == null || cart.getItems() == null || cart.getItems().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/cart");
            return;
        }

        // 3. Extract and verify payment parameters
        String paymentMode = req.getParameter("paymentMode");
        if (paymentMode == null || paymentMode.trim().isEmpty()) {
            paymentMode = "COD";
        }

        // Razorpay Cryptographic Verification for Online checkout
        if ("Online".equalsIgnoreCase(paymentMode)) {
            String razorpayPaymentId = req.getParameter("razorpay_payment_id");
            String razorpayOrderId = req.getParameter("razorpay_order_id");
            String razorpaySignature = req.getParameter("razorpay_signature");

            if (razorpayPaymentId == null || razorpayOrderId == null || razorpaySignature == null) {
                req.setAttribute("error", "Payment details missing. Please try again.");
                req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                return;
            }

            try {
                JSONObject attributes = new JSONObject();
                attributes.put("razorpay_order_id", razorpayOrderId);
                attributes.put("razorpay_payment_id", razorpayPaymentId);
                attributes.put("razorpay_signature", razorpaySignature);

                boolean isValidSignature = Utils.verifyPaymentSignature(attributes, RAZORPAY_KEY_SECRET);
                if (!isValidSignature) {
                    req.setAttribute("error", "Payment verification failed. Potential tampering detected.");
                    req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                    return;
                }

                paymentMode = "Online (UPI/Cards)";
            } catch (Exception e) {
                e.printStackTrace();
                req.setAttribute("error", "Unable to complete payment verification: " + e.getMessage());
                req.getRequestDispatcher("checkout.jsp").forward(req, resp);
                return;
            }
        }

        double totalAmount = 0.0;
        String totalAmountStr = req.getParameter("totalAmount");
        if (totalAmountStr != null && !totalAmountStr.trim().isEmpty()) {
            try {
                totalAmount = Double.parseDouble(totalAmountStr);
            } catch (NumberFormatException e) {
                totalAmount = 0.0;
            }
        }

        // Capture delivery address from form inputs
        String flat = req.getParameter("flat");
        String building = req.getParameter("building");
        String street = req.getParameter("address");
        String landmark = req.getParameter("landmark");
        String pincode = req.getParameter("pincode");

        StringBuilder fullAddress = new StringBuilder();
        if (flat != null && !flat.trim().isEmpty()) fullAddress.append(flat.trim()).append(", ");
        if (building != null && !building.trim().isEmpty()) fullAddress.append(building.trim()).append(", ");
        if (street != null && !street.trim().isEmpty()) fullAddress.append(street.trim());
        if (landmark != null && !landmark.trim().isEmpty()) fullAddress.append(" (Near ").append(landmark.trim()).append(")");
        if (pincode != null && !pincode.trim().isEmpty()) fullAddress.append(" - ").append(pincode.trim());

        String deliveryAddress = fullAddress.length() > 0 ? fullAddress.toString() : user.getAddress();

        // 4. Determine restaurantId from cart
        Collection<CartItem> cartItems = cart.getItems();
        int restaurantId = 0;
        for (CartItem item : cartItems) {
            if (item.getMenu() != null) {
                restaurantId = item.getMenu().getRestaurantId();
                break;
            }
        }

        // 5. Construct and insert parent order
        Orders order = new Orders();
        order.setUserId(user.getUserId());
        order.setRestaurantId(restaurantId);
        order.setOrderDate(new Timestamp(System.currentTimeMillis()));
        order.setTotalAmount(totalAmount);
        order.setStatus("Placed");
        order.setPaymentMode(paymentMode);

        int orderId = orderDao.addOrder(order);

        // 6. Save items and stash confirmation state
        if (orderId > 0) {
            order.setOrderId(orderId);

            for (CartItem item : cartItems) {
                OrderItem orderItem = new OrderItem();
                orderItem.setOrderId(orderId);
                orderItem.setMenuId(item.getMenu().getMenuId());
                orderItem.setQuantity(item.getQuantity());
                orderItem.setTotalAmount(item.getMenu().getPrice() * item.getQuantity());

                orderItemDao.addOrderItem(orderItem);
            }

            // Stash real data for orderConfirmation.jsp before cart is cleared
            List<CartItem> itemsSnapshot = new ArrayList<>(cartItems);
            session.setAttribute("confirmedItems", itemsSnapshot);
            session.setAttribute("confirmedOrder", order);
            session.setAttribute("latestOrder", order);
            session.setAttribute("confirmedAddress", deliveryAddress);

            // Fetch restaurant details for the confirmation receipt header
            try {
                Restaurant orderedRestaurant = restaurantDao.getRestaurant(restaurantId);
                session.setAttribute("confirmedRestaurant", orderedRestaurant);
            } catch (Exception e) {
                e.printStackTrace();
            }

            // 7. Clear cart
            session.removeAttribute("cart");

            // 8. Redirect to tracking view
            session.setAttribute("isFreshOrder", true);
            resp.sendRedirect(req.getContextPath() + "/orderConfirmation.jsp");
        } else {
            req.setAttribute("error", "Failed to place order. Please try again.");
            req.getRequestDispatcher("checkout.jsp").forward(req, resp);
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        resp.sendRedirect(req.getContextPath() + "/restaurant");
    }
}