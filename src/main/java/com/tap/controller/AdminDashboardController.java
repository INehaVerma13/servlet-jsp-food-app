package com.tap.controller;

import java.io.IOException;
import java.util.List;

import com.tap.dao.OrderDao;
import com.tap.dao.RestaurantDao;
import com.tap.dao.UserDao;
import com.tap.daoImpl.OrderDaoImpl;
import com.tap.daoImpl.RestaurantDaoImpl;
import com.tap.daoImpl.UserDaoImpl;
import com.tap.model.Orders;
import com.tap.model.Restaurant;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/dashboard")
public class AdminDashboardController extends HttpServlet {

    private UserDao userDao;
    private RestaurantDao restaurantDao;
    private OrderDao orderDao;

    @Override
    public void init() throws ServletException {
        userDao = new UserDaoImpl();
        restaurantDao = new RestaurantDaoImpl();
        orderDao = new OrderDaoImpl();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        // 1. Authorization Guard: Check for SUPER_ADMIN or ADMIN role
        if (user == null || (!"SUPER_ADMIN".equalsIgnoreCase(user.getRole()) && !"ADMIN".equalsIgnoreCase(user.getRole()))) {
            req.setAttribute("error", "Access denied. Administrator credentials required.");
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        // 2. Fetch Aggregated Platform Statistics
        int totalUsers = userDao.getTotalUsersCount();
        int totalRestaurants = restaurantDao.getTotalRestaurantsCount();
        int totalOrders = orderDao.getTotalOrdersCount();
        double totalRevenue = orderDao.getTotalPlatformRevenue();

        // 3. Fetch Data Feeds for Audit Tables
        List<Orders> recentOrders = orderDao.getAllPlatformOrders();
        List<Restaurant> restaurantList = restaurantDao.getAllRestaurant();

        // 4. Set Request Attributes
        req.setAttribute("totalUsers", totalUsers);
        req.setAttribute("totalRestaurants", totalRestaurants);
        req.setAttribute("totalOrders", totalOrders);
        req.setAttribute("totalRevenue", totalRevenue);
        req.setAttribute("recentOrders", recentOrders);
        req.setAttribute("restaurantList", restaurantList);

        // 5. Forward to Admin Dashboard JSP
        req.getRequestDispatcher("/adminDashboard.jsp").forward(req, resp);
    }
}