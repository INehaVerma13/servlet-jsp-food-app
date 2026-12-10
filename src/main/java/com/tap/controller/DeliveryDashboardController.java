package com.tap.controller;

import java.io.IOException;
import java.util.List;

import com.tap.dao.OrderDao;
import com.tap.daoImpl.OrderDaoImpl;
import com.tap.model.Orders;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/deliveryDashboard")
public class DeliveryDashboardController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // Security Guard
        if (user == null || !"DELIVERY_AGENT".equalsIgnoreCase(user.getRole())) {
            resp.sendRedirect("login");
            return;
        }

        OrderDao orderDao = new OrderDaoImpl();

        // 1. Orders ready for any agent to pick up
        List<Orders> availableOrders = orderDao.getOrdersByStatus("READY_FOR_PICKUP");

        // 2. Orders currently accepted by this delivery agent
        List<Orders> myActiveDeliveries = orderDao.getOrdersByDeliveryAgent(user.getUserId());

        req.setAttribute("availableOrders", availableOrders);
        req.setAttribute("myActiveDeliveries", myActiveDeliveries);

        req.getRequestDispatcher("deliveryDashboard.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || !"DELIVERY_AGENT".equalsIgnoreCase(user.getRole())) {
            resp.sendRedirect("login");
            return;
        }

        String action = req.getParameter("action");
        int orderId = Integer.parseInt(req.getParameter("orderId"));
        OrderDao orderDao = new OrderDaoImpl();

        if ("accept".equals(action)) {
            // Assign order to this agent and mark OUT_FOR_DELIVERY
            orderDao.assignDeliveryAgent(orderId, user.getUserId(), "OUT_FOR_DELIVERY");
        } else if ("delivered".equals(action)) {
            // Complete delivery
            orderDao.updateOrderStatus(orderId, "DELIVERED");
        }

        resp.sendRedirect("deliveryDashboard");
    }
}