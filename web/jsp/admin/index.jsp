<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>管理员后台</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <style>
        .admin-container {
            width: 1200px;
            margin: 20px auto;
            padding: 20px;
            background-color: #fff;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding-bottom: 20px;
            border-bottom: 1px solid #eee;
        }
        .menu {
            display: flex;
            gap: 20px;
            margin: 20px 0;
        }
        .menu-item {
            padding: 10px 20px;
            background-color: #f5f7fa;
            border-radius: 4px;
            cursor: pointer;
        }
        .menu-item:hover {
            background-color: #409eff;
            color: white;
        }
    </style>
</head>
<body>
    <div class="admin-container">
        <div class="header">
            <h2>管理员控制台</h2>
            <div>
                欢迎，${user.username} 
                <a href="${pageContext.request.contextPath}/logout" class="btn" style="padding: 5px 10px; margin-left: 10px;">退出</a>
            </div>
        </div>
        <div class="menu">
            <div class="menu-item">用户管理</div>
            <div class="menu-item">商品管理</div>
            <div class="menu-item">订单管理</div>
            <div class="menu-item">系统设置</div>
        </div>
        <div class="content">
            <!-- 内容区域 -->
        </div>
    </div>
</body>
</html> 