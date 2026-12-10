<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.tap.model.User" %>
<%@ page import="com.tap.model.Restaurant" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"RESTAURANT_ADMIN".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("login");
        return;
    }

    Restaurant restaurant = (Restaurant) request.getAttribute("restaurant");
    String status = request.getParameter("status");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Store Settings - <%= restaurant != null ? restaurant.getName() : "FoodWalla" %></title>

    <!-- App Styles -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/vendor-settings.css">
</head>
<body>

    <!-- Ambient Glowing Orbs -->
    <div class="bg-orb bg-orb-1"></div>
    <div class="bg-orb bg-orb-2"></div>
    <div class="bg-orb bg-orb-3"></div>

    <!-- Reusable Navbar -->
    <jsp:include page="includes/navbar.jsp" />

    <main class="page-wrapper settings-wrapper">

        <div class="settings-header">
            <h1>Store Settings - <span><%= restaurant != null ? restaurant.getName() : "" %></span></h1>
            <p>Manage outlet operating status, delivery estimation, and store details.</p>
        </div>

        <% if ("updated".equals(status)) { %>
            <div class="alert-success">
                <i class="fa-solid fa-circle-check"></i> Store profile updated successfully!
            </div>
        <% } %>

        <div class="settings-card">
            <form action="vendorSettings" method="post">
                <input type="hidden" name="restaurantId" value="<%= restaurant != null ? restaurant.getRestaurantId() : 0 %>">

                <div class="settings-grid">

                    <div class="full-col">
                        <div class="status-toggle-card">
                            <div class="status-info">
                                <strong>Outlet Online Status</strong>
                                <span>When disabled, your store appears closed to customers on the app.</span>
                            </div>
                            <label class="switch">
                                <input type="checkbox" name="isActive" <%= (restaurant != null && restaurant.isActive()) ? "checked" : "" %>>
                                <span class="slider"></span>
                            </label>
                        </div>
                    </div>

                    <div class="form-field">
                        <label>Restaurant Name</label>
                        <input type="text" name="name" required value="<%= restaurant != null ? restaurant.getName() : "" %>">
                    </div>

                    <div class="form-field">
                        <label>Cuisine Tags (Comma separated)</label>
                        <input type="text" name="cuisineType" required value="<%= restaurant != null ? restaurant.getCuisineType() : "" %>">
                    </div>

                    <div class="form-field">
                        <label>Estimated Delivery Time (Mins)</label>
                        <input type="number" name="deliveryTime" required value="<%= restaurant != null ? restaurant.getDeliveryTime() : 30 %>">
                    </div>

                    <div class="form-field">
                        <label>Hero Banner Image URL</label>
                        <input type="url" name="imagePath" id="bannerInput" value="<%= (restaurant != null && restaurant.getImagePath() != null) ? restaurant.getImagePath() : "" %>" oninput="updatePreview(this.value)">
                    </div>

                    <div class="full-col form-field">
                        <label>Banner Preview</label>
                        <div class="banner-preview-box">
                            <img id="bannerPreview" src="<%= (restaurant != null && restaurant.getImagePath() != null && !restaurant.getImagePath().trim().isEmpty()) ? restaurant.getImagePath() : "https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=1000" %>" alt="Banner Preview">
                        </div>
                    </div>

                    <div class="full-col form-field">
                        <label>Store Address</label>
                        <textarea name="address" rows="3" required><%= restaurant != null ? restaurant.getAddress() : "" %></textarea>
                    </div>

                </div>

                <div class="settings-actions">
                    <a href="vendorDashboard" class="btn-toggle" style="padding: 12px 20px; text-decoration: none; display: inline-flex; align-items: center;">Cancel</a>
                    <button type="submit" class="btn-save-settings">
                        <i class="fa-solid fa-floppy-disk"></i> Save Changes
                    </button>
                </div>
            </form>
        </div>

    </main>

    <!-- Reusable Footer -->
    <jsp:include page="includes/footer.jsp" />

    <script>
        function updatePreview(url) {
            const preview = document.getElementById('bannerPreview');
            if (url && url.trim().length > 0) {
                preview.src = url;
            } else {
                preview.src = "https://images.unsplash.com/photo-1546833999-b9f581a1996d?w=1000";
            }
        }
    </script>

</body>
</html>