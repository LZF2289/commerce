package com.market.dao.impl;

import java.sql.*;
import java.util.Date;

import com.market.dao.ResellerDao;
import com.market.model.Reseller;
import com.market.util.DBUtil;

public class ResellerDaoImpl implements ResellerDao {

    @Override
    public Reseller findById(Integer id) {
        String sql = "SELECT * FROM reseller WHERE id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, id);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractReseller(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public Reseller findByUserId(Integer userId) {
        String sql = "SELECT r.* FROM reseller r " +
                    "WHERE r.user_id = ? AND EXISTS (" +
                    "SELECT 1 FROM sys_user u WHERE u.id = r.user_id AND u.role_type = 3)";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setInt(1, userId);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                return extractReseller(rs);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    @Override
    public boolean save(Reseller reseller) {
        String sql = "INSERT INTO reseller (user_id, name, address, contact, phone, email, " +
                    "description, create_time, update_time, status) " +
                    "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        
        Date now = new Date();
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql, Statement.RETURN_GENERATED_KEYS)) {
            
            conn.setAutoCommit(false);
            try {
                stmt.setInt(1, reseller.getUserId());
                stmt.setString(2, reseller.getName());
                stmt.setString(3, reseller.getAddress());
                stmt.setString(4, reseller.getContact());
                stmt.setString(5, reseller.getPhone());
                stmt.setString(6, reseller.getEmail());
                stmt.setString(7, reseller.getDescription());
                stmt.setTimestamp(8, new java.sql.Timestamp(now.getTime()));
                stmt.setTimestamp(9, new java.sql.Timestamp(now.getTime()));
                stmt.setInt(10, 1); // 默认状态为启用
                
                int affectedRows = stmt.executeUpdate();
                
                if (affectedRows == 0) {
                    throw new SQLException("创建借卖方失败");
                }
                
                // 获取生成的借卖方ID
                try (ResultSet generatedKeys = stmt.getGeneratedKeys()) {
                    if (generatedKeys.next()) {
                        reseller.setId(generatedKeys.getInt(1));
                        conn.commit();
                        return true;
                    } else {
                        throw new SQLException("创建借卖方失败，未获取到ID");
                    }
                }
            } catch (SQLException e) {
                conn.rollback();
                throw e;
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    @Override
    public boolean update(Reseller reseller) {
        String sql = "UPDATE reseller SET name = ?, address = ?, contact = ?, " +
                    "phone = ?, email = ?, description = ?, update_time = ? " +
                    "WHERE id = ? AND user_id = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, reseller.getName());
            stmt.setString(2, reseller.getAddress());
            stmt.setString(3, reseller.getContact());
            stmt.setString(4, reseller.getPhone());
            stmt.setString(5, reseller.getEmail());
            stmt.setString(6, reseller.getDescription());
            stmt.setTimestamp(7, new java.sql.Timestamp(new Date().getTime()));
            stmt.setInt(8, reseller.getId());
            stmt.setInt(9, reseller.getUserId());
            
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    private Reseller extractReseller(ResultSet rs) throws SQLException {
        Reseller reseller = new Reseller();
        reseller.setId(rs.getInt("id"));
        reseller.setUserId(rs.getInt("user_id"));
        reseller.setName(rs.getString("name"));
        reseller.setAddress(rs.getString("address"));
        reseller.setContact(rs.getString("contact"));
        reseller.setPhone(rs.getString("phone"));
        reseller.setEmail(rs.getString("email"));
        reseller.setDescription(rs.getString("description"));
        reseller.setCreateTime(rs.getTimestamp("create_time"));
        reseller.setUpdateTime(rs.getTimestamp("update_time"));
        reseller.setStatus(rs.getInt("status"));
        return reseller;
    }
} 