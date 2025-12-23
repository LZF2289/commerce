package com.market.servlet.product;

import com.market.dao.ProductDao;
import com.market.dao.impl.ProductDaoImpl;
import com.market.model.Product;
import com.alibaba.fastjson2.JSON;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

@WebServlet("/product/list")
public class ProductListServlet extends HttpServlet {
    private ProductDao productDao = new ProductDaoImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        try {
            List<Product> products = productDao.findAllActive();
            
            // 设置响应类型为JSON
            resp.setContentType("application/json;charset=utf-8");
            // 将商品列表转换为JSON并写入响应
            String jsonString = JSON.toJSONString(products);
            resp.getWriter().write(jsonString);
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\": \"加载商品列表失败\"}");
        }
    }
} 