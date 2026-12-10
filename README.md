# 🍔 FoodWalla — Full-Stack Multi-Role Food Delivery Platform

![Java](https://img.shields.io/badge/Java-JDK%2021-orange?style=for-the-badge&logo=openjdk)
![Jakarta EE](https://img.shields.io/badge/Jakarta%20EE-Servlets%20%26%20JSP-blue?style=for-the-badge)
![MySQL](https://img.shields.io/badge/MySQL-9.2-4479A1?style=for-the-badge&logo=mysql&logoColor=white)
![Apache Tomcat](https://img.shields.io/badge/Apache%20Tomcat-10.1-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)
![Razorpay](https://img.shields.io/badge/Payment-Razorpay%20API-02042B?style=for-the-badge&logo=razorpay)

**FoodWalla** is an end-to-end, production-oriented online food ordering and delivery web application built with **Java EE (Servlets & JSP)**, **JDBC**, and **MySQL** following a strict **MVC (Model-View-Controller)** and **DAO (Data Access Object)** architectural pattern. 

Designed around real-world logistics and security standards, the platform supports **four distinct user roles**—Customers, Restaurant Vendors, Delivery Partners, and Super Admins—complete with **HMAC-SHA256 payment signature verification**, **salted BCrypt password hashing**, and **SMTP email OTP recovery**.

---

## 🔗 Live Links & Developer Portfolio
* **GitHub Repository:** [github.com/INehaVerma13/FoodWalla](https://github.com/INehaVerma13)
* **Developer Portfolio:** [neha-coder-port.lovable.app](https://neha-coder-port.lovable.app)
* **LinkedIn:** [linkedin.com/in/nehaverma13](https://linkedin.com/in/nehaverma13)

---

## 🚀 Key Features by Role

### 1. Customer Experience
* **Dynamic Restaurant & Menu Discovery:** Browse active dining partners, filter cuisines, and inspect item availability and pricing.
* **In-Memory Session Cart (`LinkedHashMap`):** Add, increment, decrement, or remove dishes in $O(1)$ lookup time without triggering premature database writes during active browsing.
* **Dual Payment Modes:** Checkout seamlessly via **Cash on Delivery (COD)** or **Online Payment (UPI, Cards, Net Banking)** powered by the **Razorpay Java SDK**.
* **Order Lifecycle & Self-Service:** View printable order confirmation receipts, track live order status transitions (`Placed` $\rightarrow$ `Preparing` $\rightarrow$ `Out for Delivery` $\rightarrow$ `Delivered`), cancel eligible orders, and manage profile details.

### 2. Restaurant Partner (Vendor) Portal
* **Live Kitchen Order Queue:** View incoming orders in real time and update preparation milestones.
* **Menu Catalog Management:** Full CRUD operations to add new dishes, update pricing, toggle item availability, or remove menu items.
* **Store Profile Settings:** Manage restaurant operational details, cuisine tags, and addresses.

### 3. Delivery Agent Portal
* **Assigned Delivery Queue:** View active pickup and drop-off assignments with customer address details.
* **Status Updates:** Transition orders through pickup and final delivery completion.

### 4. Super Admin Console
* **Platform-Wide Analytics:** Monitor total platform revenue, active user counts, and live order feeds across all vendors.
* **Merchant Visibility Control:** One-click activation/deactivation toggles (`ToggleRestaurantStatusController`) to control which restaurants appear live to customers.

---

## 🛡️ Security & Core Engineering Implementations

Unlike basic CRUD prototypes, FoodWalla implements server-side security and financial integrity guards:

1. **Cryptographic Payment Verification (`HMAC-SHA256`):**
   * **Two-Step Handshake:** `CreatePaymentOrderServlet` converts rupee totals into integer subunits (`Math.round(amount * 100)` paise) and creates a server-authorized order token via Razorpay's API.
   * **Zero-Trust Validation:** Before writing any order to MySQL, `OrderController` verifies `razorpay_order_id`, `razorpay_payment_id`, and `razorpay_signature` using `Utils.verifyPaymentSignature()` with the server's private key secret to prevent client-side HTTP spoofing.
2. **Salted Password Hashing (`jBCrypt`):**
   * Plain-text credentials are never stored in the database. `PasswordUtil` hashes all user passwords during registration and password resets using `BCrypt.hashpw()` and validates logins via `BCrypt.checkpw()`.
3. **Time-Fenced Email OTP Recovery (`Jakarta Mail SMTP`):**
   * `ForgotPasswordController` and `EmailUtil` generate a 6-digit OTP bound to `HttpSession` with a strict **5-minute expiration timestamp** (`System.currentTimeMillis() + 300000`), automatically purging session tokens upon successful reset.
4. **Role-Based Access Control (RBAC) & Servlet Filters:**
   * `AdminSecurityFilter` and session guards inspect `user.getRole()` on every protected route, blocking unauthorized direct-URL access and redirecting unauthenticated requests to `login.jsp`.

---

## 🏗️ System Architecture & Project Structure

FoodWalla separates presentation, routing, business rules, and SQL persistence across dedicated packages:

```text
FoodWalla/
├── src/main/java/com/tap/
│   ├── controller/          # 21 HttpServlets handling routing, validation & session state
│   │   ├── LoginController.java, SignupController.java, LogoutController.java
│   │   ├── ForgotPasswordController.java, ProfileController.java
│   │   ├── RestaurantController.java, MenuController.java, CartController.java
│   │   ├── CheckoutController.java, CreatePaymentOrderServlet.java, OrderController.java
│   │   ├── OrdersHistoryController.java, OrderTrackController.java, CancelOrderController.java
│   │   ├── AdminDashboardController.java, ToggleRestaurantStatusController.java
│   │   ├── VendorDashboardController.java, VendorMenuController.java, VendorOrdersController.java, VendorSettingsController.java
│   │   └── DeliveryDashboardController.java
│   ├── dao/                 # Data Access Object interfaces (UserDao, RestaurantDao, MenuDao, OrderDao, OrderItemDao)
│   ├── daoImpl/             # JDBC implementations executing parameterized PreparedStatements
│   ├── filter/              # AdminSecurityFilter for route-level authorization
│   ├── model/               # Domain POJOs (User, Restaurant, Menu, Cart, CartItem, Orders, OrderItem)
│   └── utility/             # DBConnection (JDBC), PasswordUtil (BCrypt), EmailUtil (SMTP)
└── src/main/webapp/
    ├── css/                 # Modular, view-specific stylesheets (admin.css, checkout.css, menu.css, etc.)
    ├── includes/            # Reusable navbar.jsp and footer.jsp components
    ├── WEB-INF/lib/         # JDBC Connector, Razorpay SDK, jBCrypt, Jakarta Mail, OkHttp, Org.JSON
    └── *.jsp                # 16 dynamic JSP views rendered via JSTL & Expression Language (EL)
