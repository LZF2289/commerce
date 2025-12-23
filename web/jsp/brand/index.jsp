<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <title>品牌商后台</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/brand/index.css">
</head>
<body>
    <div class="brand-container">
        <div class="header">
            <h2>品牌商控制台</h2>
            <div>
                欢迎，${user.username}
                <a href="${pageContext.request.contextPath}/logout" class="btn" style="padding: 5px 10px; margin-left: 10px;">退出</a>
            </div>
        </div>
        <div class="menu">
            <a href="${pageContext.request.contextPath}/jsp/brand/product.jsp" class="menu-item">商品管理</a>
            <a href="${pageContext.request.contextPath}/jsp/brand/brand.jsp" class="menu-item">品牌管理</a>
            <a href="#" class="menu-item" onclick="alert('订单功能开发中')">订单管理</a>
            <a href="${pageContext.request.contextPath}/jsp/brand/account.jsp" class="menu-item">账户管理</a>
        </div>
        <div class="content">
            <h3>控制台概览</h3>
            <div class="dashboard-stats">
                <div class="stat-card">
                    <div class="stat-label">商品总数</div>
                    <div class="stat-value">2</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">今日订单</div>
                    <div class="stat-value">0</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">活跃品牌</div>
                    <div class="stat-value">1</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">本月收入</div>
                    <div class="stat-value">¥0</div>
                </div>
            </div>
            <p>欢迎使用品牌商管理系统，请从上方菜单选择要进行的操作。</p>
        </div>
    </div>
</body>
</html> 