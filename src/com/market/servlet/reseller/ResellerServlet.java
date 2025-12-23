package com.market.servlet.reseller;

import java.io.IOException;
import java.util.Date;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

import com.alibaba.fastjson2.JSON;
import com.market.dao.ResellerDao;
import com.market.dao.impl.ResellerDaoImpl;
import com.market.model.Reseller;
import com.market.model.User;

@WebServlet("/api/reseller/*")
public class ResellerServlet extends HttpServlet {
    private ResellerDao resellerDao = new ResellerDaoImpl();
    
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
                if (user == null || user.getRoleType() != 3) {
                    resp.getWriter().write("{\"error\": \"未授权访问\"}");
                    return;
                }
                
                Reseller reseller = resellerDao.findByUserId(user.getId());
                if (reseller == null) {
                    // 如果不存在借卖方信息，则自动创建
                    reseller = new Reseller();
                    reseller.setUserId(user.getId());
                    reseller.setName(user.getUsername()); // 初始名称使用用户名
                    reseller.setAddress(""); // 设置空地址
                    reseller.setContact(user.getUsername()); // 初始联系人使用用户名
                    reseller.setPhone(""); // 设置空电话
                    reseller.setEmail(""); // 设置空邮箱
                    reseller.setDescription(""); // 设置空描述
                    reseller.setStatus(1); // 设置状态为启用
                    
                    if (resellerDao.save(reseller)) {
                        reseller = resellerDao.findByUserId(user.getId());
                        resp.getWriter().write(JSON.toJSONString(reseller));
                    } else {
                        resp.getWriter().write("{\"error\": \"创建借卖方信息失败\"}");
                    }
                } else {
                    resp.getWriter().write(JSON.toJSONString(reseller));
                }
            }
        } catch (Exception e) {
            e.printStackTrace();
            resp.getWriter().write("{\"error\": \"获取借卖方信息失败\"}");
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
                if (user == null || user.getRoleType() != 3) {
                    resp.getWriter().write("{\"error\": \"未授权访问\"}");
                    return;
                }
                
                String field = req.getParameter("field");
                String value = req.getParameter("value");
                
                if (field == null || value == null) {
                    resp.getWriter().write("{\"error\": \"参数不完整\"}");
                    return;
                }
                
                Reseller reseller = resellerDao.findByUserId(user.getId());
                if (reseller == null) {
                    resp.getWriter().write("{\"error\": \"未找到借卖方信息\"}");
                    return;
                }
                
                // 更新指定字段
                switch (field) {
                    case "name":
                        reseller.setName(value);
                        break;
                    case "address":
                        reseller.setAddress(value);
                        break;
                    case "contact":
                        reseller.setContact(value);
                        break;
                    case "phone":
                        reseller.setPhone(value);
                        break;
                    case "email":
                        reseller.setEmail(value);
                        break;
                    case "description":
                        reseller.setDescription(value);
                        break;
                    default:
                        resp.getWriter().write("{\"error\": \"无效的字段名\"}");
                        return;
                }
                
                reseller.setUpdateTime(new Date()); // 设置更新时间
                
                boolean success = resellerDao.update(reseller);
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