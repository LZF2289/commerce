package com.market.servlet.product;

import java.io.IOException;
import java.util.List;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.alibaba.fastjson2.JSON;
import com.market.dao.ProductDao;
import com.market.dao.impl.ProductDaoImpl;
import com.market.model.Product;

@WebServlet("/product/*")
public class ProductServlet extends HttpServlet {
    private ProductDao productDao = new ProductDaoImpl();
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        
        try {
            if ("/list".equals(pathInfo)) {
                // 只获取上架的商品
                List<Product> products = productDao.findAllActive();
                resp.setContentType("application/json;charset=utf-8");
                resp.getWriter().write(JSON.toJSONString(products));
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\": \"获取商品列表失败\"}");
        }
    }
} 