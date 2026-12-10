<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.tap.model.User" %>
<%@ page import="com.tap.model.Orders" %>
<%@ page import="com.tap.model.Restaurant" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"RESTAURANT_ADMIN".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("login");
        return;
    }

    Restaurant restaurant = (Restaurant) request.getAttribute("restaurant");
    List<Orders> ordersList = (List<Orders>) request.getAttribute("ordersList");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Incoming Orders | <%= restaurant != null ? restaurant.getName() : "Vendor Portal" %></title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/vendor-orders.css">
</head>
<body>

    <header class="vendor-nav">
        <div class="brand-title">FoodWalla <span style="font-weight: 400; font-size: 14px; color: var(--slate);">| <%= restaurant != null ? restaurant.getName() : "" %></span></div>
        <div>
            <a href="vendorDashboard" class="nav-link">&larr; Dashboard</a>
            <a href="logout" class="nav-link">Logout</a>
        </div>
    </header>

    <main class="orders-container">
        <div class="page-header">
            <h1>Customer Orders</h1>
            <p>Manage real-time order states and kitchen preparation flow.</p>
        </div>

        <div class="table-card">
            <% if (ordersList != null && !ordersList.isEmpty()) { %>
                <table>
                    <thead>
                        <tr>
                            <th>Order ID</th>
                            <th>Order Date</th>
                            <th>Payment</th>
                            <th>Amount</th>
                            <th>Status</th>
                            <th>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Orders o : ordersList) { 
                            String status = o.getStatus() != null ? o.getStatus().toUpperCase() : "PENDING";
                            String badgeClass = "status-pending";
                            if (status.contains("PREPAR")) badgeClass = "status-preparing";
                            else if (status.contains("READY")) badgeClass = "status-ready";
                            else if (status.contains("OUT")) badgeClass = "status-preparing";
                            else if (status.contains("DELIVERED")) badgeClass = "status-delivered";
                        %>
                            <tr>
                                <td><strong>#<%= o.getOrderId() %></strong></td>
                                <td><%= o.getOrderDate() %></td>
                                <td><%= o.getPaymentMode() %></td>
                                <td><strong>&#8377;<%= o.getTotalAmount() %></strong></td>
                                <td>
                                    <span class="status-pill <%= badgeClass %>"><%= status.replace("_", " ") %></span>
                                </td>
                                <td>
                                    <% if ("PENDING".equalsIgnoreCase(status) || "PLACED".equalsIgnoreCase(status)) { %>
                                        <form action="vendorOrders" method="post" style="display:inline;">
                                            <input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
                                            <input type="hidden" name="status" value="PREPARING">
                                            <button type="submit" class="btn-action btn-prepare">Accept & Prepare</button>
                                        </form>
                                    <% } else if ("PREPARING".equalsIgnoreCase(status)) { %>
                                        <form action="vendorOrders" method="post" style="display:inline;">
                                            <input type="hidden" name="orderId" value="<%= o.getOrderId() %>">
                                            <input type="hidden" name="status" value="READY_FOR_PICKUP">
                                            <button type="submit" class="btn-action btn-ready">Mark as Ready</button>
                                        </form>
                                    <% } else if ("READY_FOR_PICKUP".equalsIgnoreCase(status)) { %>
                                        <span style="color: #ea580c; font-size: 13px; font-weight: 600;">Awaiting Delivery Partner</span>
                                    <% } else if (status.contains("OUT")) { %>
                                        <span style="color: #2563eb; font-size: 13px; font-weight: 600;">
                                            &#128757; Picked up by Agent
                                        </span>
                                    <% } else { %>
                                        <span style="color: #10b981; font-size: 13px; font-weight: 600;">&#10003; Complete</span>
                                    <% } %>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } else { %>
                <div class="empty-state">
                    <h3>No orders received yet</h3>
                    <p style="margin-top: 8px;">New customer orders will appear here automatically.</p>
                </div>
            <% } %>
        </div>
    </main>

</body>
</html>