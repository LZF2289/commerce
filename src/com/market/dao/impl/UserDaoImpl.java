package com.market.dao.impl;

import com.market.dao.UserDao;
import com.market.model.User;
import com.market.util.DBUtil;

import java.sql.*;

public class UserDaoImpl implements UserDao {

    @Override
    public boolean register(User user) throws SQLException {
        String sql = "INSERT INTO sys_user (username, password, role_type, create_time, status) VALUES (?, ?, ?, NOW(), ?)";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, user.getUsername());
            pstmt.setString(2, user.getPassword());
            pstmt.setInt(3, user.getRoleType());
            pstmt.setInt(4, user.getStatus());
            
            return pstmt.executeUpdate() > 0;
        }
    }

    @Override
    public User login(String username, String password) throws SQLException {
        String sql = "SELECT * FROM sys_user WHERE username = ? AND password = ? AND status = 1";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setString(1, username);
            pstmt.setString(2, password);
            
            ResultSet rs = pstmt.executeQuery();
            if (rs.next()) {
                return extractUserFromResultSet(rs);
            }
        }
        return null;
    }

    @Override
    public User findByUsername(String username) throws SQLException {
        String sql = "SELECT u.*, m.id as manufacturer_id " +
                    "FROM sys_user u " +
                    "LEFT JOIN manufacturer m ON u.id = m.id " +
                    "WHERE u.username = ?";
        
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            
            stmt.setString(1, username);
            ResultSet rs = stmt.executeQuery();
            
            if (rs.next()) {
                User user = new User();
                user.setId(rs.getInt("id"));
                user.setUsername(rs.getString("username"));
                user.setPassword(rs.getString("password"));
                user.setRoleType(rs.getInt("role_type"));
                user.setManufacturerId(rs.getInt("manufacturer_id"));
                user.setCreateTime(rs.getString("create_time"));
                user.setUpdateTime(rs.getString("update_time"));
                user.setStatus(rs.getInt("status"));
                return user;
            }
        }
        
        return null;
    }

    @Override
    public boolean updateStatus(Integer userId, Integer status) throws SQLException {
        String sql = "UPDATE sys_user SET status = ? WHERE id = ?";
        try (Connection conn = DBUtil.getConnection();
             PreparedStatement pstmt = conn.prepareStatement(sql)) {
            
            pstmt.setInt(1, status);
            pstmt.setInt(2, userId);
            
            return pstmt.executeUpdate() > 0;
        }
    }

    private User extractUserFromResultSet(ResultSet rs) throws SQLException {
        User user = new User();
        user.setId(rs.getInt("id"));
        user.setUsername(rs.getString("username"));
        user.setPassword(rs.getString("password"));
        user.setRoleType(rs.getInt("role_type"));
        user.setCreateTime(rs.getString("create_time"));
        user.setStatus(rs.getInt("status"));
        return user;
    }
} 