package com.tap.model;

public class OrderItem {
    private int orderItemId; 
    private int orderId; 
    private int menuId;
    private int quantity = 1;
    private double totalAmount;
    private String itemName; // Joined from menu table

    public OrderItem() {
    }

    public OrderItem(int orderId, int menuId, double totalAmount) {
        this.orderId = orderId;
        this.menuId = menuId; 
        this.totalAmount = totalAmount;    
    }

    public OrderItem(int orderItemId, int orderId, int menuId, double totalAmount) {
        this.orderItemId = orderItemId;
        this.orderId = orderId;
        this.menuId = menuId; 
        this.totalAmount = totalAmount;    
    }

    public int getOrderItemId() {
        return orderItemId;
    }
    public void setOrderItemId(int orderItemId) {
        this.orderItemId = orderItemId;
    }

    public int getOrderId() {
        return orderId;
    }
    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getMenuId() {
        return menuId;
    }
    public void setMenuId(int menuId) {
        this.menuId = menuId;
    }

    public int getQuantity() {
        return quantity;
    }
    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public double getTotalAmount() {
        return totalAmount;
    }
    public void setTotalAmount(double totalAmount) {
        this.totalAmount = totalAmount;
    }

    public String getItemName() {
        return itemName;
    }
    public void setItemName(String itemName) {
        this.itemName = itemName;
    }

    @Override
    public String toString() {
        return "OrderItem [OrderItemId=" + orderItemId + ", OrderId=" + orderId 
                + ", MenuId=" + menuId + ", ItemName=" + itemName 
                + ", Quantity=" + quantity + ", TotalAmount=" + totalAmount + "]";
    }
}