package com.tap.controller;

import java.io.IOException;
import java.util.List;

import com.tap.dao.RestaurantDao;
import com.tap.daoImpl.MenuDaoImpl;
import com.tap.daoImpl.RestaurantDaoImpl;
import com.tap.model.Menu;
import com.tap.model.Restaurant;

import jakarta.servlet.RequestDispatcher;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

@WebServlet("/menu")
public class MenuController extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        String restIdParam = req.getParameter("restaurantId");
        if (restIdParam == null || restIdParam.trim().isEmpty()) {
            resp.sendRedirect("restaurant");
            return;
        }

        int restaurantId = Integer.parseInt(restIdParam.trim());

        // 1. Fetch Restaurant details & active/closed status
        RestaurantDao restaurantDao = new RestaurantDaoImpl();
        Restaurant restaurant = restaurantDao.getRestaurant(restaurantId);

        // 2. Fetch Menu items for this restaurant
        MenuDaoImpl menuDao = new MenuDaoImpl();
        List<Menu> menuList = menuDao.getAllMenusByRestaurant(restaurantId);

        // 3. Attach BOTH to the request scope
        req.setAttribute("restaurant", restaurant);
        req.setAttribute("allMenu", menuList);

        RequestDispatcher rd = req.getRequestDispatcher("menu.jsp");
        rd.forward(req, resp);
    }
}