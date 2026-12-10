package com.tap.controller;

import java.io.IOException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

import com.tap.dao.OrderDao;
import com.tap.dao.OrderItemDao;
import com.tap.dao.RestaurantDao;
import com.tap.daoImpl.OrderDaoImpl;
import com.tap.daoImpl.OrderItemImpl;
import com.tap.daoImpl.RestaurantDaoImpl;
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

@WebServlet("/orders")
public class OrdersHistoryController extends HttpServlet {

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
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws ServletException, IOException {
        HttpSession session = req.getSession();

        // 1. Guard check: Must be logged in
        User user = (User) session.getAttribute("user");
        if (user == null) {
            req.setAttribute("error", "Please sign in to view your orders.");
            req.getRequestDispatcher("login.jsp").forward(req, resp);
            return;
        }

        // 2. Fetch all orders for this user
        List<Orders> orderList = orderDao.getAllOrdersByUser(user.getUserId());
        req.setAttribute("orderList", orderList);

        // 3. Fetch ordered items and restaurant for each order
        Map<Integer, List<OrderItem>> orderItemsMap = new HashMap<>();
        Map<Integer, Restaurant> restaurantMap = new HashMap<>();

        if (orderList != null) {
            for (Orders ord : orderList) {
                List<OrderItem> items = orderItemDao.getOrderItemByOrders(ord.getOrderId());
                orderItemsMap.put(ord.getOrderId(), items);

                if (!restaurantMap.containsKey(ord.getRestaurantId())) {
                    try {
                        Restaurant rest = restaurantDao.getRestaurant(ord.getRestaurantId());
                        restaurantMap.put(ord.getRestaurantId(), rest);
                    } catch (Exception e) {
                        e.printStackTrace();
                    }
                }
            }
        }
        
        req.setAttribute("orderItemsMap", orderItemsMap);
        req.setAttribute("restaurantMap", restaurantMap);

        // 4. Forward to orders.jsp
        req.getRequestDispatcher("orders.jsp").forward(req, resp);
    }
}