package com.market.servlet.brand;

import com.market.dao.BrandDao;
import com.market.dao.ManufacturerDao;
import com.market.dao.impl.BrandDaoImpl;
import com.market.dao.impl.ManufacturerDaoImpl;
import com.market.model.Brand;
import com.market.model.User;
import com.market.model.Manufacturer;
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
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.sql.SQLException;

@WebServlet("/brand/manage/*")
@MultipartConfig(
    maxFileSize = 1024 * 1024 * 5,      // 5MB
    maxRequestSize = 1024 * 1024 * 10    // 10MB
)
public class BrandManageServlet extends HttpServlet {
    private BrandDao brandDao = new BrandDaoImpl();
    private ManufacturerDao manufacturerDao = new ManufacturerDaoImpl();
    private static final String UPLOAD_DIR = "static/uploads/brand/logo";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        resp.setCharacterEncoding("UTF-8");
        String pathInfo = req.getPathInfo();
        User user = (User) req.getSession().getAttribute("user");
        resp.setContentType("application/json;charset=utf-8");
        Map<String, Object> result = new HashMap<>();

        try {
            if ("/list".equals(pathInfo)) {
                // 检查品牌商记录是否存在
                Manufacturer manufacturer = manufacturerDao.findByUserId(user.getId());
                if (manufacturer == null) {
                    // 如果不存在，创建一个新的品牌商记录
                    manufacturer = new Manufacturer();
                    manufacturer.setId(user.getId());
                    manufacturer.setName(user.getUsername() + "的公司"); // 临时名称
                    manufacturerDao.save(manufacturer);
                }
                // 设置用户的manufacturerId
                user.setManufacturerId(manufacturer.getId());
                req.getSession().setAttribute("user", user);

                // 获取品牌列表
                List<Brand> brands = brandDao.findByManufacturerId(user.getManufacturerId());
                resp.getWriter().write(JSON.toJSONString(brands));
            } else if ("/detail".equals(pathInfo)) {
                // 获取品牌详情
                String idStr = req.getParameter("id");
                if (idStr == null || idStr.trim().isEmpty()) {
                    result.put("success", false);
                    result.put("message", "参数错误");
                    resp.getWriter().write(JSON.toJSONString(result));
                    return;
                }

                try {
                    int id = Integer.parseInt(idStr.trim());
                    Brand brand = brandDao.findById(id);
                    
                    // 验证品牌所属权
                    if (brand == null) {
                        result.put("success", false);
                        result.put("message", "品牌不存在");
                        resp.getWriter().write(JSON.toJSONString(result));
                        return;
                    }
                    
                    if (!brand.getManufacturerId().equals(user.getManufacturerId())) {
                        result.put("success", false);
                        result.put("message", "无权访问此品牌");
                        resp.getWriter().write(JSON.toJSONString(result));
                        return;
                    }
                    
                    result.put("success", true);
                    result.put("data", brand);
                    resp.getWriter().write(JSON.toJSONString(result));
                    
                } catch (NumberFormatException e) {
                    result.put("success", false);
                    result.put("message", "参数格式错误");
                    resp.getWriter().write(JSON.toJSONString(result));
                }
            } else {
                result.put("success", false);
                result.put("message", "无效的请求路径");
                resp.getWriter().write(JSON.toJSONString(result));
            }
        } catch (SQLException e) {
            e.printStackTrace();
            result.put("success", false);
            result.put("message", "系统错误，请稍后重试");
            resp.getWriter().write(JSON.toJSONString(result));
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        req.setCharacterEncoding("UTF-8");
        String pathInfo = req.getPathInfo();
        User user = (User) req.getSession().getAttribute("user");
        Map<String, Object> result = new HashMap<>();
        resp.setContentType("application/json;charset=utf-8");

        try {
            if ("/save".equals(pathInfo)) {
                // 保存品牌信息
                Brand brand = new Brand();
                String id = req.getParameter("id");
                if (id != null && !id.trim().isEmpty()) {
                    brand.setId(Integer.parseInt(id));
                }
                brand.setName(req.getParameter("name"));
                brand.setDescription(req.getParameter("description"));
                brand.setManufacturerId(user.getManufacturerId());
                
                // 处理logo文件上传
                Part logoPart = req.getPart("logo");
                if (logoPart != null && logoPart.getSize() > 0) {
                    String fileName = getUniqueFileName(logoPart);
                    String uploadPath = getUploadPath(req);
                    
                    // 确保目录存在
                    File uploadDir = new File(uploadPath);
                    if (!uploadDir.exists()) {
                        uploadDir.mkdirs();
                    }
                    
                    // 保存文件
                    String filePath = uploadPath + File.separator + fileName;
                    logoPart.write(filePath);
                    
                    // 设置logo路径
                    brand.setLogo(UPLOAD_DIR + "/" + fileName);
                }
                
                boolean success;
                if (brand.getId() == null) {
                    success = brandDao.save(brand);
                } else {
                    // 如果是更新且没有上传新logo，保留原有logo
                    if (logoPart == null || logoPart.getSize() == 0) {
                        Brand oldBrand = brandDao.findById(brand.getId());
                        brand.setLogo(oldBrand.getLogo());
                    }
                    success = brandDao.update(brand);
                }

                result.put("success", success);
                result.put("message", success ? "保存成功" : "保存失败");
            } else if ("/status".equals(pathInfo)) {
                // 更新品牌状态
                String idStr = req.getParameter("id");
                String statusStr = req.getParameter("status");
                
                // 参数验证
                if (idStr == null || idStr.trim().isEmpty() || 
                    statusStr == null || statusStr.trim().isEmpty()) {
                    result.put("success", false);
                    result.put("message", "参数错误");
                    resp.getWriter().write(JSON.toJSONString(result));
                    return;
                }
                
                try {
                    Integer id = Integer.parseInt(idStr.trim());
                    Integer status = Integer.parseInt(statusStr.trim());
                    
                    // 检查品牌是否属于当前用户
                    Brand brand = brandDao.findById(id);
                    if (brand == null || !brand.getManufacturerId().equals(user.getManufacturerId())) {
                        result.put("success", false);
                        result.put("message", "无权操作此品牌");
                        resp.getWriter().write(JSON.toJSONString(result));
                        return;
                    }
                    
                    boolean success = brandDao.updateStatus(id, status);
                    result.put("success", success);
                    result.put("message", success ? "状态更新成功" : "状态更新失败");
                } catch (NumberFormatException e) {
                    result.put("success", false);
                    result.put("message", "参数格式错误");
                }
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
        return request.getServletContext().getRealPath("") + UPLOAD_DIR;
    }
} 