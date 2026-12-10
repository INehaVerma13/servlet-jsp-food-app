package com.tap.controller;

import java.io.IOException;

import com.tap.dao.RestaurantDao;
import com.tap.daoImpl.RestaurantDaoImpl;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/admin/toggleRestaurant")
public class ToggleRestaurantStatusController extends HttpServlet {

    private RestaurantDao restaurantDao;

    @Override
    public void init() throws ServletException {
        restaurantDao = new RestaurantDaoImpl();
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        // Guard: check Super Admin credentials
        if (user == null || (!"SUPER_ADMIN".equalsIgnoreCase(user.getRole()) && !"ADMIN".equalsIgnoreCase(user.getRole()))) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String restIdStr = req.getParameter("restaurantId");
        String currentStatusStr = req.getParameter("currentStatus");

        if (restIdStr != null && currentStatusStr != null) {
            try {
                int restaurantId = Integer.parseInt(restIdStr.trim());
                boolean currentStatus = Boolean.parseBoolean(currentStatusStr.trim());
                
                // Toggle the boolean state
                restaurantDao.updateRestaurantStatus(restaurantId, !currentStatus);
            } catch (Exception e) {
                e.printStackTrace();
            }
        }

        // Redirect back to the Super Admin Dashboard
        resp.sendRedirect(req.getContextPath() + "/admin/dashboard");
    }
}