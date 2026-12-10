<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Map"%>
<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="com.tap.model.Orders"%>
<%@ page import="com.tap.model.OrderItem"%>
<%@ page import="com.tap.model.Restaurant"%>
<%@ page import="com.tap.model.User"%>

<%
User user = (User) session.getAttribute("user");
if (user == null) {
	response.sendRedirect("login.jsp");
	return;
}

List<Orders> orderList = (List<Orders>) request.getAttribute("orderList");
@SuppressWarnings("unchecked")
Map<Integer, List<OrderItem>> orderItemsMap = (Map<Integer, List<OrderItem>>) request.getAttribute("orderItemsMap");
@SuppressWarnings("unchecked")
Map<Integer, Restaurant> restaurantMap = (Map<Integer, Restaurant>) request.getAttribute("restaurantMap");
SimpleDateFormat dateFormat = new SimpleDateFormat("dd MMM yyyy, hh:mm a");
%>

<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>My Orders | FoodWalla</title>

<!-- Fonts & Font Awesome -->
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">

<!-- External Stylesheets -->
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/style.css">
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/orders.css?v=<%=System.currentTimeMillis()%>">
</head>
<body>

	<!-- Ambient Glowing Orbs -->
	<div class="bg-orb bg-orb-1"></div>
	<div class="bg-orb bg-orb-2"></div>

	<!-- Navigation Bar -->
	<jsp:include page="/includes/navbar.jsp" />

	<main class="orders-container">

		<!-- Header Title Banner -->
		<div class="orders-head">
			<div>
				<h1 class="orders-title">My Orders</h1>
				<p class="orders-subtitle">Track active orders and download past invoices</p>
			</div>
			<% if (orderList != null && !orderList.isEmpty()) { %>
			<div class="orders-count-badge">
				<span><%=orderList.size()%> Total Orders</span>
			</div>
			<% } %>
		</div>

		<%
		if (orderList == null || orderList.isEmpty()) {
		%>
		<!-- Empty State -->
		<div class="empty-orders-card">
			<div class="empty-icon-wrap">
				<i class="fa-solid fa-box-open"></i>
			</div>
			<h2>No Orders Placed Yet</h2>
			<p>Looks like you haven't ordered anything yet. Delicious dishes are just a click away!</p>
			<a href="restaurant" class="btn-browse-food">
				<i class="fa-solid fa-utensils"></i> Explore Restaurants
			</a>
		</div>
		<%
		} else {
		%>
		<!-- Orders Feed -->
		<div class="orders-grid">
			<%
			for (Orders ord : orderList) {
				String formattedDate = (ord.getOrderDate() != null) ? dateFormat.format(ord.getOrderDate()) : "Recent";
				String rawStatus = (ord.getStatus() != null) ? ord.getStatus().trim().toUpperCase() : "PLACED";

				Restaurant rest = (restaurantMap != null) ? restaurantMap.get(ord.getRestaurantId()) : null;
				String restName = (rest != null && rest.getName() != null) ? rest.getName() : "FoodWalla Kitchen";

				String statusClass = "status-placed";
				String statusIcon = "fa-solid fa-clock";
				String displayLabel = "Order Placed";

				if ("DELIVERED".equals(rawStatus)) {
					statusClass = "status-delivered";
					statusIcon = "fa-solid fa-circle-check";
					displayLabel = "Delivered";
				} else if ("OUT_FOR_DELIVERY".equals(rawStatus) || rawStatus.contains("OUT")) {
					statusClass = "status-out";
					statusIcon = "fa-solid fa-motorcycle";
					displayLabel = "Out for Delivery";
				} else if ("READY_FOR_PICKUP".equals(rawStatus) || rawStatus.contains("READY")) {
					statusClass = "status-ready";
					statusIcon = "fa-solid fa-box";
					displayLabel = "Food Ready";
				} else if ("PREPARING".equals(rawStatus) || rawStatus.contains("PREPAR")) {
					statusClass = "status-preparing";
					statusIcon = "fa-solid fa-fire-burner";
					displayLabel = "In Kitchen";
				} else if (rawStatus.contains("CANCEL")) {
					statusClass = "status-cancelled";
					statusIcon = "fa-solid fa-circle-xmark";
					displayLabel = "Cancelled";
				}

				int step = 1;
				if ("PREPARING".equals(rawStatus)) {
					step = 2;
				} else if ("READY_FOR_PICKUP".equals(rawStatus) || "OUT_FOR_DELIVERY".equals(rawStatus) || rawStatus.contains("OUT")) {
					step = 3;
				} else if ("DELIVERED".equals(rawStatus)) {
					step = 4;
				}
				
				boolean isActiveOrder = !"DELIVERED".equals(rawStatus) && !rawStatus.contains("CANCEL");

				long secondsElapsed = 999;
				if (ord.getOrderDate() != null) {
					secondsElapsed = (System.currentTimeMillis() - ord.getOrderDate().getTime()) / 1000;
				}
				long secondsRemaining = Math.max(0, 60 - secondsElapsed);
			%>
			<div class="order-card">

				<!-- Order Top Header: Restaurant Name & Status -->
				<div class="order-card-header">
					<div class="order-ref">
						<div class="order-restaurant-title"><%=restName%></div>
						<div class="order-timestamp">
							<span class="order-id-label">ORDER #FW-<%=ord.getOrderId()%></span>
							<span>&bull;</span>
							<span><i class="fa-regular fa-calendar"></i> <%=formattedDate%></span>
						</div>
					</div>
					<span class="status-pill <%=statusClass%>">
						<i class="<%=statusIcon%>"></i> <%=displayLabel%>
					</span>
				</div>

				<% if (isActiveOrder) { %>
				<!-- Horizontal Step Timeline -->
				<div class="order-tracker-bar">
					<div class="step-node <%=step > 1 ? "completed" : (step == 1 ? "active" : "")%>">
						<div class="step-circle"><%=step > 1 ? "&#10003;" : "1"%></div>
						<span class="step-label">Placed</span>
					</div>

					<div class="step-node <%=step > 2 ? "completed" : (step == 2 ? "active" : "")%>">
						<div class="step-circle"><%=step > 2 ? "&#10003;" : "2"%></div>
						<span class="step-label">Preparing</span>
					</div>

					<div class="step-node <%=step > 3 ? "completed" : (step == 3 ? "active" : "")%>">
						<div class="step-circle"><%=step > 3 ? "&#10003;" : "3"%></div>
						<span class="step-label">On the Way</span>
					</div>

					<div class="step-node <%=step == 4 ? "completed" : ""%>">
						<div class="step-circle"><%=step == 4 ? "&#10003;" : "4"%></div>
						<span class="step-label">Delivered</span>
					</div>
				</div>
				<% } %>

				<!-- Ordered Food Items Breakdown -->
				<%
				List<OrderItem> items = (orderItemsMap != null) ? orderItemsMap.get(ord.getOrderId()) : null;
				if (items != null && !items.isEmpty()) {
				%>
				<div class="order-items-box">
					<div class="order-items-title">
						<i class="fa-solid fa-utensils"></i> Items Ordered
					</div>
					<ul class="order-items-list">
						<%
						for (OrderItem itm : items) {
						%>
						<li class="order-item-row">
							<span class="order-item-name">
								<span class="item-qty-badge"><%=itm.getQuantity()%>x</span>
								<%=(itm.getItemName() != null && !itm.getItemName().isEmpty()) ? itm.getItemName() : ("Item #" + itm.getMenuId())%>
							</span>
							<span class="order-item-price">&#8377;<%=String.format("%.2f", itm.getTotalAmount())%></span>
						</li>
						<%
						}
						%>
					</ul>
				</div>
				<%
				}
				%>

				<%
				double itemSubtotal = 0.0;
				if (items != null) {
					for (OrderItem itm : items) {
						itemSubtotal += itm.getTotalAmount();
					}
				}
				double totalPaid = ord.getTotalAmount();
				double deliveryAndTaxes = totalPaid - itemSubtotal;
				if (deliveryAndTaxes < 0) {
					deliveryAndTaxes = 0.0;
				}
				%>

				<!-- Vertical Bill Summary -->
				<div class="order-bill-summary">
					<div class="bill-row">
						<span>Item Subtotal</span>
						<span>&#8377;<%=String.format("%.2f", itemSubtotal)%></span>
					</div>

					<% if (deliveryAndTaxes > 0) { %>
					<div class="bill-row">
						<span>Delivery &amp; Platform Charges</span>
						<span>&#8377;<%=String.format("%.2f", deliveryAndTaxes)%></span>
					</div>
					<% } %>

					<div class="bill-divider"></div>

					<div class="bill-row total-row">
						<span>Total Paid <span class="payment-tag"><%=ord.getPaymentMode()%></span></span>
						<span class="total-amount-highlight">&#8377;<%=String.format("%.2f", totalPaid)%></span>
					</div>
				</div>

				<!-- Card Footer Actions -->
				<div class="order-card-footer">
					
					<%-- 1. Primary Live Tracking (Only if active) --%>
					<% if (isActiveOrder) { %>
					<a href="<%=request.getContextPath()%>/trackOrder?orderId=<%=ord.getOrderId()%>" class="btn-track-live">
						<span class="pulse-indicator"></span> Track Live Order
					</a>
					<% } %>

					<%-- 2. Tax Invoice Trigger --%>
					<button type="button" class="btn-invoice" 
						onclick="showInvoiceModal('<%=ord.getOrderId()%>', '<%=restName%>', '<%=formattedDate%>', '<%=String.format("%.2f", totalPaid)%>', '<%=ord.getPaymentMode()%>')">
						<i class="fa-solid fa-file-invoice"></i> View Invoice
					</button>

					<%-- 3. Live Cancellation Button (Decrements dynamically) --%>
					<% if ("PLACED".equals(rawStatus) && secondsRemaining > 0) { %>
					<form action="cancelOrder" method="post" style="margin: 0;"
						onsubmit="return confirm('Are you sure you want to cancel Order #FW-<%=ord.getOrderId()%>?');">
						<input type="hidden" name="orderId" value="<%=ord.getOrderId()%>">
						<button type="submit" class="btn-cancel-order history-cancel-btn" data-remaining="<%=secondsRemaining%>">
							<i class="fa-solid fa-xmark"></i> Cancel (<span class="sec-left"><%=secondsRemaining%></span>s)
						</button>
					</form>
					<% } %>

					<%-- 4. Reorder Button --%>
					<a href="restaurant" class="btn-reorder">
						<i class="fa-solid fa-rotate-right"></i> Order Again
					</a>
				</div>

			</div>
			<%
			}
			%>
		</div>
		<%
		}
		%>

	</main>

	<!-- Tax Invoice Popup Modal -->
	<div id="invoiceModal" class="invoice-modal">
		<div class="invoice-box">
			<div style="display: flex; justify-content: space-between; align-items: center; border-bottom: 1px solid #e2e8f0; padding-bottom: 1rem; margin-bottom: 1.25rem;">
				<div>
					<h3 style="margin: 0; font-size: 1.3rem; font-weight: 800; color: #fc8019;">Food<span style="color: #0f172a;">Walla</span></h3>
					<small style="color: #64748b;">Official Tax Invoice &amp; Payment Receipt</small>
				</div>
				<button type="button" onclick="closeInvoiceModal()" class="no-print" style="background: none; border: none; font-size: 1.25rem; cursor: pointer; color: #94a3b8;">
					<i class="fa-solid fa-xmark"></i>
				</button>
			</div>

			<div style="font-size: 0.9rem; line-height: 1.8; margin-bottom: 1.25rem;">
				<div><strong>Billed From:</strong> <span id="modalRest"></span></div>
				<div><strong>Order ID:</strong> <span id="modalOrderId" style="font-weight: 700; color: #0f172a;"></span></div>
				<div><strong>Order Date:</strong> <span id="modalDate"></span></div>
				<div><strong>Billed To:</strong> <%=user.getUserName()%> (<%=user.getEmail()%>)</div>
				<div><strong>Payment Mode:</strong> <span id="modalMode" style="text-transform: uppercase;"></span></div>
			</div>

			<div style="background: #f8fafc; border: 1px solid #e2e8f0; border-radius: 12px; padding: 1.2rem; margin-bottom: 1.5rem;">
				<div style="display: flex; justify-content: space-between; font-weight: 800; font-size: 1.15rem; color: #0f172a;">
					<span>Total Amount Paid</span>
					<span id="modalTotal" style="color: #fc8019;"></span>
				</div>
				<small style="color: #64748b; display: block; margin-top: 4px;">Inclusive of all restaurant GST, platform levies &amp; delivery charges.</small>
			</div>

			<div class="no-print" style="display: flex; gap: 10px; justify-content: flex-end;">
				<button type="button" onclick="window.print()" class="btn-track-live" style="background: #0f172a; box-shadow: none;">
					<i class="fa-solid fa-print"></i> Print Invoice
				</button>
				<button type="button" onclick="closeInvoiceModal()" class="btn-invoice">Close</button>
			</div>
		</div>
	</div>

	<!-- Reusable Footer -->
	<jsp:include page="/includes/footer.jsp" />

	<!-- Real-Time Countdown & Invoice Script -->
	<script>
		// 1. Live Countdown for Cancel Buttons on Orders History
		document.querySelectorAll('.history-cancel-btn').forEach(btn => {
			let seconds = parseInt(btn.getAttribute('data-remaining'), 10);
			const label = btn.querySelector('.sec-left');

			if (seconds > 0) {
				const interval = setInterval(() => {
					seconds--;
					if (label) label.textContent = seconds;

					if (seconds <= 0) {
						clearInterval(interval);
						btn.parentElement.remove();
					}
				}, 1000);
			}
		});

		// 2. Invoice Modal Controller
		function showInvoiceModal(orderId, restName, date, total, mode) {
			document.getElementById('modalOrderId').textContent = '#FW-' + orderId;
			document.getElementById('modalRest').textContent = restName;
			document.getElementById('modalDate').textContent = date;
			document.getElementById('modalTotal').textContent = '₹' + total;
			document.getElementById('modalMode').textContent = mode;
			document.getElementById('invoiceModal').style.display = 'flex';
		}

		function closeInvoiceModal() {
			document.getElementById('invoiceModal').style.display = 'none';
		}

		window.onclick = function(e) {
			const modal = document.getElementById('invoiceModal');
			if (e.target === modal) {
				closeInvoiceModal();
			}
		};
	</script>

</body>
</html>