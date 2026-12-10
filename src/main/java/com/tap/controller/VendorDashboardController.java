package com.tap.controller;

import java.io.IOException;

import com.tap.dao.RestaurantDao;
import com.tap.daoImpl.RestaurantDaoImpl;
import com.tap.model.Restaurant;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/vendorDashboard")
public class VendorDashboardController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        // 1. Guard check: Must be logged in as RESTAURANT_ADMIN
        if (user == null || !"RESTAURANT_ADMIN".equalsIgnoreCase(user.getRole())) {
            resp.sendRedirect("login");
            return;
        }

        // 2. Fetch the restaurant managed by this admin
        RestaurantDao restaurantDao = new RestaurantDaoImpl();
        Restaurant restaurant = restaurantDao.getRestaurantByAdminId(user.getUserId());

        // 3. Attach restaurant to request scope
        req.setAttribute("restaurant", restaurant);

        // 4. Forward to the presentation JSP
        req.getRequestDispatcher("vendorDashboard.jsp").forward(req, resp);
    }
}