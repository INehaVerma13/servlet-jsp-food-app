<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@ page
	import="com.tap.model.Cart,com.tap.model.CartItem,com.tap.model.User, java.util.Collection"%>
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Checkout - FoodWalla</title>

<!-- Font Awesome -->
<link rel="stylesheet"
	href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">

<!-- External CSS -->
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/style.css">
<link rel="stylesheet"
	href="<%=request.getContextPath()%>/css/checkout.css">

<!-- Razorpay Official Checkout Engine -->
<script src="https://checkout.razorpay.com/v1/checkout.js"></script>
</head>
<body>

	<!-- Ambient Glowing Orbs -->
	<div class="bg-orb bg-orb-1"></div>
	<div class="bg-orb bg-orb-2"></div>

	<!-- Reusable Navbar -->
	<jsp:include page="includes/navbar.jsp" />

	<div class="checkout-wrapper">
		<h1 class="checkout-heading">Review &amp; Place Order</h1>

		<%
		Cart cart = (Cart) session.getAttribute("cart");
		User user = (User) session.getAttribute("user");
		Collection<CartItem> cartItems = (cart != null) ? cart.getItems() : null;

		// 1. Guard against empty cart
		if (cartItems == null || cartItems.isEmpty()) {
			response.sendRedirect("cart");
			return;
		}

		// 2. Guard against guest access
		if (user == null) {
			request.setAttribute("error", "Please login to proceed to checkout.");
			request.getRequestDispatcher("login.jsp").forward(request, response);
			return;
		}

		double itemTotal = 0.0;
		for (CartItem ci : cartItems) {
			itemTotal += (ci.getMenu().getPrice() * ci.getQuantity());
		}
		double deliveryFee = 40.0;
		double platformFee = 10.0;
		double grandTotal = itemTotal + deliveryFee + platformFee;

		// Pre-fill user values from session
		String userName = (user.getUserName() != null) ? user.getUserName() : "";
		String userEmail = (user.getEmail() != null) ? user.getEmail() : "";
		String userPhone = (user.getPhone() != null) ? user.getPhone() : "";
		String userAddress = (user.getAddress() != null) ? user.getAddress() : "";
		%>

		<form id="checkoutForm" action="order" method="post">
			<input type="hidden" id="totalAmount" name="totalAmount" value="<%=grandTotal%>">

			<!-- Hidden fields populated by Razorpay upon successful transaction -->
			<input type="hidden" id="razorpayPaymentId" name="razorpay_payment_id" value="">
			<input type="hidden" id="razorpayOrderId" name="razorpay_order_id" value="">
			<input type="hidden" id="razorpaySignature" name="razorpay_signature" value="">

			<div class="checkout-grid">
				<!-- Left Column: Form Details -->
				<div>
					<!-- 1. Contact Details -->
					<div class="checkout-card">
						<div class="card-heading">
							<i class="fa-solid fa-user-check"></i> Receiver Contact Details
						</div>

						<div class="form-row">
							<div class="form-group">
								<label for="fullName">Receiver Name</label> <input type="text"
									id="fullName" name="fullName" class="form-control"
									value="<%=userName%>" placeholder="e.g. John Doe" required>
							</div>
							<div class="form-group">
								<label for="phone">10-Digit Mobile Number</label> <input
									type="tel" id="phone" name="phone" class="form-control"
									value="<%=userPhone%>" pattern="[0-9]{10}"
									placeholder="e.g. 9876543210" required>
							</div>
						</div>

						<div class="form-row">
							<div class="form-group">
								<label for="email">Email Receipt Address</label> <input
									type="email" id="email" name="email" class="form-control"
									value="<%=userEmail%>" placeholder="name@example.com"
									required>
							</div>
							<div class="form-group">
								<label for="altPhone">Alternate Mobile (Optional)</label> <input
									type="tel" id="altPhone" name="altPhone" class="form-control"
									pattern="[0-9]{10}" placeholder="Emergency contact">
							</div>
						</div>
					</div>

					<!-- 2. Delivery Address -->
					<div class="checkout-card">
						<div class="card-heading">
							<i class="fa-solid fa-location-dot"></i> Delivery Location
						</div>

						<div class="form-row">
							<div class="form-group">
								<label for="flat">House / Flat / Floor No.</label> <input
									type="text" id="flat" name="flat" class="form-control"
									placeholder="Flat 402, 4th Floor" required>
							</div>
							<div class="form-group">
								<label for="building">Building / Apartment Name</label> <input
									type="text" id="building" name="building" class="form-control"
									placeholder="e.g. Prestige Greenwoods" required>
							</div>
						</div>

						<div class="form-group">
							<label for="address">Street / Area / Locality</label> <input
								type="text" id="address" name="address" class="form-control"
								value="<%=userAddress%>"
								placeholder="e.g. 100ft Road, Indiranagar" required>
						</div>

						<div class="form-row">
							<div class="form-group">
								<label for="landmark">Nearby Landmark (Optional)</label> <input
									type="text" id="landmark" name="landmark" class="form-control"
									placeholder="e.g. Opposite Metro Station / Near Apollo">
							</div>
							<div class="form-group">
								<label for="pincode">PIN Code</label> <input type="text"
									id="pincode" name="pincode" class="form-control"
									pattern="[0-9]{6}" placeholder="e.g. 560038" required>
							</div>
						</div>

						<div class="form-group">
							<label>Save Address As</label>
							<div class="tag-pills">
								<label class="tag-pill"> <input type="radio"
									name="addressType" value="Home" checked> <i
									class="fa-solid fa-house"></i> Home
								</label> <label class="tag-pill"> <input type="radio"
									name="addressType" value="Work"> <i
									class="fa-solid fa-briefcase"></i> Work
								</label> <label class="tag-pill"> <input type="radio"
									name="addressType" value="Other"> <i
									class="fa-solid fa-location-dot"></i> Other
								</label>
							</div>
						</div>
					</div>

					<!-- 3. Instructions & Notes -->
					<div class="checkout-card">
						<div class="card-heading">
							<i class="fa-solid fa-person-biking"></i> Delivery &amp; Cooking
							Instructions
						</div>

						<div class="instruction-chips">
							<label class="instruction-chip"> <input type="checkbox"
								name="instructions" value="leave_at_door"> <i
								class="fa-solid fa-door-open"></i> <span>Leave at Door</span>
							</label> <label class="instruction-chip"> <input type="checkbox"
								name="instructions" value="dont_ring_bell"> <i
								class="fa-regular fa-bell-slash"></i> <span>Don't Ring
									Bell</span>
							</label> <label class="instruction-chip"> <input type="checkbox"
								name="instructions" value="avoid_calling"> <i
								class="fa-solid fa-phone-slash"></i> <span>Avoid Calling</span>
							</label> <label class="instruction-chip"> <input type="checkbox"
								name="instructions" value="leave_with_guard"> <i
								class="fa-solid fa-shield-halved"></i> <span>Leave with
									Guard</span>
							</label>
						</div>

						<div class="form-group" style="margin-top: 1rem;">
							<label for="cookingNotes">Notes for the Chef / Restaurant</label>
							<input type="text" id="cookingNotes" name="cookingNotes"
								class="form-control"
								placeholder="e.g. Less spicy, extra tissues, separate gravy...">
						</div>
					</div>

					<!-- 4. Payment Method -->
					<div class="checkout-card">
						<div class="card-heading">
							<i class="fa-solid fa-credit-card"></i> Payment Method
						</div>

						<div class="payment-options">

							<!-- Online Payment via Razorpay (UPI, QR, Cards, NetBanking) -->
							<div class="payment-option-block">
								<label class="payment-radio-label"> <input type="radio"
									name="paymentMode" value="Online" checked> <i
									class="fa-solid fa-bolt payment-icon" style="color: #fc8019;"></i>
									<div>
										<div style="font-weight: 700;">Online Payment (Razorpay Secure)</div>
										<small style="color: var(--slate);">Instant UPI QR (GPay / PhonePe / Paytm), Debit / Credit Cards &amp; NetBanking</small>
									</div>
								</label>
							</div>

							<!-- Cash on Delivery Option -->
							<div class="payment-option-block">
								<label class="payment-radio-label"> <input type="radio"
									name="paymentMode" value="COD"> <i
									class="fa-solid fa-money-bill-wave payment-icon"></i>
									<div>
										<div style="font-weight: 700;">Cash on Delivery</div>
										<small style="color: var(--slate);">Pay via cash or UPI scan upon arrival at your doorstep</small>
									</div>
								</label>
							</div>

						</div>
					</div>
				</div>

				<!-- Right Column: Summary Box -->
				<div>
					<div class="order-summary-box">
						<div class="card-heading">
							<i class="fa-solid fa-receipt"></i> Order Summary
						</div>

						<div style="margin-bottom: 1.2rem;">
							<%
							for (CartItem ci : cartItems) {
							%>
							<div class="summary-item-row">
								<span class="summary-item-name"><%=ci.getQuantity()%>
									&times; <%=ci.getMenu().getItemName()%></span> <span>&#8377;<%=String.format("%.2f", ci.getMenu().getPrice() * ci.getQuantity())%></span>
							</div>
							<%
							}
							%>
						</div>

						<div class="calc-divider"></div>

						<div class="calc-row">
							<span>Item Total</span> <span>&#8377;<%=String.format("%.2f", itemTotal)%></span>
						</div>
						<div class="calc-row highlight">
							<span>Delivery Partner Fee</span> <span>&#8377;<%=String.format("%.2f", deliveryFee)%></span>
						</div>
						<div class="calc-row">
							<span>Platform Fee &amp; Taxes</span> <span>&#8377;<%=String.format("%.2f", platformFee)%></span>
						</div>

						<div class="calc-divider"></div>

						<div class="grand-total-row">
							<span>To Pay</span> <span>&#8377;<%=String.format("%.2f", grandTotal)%></span>
						</div>

						<button type="submit" id="btnPlaceOrder" class="btn-place-order">
							Confirm &amp; Place Order <i class="fa-solid fa-arrow-right"
								style="margin-left: 0.35rem;"></i>
						</button>

						<div class="policy-card">
							<strong style="color: var(--dark);">100% On-time guarantee:</strong> 
							Backed by full customer refund protection in case of delays.
						</div>
					</div>
				</div>
			</div>
		</form>
	</div>

	<!-- Reusable Universal Footer -->
	<jsp:include page="includes/footer.jsp" />

	<!-- Razorpay Trigger & Interceptor Script -->
	<script>
		const checkoutForm = document.getElementById('checkoutForm');
		const btnPlaceOrder = document.getElementById('btnPlaceOrder');

		checkoutForm.addEventListener('submit', function(e) {
			const paymentMode = document.querySelector('input[name="paymentMode"]:checked').value;

			// If COD, submit straight to servlet
			if (paymentMode === 'COD') {
				return true;
			}

			// If Online Payment, prevent default submission and launch Razorpay Modal
			e.preventDefault();

			// Validate HTML5 required fields
			if (!checkoutForm.checkValidity()) {
				checkoutForm.reportValidity();
				return;
			}

			const grandTotal = document.getElementById('totalAmount').value;
			const userName = document.getElementById('fullName').value;
			const userEmail = document.getElementById('email').value;
			const userPhone = document.getElementById('phone').value;

			btnPlaceOrder.disabled = true;
			btnPlaceOrder.innerHTML = '<i class="fa-solid fa-circle-notch fa-spin"></i> Initializing Payment...';

			// 1. Request backend to create Razorpay Order
			fetch('<%=request.getContextPath()%>/createPaymentOrder?amount=' + encodeURIComponent(grandTotal), {
				method: 'POST'
			})
			.then(response => {
				if (!response.ok) {
					throw new Error('Failed to create payment order on server.');
				}
				return response.json();
			})
			.then(data => {
				// 2. Configure Razorpay Standard Checkout options with explicit UPI support
				const options = {
					"key": data.keyId,
					"amount": data.amount,
					"currency": "INR",
					"name": "FoodWalla",
					"description": "Order Payment",
					"image": "https://cdn-icons-png.flaticon.com/512/3075/3075977.png",
					"order_id": data.razorpayOrderId,
					"method": {
						"upi": true,        // Force UPI / QR options to display
						"netbanking": true,
						"card": true,
						"wallet": true
					},
					"handler": function (response) {
						// 3. On success, populate cryptographic tokens and submit form
						document.getElementById('razorpayPaymentId').value = response.razorpay_payment_id;
						document.getElementById('razorpayOrderId').value = response.razorpay_order_id;
						document.getElementById('razorpaySignature').value = response.razorpay_signature;

						btnPlaceOrder.innerHTML = '<i class="fa-solid fa-circle-check"></i> Payment Verified! Placing order...';
						checkoutForm.submit();
					},
					"prefill": {
						"name": userName,
						"email": userEmail,
						"contact": userPhone
					},
					"theme": {
						"color": "#fc8019" // FoodWalla brand orange
					},
					"modal": {
						"ondismiss": function() {
							btnPlaceOrder.disabled = false;
							btnPlaceOrder.innerHTML = 'Confirm &amp; Place Order <i class="fa-solid fa-arrow-right" style="margin-left: 0.35rem;"></i>';
						}
					}
				};

				const rzp = new Razorpay(options);
				rzp.open();
			})
			.catch(err => {
				console.error(err);
				alert("Could not initialize Razorpay checkout. Please check server logs.");
				btnPlaceOrder.disabled = false;
				btnPlaceOrder.innerHTML = 'Confirm &amp; Place Order <i class="fa-solid fa-arrow-right" style="margin-left: 0.35rem;"></i>';
			});
		});
	</script>

</body>
</html>