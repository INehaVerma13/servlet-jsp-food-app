package com.tap.dao;

import java.util.List;

import com.tap.model.Restaurant;

public interface RestaurantDao {
	int addRestaurant(Restaurant restaurant);
	Restaurant getRestaurant(int restaurantId);
	int updateRestaurant(Restaurant restaurant);
	int deleteRestaurant(int restaurantId);
	List<Restaurant> getAllRestaurant();
	Restaurant getRestaurantByAdminId(int adminUserId);
	int updateRestaurantSettings(Restaurant restaurant);
	int toggleRestaurantActiveStatus(int restaurantId, boolean isActive);
	int getTotalRestaurantsCount();
	
	boolean updateRestaurantStatus(int restaurantId, boolean isActive);

}
