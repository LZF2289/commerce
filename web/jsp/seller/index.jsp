<%@ page contentType="text/html;charset=UTF-8" language="java" %>

<!DOCTYPE html>
<html>
<head>
    <title>卖家控制台</title>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/seller/index.css">
</head>
<body>
    <div class="seller-container">
        <div class="header">
            <h2>借卖方控制台</h2>
            <div>
                欢迎，${user.username}
                <a href="${pageContext.request.contextPath}/logout" class="btn" style="padding: 5px 10px; margin-left: 10px;">退出</a>
            </div>
        </div>
        <div class="menu">
            <div class="menu-item" onclick="location.href='${pageContext.request.contextPath}/jsp/seller/products.jsp'">商品浏览</div>
            <div class="menu-item" onclick="location.href='${pageContext.request.contextPath}/jsp/seller/wishlist.jsp'">我的心愿单</div>
            <div class="menu-item" onclick="alert('订单功能开发中')">我的订单</div>
            <div class="menu-item">我的钱包</div>
            <div class="menu-item" onclick="location.href='${pageContext.request.contextPath}/jsp/reseller/account.jsp'">个人设置</div>
        </div>
        <div class="content">
            <h3>借卖方概览</h3>
            <div class="dashboard-stats">
                <div class="stat-card">
                    <div class="stat-label">在售商品</div>
                    <div class="stat-value">0</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">待发货订单</div>
                    <div class="stat-value">0</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">本月收入</div>
                    <div class="stat-value">¥0</div>
                </div>
                <div class="stat-card">
                    <div class="stat-label">心愿单商品</div>
                    <div class="stat-value">2</div>
                </div>
            </div>
            <p>欢迎使用借卖方管理系统，请从上方菜单选择要进行的操作。</p>
        </div>
    </div>
</body>
</html> 