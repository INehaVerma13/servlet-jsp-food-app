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

@WebServlet("/vendorSettings")
public class VendorSettingsController extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {

        HttpSession session = req.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;

        if (user == null || !"RESTAURANT_ADMIN".equalsIgnoreCase(user.getRole())) {
            resp.sendRedirect("login");
            return;
        }

        RestaurantDao restaurantDao = new RestaurantDaoImpl();
        Restaurant restaurant = null;

        String restaurantIdParam = req.getParameter("restaurantId");
        if (restaurantIdParam != null && !restaurantIdParam.trim().isEmpty()) {
            try {
                int restaurantId = Integer.parseInt(restaurantIdParam.trim());
                restaurant = restaurantDao.getRestaurant(restaurantId);
            } catch (NumberFormatException ignored) {}
        }

        if (restaurant == null) {
            restaurant = restaurantDao.getRestaurantByAdminId(user.getUserId());
        }

        if (restaurant == null) {
            resp.sendRedirect("vendorDashboard");
            return;
        }

        req.setAttribute("restaurant", restaurant);
        req.getRequestDispatcher("vendorSettings.jsp").forward(req, resp);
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

        int restaurantId = Integer.parseInt(req.getParameter("restaurantId"));
        String name = req.getParameter("name");
        String cuisineType = req.getParameter("cuisineType");
        int deliveryTime = Integer.parseInt(req.getParameter("deliveryTime"));
        String address = req.getParameter("address");
        String imagePath = req.getParameter("imagePath");
        boolean isActive = "on".equalsIgnoreCase(req.getParameter("isActive")) 
                        || "true".equalsIgnoreCase(req.getParameter("isActive"));

        RestaurantDao restaurantDao = new RestaurantDaoImpl();
        Restaurant restaurant = restaurantDao.getRestaurant(restaurantId);

        if (restaurant != null) {
            restaurant.setName(name);
            restaurant.setCuisineType(cuisineType);
            restaurant.setDeliveryTime(deliveryTime);
            restaurant.setAddress(address);
            restaurant.setImagePath(imagePath);
            restaurant.setActive(isActive);

            restaurantDao.updateRestaurantSettings(restaurant);
        }

        resp.sendRedirect("vendorSettings?restaurantId=" + restaurantId + "&status=updated");
    }
}