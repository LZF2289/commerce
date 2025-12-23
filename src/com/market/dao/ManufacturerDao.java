package com.market.dao;

import com.market.model.Manufacturer;

public interface ManufacturerDao {
    Manufacturer findById(Integer id);
    Manufacturer findByUserId(Integer userId);
    boolean update(Manufacturer manufacturer);
    boolean save(Manufacturer manufacturer);
} 