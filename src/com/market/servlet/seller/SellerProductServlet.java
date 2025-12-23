package com.market.servlet.seller;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.alibaba.fastjson2.JSON;
import com.market.dao.ProductDao;
import com.market.dao.impl.ProductDaoImpl;
import com.market.dao.WishlistDao;
import com.market.dao.impl.WishlistDaoImpl;
import com.market.model.Product;
import com.market.model.User;

@WebServlet("/api/seller/product/*")
public class SellerProductServlet extends HttpServlet {
    private ProductDao productDao = new ProductDaoImpl();
    private WishlistDao wishlistDao = new WishlistDaoImpl();
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=utf-8");
        
        String pathInfo = req.getPathInfo();
        System.out.println("Received GET request with pathInfo: " + pathInfo);
        
        try {
            User user = (User) req.getSession().getAttribute("user");
            if (user == null || user.getRoleType() != 3) {
                resp.getWriter().write("{\"success\":false,\"message\":\"未授权访问\"}");
                return;
            }

            if ("/list".equals(pathInfo)) {
                List<Product> products = productDao.findAllActive();
                resp.getWriter().write(JSON.toJSONString(products));
            } else if ("/wishlist".equals(pathInfo)) {
                try {
                    List<Product> products = wishlistDao.findByUserId(user.getId());
                    System.out.println("Found " + products.size() + " products in wishlist");
                    resp.getWriter().write(JSON.toJSONString(products));
                } catch (SQLException e) {
                    e.printStackTrace();
                    System.out.println("Error getting wishlist: " + e.getMessage());
                    resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
                    resp.getWriter().write("{\"success\":false,\"message\":\"获取心愿单失败\"}");
                }
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                resp.getWriter().write("{\"error\":\"Invalid path\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"success\":false,\"message\":\"操作失败\"}");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=utf-8");
        
        String pathInfo = req.getPathInfo();
        System.out.println("Received POST request with pathInfo: " + pathInfo);
        
        try {
            User user = (User) req.getSession().getAttribute("user");
            if (user == null || user.getRoleType() != 3) {
                resp.getWriter().write("{\"success\":false,\"message\":\"未授权访问\"}");
                return;
            }

            if ("/lend".equals(pathInfo)) {
                // 处理借卖请求
                Integer productId = Integer.parseInt(req.getParameter("productId"));
                resp.getWriter().write("{\"success\":true,\"message\":\"借卖成功\"}");
            } else if ("/wishlist/add".equals(pathInfo)) {
                Integer productId = Integer.parseInt(req.getParameter("productId"));
                Integer userId = user.getId();
                
                try {
                    if (wishlistDao.exists(userId, productId)) {
                        resp.getWriter().write("{\"success\":false,\"message\":\"商品已在心愿单中\"}");
                        return;
                    }
                    
                    boolean success = wishlistDao.add(userId, productId);
                    if (success) {
                        resp.getWriter().write("{\"success\":true,\"message\":\"添加心愿单成功\"}");
                    } else {
                        resp.getWriter().write("{\"success\":false,\"message\":\"添加心愿单失败\"}");
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                    resp.getWriter().write("{\"success\":false,\"message\":\"系统错误\"}");
                }
            } else if ("/wishlist/remove".equals(pathInfo)) {
                Integer productId = Integer.parseInt(req.getParameter("productId"));
                Integer userId = user.getId();
                
                try {
                    boolean success = wishlistDao.remove(userId, productId);
                    if (success) {
                        resp.getWriter().write("{\"success\":true,\"message\":\"移除心愿单成功\"}");
                    } else {
                        resp.getWriter().write("{\"success\":false,\"message\":\"移除心愿单失败\"}");
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                    resp.getWriter().write("{\"success\":false,\"message\":\"系统错误\"}");
                }
            } else {
                resp.setStatus(HttpServletResponse.SC_NOT_FOUND);
                resp.getWriter().write("{\"success\":false,\"message\":\"未知的请求路径\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"success\":false,\"message\":\"操作失败\"}");
        }
    }
} 