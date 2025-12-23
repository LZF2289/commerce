package com.market.util;

import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class DBUtil {
    private static String driver;
    private static String url;
    private static String username;
    private static String password;
    
    static {
        try {
            Properties prop = new Properties();
            // 使用类加载器加载配置文件
            InputStream in = DBUtil.class.getClassLoader().getResourceAsStream("jdbc.properties");
            prop.load(in);
            
            driver = prop.getProperty("driver");
            url = prop.getProperty("url");
            username = prop.getProperty("username");
            password = prop.getProperty("password");
            
            // 加载驱动
            Class.forName(driver);
        } catch (Exception e) {
            e.printStackTrace();
            throw new RuntimeException("数据库配置加载失败", e);
        }
    }
    
    public static Connection getConnection() throws SQLException {
        Properties props = new Properties();
        props.setProperty("user", username);
        props.setProperty("password", password);
        props.setProperty("useUnicode", "true");
        props.setProperty("characterEncoding", "UTF-8");
        return DriverManager.getConnection(url, props);
    }

    // 测试数据库连接
    public static void main(String[] args) {
        try {
            Connection conn = getConnection();
            System.out.println("数据库连接成功！");
            conn.close();
        } catch (SQLException e) {
            System.out.println("数据库连接失败：" + e.getMessage());
            e.printStackTrace();
        }
    }
} 