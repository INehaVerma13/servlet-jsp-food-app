package com.tap.controller;

import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

import com.tap.dao.MenuDao;
import com.tap.dao.OrderDao;
import com.tap.dao.OrderItemDao;
import com.tap.dao.RestaurantDao;
import com.tap.daoImpl.MenuDaoImpl;
import com.tap.daoImpl.OrderDaoImpl;
import com.tap.daoImpl.OrderItemImpl;
import com.tap.daoImpl.RestaurantDaoImpl;
import com.tap.model.CartItem;
import com.tap.model.Menu;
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

@WebServlet("/trackOrder")
public class OrderTrackController extends HttpServlet {

    private OrderDao orderDao;
    private OrderItemDao orderItemDao;
    private RestaurantDao restaurantDao;
    private MenuDao menuDao;

    @Override
    public void init() throws ServletException {
        orderDao = new OrderDaoImpl();
        orderItemDao = new OrderItemImpl();
        restaurantDao = new RestaurantDaoImpl();
        menuDao = new MenuDaoImpl();
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();
        User user = (User) session.getAttribute("user");

        if (user == null) {
            resp.sendRedirect(req.getContextPath() + "/login.jsp");
            return;
        }

        String orderIdStr = req.getParameter("orderId");
        if (orderIdStr == null || orderIdStr.trim().isEmpty()) {
            resp.sendRedirect(req.getContextPath() + "/orders");
            return;
        }

        try {
            int orderId = Integer.parseInt(orderIdStr.trim());
            Orders order = orderDao.getOrder(orderId);

            if (order != null) {
                List<OrderItem> orderItems = orderItemDao.getOrderItemByOrders(orderId);
                List<CartItem> displayItems = new ArrayList<>();

                if (orderItems != null) {
                    for (OrderItem oi : orderItems) {
                        Menu menu = menuDao.getMenu(oi.getMenuId());
                        if (menu != null) {
                            displayItems.add(new CartItem(menu, oi.getQuantity()));
                        }
                    }
                }

                Restaurant restaurant = restaurantDao.getRestaurant(order.getRestaurantId());

                // Pass context flags
                session.setAttribute("confirmedOrder", order);
                session.setAttribute("confirmedItems", displayItems);
                session.setAttribute("confirmedRestaurant", restaurant);

                // EXPLICIT: Don't replay celebration popup when tracking from history
                req.setAttribute("skipCelebration", true);

                req.getRequestDispatcher("orderConfirmation.jsp").forward(req, resp);
                return;
            }
        } catch (Exception e) {
            e.printStackTrace();
        }

        resp.sendRedirect(req.getContextPath() + "/orders");
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        doGet(req, resp);
    }
}