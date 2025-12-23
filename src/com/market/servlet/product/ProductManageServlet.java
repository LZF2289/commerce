package com.market.servlet.product;

import com.market.dao.ProductDao;
import com.market.dao.impl.ProductDaoImpl;
import com.market.model.Product;
import com.market.model.User;
import com.alibaba.fastjson2.JSON;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;

@WebServlet("/product/manage/*")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,
    maxFileSize = 1024 * 1024 * 10,
    maxRequestSize = 1024 * 1024 * 15
)
public class ProductManageServlet extends HttpServlet {
    private static final String UPLOAD_DIR = "uploads/products";
    private ProductDao productDao = new ProductDaoImpl();

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        String pathInfo = req.getPathInfo();
        User user = (User) req.getSession().getAttribute("user");
        
        try {
            // 添加一个新的路径处理
            if ("/list".equals(pathInfo)) {
                // 获取当前用户的商品列表
                List<Product> products = productDao.findBySellerId(user.getId());
                resp.setContentType("application/json;charset=utf-8");
                resp.getWriter().write(JSON.toJSONString(products));
                return;
            }

        } catch (Exception e) {
            e.printStackTrace();
            resp.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            Map<String, Object> result = new HashMap<>();
            result.put("success", false);
            result.put("message", "获取商品列表失败：" + e.getMessage());
            resp.getWriter().write(JSON.toJSONString(result));
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        // 设置编码
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        resp.setContentType("application/json;charset=utf-8");

        String pathInfo = req.getPathInfo();
        User user = (User) req.getSession().getAttribute("user");
        Map<String, Object> result = new HashMap<>();

        try {
            // 检查用户是否是品牌商
            if (user == null || user.getRoleType() != 2) {
                result.put("success", false);
                result.put("message", "无权限操作");
                resp.getWriter().write(JSON.toJSONString(result));
                return;
            }

            if ("/add".equals(pathInfo) || "/update".equals(pathInfo)) {
                // 添加调试日志
                System.out.println("接收到的参数：");
                System.out.println("name=" + req.getParameter("name"));
                System.out.println("description=" + req.getParameter("description"));
                
                Product product = new Product();
                String id = req.getParameter("id");
                if (id != null && !id.isEmpty()) {
                    product.setId(Integer.parseInt(id));
                }

                // 设置参数
                product.setName(req.getParameter("name"));
                product.setDescription(req.getParameter("description"));
                product.setPrice(new BigDecimal(req.getParameter("price")));
                product.setStock(Integer.parseInt(req.getParameter("stock")));
                product.setSellerId(user.getId());
                product.setStatus(1);

                // 处理图片上传
                Part imagePart = req.getPart("image");
                if (imagePart != null && imagePart.getSize() > 0) {
                    String fileName = getUniqueFileName(imagePart);
                    String uploadPath = getUploadPath(req);
                    
                    // 确保上传目录存在
                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) {
                        boolean created = uploadDir.mkdirs();
                        if (!created) {
                            throw new IOException("无法创建上传目录：" + uploadPath);
                        }
                    }
                    
                    // 保存图片
                    String filePath = uploadPath + File.separator + fileName;
                    imagePart.write(filePath);
                    product.setImage(UPLOAD_DIR + "/" + fileName);
                }

                boolean success;
                if (product.getId() == null) {
                    success = productDao.add(product);
                } else {
                    // 更新时检查商品所有权
                    Product existingProduct = productDao.findById(product.getId());
                    if (existingProduct == null || !existingProduct.getSellerId().equals(user.getId())) {
                        result.put("success", false);
                        result.put("message", "无权操作此商品");
                        resp.getWriter().write(JSON.toJSONString(result));
                        return;
                    }
                    success = productDao.update(product);
                }

                result.put("success", success);
                result.put("message", success ? "保存成功" : "保存失败");
                
            } else if ("/status".equals(pathInfo)) {
                // 更新商品状态
                Integer id = Integer.parseInt(req.getParameter("id"));
                Integer status = Integer.parseInt(req.getParameter("status"));
                
                // 检查商品是否属于当前用户
                Product product = productDao.findById(id);
                if (product == null || !product.getSellerId().equals(user.getId())) {
                    result.put("success", false);
                    result.put("message", "无权操作此商品");
                    resp.getWriter().write(JSON.toJSONString(result));
                    return;
                }
                
                // 更新状态
                product.setStatus(status);
                boolean success = productDao.update(product);
                result.put("success", success);
                result.put("message", success ? "状态更新成功" : "状态更新失败");
            }
        } catch (Exception e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "操作失败：" + e.getMessage());
        }

        resp.getWriter().write(JSON.toJSONString(result));
    }

    // 生成唯一文件名
    private String getUniqueFileName(Part part) {
        String submittedFileName = part.getSubmittedFileName();
        String extension = "";
        if (submittedFileName != null && submittedFileName.contains(".")) {
            extension = submittedFileName.substring(submittedFileName.lastIndexOf("."));
        }
        return UUID.randomUUID().toString() + extension;
    }

    // 获取上传路径
    private String getUploadPath(HttpServletRequest request) {
        // 获取项目的实际部署路径
        String realPath = request.getServletContext().getRealPath("/");
        return realPath + UPLOAD_DIR;
    }
} 