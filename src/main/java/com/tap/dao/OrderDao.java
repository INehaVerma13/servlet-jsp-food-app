package com.tap.dao;

import java.util.List;

import com.tap.model.Orders;

public interface OrderDao {
	int addOrder(Orders order);
	Orders getOrder(int orderId);
	int updateOrder(Orders order);
	int deleteOrder(int orderId);
	List<Orders>getAllOrdersByUser(int userId);
	List<Orders> getOrdersByRestaurantId(int restaurantId);
	boolean updateOrderStatus(int orderId, String status);
	List<Orders> getOrdersByStatus(String status);
	List<Orders> getOrdersByDeliveryAgent(int deliveryAgentId);
	boolean assignDeliveryAgent(int orderId, int deliveryAgentId, String status);
	boolean cancelOrder(int orderId, int userId);
	
	int getTotalOrdersCount();
	double getTotalPlatformRevenue();
	List<Orders> getAllPlatformOrders();

}
