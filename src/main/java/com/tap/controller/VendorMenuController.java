package com.tap.controller;

import java.io.IOException;
import java.util.List;

import com.tap.dao.MenuDao;
import com.tap.dao.RestaurantDao;
import com.tap.daoImpl.MenuDaoImpl;
import com.tap.daoImpl.RestaurantDaoImpl;
import com.tap.model.Menu;
import com.tap.model.Restaurant;
import com.tap.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

@WebServlet("/vendorMenu")
public class VendorMenuController extends HttpServlet {
	
	
	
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

	    // 1. Try reading restaurantId from query string (?restaurantId=1)
	    String restaurantIdParam = req.getParameter("restaurantId");
	    if (restaurantIdParam != null && !restaurantIdParam.trim().isEmpty()) {
	        try {
	            int restaurantId = Integer.parseInt(restaurantIdParam.trim());
	            restaurant = restaurantDao.getRestaurant(restaurantId);
	        } catch (NumberFormatException ignored) {}
	    }

	    // 2. Fallback to admin ID if parameter wasn't present
	    if (restaurant == null) {
	        restaurant = restaurantDao.getRestaurantByAdminId(user.getUserId());
	    }

	    // If still null, return to dashboard
	    if (restaurant == null) {
	        resp.sendRedirect("vendorDashboard");
	        return;
	    }

	    MenuDao menuDao = new MenuDaoImpl();
	    List<Menu> menuList = menuDao.getAllMenusByRestaurant(restaurant.getRestaurantId());

	    req.setAttribute("restaurant", restaurant);
	    req.setAttribute("menuList", menuList);

	    req.getRequestDispatcher("vendorMenu.jsp").forward(req, resp);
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

        String action = req.getParameter("action");
        MenuDao menuDao = new MenuDaoImpl();

        if ("add".equals(action)) {
            int restaurantId = Integer.parseInt(req.getParameter("restaurantId"));
            String itemName = req.getParameter("itemName");
            String description = req.getParameter("description");
            double price = Double.parseDouble(req.getParameter("price"));
            String imagePath = req.getParameter("imagePath");
            boolean isVeg = Boolean.parseBoolean(req.getParameter("isVeg"));

            if (imagePath == null || imagePath.trim().isEmpty()) {
                imagePath = "https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400";
            }

            Menu item = new Menu();
            item.setRestaurantId(restaurantId);
            item.setItemName(itemName);
            item.setDescription(description);
            item.setPrice(price);
            item.setIsAvailable(true);
            item.setImagePath(imagePath);
            item.setVeg(isVeg);

            menuDao.addMenu(item);
        }else if ("toggleStatus".equals(action)) {
            int menuId = Integer.parseInt(req.getParameter("menuId"));
            boolean isAvailable = Boolean.parseBoolean(req.getParameter("isAvailable"));
            menuDao.updateItemAvailability(menuId, !isAvailable);

        } else if ("delete".equals(action)) {
            int menuId = Integer.parseInt(req.getParameter("menuId"));
            menuDao.deleteMenu(menuId);
        }

        resp.sendRedirect("vendorMenu");
    }
}