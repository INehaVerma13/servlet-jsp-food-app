<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List" %>
<%@ page import="com.tap.model.User" %>
<%@ page import="com.tap.model.Menu" %>
<%@ page import="com.tap.model.Restaurant" %>
<%
    User user = (User) session.getAttribute("user");
    if (user == null || !"RESTAURANT_ADMIN".equalsIgnoreCase(user.getRole())) {
        response.sendRedirect("login");
        return;
    }

    Restaurant restaurant = (Restaurant) request.getAttribute("restaurant");
    List<Menu> menuList = (List<Menu>) request.getAttribute("menuList");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Menu Management - <%= restaurant != null ? restaurant.getName() : "FoodWalla" %></title>
    
    <!-- Shared App Style Sheets -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/vendor-menu.css">
</head>
<body>

    <!-- Ambient Glowing Orbs -->
    <div class="bg-orb bg-orb-1"></div>
    <div class="bg-orb bg-orb-2"></div>
    <div class="bg-orb bg-orb-3"></div>

    <!-- Reusable Navbar -->
    <jsp:include page="includes/navbar.jsp" />

    <main class="page-wrapper menu-wrapper">

        <div class="menu-top-row">
            <div>
                <h1>Menu Management - <span><%= restaurant != null ? restaurant.getName() : "" %></span></h1>
                <p style="color: #64748b; font-size: 0.95rem; margin-top: 4px;">
                    Add dishes, update pricing, or toggle availability in real-time.
                </p>
            </div>
            <button class="btn-open-modal" onclick="openAddModal()">
                <i class="fa-solid fa-plus"></i> Add New Dish
            </button>
        </div>

        <div class="menu-table-card">
            <% if (menuList != null && !menuList.isEmpty()) { %>
                <table class="menu-table">
                    <thead>
                        <tr>
                            <th>Dish</th>
                            <th>Type</th>
                            <th>Price</th>
                            <th>Status</th>
                            <th>Actions</th>
                        </tr>
                    </thead>
                    <tbody>
                        <% for (Menu m : menuList) { %>
                            <tr>
                                <td>
                                    <div class="dish-cell">
                                        <img src="<%= m.getImagePath() %>" alt="<%= m.getItemName() %>" onerror="this.src='https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400'">
                                        <div>
                                            <div class="dish-name"><%= m.getItemName() %></div>
                                            <div class="dish-desc"><%= m.getDescription() %></div>
                                        </div>
                                    </div>
                                </td>
                                <td>
                                    <% if (m.isVeg()) { %>
                                        <span class="veg-badge">
                                            <span class="indicator-box"><span class="indicator-dot"></span></span>
                                            Veg
                                        </span>
                                    <% } else { %>
                                        <span class="nonveg-badge">
                                            <span class="indicator-box"><span class="indicator-dot"></span></span>
                                            Non-Veg
                                        </span>
                                    <% } %>
                                </td>
                                <td><span class="dish-price">&#8377;<%= m.getPrice() %></span></td>
                                <td>
                                    <span class="stock-pill <%= m.isAvailable() ? "in-stock" : "out-of-stock" %>">
                                        <%= m.isAvailable() ? "In Stock" : "Out of Stock" %>
                                    </span>
                                </td>
                                <td>
                                    <div class="table-actions">
                                        <!-- Toggle Availability Form -->
                                        <form action="vendorMenu" method="post" style="display:inline;">
                                            <input type="hidden" name="action" value="toggleStatus">
                                            <input type="hidden" name="menuId" value="<%= m.getMenuId() %>">
                                            <input type="hidden" name="isAvailable" value="<%= m.isAvailable() %>">
                                            <button type="submit" class="btn-toggle">
                                                <%= m.isAvailable() ? "Mark Unavailable" : "Mark Available" %>
                                            </button>
                                        </form>

                                        <!-- Delete Item Form -->
                                        <form action="vendorMenu" method="post" style="display:inline;" onsubmit="return confirm('Are you sure you want to delete this dish?');">
                                            <input type="hidden" name="action" value="delete">
                                            <input type="hidden" name="menuId" value="<%= m.getMenuId() %>">
                                            <button type="submit" class="btn-delete">
                                                <i class="fa-solid fa-trash"></i>
                                            </button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        <% } %>
                    </tbody>
                </table>
            <% } else { %>
                <div style="padding: 48px; text-align: center; color: #64748b;">
                    <i class="fa-solid fa-utensils" style="font-size: 2.5rem; color: #cbd5e1; margin-bottom: 12px;"></i>
                    <h3>No menu items found</h3>
                    <p style="margin-top: 4px;">Click "Add New Dish" above to populate your restaurant menu.</p>
                </div>
            <% } %>
        </div>

    </main>

    <!-- Modal Popup for Adding New Dish -->
    <div class="modal-overlay" id="addModal">
        <div class="modal-card">
            <div class="modal-header">
                <h3>Add New Menu Item</h3>
                <button class="modal-close" onclick="closeAddModal()">&times;</button>
            </div>
            <form action="vendorMenu" method="post">
                <input type="hidden" name="action" value="add">
                <input type="hidden" name="restaurantId" value="<%= restaurant != null ? restaurant.getRestaurantId() : 0 %>">

                <div class="form-group">
                    <label>Dish Name</label>
                    <input type="text" name="itemName" required placeholder="e.g., Paneer Butter Masala">
                </div>

                <div class="form-group">
                    <label>Food Type</label>
                    <select name="isVeg">
                        <option value="true">Veg</option>
                        <option value="false">Non-Veg</option>
                    </select>
                </div>

                <div class="form-group">
                    <label>Price (&#8377;)</label>
                    <input type="number" step="0.5" name="price" required placeholder="e.g., 280.00">
                </div>

                <div class="form-group">
                    <label>Description</label>
                    <textarea name="description" rows="2" placeholder="Brief ingredients or dish description"></textarea>
                </div>

                <div class="form-group">
                    <label>Image URL</label>
                    <input type="url" name="imagePath" placeholder="https://images.unsplash.com/...">
                </div>

                <button type="submit" class="btn-submit-dish">Add to Menu</button>
            </form>
        </div>
    </div>

    <!-- Reusable Footer -->
    <jsp:include page="includes/footer.jsp" />

    <script>
        function openAddModal() {
            document.getElementById('addModal').style.display = 'flex';
        }
        function closeAddModal() {
            document.getElementById('addModal').style.display = 'none';
        }
        // Close modal if user clicks outside of modal-card
        window.onclick = function(event) {
            const modal = document.getElementById('addModal');
            if (event.target === modal) {
                closeAddModal();
            }
        };
    </script>

</body>
</html>