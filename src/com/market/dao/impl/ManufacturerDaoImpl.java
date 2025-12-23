package com.market.dao.impl;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.util.Date;

import com.market.dao.ManufacturerDao;
import com.market.model.Manufacturer;
import com.market.util.DBUtil;

public class ManufacturerDaoImpl implements ManufacturerDao {
    
    @Override
    public Manufacturer findById(Integer id) {
        String sql = "SELECT * FROM manufacturer WHERE id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractManufacturer(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    @Override
    public Manufacturer findByUserId(Integer userId) {
        String sql = "SELECT m.* FROM manufacturer m " +
                    "JOIN sys_user u ON m.id = u.manufacturer_id " +
                    "WHERE u.id = ? AND u.role_type = 2";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractManufacturer(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
    
    @Override
    public boolean update(Manufacturer manufacturer) {
        String sql = "UPDATE manufacturer SET name = ?, address = ?, contact = ?, " +
                    "phone = ?, email = ?, description = ?, update_time = ? " +
                    "WHERE id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, manufacturer.getName());
            stmt.setString(2, manufacturer.getAddress());
            stmt.setString(3, manufacturer.getContact());
            stmt.setString(4, manufacturer.getPhone());
            stmt.setString(5, manufacturer.getEmail());
            stmt.setString(6, manufacturer.getDescription());
            stmt.setTimestamp(7, new java.sql.Timestamp(new Date().getTime()));
            stmt.setInt(8, manufacturer.getId());
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    @Override
    public boolean save(Manufacturer manufacturer) {
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            conn.setAutoCommit(false); // 开启事务
            
            // 1. 插入品牌商记录
            String manufacturerSql = "INSERT INTO manufacturer (name, address, contact, phone, email, " +
                    "description, create_time, update_time, status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)";
            
            try (PreparedStatement stmt = conn.prepareStatement(manufacturerSql, Statement.RETURN_GENERATED_KEYS)) {
                Date now = new Date();
                stmt.setString(1, manufacturer.getName());
                stmt.setString(2, manufacturer.getAddress());
                stmt.setString(3, manufacturer.getContact());
                stmt.setString(4, manufacturer.getPhone());
                stmt.setString(5, manufacturer.getEmail());
                stmt.setString(6, manufacturer.getDescription());
                stmt.setTimestamp(7, new java.sql.Timestamp(now.getTime()));
                stmt.setTimestamp(8, new java.sql.Timestamp(now.getTime()));
                stmt.setInt(9, 1); // 默认状态为启用
                
                int affectedRows = stmt.executeUpdate();
                
                if (affectedRows == 0) {
                    throw new SQLException("创建品牌商失败");
                }
                
                // 获取生成的品牌商ID
                try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        int manufacturerId = generatedKeys.getInt(1);
                        
                        // 2. 更新用户表的manufacturer_id
                        String userSql = "UPDATE sys_user SET manufacturer_id = ? WHERE id = ? AND role_type = 2";
                        try (PreparedStatement userStmt = conn.prepareStatement(userSql)) {
                            userStmt.setInt(1, manufacturerId);
                            userStmt.setInt(2, manufacturer.getUserId()); // 需要在Manufacturer类中添加userId字段
                            
                            if (userStmt.executeUpdate() == 0) {
                                throw new SQLException("更新用户品牌商ID失败");
                            }
                        }
                    } else {
                        throw new SQLException("创建品牌商失败，未获取到ID");
                    }
                }
            }
            
            conn.commit(); // 提交事务
            return true;
            
        } catch (SQLException e) {
            try {
                if (conn != null) {
                    conn.rollback(); // 发生异常时回滚事务
                }
            } catch (SQLException ex) {
                ex.printStackTrace();
            }
            e.printStackTrace();
            return false;
        } finally {
            try {
                if (conn != null) {
                    conn.setAutoCommit(true); // 恢复自动提交
                    conn.close();
                }
            } catch (SQLException e) {
                e.printStackTrace();
            }
        }
    }
    
    private Manufacturer extractManufacturer(ResultSet rs) throws SQLException {
        Manufacturer manufacturer = new Manufacturer();
        manufacturer.setId(rs.getInt("id"));
        manufacturer.setName(rs.getString("name"));
        manufacturer.setAddress(rs.getString("address"));
        manufacturer.setContact(rs.getString("contact"));
        manufacturer.setPhone(rs.getString("phone"));
        manufacturer.setEmail(rs.getString("email"));
        manufacturer.setDescription(rs.getString("description"));
        manufacturer.setCreateTime(rs.getTimestamp("create_time"));
        manufacturer.setUpdateTime(rs.getTimestamp("update_time"));
        manufacturer.setStatus(rs.getInt("status"));
        return manufacturer;
    }
} 