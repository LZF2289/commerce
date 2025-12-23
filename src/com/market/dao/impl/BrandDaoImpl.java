package com.market.dao.impl;

import com.market.dao.BrandDao;
import com.market.model.Brand;
import com.market.util.DBUtil;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class BrandDaoImpl implements BrandDao {

    @Override
    public List<Brand> findByManufacturerId(Integer manufacturerId) throws SQLException {
        String sql = "SELECT * FROM brand WHERE manufacturer_id = ? ORDER BY create_time DESC";
        List<Brand> brands = new ArrayList<>();
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, manufacturerId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Brand brand = new Brand();
                brand.setId(rs.getInt("id"));
                brand.setManufacturerId(rs.getInt("manufacturer_id"));
                brand.setName(rs.getString("name"));
                brand.setLogo(rs.getString("logo"));
                brand.setDescription(rs.getString("description"));
                brand.setCreateTime(rs.getString("create_time"));
                brand.setUpdateTime(rs.getString("update_time"));
                brand.setStatus(rs.getInt("status"));
                brands.add(brand);
            }
        }
        
        return brands;
    }

    @Override
    public Brand findById(Integer id) throws SQLException {
        String sql = "SELECT * FROM brand WHERE id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                Brand brand = new Brand();
                brand.setId(rs.getInt("id"));
                brand.setManufacturerId(rs.getInt("manufacturer_id"));
                brand.setName(rs.getString("name"));
                brand.setLogo(rs.getString("logo"));
                brand.setDescription(rs.getString("description"));
                brand.setCreateTime(rs.getString("create_time"));
                brand.setUpdateTime(rs.getString("update_time"));
                brand.setStatus(rs.getInt("status"));
                return brand;
            }
        }
        
        return null;
    }

    @Override
    public boolean save(Brand brand) throws SQLException {
        String sql = "INSERT INTO brand (manufacturer_id, name, logo, description, status, create_time, update_time) " +
                    "VALUES (?, ?, ?, ?, 1, NOW(), NOW())";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, brand.getManufacturerId());
            stmt.setString(2, brand.getName());
            stmt.setString(3, brand.getLogo());
            stmt.setString(4, brand.getDescription());
            
            return stmt.executeUpdate() > 0;
        }
    }

    @Override
    public boolean update(Brand brand) throws SQLException {
        String sql = "UPDATE brand SET name = ?, logo = ?, description = ?, update_time = NOW() " +
                    "WHERE id = ? AND manufacturer_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, brand.getName());
            stmt.setString(2, brand.getLogo());
            stmt.setString(3, brand.getDescription());
            stmt.setInt(4, brand.getId());
            stmt.setInt(5, brand.getManufacturerId());
            
            return stmt.executeUpdate() > 0;
        }
    }

    @Override
    public boolean updateStatus(Integer id, Integer status) throws SQLException {
        String sql = "UPDATE brand SET status = ? WHERE id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, status);
            stmt.setInt(2, id);
            
            return stmt.executeUpdate() > 0;
        }
    }
} 