<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="com.tap.model.User"%>
<%@ page import="com.tap.model.Orders"%>
<%
User user = (User) session.getAttribute("user");
if (user == null || !"DELIVERY_AGENT".equalsIgnoreCase(user.getRole())) {
	response.sendRedirect("login");
	return;
}

List<Orders> availableOrders = (List<Orders>) request.getAttribute("availableOrders");
List<Orders> myActiveDeliveries = (List<Orders>) request.getAttribute("myActiveDeliveries");

int activeCount = (myActiveDeliveries != null) ? myActiveDeliveries.size() : 0;
int availableCount = (availableOrders != null) ? availableOrders.size() : 0;
int activeEarnings = activeCount * 40;
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Delivery Partner Portal - FoodWalla</title>

<!-- Shared App Style Sheets -->
<link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/style.css">
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/delivery-dashboard.css">
</head>
<body>

	<!-- Ambient Glowing Orbs -->
	<div class="bg-orb bg-orb-1"></div>
	<div class="bg-orb bg-orb-2"></div>
	<div class="bg-orb bg-orb-3"></div>

	<!-- Reusable Navbar -->
	<jsp:include page="includes/navbar.jsp" />

	<main class="page-wrapper delivery-wrapper">

		<!-- Agent Overview Banner -->
		<section class="agent-hero">
			<div class="agent-title-row">
				<div class="agent-intro">
					<h1>
						Welcome, <span><%=user.getUserName()%></span>!
					</h1>
					<p>
						<i class="fa-solid fa-motorcycle"></i> FoodWalla Authorized
						Delivery Partner
					</p>
				</div>
				<div class="agent-duty-pill">
					<span class="pulse-point"></span> <span>On Duty &bull;
						Active</span>
				</div>
			</div>

			<!-- Metric Stats Row -->
			<div class="delivery-stats-row">
				<div class="stat-box">
					<span class="stat-icon"><i class="fa-solid fa-route"></i></span>
					<div class="stat-data">
						<span class="stat-number"><%=activeCount%></span> <span
							class="stat-label">Active Orders</span>
					</div>
				</div>

				<div class="stat-box">
					<span class="stat-icon"><i class="fa-solid fa-box-open"></i></span>
					<div class="stat-data">
						<span class="stat-number"><%=availableCount%></span> <span
							class="stat-label">Ready for Pickup</span>
					</div>
				</div>

				<div class="stat-box">
					<span class="stat-icon"><i class="fa-solid fa-wallet"></i></span>
					<div class="stat-data">
						<span class="stat-number">&#8377;<%=activeEarnings%>.00</span>
						<span class="stat-label">Active Earnings</span>
					</div>
				</div>
			</div>
		</section>

		<!-- 1. Active Deliveries Assigned to this Agent -->
		<section class="orders-section">
			<div class="section-head">
				<h2>
					<i class="fa-solid fa-location-dot"></i> My Active Deliveries
				</h2>
			</div>

			<%
			if (myActiveDeliveries != null && !myActiveDeliveries.isEmpty()) {
			%>
			<div class="agent-orders-grid">
				<%
				for (Orders o : myActiveDeliveries) {
				%>
				<div class="delivery-order-card active-card">
					<div class="order-card-header">
						<span class="order-id-tag">Order #<%=o.getOrderId()%></span> <span
							class="order-amount-tag">&#8377;<%=o.getTotalAmount()%></span>
					</div>

					<div class="order-card-body">
						<div class="order-info-row">
							<span><i class="fa-solid fa-store"></i> Restaurant:</span> <strong>Restaurant
								#<%=o.getRestaurantId()%></strong>
						</div>
						<div class="order-info-row">
							<span><i class="fa-solid fa-credit-card"></i> Payment:</span> <strong><%=o.getPaymentMode()%></strong>
						</div>
						<div class="order-info-row">
							<span><i class="fa-regular fa-clock"></i> Placed:</span> <strong><%=o.getOrderDate()%></strong>
						</div>
						<div class="order-info-row status-line">
							<span><i class="fa-solid fa-truck-fast"></i> Current
								Status:</span> <span class="order-status-pill pill-out">OUT FOR
								DELIVERY</span>
						</div>
					</div>

					<div class="order-card-footer">
						<form action="deliveryDashboard" method="post"
							class="delivery-form">
							<input type="hidden" name="action" value="delivered"> <input
								type="hidden" name="orderId" value="<%=o.getOrderId()%>">
							<button type="submit" class="btn-complete-delivery">
								<i class="fa-solid fa-circle-check"></i> Mark as Delivered
							</button>
						</form>
					</div>
				</div>
				<%
				}
				%>
			</div>
			<%
			} else {
			%>
			<div class="empty-delivery-box">
				<i class="fa-solid fa-moped"></i>
				<h3>No active runs currently in progress</h3>
				<p>Select any available order below to start delivering.</p>
			</div>
			<%
			}
			%>
		</section>

		<!-- 2. Orders Ready For Pickup across all restaurants -->
		<section class="orders-section">
			<div class="section-head">
				<h2>
					<i class="fa-solid fa-utensils"></i> Orders Ready for Pickup
				</h2>
			</div>

			<%
			if (availableOrders != null && !availableOrders.isEmpty()) {
			%>
			<div class="agent-orders-grid">
				<%
				for (Orders o : availableOrders) {
				%>
				<div class="delivery-order-card">
					<div class="order-card-header">
						<span class="order-id-tag">Order #<%=o.getOrderId()%></span> <span
							class="order-amount-tag">&#8377;<%=o.getTotalAmount()%></span>
					</div>

					<div class="order-card-body">
						<div class="order-info-row">
							<span><i class="fa-solid fa-store"></i> Restaurant:</span> <strong>Restaurant
								#<%=o.getRestaurantId()%></strong>
						</div>
						<div class="order-info-row">
							<span><i class="fa-solid fa-credit-card"></i> Payment:</span> <strong><%=o.getPaymentMode()%></strong>
						</div>
						<div class="order-info-row">
							<span><i class="fa-regular fa-clock"></i> Ordered at:</span> <strong><%=o.getOrderDate()%></strong>
						</div>
						<div class="order-info-row status-line">
							<span><i class="fa-solid fa-bell"></i> Kitchen Status:</span> <span
								class="order-status-pill pill-ready">READY FOR PICKUP</span>
						</div>
					</div>

					<div class="order-card-footer">
						<form action="deliveryDashboard" method="post"
							class="delivery-form">
							<input type="hidden" name="action" value="accept"> <input
								type="hidden" name="orderId" value="<%=o.getOrderId()%>">
							<button type="submit" class="btn-pickup-delivery">
								<i class="fa-solid fa-box"></i> Accept & Pick Up
							</button>
						</form>
					</div>
				</div>
				<%
				}
				%>
			</div>
			<%
			} else {
			%>
			<div class="empty-delivery-box">
				<i class="fa-solid fa-clock-rotate-left"></i>
				<h3>No orders waiting for pickup right now</h3>
				<p>When restaurants finish preparing orders, they will show up
					here live.</p>
			</div>
			<%
			}
			%>
		</section>

	</main>

	<!-- Reusable Shared Footer -->
	<jsp:include page="includes/footer.jsp" />

</body>
</html>