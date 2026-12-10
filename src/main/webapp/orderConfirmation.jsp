<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.tap.model.User"%>
<%@ page import="com.tap.model.Orders"%>
<%@ page import="com.tap.model.CartItem"%>
<%@ page import="com.tap.model.Restaurant"%>
<%@ page import="java.util.List"%>

<%
User user = (User) session.getAttribute("user");

Orders order = (Orders) session.getAttribute("confirmedOrder");
if (order == null) {
	order = (Orders) session.getAttribute("latestOrder");
}

@SuppressWarnings("unchecked")
List<CartItem> orderedItems = (List<CartItem>) session.getAttribute("confirmedItems");

Restaurant restaurant = (Restaurant) session.getAttribute("confirmedRestaurant");
String restName = (restaurant != null && restaurant.getName() != null) ? restaurant.getName() : "Partner Kitchen";

String deliveryAddress = (String) session.getAttribute("confirmedAddress");
if (deliveryAddress == null || deliveryAddress.trim().isEmpty()) {
	deliveryAddress = (user != null && user.getAddress() != null) ? user.getAddress() : "Delivery address on file";
}

// 1. Calculate remaining seconds based on server creation time
long remainingSeconds = 0;
if (order != null && order.getOrderDate() != null) {
	long elapsedSeconds = (System.currentTimeMillis() - order.getOrderDate().getTime()) / 1000;
	remainingSeconds = Math.max(0, 60 - elapsedSeconds);
}

// 2. Check celebration flag: Only play on first redirect from checkout
Boolean isFresh = (Boolean) session.getAttribute("isFreshOrder");
Boolean skipCelebration = (Boolean) request.getAttribute("skipCelebration");
boolean showCelebration = (isFresh != null && isFresh) && (skipCelebration == null || !skipCelebration);

// Consume the flag so refreshing does not trigger it again
if (showCelebration) {
	session.removeAttribute("isFreshOrder");
}

// Dynamic fee calculations
double deliveryFee = 40.00;
double platformFee = 10.00;
double itemTotal = 0.0;

if (orderedItems != null) {
	for (CartItem ci : orderedItems) {
		if (ci.getMenu() != null) {
			itemTotal += (ci.getMenu().getPrice() * ci.getQuantity());
		}
	}
}

double grandTotal = (order != null && order.getTotalAmount() > 0)
		? order.getTotalAmount()
		: (itemTotal + deliveryFee + platformFee);
%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Tracking Order #<%=(order != null && order.getOrderId() > 0) ? order.getOrderId() : "Live"%> | FoodWalla</title>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Plus+Jakarta+Sans:wght@400;500;600;700;800&display=swap" rel="stylesheet">
<link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
<link rel="stylesheet" href="<%=request.getContextPath()%>/css/tracking-real.css">
</head>
<body class="tracking-body">

	<% if (showCelebration) { %>
	<!-- Celebration Modal Overlay (Only rendered on fresh placement) -->
	<div id="celebrationOverlay" style="position: fixed; inset: 0; background: rgba(15, 23, 42, 0.82); backdrop-filter: blur(8px); z-index: 99999; display: flex; align-items: center; justify-content: center; transition: opacity 0.6s ease, visibility 0.6s ease;">
		<canvas id="confettiCanvas" style="position: absolute; inset: 0; width: 100%; height: 100%; pointer-events: none; z-index: 100000;"></canvas>

		<div style="position: relative; z-index: 100001; background: #ffffff; border-radius: 24px; padding: 2.5rem 2rem; text-align: center; max-width: 460px; width: 90%; box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.45); animation: popModal 0.4s cubic-bezier(0.16, 1, 0.3, 1);">
			<div style="width: 76px; height: 76px; background: #dcfce7; color: #16a34a; border-radius: 50%; display: flex; align-items: center; justify-content: center; margin: 0 auto 1.25rem; font-size: 2.2rem; box-shadow: 0 0 0 8px rgba(34, 197, 94, 0.15);">
				<i class="fa-solid fa-check"></i>
			</div>
			<h2 style="font-size: 1.6rem; font-weight: 800; color: #0f172a; margin-bottom: 0.5rem;">Woohoo! Order Placed!</h2>
			<p style="font-size: 0.95rem; color: #475569; line-height: 1.5; margin-bottom: 1.25rem;">
				Hang tight! <strong><%=restName%></strong> has received your ticket and the chef is firing up the kitchen.
			</p>
			<div style="display: inline-block; background: #fff7ed; color: #ea580c; border: 1px solid #ffedd5; padding: 6px 16px; border-radius: 30px; font-weight: 800; font-size: 0.88rem;">
				<i class="fa-solid fa-receipt"></i> Order #FW-<%=(order != null && order.getOrderId() > 0) ? order.getOrderId() : "1042"%>
			</div>
		</div>
	</div>
	<% } %>

	<!-- Top App Navigation -->
	<header class="app-navbar">
		<div class="nav-container">
			<a href="<%=request.getContextPath()%>/restaurant" class="nav-brand">
				<i class="fa-solid fa-fire-flame-curved"></i> Food<strong>Walla</strong>
			</a>
			<div class="nav-actions">
				<a href="<%=request.getContextPath()%>/orders" class="nav-link"><i class="fa-solid fa-clock-rotate-left"></i> My Orders</a>
				<span class="user-greeting"><i class="fa-regular fa-circle-user"></i> <%=user != null ? user.getUserName() : "Guest"%></span>
				<a href="<%=request.getContextPath()%>/logout" class="nav-logout-btn">Logout</a>
			</div>
		</div>
	</header>

	<!-- Main Live Operations Dashboard -->
	<main class="tracking-layout">

		<section class="tracking-feed">
			<div class="status-banner-card">
				<div class="banner-top">
					<div>
						<span class="live-pill"><span class="pulse-dot"></span> LIVE ORDER TRACKING</span>
						<h1 class="eta-headline">
							Arriving in <span class="highlight-eta">25–35 mins</span>
						</h1>
						<p class="order-subtext">
							Order <strong>#FW-<%=(order != null && order.getOrderId() > 0) ? order.getOrderId() : "1042"%></strong> • Placed just now
						</p>
					</div>
					<div class="status-badge-live">
						<i class="fa-solid fa-fire-burner"></i> Food Being Prepared
					</div>
				</div>

				<div class="tracker-pipeline">
					<div class="step-node completed">
						<div class="node-icon"><i class="fa-solid fa-check"></i></div>
						<span class="node-label">Confirmed</span>
					</div>
					<div class="pipe-bar active-fill"></div>
					<div class="step-node in-progress">
						<div class="node-icon"><i class="fa-solid fa-fire-burner"></i></div>
						<span class="node-label">In Kitchen</span>
					</div>
					<div class="pipe-bar"></div>
					<div class="step-node">
						<div class="node-icon"><i class="fa-solid fa-person-biking"></i></div>
						<span class="node-label">On the Way</span>
					</div>
					<div class="pipe-bar"></div>
					<div class="step-node">
						<div class="node-icon"><i class="fa-solid fa-house-chimney"></i></div>
						<span class="node-label">Delivered</span>
					</div>
				</div>
			</div>

			<div class="map-simulation-card">
				<div class="map-grid-pattern"></div>
				<div class="road-track">
					<div class="road-stripe"></div>
				</div>
				<div class="map-overlay-route">
					<div class="route-point restaurant-pin">
						<i class="fa-solid fa-store"></i> <span class="pin-tooltip"><%=restName%></span>
					</div>
					<div class="rider-marker animated-rider">
						<i class="fa-solid fa-motorcycle"></i>
					</div>
					<div class="route-point home-pin">
						<i class="fa-solid fa-house-chimney"></i> <span class="pin-tooltip">Delivery Location</span>
					</div>
				</div>
			</div>

			<div class="details-cards-grid">
				<div class="agent-card">
					<div class="agent-avatar"><i class="fa-solid fa-helmet-safety"></i></div>
					<div class="agent-info">
						<span class="agent-role">Delivery Partner</span>
						<h4 class="agent-name">Vikram Singh</h4>
						<span class="agent-meta"><i class="fa-solid fa-star"></i> 4.9 • On Delivery Run</span>
					</div>
					<a href="tel:1800123456" class="btn-contact-agent" title="Contact Support"><i class="fa-solid fa-phone"></i></a>
				</div>
				<div class="destination-card">
					<div class="dest-icon"><i class="fa-solid fa-location-dot"></i></div>
					<div class="dest-info">
						<span class="dest-label">Delivery Address</span>
						<p class="dest-address"><%=deliveryAddress%></p>
					</div>
				</div>
			</div>
		</section>

		<aside class="receipt-column">
			<div class="receipt-card">
				<div class="receipt-head">
					<h3>Order Summary</h3>
					<span class="rest-badge"><i class="fa-solid fa-store"></i> <%=restName%></span>
				</div>

				<div class="receipt-items-list">
					<%
					if (orderedItems != null && !orderedItems.isEmpty()) {
						for (CartItem ci : orderedItems) {
							String dishName = (ci.getMenu() != null) ? ci.getMenu().getItemName() : "Menu Item";
							double itemPrice = (ci.getMenu() != null) ? ci.getMenu().getPrice() : 0.0;
							double itemSubtotal = itemPrice * ci.getQuantity();
					%>
					<div class="receipt-item">
						<div class="item-name-group">
							<span class="veg-nonveg-badge nonveg"><i class="fa-solid fa-circle"></i></span>
							<span class="item-name"><%=dishName%></span>
						</div>
						<div class="item-qty-price">
							<span class="item-qty"><%=ci.getQuantity()%> x</span>
							<span class="item-price">&#8377;<%=String.format("%.2f", itemSubtotal)%></span>
						</div>
					</div>
					<%
						}
					}
					%>
				</div>

				<hr class="receipt-divider">

				<div class="bill-breakdown">
					<div class="bill-line">
						<span>Item Total</span> <span>&#8377;<%=String.format("%.2f", itemTotal)%></span>
					</div>
					<div class="bill-line">
						<span>Delivery Partner Fee</span> <span>&#8377;<%=String.format("%.2f", deliveryFee)%></span>
					</div>
					<div class="bill-line">
						<span>Platform Fee &amp; Taxes</span> <span>&#8377;<%=String.format("%.2f", platformFee)%></span>
					</div>
					<hr class="receipt-divider dashed">
					<div class="bill-line total-line">
						<span>Paid Total</span> <span class="final-amount">&#8377;<%=String.format("%.2f", grandTotal)%></span>
					</div>
					<div class="payment-method-chip">
						<i class="fa-solid fa-shield-check"></i> Paid via <%=(order != null && order.getPaymentMode() != null) ? order.getPaymentMode() : "COD"%>
					</div>
				</div>

				<div class="receipt-actions">
					<% if (remainingSeconds > 0) { %>
					<button id="cancelOrderBtn" class="btn-cancel-order" onclick="confirmCancel()">
						<i class="fa-solid fa-xmark"></i> Cancel Order (<span id="cancelTimer"><%=remainingSeconds%></span>s)
					</button>
					<% } else { %>
					<button class="btn-cancel-order" disabled style="opacity: 0.5; cursor: not-allowed;">
						<i class="fa-solid fa-lock"></i> Cancellation Window Closed
					</button>
					<% } %>

					<a href="<%=request.getContextPath()%>/restaurant" class="btn-back-home"> Order Something Else </a>
				</div>
			</div>
		</aside>
	</main>

	<script>
		<% if (showCelebration) { %>
		// Pure Canvas Confetti Engine (Executes ONLY on fresh order)
		(function triggerCelebration() {
			const canvas = document.getElementById("confettiCanvas");
			if (!canvas) return;

			const ctx = canvas.getContext("2d");
			canvas.width = window.innerWidth;
			canvas.height = window.innerHeight;

			const pieces = [];
			const colors = ["#fc8019", "#22c55e", "#3b82f6", "#eab308", "#ec4899", "#8b5cf6"];

			for (let i = 0; i < 180; i++) {
				pieces.push({
					x: Math.random() * canvas.width,
					y: Math.random() * (canvas.height * 0.45) - 20,
					size: Math.random() * 9 + 6,
					color: colors[Math.floor(Math.random() * colors.length)],
					rotation: Math.random() * 360,
					speedX: (Math.random() - 0.5) * 6,
					speedY: Math.random() * 4 + 3.5,
					rotationSpeed: (Math.random() - 0.5) * 10
				});
			}

			let animationFrame;
			function render() {
				ctx.clearRect(0, 0, canvas.width, canvas.height);
				pieces.forEach(p => {
					p.x += p.speedX;
					p.y += p.speedY;
					p.rotation += p.rotationSpeed;

					if (p.y > canvas.height) {
						p.y = -15;
						p.x = Math.random() * canvas.width;
					}

					ctx.save();
					ctx.translate(p.x, p.y);
					ctx.rotate((p.rotation * Math.PI) / 180);
					ctx.fillStyle = p.color;
					ctx.fillRect(-p.size / 2, -p.size / 2, p.size, p.size * 0.6);
					ctx.restore();
				});

				animationFrame = requestAnimationFrame(render);
			}

			render();

			setTimeout(() => {
				const overlay = document.getElementById("celebrationOverlay");
				if (overlay) {
					overlay.style.opacity = "0";
					overlay.style.visibility = "hidden";
					setTimeout(() => {
						cancelAnimationFrame(animationFrame);
						overlay.remove();
					}, 600);
				}
			}, 3200);
		})();
		<% } %>

		// Dynamic Countdown initialized from Server-side calculation
		let timeLeft = <%=remainingSeconds%>;
		const timerSpan = document.getElementById("cancelTimer");
		const cancelBtn = document.getElementById("cancelOrderBtn");

		if (timeLeft > 0 && cancelBtn) {
			const countdown = setInterval(() => {
				timeLeft--;
				if (timerSpan) timerSpan.textContent = timeLeft;

				if (timeLeft <= 0) {
					clearInterval(countdown);
					cancelBtn.disabled = true;
					cancelBtn.style.opacity = "0.5";
					cancelBtn.style.cursor = "not-allowed";
					cancelBtn.innerHTML = '<i class="fa-solid fa-lock"></i> Cancellation Window Closed';
				}
			}, 1000);
		}

		function confirmCancel() {
			if (confirm("Are you sure you want to cancel this order? Kitchen preparation has already started.")) {
				window.location.href = "<%=request.getContextPath()%>/cancelOrder?orderId=<%=(order != null) ? order.getOrderId() : 0%>";
			}
		}
	</script>
</body>
</html>