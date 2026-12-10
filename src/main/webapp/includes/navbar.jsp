<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page
	import="com.tap.model.User, com.tap.model.Cart, com.tap.model.CartItem"%>

<%
Cart navCart = (Cart) session.getAttribute("cart");
int navCartCount = 0;
if (navCart != null && navCart.getItems() != null) {
	for (CartItem item : navCart.getItems()) {
		navCartCount += item.getQuantity();
	}
}
%>

<!-- FontAwesome SVG JS: Ensures navbar icons render cleanly -->
<script
	src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/js/all.min.js"
	crossorigin="anonymous"></script>

<header class="app-navbar">

	<!-- Brand -->
	<a href="<%=request.getContextPath()%>/restaurant" class="nav-brand">
		<i class="fa-solid fa-fire-flame-curved brand-icon"></i> <span>Food
			<span class="brand-accent">Walla</span>
	</span>
	</a>

	<!-- Menu Navigation Links -->
	<nav class="nav-menu">
		<%
		User navUser = (User) session.getAttribute("user");
		if (navUser == null) {
		%>
		<!-- Home Link -->
		<a href="<%=request.getContextPath()%>/restaurant" class="nav-link">
			<i class="fa-solid fa-house"></i> <span>Home</span>
		</a>

		<!-- Cart Link -->
		<a href="<%=request.getContextPath()%>/cart" class="nav-cart-btn">
			<%
			if (navCartCount > 0) {
			%> <span class="nav-cart-badge"><%=navCartCount%></span>
			<%
			} else {
			%> <i class="fa-solid fa-cart-shopping nav-cart-icon"></i>
			<%
			}
			%> <span class="nav-cart-text">Cart</span>
		</a>




		<!-- Sign In Button -->
		<a href="<%=request.getContextPath()%>/login" class="btn-nav-login" style="display: inline-flex; align-items: center; gap: 8px;">
			<i class="fa-regular fa-user"></i> <span> Sign In</span>
		</a>

		<%
		} else {
		String role = navUser.getRole();
		if ("DELIVERY_AGENT".equalsIgnoreCase(role)) {
		%>
		<a href="<%=request.getContextPath()%>/deliveryDashboard"
			class="nav-link"> <i class="fa-solid fa-motorcycle"></i> <span>Dashboard</span>
		</a> <span
			style="background: rgba(226, 55, 68, 0.1); color: #e23744; padding: 4px 12px; border-radius: 20px; font-size: 13px; font-weight: 700;">
			Delivery Partner </span>
		<%
		} else if ("RESTAURANT_ADMIN".equalsIgnoreCase(role)) {
		%>
		<a href="<%=request.getContextPath()%>/vendorDashboard"
			class="nav-link"> <i class="fa-solid fa-gauge"></i> <span>Dashboard</span>
		</a> <a href="<%=request.getContextPath()%>/vendorOrders" class="nav-link">
			<i class="fa-solid fa-utensils"></i> <span>Orders</span>
		</a>
		<%
		} else {
		%>
		<!-- Customer Logged In -->
		<a href="<%=request.getContextPath()%>/restaurant" class="nav-link">
			<i class="fa-solid fa-house"></i> <span>Home</span>
		</a>

		<!-- Cart Link -->
		<a href="<%=request.getContextPath()%>/cart" class="nav-cart-btn">
			<%
			if (navCartCount > 0) {
			%> <span class="nav-cart-badge"><%=navCartCount%></span>
			<%
			} else {
			%> <i class="fa-solid fa-cart-shopping nav-cart-icon"></i>
			<%
			}
			%> <span class="nav-cart-text">Cart</span>
		</a> <a href="<%=request.getContextPath()%>/orders" class="nav-link">
			<i class="fa-solid fa-clock-rotate-left"></i> <span>Orders</span>
		</a>
		<%
		}
		%>
		<a href="<%=request.getContextPath()%>/profile.jsp" class="nav-avatar" title="<%=navUser.getUserName()%>"> 
			<i class="fa-regular fa-user"></i>
		</a> <a href="<%=request.getContextPath()%>/logout" class="nav-logout-btn">
			Logout </a>
		<%
		}
		%>
	</nav>
</header>