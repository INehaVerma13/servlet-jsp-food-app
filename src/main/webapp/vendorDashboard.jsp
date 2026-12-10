<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.tap.model.User" %>
<%@ page import="com.tap.model.Restaurant" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null) {
        response.sendRedirect("login");
        return;
    }
    
    String role = user.getRole();
    if (role == null || !"RESTAURANT_ADMIN".equalsIgnoreCase(role.trim())) {
        response.sendRedirect("restaurant");
        return;
    }

    Restaurant restaurant = (Restaurant) request.getAttribute("restaurant");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Vendor Dashboard | FoodWalla Partner</title>
    
    <!-- Link to external stylesheet -->
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/vendor-dashboard.css">
</head>
<body>

    <!-- Header Navigation -->
    <header class="vendor-nav">
        <div class="brand-section">
            <span class="brand-title">FoodWalla</span>
            <span class="portal-tag">Partner Hub</span>
        </div>

        <div class="nav-actions">
            <div class="admin-chip">
                <div class="avatar"><%= user.getUserName().substring(0, 1).toUpperCase() %></div>
                <span class="admin-name"><%= user.getUserName() %></span>
            </div>
            <a href="logout" class="btn-logout">Logout</a>
        </div>
    </header>

    <main class="dashboard-container">

        <% if (restaurant != null) { %>
            <!-- Restaurant Banner -->
            <section class="store-hero">
                <div>
                    <h1 class="store-name"><%= restaurant.getName() %></h1>
                    <div class="store-details">
                        <span class="rating-pill">&#9733; <%= restaurant.getRating() %></span>
                        <span><%= restaurant.getCuisineType() %></span>
                        <span>&bull;</span>
                        <span><%= restaurant.getDeliveryTime() %> mins delivery</span>
                        <span>&bull;</span>
                        <span><%= restaurant.getAddress() %></span>
                    </div>
                </div>
                <div>
                    <div class="status-indicator online">
                        <span class="pulse-dot"></span>
                        Accepting Orders
                    </div>
                </div>
            </section>
        <% } %>

        <!-- KPI Performance Cards -->
        <section class="kpi-row">
            <div class="kpi-card">
                <div class="kpi-label">Today's Orders</div>
                <div class="kpi-val">0</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">In Kitchen</div>
                <div class="kpi-val">0</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Ready for Pickup</div>
                <div class="kpi-val">0</div>
            </div>
            <div class="kpi-card">
                <div class="kpi-label">Today's Revenue</div>
                <div class="kpi-val">&#8377;0.00</div>
            </div>
        </section>

        <!-- Operations Navigation -->
        <h2 class="actions-title">Store Management</h2>
        <section class="actions-grid">
            <div class="action-card">
                <div>
                    <h3 class="card-heading">Live Orders</h3>
                    <p class="card-desc">Review incoming orders, update kitchen preparation status, and assign delivery agents.</p>
                </div>
                <a href="vendorOrders?restaurantId=<%= restaurant != null ? restaurant.getRestaurantId() : "" %>" class="btn-primary-action">Manage Orders</a>
            </div>

            <div class="action-card">
                <div>
                    <h3 class="card-heading">Menu & Pricing</h3>
                    <p class="card-desc">Add new food items, update prices, or mark dishes as out-of-stock in real time.</p>
                </div>
                <a href="vendorMenu?restaurantId=<%= restaurant != null ? restaurant.getRestaurantId() : "" %>" class="btn-primary-action">Manage Menu</a>
            </div>

            <div class="action-card">
                <div>
                    <h3 class="card-heading">Store Settings</h3>
                    <p class="card-desc">Adjust operating hours, contact details, delivery boundaries, and kitchen delays.</p>
                </div>
                <a href="vendorSettings?restaurantId=<%= restaurant != null ? restaurant.getRestaurantId() : "" %>" class="btn-primary-action">Settings</a>
            </div>
        </section>

    </main>

</body>
</html>