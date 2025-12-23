package com.market.servlet.user;

import com.market.dao.UserDao;
import com.market.dao.impl.UserDaoImpl;
import com.market.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

@WebServlet("/register")
public class RegisterServlet extends HttpServlet {
    private UserDao userDao = new UserDaoImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // 显示注册页面
        req.getRequestDispatcher("/jsp/user/register.jsp").forward(req, resp);
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        String username = req.getParameter("username");
        String password = req.getParameter("password");
        String confirmPassword = req.getParameter("confirmPassword");
        Integer roleType = Integer.parseInt(req.getParameter("roleType"));

        try {
            // 验证两次密码是否一致
            if (!password.equals(confirmPassword)) {
                req.setAttribute("error", "两次输入的密码不一致");
                req.getRequestDispatcher("/jsp/user/register.jsp").forward(req, resp);
                return;
            }

            // 检查用户名是否已存在
            if (userDao.findByUsername(username) != null) {
                req.setAttribute("error", "用户名已存在");
                req.getRequestDispatcher("/jsp/user/register.jsp").forward(req, resp);
                return;
            }

            // 创建新用户
            User user = new User(username, password, roleType);
            if (userDao.register(user)) {
                // 注册成功，跳转到登录页面
                resp.sendRedirect(req.getContextPath() + "/login");
            } else {
                req.setAttribute("error", "注册失败，请稍后重试");
                req.getRequestDispatcher("/jsp/user/register.jsp").forward(req, resp);
            }
        } catch (Exception e) {
            e.printStackTrace();
            req.setAttribute("error", "系统错误，请稍后重试");
            req.getRequestDispatcher("/jsp/user/register.jsp").forward(req, resp);
        }
    }
} 