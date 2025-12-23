package com.market.model;

public class User {
    private Integer id;
    private String username;
    private String password;
    private Integer roleType;  // 1:admin 2:品牌商 3:借卖方
    private Integer manufacturerId; // 品牌商ID(仅roleType=2时有值)
    private String createTime;
    private String updateTime;
    private Integer status;    // 0:禁用 1:启用

    // 构造函数
    public User() {}

    public User(String username, String password, Integer roleType) {
        this.username = username;
        this.password = password;
        this.roleType = roleType;
        this.status = 1; // 默认启用
    }

    // Getter和Setter方法
    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public String getPassword() {
        return password;
    }

    public void setPassword(String password) {
        this.password = password;
    }

    public Integer getRoleType() {
        return roleType;
    }

    public void setRoleType(Integer roleType) {
        this.roleType = roleType;
    }

    public String getCreateTime() {
        return createTime;
    }

    public void setCreateTime(String createTime) {
        this.createTime = createTime;
    }

    public String getUpdateTime() {
        return updateTime;
    }

    public void setUpdateTime(String updateTime) {
        this.updateTime = updateTime;
    }

    public Integer getStatus() {
        return status;
    }

    public void setStatus(Integer status) {
        this.status = status;
    }

    public Integer getManufacturerId() {
        return manufacturerId;
    }

    public void setManufacturerId(Integer manufacturerId) {
        this.manufacturerId = manufacturerId;
    }
} 