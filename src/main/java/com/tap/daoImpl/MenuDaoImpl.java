package com.tap.daoImpl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.List;

import com.tap.dao.MenuDao;
import com.tap.model.Menu;
import com.tap.utility.DBConnection;

public class MenuDaoImpl implements MenuDao {

    private static final String INSERT_MENU = 
        "INSERT INTO `menu` (`restaurantId`, `itemName`, `description`, `price`, `isAvailable`, `imagePath`, `isVeg`) VALUES (?, ?, ?, ?, ?, ?, ?)";

    private static final String GET_MENU = 
        "SELECT * FROM `menu` WHERE `menuId` = ?";

    private static final String UPDATE_MENU = 
        "UPDATE `menu` SET `itemName` = ?, `description` = ?, `price` = ?, `isAvailable` = ?, `imagePath` = ?, `isVeg` = ? WHERE `menuId` = ?";

    private static final String DELETE_MENU = 
        "DELETE FROM `menu` WHERE `menuId` = ?";

    private static final String GET_ALL_BY_RESTAURANT = 
        "SELECT * FROM `menu` WHERE `restaurantId` = ? ORDER BY `menuId` DESC";

    private static final String UPDATE_AVAILABILITY = 
        "UPDATE `menu` SET `isAvailable` = ? WHERE `menuId` = ?";

    @Override
    public int addMenu(Menu menu) {
        int generatedId = 0;
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(INSERT_MENU, Statement.RETURN_GENERATED_KEYS)) {

            ps.setInt(1, menu.getRestaurantId());
            ps.setString(2, menu.getItemName());
            ps.setString(3, menu.getDescription());
            ps.setDouble(4, menu.getPrice());
            ps.setBoolean(5, menu.isAvailable());
            ps.setString(6, menu.getImagePath());
            ps.setBoolean(7, menu.isVeg());

            int rows = ps.executeUpdate();
            if (rows > 0) {
                try (ResultSet rs = ps.getGeneratedKeys()) {
                    if (rs.next()) {
                        generatedId = rs.getInt(1);
                        menu.setMenuId(generatedId);
                    }
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return generatedId;
    }

    @Override
    public Menu getMenu(int menuId) {
        Menu menu = null;
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(GET_MENU)) {

            ps.setInt(1, menuId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    menu = extractMenuFromResultSet(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return menu;
    }

    @Override
    public int updateMenu(Menu menu) {
        int rows = 0;
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_MENU)) {

            ps.setString(1, menu.getItemName());
            ps.setString(2, menu.getDescription());
            ps.setDouble(3, menu.getPrice());
            ps.setBoolean(4, menu.isAvailable());
            ps.setString(5, menu.getImagePath());
            ps.setBoolean(6, menu.isVeg());
            ps.setInt(7, menu.getMenuId());

            rows = ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rows;
    }

    @Override
    public int deleteMenu(int menuId) {
        int rows = 0;
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(DELETE_MENU)) {

            ps.setInt(1, menuId);
            rows = ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rows;
    }

    @Override
    public List<Menu> getAllMenusByRestaurant(int restaurantId) {
        List<Menu> list = new ArrayList<>();
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(GET_ALL_BY_RESTAURANT)) {

            ps.setInt(1, restaurantId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(extractMenuFromResultSet(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    @Override
    public int updateItemAvailability(int menuId, boolean isAvailable) {
        int rows = 0;
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(UPDATE_AVAILABILITY)) {

            ps.setBoolean(1, isAvailable);
            ps.setInt(2, menuId);
            rows = ps.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rows;
    }

    private Menu extractMenuFromResultSet(ResultSet rs) throws SQLException {
        Menu m = new Menu();
        m.setMenuId(rs.getInt("menuId"));
        m.setRestaurantId(rs.getInt("restaurantId"));
        m.setItemName(rs.getString("itemName"));
        m.setDescription(rs.getString("description"));
        m.setPrice(rs.getDouble("price"));
        m.setIsAvailable(rs.getBoolean("isAvailable"));
        m.setImagePath(rs.getString("imagePath"));
        m.setVeg(rs.getBoolean("isVeg"));
        return m;
    }
}