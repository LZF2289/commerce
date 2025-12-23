package com.market.dao;

import com.market.model.Brand;
import java.sql.SQLException;
import java.util.List;

public interface BrandDao {
    // 根据品牌商ID查询品牌列表
    List<Brand> findByManufacturerId(Integer manufacturerId) throws SQLException;
    
    // 根据ID查询品牌
    Brand findById(Integer id) throws SQLException;
    
    // 保存品牌
    boolean save(Brand brand) throws SQLException;
    
    // 更新品牌
    boolean update(Brand brand) throws SQLException;
    
    // 更新品牌状态
    boolean updateStatus(Integer id, Integer status) throws SQLException;
} 