package com.market.servlet.manufacturer;

import java.io.IOException;
import java.util.Date;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.alibaba.fastjson2.JSON;
import com.market.dao.ManufacturerDao;
import com.market.dao.impl.ManufacturerDaoImpl;
import com.market.model.Manufacturer;
import com.market.model.User;

@WebServlet("/api/manufacturer/*")
public class ManufacturerServlet extends HttpServlet {
    private ManufacturerDao manufacturerDao = new ManufacturerDaoImpl();
    
    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=utf-8");
        
        String pathInfo = req.getPathInfo();
        
        try {
            if ("/info".equals(pathInfo)) {
                User user = (User) req.getSession().getAttribute("user");
                if (user == null || user.getRoleType() != 2) {
                    resp.getWriter().write("{\"error\": \"未授权访问\"}");
                    return;
                }
                
                Manufacturer manufacturer = manufacturerDao.findByUserId(user.getId());
                if (manufacturer != null) {
                    resp.getWriter().write(JSON.toJSONString(manufacturer));
                } else {
                    resp.getWriter().write("{\"error\": \"未找到品牌商信息\"}");
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\": \"获取品牌商信息失败\"}");
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=utf-8");
        
        String pathInfo = req.getPathInfo();
        
        try {
            if ("/update".equals(pathInfo)) {
                User user = (User) req.getSession().getAttribute("user");
                if (user == null || user.getRoleType() != 2) {
                    resp.getWriter().write("{\"error\": \"未授权访问\"}");
                    return;
                }
                
                String field = req.getParameter("field");
                String value = req.getParameter("value");
                
                if (field == null || value == null) {
                    resp.getWriter().write("{\"error\": \"参数不完整\"}");
                    return;
                }
                
                Manufacturer manufacturer = manufacturerDao.findByUserId(user.getId());
                if (manufacturer == null) {
                    resp.getWriter().write("{\"error\": \"未找到品牌商信息\"}");
                    return;
                }
                
                // 更新指定字段
                switch (field) {
                    case "name":
                        manufacturer.setName(value);
                        break;
                    case "address":
                        manufacturer.setAddress(value);
                        break;
                    case "contact":
                        manufacturer.setContact(value);
                        break;
                    case "phone":
                        manufacturer.setPhone(value);
                        break;
                    case "email":
                        manufacturer.setEmail(value);
                        break;
                    case "description":
                        manufacturer.setDescription(value);
                        break;
                    default:
                        resp.getWriter().write("{\"error\": \"无效的字段名\"}");
                        return;
                }
                
                manufacturer.setUpdateTime(new Date());
                
                boolean success = manufacturerDao.update(manufacturer);
                if (success) {
                    resp.getWriter().write("{\"success\": true}");
                } else {
                    resp.getWriter().write("{\"error\": \"更新失败\"}");
                }
            } else {
                resp.getWriter().write("{\"error\": \"无效的请求路径\"}");
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            resp.getWriter().write("{\"error\": \"系统错误\"}");
        }
    }
} 