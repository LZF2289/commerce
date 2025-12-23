package com.market.dao;

import java.sql.SQLException;
import java.util.List;
import com.market.model.Product;

public interface WishlistDao {
    boolean add(Integer userId, Integer productId) throws SQLException;
    boolean remove(Integer userId, Integer productId) throws SQLException;
    List<Product> findByUserId(Integer userId) throws SQLException;
    boolean exists(Integer userId, Integer productId) throws SQLException;
    int countByUserId(Integer userId) throws SQLException;
} 