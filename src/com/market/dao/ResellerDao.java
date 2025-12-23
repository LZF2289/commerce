package com.market.dao;

import com.market.model.Reseller;

public interface ResellerDao {
    Reseller findById(Integer id);
    Reseller findByUserId(Integer userId);
    boolean update(Reseller reseller);
    boolean save(Reseller reseller);
} 