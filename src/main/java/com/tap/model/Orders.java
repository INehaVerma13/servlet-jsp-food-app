package com.tap.model;

import java.sql.Timestamp;

public class Orders {
	private int orderId;
	private int userId; 
	private int restaurantId; 
	private Timestamp orderDate; 
	private double totalAmount; 
	private String status; 
	private String paymentMode;
	private int deliveryAgentId;
	
	public Orders() {
		
	}
	
	public Orders(int userId, int restaurantId, Timestamp orderDate, double totalAmount, String status, String paymentMode)
	{ 
				this.userId=userId; 
				this.restaurantId=restaurantId; 
				this.orderDate=orderDate; 
				this.totalAmount=totalAmount; 
				this.status=status; 
				this.paymentMode=paymentMode;
	}
	
	public Orders(int orderId, int userId, int restaurantId, Timestamp orderDate, double totalAmount, String status, String paymentMode)
	{
		        this.orderId=orderId; 
				this.userId=userId; 
				this.restaurantId=restaurantId; 
				this.orderDate=orderDate; 
				this.totalAmount=totalAmount; 
				this.status=status; 
				this.paymentMode=paymentMode;
	}
	
	public void setOrderId(int orderId)
	{
		this.orderId=orderId;
	}
	
	public int getOrderId()
	{
		return orderId;
	}
	
	public void setUserId(int userId)
	{
		this.userId=userId;
	}
	
	public int getUserId()
	{
		return userId;
	}
	
	public void setRestaurantId(int restaurantId)
	{
		this.restaurantId=restaurantId;
	}
	
	public int getRestaurantId()
	{
		return restaurantId;
	}
	
	public void setOrderDate(Timestamp orderDate)
	{
		this.orderDate=orderDate;
	}
	
	public Timestamp getOrderDate()
	{
		return orderDate;
	}
	
	public void setTotalAmount(double totalAmount)
	{
		this.totalAmount=totalAmount;
	}
	
	public double getTotalAmount()
	{
		return totalAmount;
	}
	
	public void setStatus(String status)
	{
		this.status=status;
	}
	
	public String getStatus()
	{
		return status;
	}
	
	public void setPaymentMode(String paymentMode)
	{
		this.paymentMode=paymentMode;
	}
	
	public String getPaymentMode()
	{
		return paymentMode;
	}
	
	public int getDeliveryAgentId() {
	    return deliveryAgentId;
	}

	public void setDeliveryAgentId(int deliveryAgentId) {
	    this.deliveryAgentId = deliveryAgentId;
	}
	
	
	@Override
	public String toString() {
		return "Orders [orderId=" + orderId + ", userId=" + userId + ", restaurantId=" + restaurantId + ", orderDate="
				+ orderDate + ", totalAmount=" + totalAmount + ", status=" + status + ", paymentMode=" + paymentMode
				+ "]";
	}
	
}
