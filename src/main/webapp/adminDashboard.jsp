<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="com.tap.model.Orders"%>
<%@ page import="com.tap.model.Restaurant"%>
<%@ page import="com.tap.model.User"%>

<%
User admin = (User) session.getAttribute("user");
if (admin == null || (!"SUPER_ADMIN".equalsIgnoreCase(admin.getRole()) && !"ADMIN".equalsIgnoreCase(admin.getRole()))) {
	response.sendRedirect("login.jsp");
	return;
}

Integer totalUsers = (Integer) request.getAttribute("totalUsers");
Integer totalRestaurants = (Integer) request.getAttribute("totalRestaurants");
Integer totalOrders = (Integer) request.getAttribute("totalOrders");
Double totalRevenue = (Double) request.getAttribute("totalRevenue");

@SuppressWarnings("unchecked")
List<Orders> recentOrders = (List<Orders>) request.getAttribute("recentOrders");

@SuppressWarnings("unchecked")
List<Restaurant> restaurantList = (List<Restaurant>) request.getAttribute("restaurantList");

SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Super Admin Console | FoodWalla HQ</title>

<!-- Icons & Fonts -->
<!-- <link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/style.css">
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/admin.css?v=<%=System.currentTimeMillis()%>"> -->


<!-- Icons & Fonts (SVG JS Engine ensures zero blank rectangle glyphs) -->
<script
	src="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/js/all.min.js"
	crossorigin="anonymous"></script>
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/style.css">
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/admin.css?v=<%=System.currentTimeMillis()%>">
</head>
<body class="admin-body">

	<!-- Admin Header Bar -->
	<header class="admin-topbar">
		<!--  <div class="admin-brand">
			<span class="brand-logo">🔥 Food<strong>Walla</strong></span> <span
				class="admin-badge">SUPER ADMIN CONSOLE</span>
		</div>-->

		<div class="admin-brand">
			<a href="<%=request.getContextPath()%>/restaurant" class="nav-brand"
				style="color: #ffffff; text-decoration: none;"> <i
				class="fa-solid fa-fire-flame-curved brand-icon"
				style="color: var(--primary);"></i> <span>Food<span
					class="brand-accent" style="color: var(--primary);">Walla</span></span>
			</a> <span class="admin-badge">SUPER ADMIN CONSOLE</span>
		</div>

		<!--  <div class="admin-profile">
			<span><i class="fa-solid fa-user-shield"></i> <%=admin.getUserName()%> </span>
			<a href="<%=request.getContextPath()%>/Logout"
				class="admin-logout-btn">  <i class="fa-solid fa-arrow-right-from-bracket"></i> Logout
			</a>
		</div> -->
		
		
	<!--  <div class="admin-profile">
    <a href="<%=request.getContextPath()%>/profile.jsp" 
       class="admin-nav-avatar" 
       title="<%=admin.getUserName()%> (Super Admin)">
        <i class="fa-solid fa-user-shield"></i>
    </a>
    <a href="<%=request.getContextPath()%>/Logout" class="admin-logout-btn">
         Logout
    </a>
</div>  -->


<div class="admin-profile">
    <div class="admin-nav-avatar" 
         title="<%=admin.getUserName()%> (Super Admin)">
        <i class="fa-solid fa-user-shield"></i>
    </div>
    <a href="<%=request.getContextPath()%>/Logout" class="admin-logout-btn">
         Logout
    </a>
</div>
		
		
	</header>

	<div class="admin-container">

		<!-- Welcome Banner -->
		<div class="admin-intro">
			<div>
				<h1>Platform Overview</h1>
				<p>Live health metrics, merchant partners, and order activity
					across the network.</p>
			</div>
		</div>

		<!-- 4-Metric Statistics Cards -->
		<div class="stats-grid">
			<div class="stat-card">
				<div class="stat-icon-wrapper revenue-icon">
					<i class="fa-solid fa-indian-rupee-sign"></i>
				</div>
				<div class="stat-content">
					<span class="stat-title">Platform Revenue</span> <span
						class="stat-value">&#8377;<%=String.format("%.2f", totalRevenue != null ? totalRevenue : 0.0)%></span>
				</div>
			</div>

			<div class="stat-card">
				<div class="stat-icon-wrapper orders-icon">
					<i class="fa-solid fa-bag-shopping"></i>
				</div>
				<div class="stat-content">
					<span class="stat-title">Total Orders</span> <span
						class="stat-value"><%=totalOrders != null ? totalOrders : 0%></span>
				</div>
			</div>

			<div class="stat-card">
				<div class="stat-icon-wrapper restaurants-icon">
					<i class="fa-solid fa-store"></i>
				</div>
				<div class="stat-content">
					<span class="stat-title">Partner Restaurants</span> <span
						class="stat-value"><%=totalRestaurants != null ? totalRestaurants : 0%></span>
				</div>
			</div>

			<div class="stat-card">
				<div class="stat-icon-wrapper users-icon">
					<i class="fa-solid fa-users"></i>
				</div>
				<div class="stat-content">
					<span class="stat-title">Total Customers</span> <span
						class="stat-value"><%=totalUsers != null ? totalUsers : 0%></span>
				</div>
			</div>
		</div>

		<!-- Platform Tables Grid -->
		<div class="dashboard-tables-grid">

			<!-- Recent Network Orders Table -->
			<div class="admin-table-card">
				<div class="table-card-head">
					<h2>
						<i class="fa-solid fa-clock-rotate-left"></i> Network Orders Feed
					</h2>
					<span class="feed-tag">Live Activity</span>
				</div>
				<div class="table-responsive">
					<table class="admin-data-table">
						<thead>
							<tr>
								<th>Order Ref</th>
								<th>User ID</th>
								<th>Rest. ID</th>
								<th>Amount</th>
								<th>Payment</th>
								<th>Status</th>
								<th>Timestamp</th>
							</tr>
						</thead>
						<tbody>
							<%
							if (recentOrders != null && !recentOrders.isEmpty()) {
								for (Orders ord : recentOrders) {
									String st = ord.getStatus() != null ? ord.getStatus().toUpperCase() : "PLACED";
									String badgeClass = "badge-placed";
									if ("DELIVERED".equals(st))
								badgeClass = "badge-delivered";
									else if (st.contains("CANCEL"))
								badgeClass = "badge-cancelled";
									else if (st.contains("PREPAR"))
								badgeClass = "badge-preparing";
									else if (st.contains("OUT") || st.contains("READY"))
								badgeClass = "badge-transit";
							%>
							<tr>
								<td><strong>#FW-<%=ord.getOrderId()%></strong></td>
								<td>UID #<%=ord.getUserId()%></td>
								<td>REST #<%=ord.getRestaurantId()%></td>
								<td>&#8377;<%=String.format("%.2f", ord.getTotalAmount())%></td>
								<td><span class="pay-chip"><%=ord.getPaymentMode()%></span></td>
								<td><span class="status-pill <%=badgeClass%>"><%=st%></span></td>
								<td class="time-col"><%=ord.getOrderDate() != null ? dateFormat.format(ord.getOrderDate()) : "—"%></td>
							</tr>
							<%
							}
							} else {
							%>
							<tr>
								<td colspan="7" class="table-empty-notice">No orders
									recorded on the platform yet.</td>
							</tr>
							<%
							}
							%>
						</tbody>
					</table>
				</div>
			</div>





			<!-- Restaurant Partners Table -->
			<div class="admin-table-card">
				<div class="table-card-head">
					<h2>
						<i class="fa-solid fa-utensils"></i> Registered Restaurants
					</h2>
					<span class="feed-tag">Directory</span>
				</div>
				<div class="table-responsive">
					<table class="admin-data-table">
						<thead>
							<tr>
								<th>ID</th>
								<th>Restaurant Name</th>
								<th>Cuisine</th>
								<th>Rating</th>
								<th>Status</th>
								<th style="text-align: right;">Action</th>
							</tr>
						</thead>
						<tbody>
							<%
							if (restaurantList != null && !restaurantList.isEmpty()) {
								for (Restaurant r : restaurantList) {
							%>
							<tr>
								<td>#<%=r.getRestaurantId()%></td>
								<td><strong><%=r.getName()%></strong></td>
								<td><%=r.getCuisineType()%></td>
								<td><span class="rating-chip"><i
										class="fa-solid fa-star"></i> <%=r.getRating()%></span></td>
								<td><span
									class="status-pill <%=r.isActive() ? "badge-delivered" : "badge-cancelled"%>">
										<%=r.isActive() ? "ACTIVE" : "INACTIVE"%>
								</span></td>
								<td style="text-align: right;">
									<form
										action="<%=request.getContextPath()%>/admin/toggleRestaurant"
										method="post" style="display: inline; margin: 0;">
										<input type="hidden" name="restaurantId"
											value="<%=r.getRestaurantId()%>"> <input
											type="hidden" name="currentStatus" value="<%=r.isActive()%>">
										<%
										if (r.isActive()) {
										%>
										<button type="submit" class="btn-toggle-deactivate"
											onclick="return confirm('Deactivate <%=r.getName()%>? Customers will not be able to order from it.');">
											<i class="fa-solid fa-ban"></i> Deactivate
										</button>
										<%
										} else {
										%>
										<button type="submit" class="btn-toggle-activate"
											onclick="return confirm('Activate <%=r.getName()%>?');">
											<i class="fa-solid fa-check"></i> Activate
										</button>
										<%
										}
										%>
									</form>
								</td>
							</tr>
							<%
							}
							} else {
							%>
							<tr>
								<td colspan="6" class="table-empty-notice">No restaurants
									registered.</td>
							</tr>
							<%
							}
							%>
						</tbody>
					</table>
				</div>
			</div>

		</div>

	</div>

</body>
</html>