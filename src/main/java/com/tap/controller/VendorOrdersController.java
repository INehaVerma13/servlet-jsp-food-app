package com.tap.controller;

import java.io.IOException;
import java.util.List;

import com.tap.dao.OrderDao;
import com.tap.dao.RestaurantDao;
import com.tap.daoImpl.OrderDaoImpl;
import com.tap.daoImpl.RestaurantDaoImpl;
import com.tap.model.Orders;
import com.tap.model.Restaurant;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/vendorOrders")
public class VendorOrdersController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // Security check
        if (user == null || !"RESTAURANT_ADMIN".equalsIgnoreCase(user.getRole())) {
            resp.sendRedirect("login");
            return;
        }

        // Fetch vendor's linked restaurant
        RestaurantDao restaurantDao = new RestaurantDaoImpl();
        Restaurant restaurant = restaurantDao.getRestaurantByAdminId(user.getUserId());

        if (restaurant == null) {
            resp.sendRedirect("vendorDashboard");
            return;
        }

        // Fetch orders for this restaurant
        OrderDao orderDao = new OrderDaoImpl();
        List<Orders> ordersList = orderDao.getOrdersByRestaurantId(restaurant.getRestaurantId());

        req.setAttribute("restaurant", restaurant);
        req.setAttribute("ordersList", ordersList);

        req.getRequestDispatcher("vendorOrders.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || !"RESTAURANT_ADMIN".equalsIgnoreCase(user.getRole())) {
            resp.sendRedirect("login");
            return;
        }

        int orderId = Integer.parseInt(req.getParameter("orderId"));
        String newStatus = req.getParameter("status");

        OrderDao orderDao = new OrderDaoImpl();
        orderDao.updateOrderStatus(orderId, newStatus);

        // Redirect back to GET so page refreshes with updated status
        resp.sendRedirect("vendorOrders");
    }
}