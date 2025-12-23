<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>用户注册</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/user/auth.css">
</head>
<body>
    <div class="container">
        <h2>用户注册</h2>
        <% if(request.getAttribute("error") != null) { %>
            <div class="error">${error}</div>
        <% } %>
        <form action="${pageContext.request.contextPath}/register" method="post">
            <div class="form-group">
                <label>用户名</label>
                <input type="text" name="username" required>
            </div>
            <div class="form-group">
                <label>密码</label>
                <input type="password" name="password" required>
            </div>
            <div class="form-group">
                <label>确认密码</label>
                <input type="password" name="confirmPassword" required>
            </div>
            <div class="form-group">
                <label>角色类型</label>
                <select name="roleType" required>
                    <option value="">请选择角色</option>
                    <option value="2">品牌商</option>
                    <option value="3">借卖方</option>
                </select>
            </div>
            <div class="form-group">
                <button type="submit" class="btn">注册</button>
            </div>
            <div style="text-align: center; margin-top: 15px;">
                已有账号？<a href="${pageContext.request.contextPath}/login">立即登录</a>
            </div>
        </form>
    </div>
</body>
</html> 