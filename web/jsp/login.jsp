<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>登录</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <style>
        .nav-bar {
            padding: 10px 20px;
            text-align: center;
            position: relative;
        }
        .back-btn {
            position: absolute;
            left: 20px;
            top: 50%;
            transform: translateY(-50%);
        }
    </style>
</head>
<body>
    <div class="main-container">
        <div class="nav-bar">
            <a href="${pageContext.request.contextPath}/" class="btn back-btn">返回首页</a>
            <h2>用户登录</h2>
        </div>
    </div>
</body>
</html> 