package com.market.dao;

import com.market.model.Product;
import java.sql.SQLException;
import java.util.List;

public interface ProductDao {
    // 查询所有上架商品
    List<Product> findAllActive() throws SQLException;
    
    // 根据ID查询商品
    Product findById(Integer id) throws SQLException;
    
    // 根据卖家ID查询商品
    List<Product> findBySellerId(Integer sellerId) throws SQLException;
    
    // 添加商品
    boolean add(Product product) throws SQLException;
    
    // 更新商品
    boolean update(Product product) throws SQLException;
    
    // 更新商品状态（上架/下架）
    boolean updateStatus(Integer id, Integer status) throws SQLException;
    
    // 查询所有已上架商品
    List<Product> findAllOnSale() throws SQLException;
} 