package com.market.dao;

import com.market.model.User;
import java.sql.SQLException;

public interface UserDao {
    // 用户注册
    boolean register(User user) throws SQLException;
    
    // 用户登录
    User login(String username, String password) throws SQLException;
    
    // 根据用户名查找用户
    User findByUsername(String username) throws SQLException;
    
    // 更新用户状态
    boolean updateStatus(Integer userId, Integer status) throws SQLException;
} 