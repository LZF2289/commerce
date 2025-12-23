package com.market.dao.impl;

import com.market.dao.ProductDao;
import com.market.model.Product;
import com.market.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class ProductDaoImpl implements ProductDao {

    @Override
    public List<Product> findAllActive() throws SQLException {
        String sql = "SELECT * FROM product WHERE status = 1 ORDER BY create_time DESC";
        List<Product> products = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql);
             ResultSet rs = pstmt.executeQuery()) {
            
            while (rs.next()) {
                products.add(extractProductFromResultSet(rs));
            }
        }
        return products;
    }

    @Override
    public Product findById(Integer id) throws SQLException {
        String sql = "SELECT * FROM product WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, id);
            ResultSet rs = pstmt.executeQuery();
            
            if (rs.next()) {
                return extractProductFromResultSet(rs);
            }
        }
        return null;
    }

    @Override
    public List<Product> findBySellerId(Integer sellerId) throws SQLException {
        String sql = "SELECT * FROM product WHERE seller_id = ? ORDER BY create_time DESC";
        List<Product> products = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, sellerId);
            ResultSet rs = pstmt.executeQuery();
            
            while (rs.next()) {
                products.add(extractProductFromResultSet(rs));
            }
        }
        return products;
    }

    @Override
    public boolean add(Product product) throws SQLException {
        String sql = "INSERT INTO product (name, description, image, price, stock, seller_id, create_time, update_time, status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, NOW(), NOW(), ?)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            int index = 1;
            pstmt.setString(index++, product.getName());
            pstmt.setString(index++, product.getDescription());
            pstmt.setString(index++, product.getImage());
            pstmt.setBigDecimal(index++, product.getPrice());
            pstmt.setInt(index++, product.getStock());
            pstmt.setInt(index++, product.getSellerId());
            pstmt.setInt(index++, product.getStatus());
            
            return pstmt.executeUpdate() > 0;
        }
    }

    @Override
    public boolean update(Product product) throws SQLException {
        String sql = "UPDATE product SET name = ?, description = ?, image = ?, " +
                    "price = ?, stock = ?, status = ?, update_time = NOW() " +
                    "WHERE id = ? AND seller_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            int index = 1;
            stmt.setString(index++, product.getName());
            stmt.setString(index++, product.getDescription());
            stmt.setString(index++, product.getImage());
            stmt.setBigDecimal(index++, product.getPrice());
            stmt.setInt(index++, product.getStock());
            stmt.setInt(index++, product.getStatus());
            stmt.setInt(index++, product.getId());
            stmt.setInt(index++, product.getSellerId());
            
            return stmt.executeUpdate() > 0;
        }
    }

    @Override
    public boolean updateStatus(Integer id, Integer status) throws SQLException {
        String sql = "UPDATE product SET status = ?, update_time = NOW() WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, status);
            pstmt.setInt(2, id);
            
            return pstmt.executeUpdate() > 0;
        }
    }

    @Override
    public List<Product> findAllOnSale() throws SQLException {
        List<Product> products = new ArrayList<>();
        String sql = "SELECT * FROM product WHERE status = 1";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            
            while (rs.next()) {
                Product product = new Product();
                product.setId(rs.getInt("id"));
                product.setName(rs.getString("name"));
                product.setDescription(rs.getString("description"));
                product.setPrice(rs.getBigDecimal("price"));
                product.setStock(rs.getInt("stock"));
                product.setSellerId(rs.getInt("seller_id"));
                product.setCreateTime(String.valueOf(rs.getTimestamp("create_time")));
                product.setUpdateTime(String.valueOf(rs.getTimestamp("update_time")));
                product.setStatus(rs.getInt("status"));
                products.add(product);
            }
        }
        return products;
    }

    private Product extractProductFromResultSet(ResultSet rs) throws SQLException {
        Product product = new Product();
        product.setId(rs.getInt("id"));
        product.setName(rs.getString("name"));
        product.setDescription(rs.getString("description"));
        product.setPrice(rs.getBigDecimal("price"));
        product.setStock(rs.getInt("stock"));
        product.setSellerId(rs.getInt("seller_id"));
        product.setCreateTime(rs.getString("create_time"));
        product.setUpdateTime(rs.getString("update_time"));
        product.setStatus(rs.getInt("status"));
        product.setImage(rs.getString("image"));
        return product;
    }
} 