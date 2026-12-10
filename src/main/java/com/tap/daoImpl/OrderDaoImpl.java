package com.tap.daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.tap.dao.OrderDao;
import com.tap.model.Orders;
import com.tap.utility.DBConnection;

public class OrderDaoImpl implements OrderDao {

    private static final String INSERT_ORDER = 
        "insert into orders (userId, restaurantId, orderDate, totalAmount, status, paymentMode) values (?,?,?,?,?,?)";
    private static final String GET_ORDER = 
        "select * from orders where orderId=?";
    private static final String UPDATE_ORDER = 
        "update orders set userId=?, restaurantId=?, orderDate=?, totalAmount=?, status=?, paymentMode=?, deliveryAgentId=? where orderId=?";
    private static final String DELETE_ORDER = 
        "delete from orders where orderId=?";
    private static final String GET_ORDERS_BY_USER = 
        "select * from orders where userId=? order by orderDate desc";
    private static final String GET_ORDERS_BY_RESTAURANT = 
        "select * from orders where restaurantId=? order by orderDate desc";
    private static final String UPDATE_STATUS = 
        "update orders set status=? where orderId=?";
    private static final String GET_ORDERS_BY_STATUS = 
        "select * from orders where status=? order by orderDate desc";
    private static final String GET_ORDERS_BY_AGENT = 
        "select * from orders where deliveryAgentId=? and status='OUT_FOR_DELIVERY' order by orderDate desc";
    private static final String ASSIGN_AGENT = 
        "update orders set deliveryAgentId=?, status=? where orderId=?";

    @Override
    public int addOrder(Orders order) {
        int generatedOrderId = 0;
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement preparedStatement = connection.prepareStatement(INSERT_ORDER, Statement.RETURN_GENERATED_KEYS)) {

            preparedStatement.setInt(1, order.getUserId());
            preparedStatement.setInt(2, order.getRestaurantId());
            preparedStatement.setTimestamp(3, order.getOrderDate());
            preparedStatement.setDouble(4, order.getTotalAmount());
            preparedStatement.setString(5, order.getStatus());
            preparedStatement.setString(6, order.getPaymentMode());

            int affectedRows = preparedStatement.executeUpdate();

            if (affectedRows > 0) {
                try (ResultSet generatedKeys = preparedStatement.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        generatedOrderId = generatedKeys.getInt(1);
                        order.setOrderId(generatedOrderId);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return generatedOrderId;
    }

    @Override
    public Orders getOrder(int orderId) {
        Orders order = null;
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement preparedStatement = connection.prepareStatement(GET_ORDER)) {

            preparedStatement.setInt(1, orderId);
            try (ResultSet resultSet = preparedStatement.executeQuery()) {
                if (resultSet.next()) {
                    order = extractOrderFromResultSet(resultSet);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return order;
    }

    @Override
    public int updateOrder(Orders order) {
        int status = 0;
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement preparedStatement = connection.prepareStatement(UPDATE_ORDER)) {

            preparedStatement.setInt(1, order.getUserId());
            preparedStatement.setInt(2, order.getRestaurantId());
            preparedStatement.setTimestamp(3, order.getOrderDate());
            preparedStatement.setDouble(4, order.getTotalAmount());
            preparedStatement.setString(5, order.getStatus());
            preparedStatement.setString(6, order.getPaymentMode());
            preparedStatement.setInt(7, order.getDeliveryAgentId());
            preparedStatement.setInt(8, order.getOrderId());

            status = preparedStatement.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return status;
    }

    @Override
    public int deleteOrder(int orderId) {
        int status = 0;
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement preparedStatement = connection.prepareStatement(DELETE_ORDER)) {

            preparedStatement.setInt(1, orderId);
            status = preparedStatement.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return status;
    }

    @Override
    public List<Orders> getAllOrdersByUser(int userId) {
        List<Orders> orderList = new ArrayList<>();
        try (Connection connection = DBConnection.getConnection();
             PreparedStatement preparedStatement = connection.prepareStatement(GET_ORDERS_BY_USER)) {

            preparedStatement.setInt(1, userId);
            try (ResultSet resultSet = preparedStatement.executeQuery()) {
                while (resultSet.next()) {
                    orderList.add(extractOrderFromResultSet(resultSet));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return orderList;
    }

    @Override
    public List<Orders> getOrdersByRestaurantId(int restaurantId) {
        List<Orders> orders = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(GET_ORDERS_BY_RESTAURANT)) {

            ps.setInt(1, restaurantId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    orders.add(extractOrderFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return orders;
    }

    @Override
    public boolean updateOrderStatus(int orderId, String status) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_STATUS)) {

            ps.setString(1, status);
            ps.setInt(2, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;        
    }

    @Override
    public List<Orders> getOrdersByStatus(String status) {
        List<Orders> orders = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(GET_ORDERS_BY_STATUS)) {

            ps.setString(1, status);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    orders.add(extractOrderFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return orders;
    }

    @Override
    public List<Orders> getOrdersByDeliveryAgent(int deliveryAgentId) {
        List<Orders> orders = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(GET_ORDERS_BY_AGENT)) {

            ps.setInt(1, deliveryAgentId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    orders.add(extractOrderFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return orders;
    }

    @Override
    public boolean assignDeliveryAgent(int orderId, int deliveryAgentId, String status) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(ASSIGN_AGENT)) {

            ps.setInt(1, deliveryAgentId);
            ps.setString(2, status);
            ps.setInt(3, orderId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    
    
    @Override
    public boolean cancelOrder(int orderId, int userId) {
        String query = "UPDATE orders SET status = 'CANCELLED' WHERE orderId = ? AND userId = ? AND status = 'PLACED'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query)) {
            
            ps.setInt(1, orderId);
            ps.setInt(2, userId);
            
            int rowsUpdated = ps.executeUpdate();
            return rowsUpdated > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    // Single unified extractor
    private Orders extractOrderFromResultSet(ResultSet rs) throws SQLException {
        Orders order = new Orders();
        order.setOrderId(rs.getInt("orderId"));
        order.setRestaurantId(rs.getInt("restaurantId"));
        order.setUserId(rs.getInt("userId"));
        order.setTotalAmount(rs.getDouble("totalAmount"));
        order.setStatus(rs.getString("status"));
        order.setPaymentMode(rs.getString("paymentMode"));
        order.setOrderDate(rs.getTimestamp("orderDate"));
        try {
            order.setDeliveryAgentId(rs.getInt("deliveryAgentId"));
        } catch (SQLException ignored) {
            // Falls back safely if column isn't present in select
        }
        return order;
    }
    
    
    @Override
    public int getTotalOrdersCount() {
        String query = "SELECT COUNT(*) FROM orders";
        int count = 0;
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                count = rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return count;
    }

    @Override
    public double getTotalPlatformRevenue() {
        String query = "SELECT COALESCE(SUM(totalAmount), 0.0) FROM orders WHERE status = 'DELIVERED'";
        double revenue = 0.0;
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) {
                revenue = rs.getDouble(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return revenue;
    }

    @Override
    public List<Orders> getAllPlatformOrders() {
        String query = "SELECT * FROM orders ORDER BY orderDate DESC LIMIT 20";
        List<Orders> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(query);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Orders order = new Orders();
                order.setOrderId(rs.getInt("orderId"));
                order.setUserId(rs.getInt("userId"));
                order.setRestaurantId(rs.getInt("restaurantId"));
                order.setTotalAmount(rs.getDouble("totalAmount"));
                order.setStatus(rs.getString("status"));
                order.setPaymentMode(rs.getString("paymentMode"));
                order.setOrderDate(rs.getTimestamp("orderDate"));
                list.add(order);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }
    
    
    
}