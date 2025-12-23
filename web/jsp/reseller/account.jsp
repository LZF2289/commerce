<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>借卖方账户管理</title>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <style>
        .account-container {
            width: 1000px;
            margin: 20px auto;
            padding: 20px;
            background-color: #fff;
            border-radius: 8px;
            box-shadow: 0 2px 10px rgba(0, 0, 0, 0.1);
        }
        .info-section {
            margin: 20px 0;
            padding: 20px;
            border: 1px solid #eee;
            border-radius: 4px;
        }
        .info-group {
            margin: 15px 0;
            display: flex;
            align-items: center;
        }
        .info-label {
            width: 100px;
            color: #666;
        }
        .info-value {
            flex: 1;
            margin: 0 15px;
        }
        .edit-btn {
            padding: 5px 15px;
            background-color: #409eff;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .edit-btn:hover {
            background-color: #66b1ff;
        }
        .header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        .back-btn {
            padding: 8px 15px;
            background-color: #409eff;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .back-btn:hover {
            background-color: #66b1ff;
        }
    </style>
</head>
<body>
    <div class="account-container">
        <div class="header">
            <h2>账户管理</h2>
            <button class="back-btn" onclick="location.href='${pageContext.request.contextPath}/jsp/seller/index.jsp'">返回控制台</button>
        </div>
        <div class="info-section">
            <h3>基本信息</h3>
            <div class="info-group">
                <span class="info-label">公司/个人名称：</span>
                <span class="info-value" id="companyName"></span>
                <button class="edit-btn" onclick="editCompanyName()">编辑</button>
            </div>
            <div class="info-group">
                <span class="info-label">联系电话：</span>
                <span class="info-value" id="phone"></span>
                <button class="edit-btn" onclick="editPhone()">编辑</button>
            </div>
            <div class="info-group">
                <span class="info-label">电子邮箱：</span>
                <span class="info-value" id="email"></span>
                <button class="edit-btn" onclick="editEmail()">编辑</button>
            </div>
            <div class="info-group">
                <span class="info-label">联系地址：</span>
                <span class="info-value" id="address"></span>
                <button class="edit-btn" onclick="editAddress()">编辑</button>
            </div>
        </div>
        
        <div class="info-section">
            <h3>钱包信息</h3>
            <div class="info-group">
                <span class="info-label">账户余额：</span>
                <span class="info-value" id="walletBalance">￥0.00</span>
            </div>
        </div>
    </div>

    <script>
        // 页面加载完成后执行
        document.addEventListener('DOMContentLoaded', function() {
            loadResellerInfo();
            loadWalletInfo();
        });

        // 加载借卖方信息
        function loadResellerInfo() {
            var xhr = new XMLHttpRequest();
            xhr.open('GET', '${pageContext.request.contextPath}/api/reseller/info', true);
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var info = JSON.parse(xhr.responseText);
                            document.getElementById('companyName').textContent = info.name || '';
                            document.getElementById('phone').textContent = info.phone || '';
                            document.getElementById('email').textContent = info.email || '';
                            document.getElementById('address').textContent = info.address || '';
                        } catch (e) {
                            console.error('解析借卖方信息失败:', e);
                        }
                    }
                }
            };
            
            try {
                xhr.send();
            } catch (e) {
                console.error('请求借卖方信息失败:', e);
            }
        }

        // 加载钱包信息
        function loadWalletInfo() {
            var xhr = new XMLHttpRequest();
            xhr.open('GET', '${pageContext.request.contextPath}/api/wallet/info', true);
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var wallet = JSON.parse(xhr.responseText);
                            document.getElementById('walletBalance').textContent = 
                                '￥' + (wallet.balance || '0.00');
                        } catch (e) {
                            console.error('解析钱包信息失败:', e);
                        }
                    }
                }
            };
            
            try {
                xhr.send();
            } catch (e) {
                console.error('请求钱包信息失败:', e);
            }
        }

        // 编辑公司名称
        function editCompanyName() {
            var newName = prompt('请输入新的公司/个人名称：', document.getElementById('companyName').textContent);
            if (newName) {
                updateResellerInfo('name', newName);
            }
        }

        // 编辑联系电话
        function editPhone() {
            var newPhone = prompt('请输入新的联系电话：', document.getElementById('phone').textContent);
            if (newPhone) {
                updateResellerInfo('phone', newPhone);
            }
        }

        // 编辑电子邮箱
        function editEmail() {
            var newEmail = prompt('请输入新的电子邮箱：', document.getElementById('email').textContent);
            if (newEmail) {
                updateResellerInfo('email', newEmail);
            }
        }

        // 编辑联系地址
        function editAddress() {
            var newAddress = prompt('请输入新的联系地址：', document.getElementById('address').textContent);
            if (newAddress) {
                updateResellerInfo('address', newAddress);
            }
        }

        // 更新借卖方信息
        function updateResellerInfo(field, value) {
            if (!value.trim()) {
                alert('输入不能为空');
                return;
            }

            var xhr = new XMLHttpRequest();
            xhr.open('POST', '${pageContext.request.contextPath}/api/reseller/update', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var response = JSON.parse(xhr.responseText);
                            if (response.success) {
                                loadResellerInfo();
                                alert('更新成功');
                            } else {
                                alert(response.error || '更新失败');
                            }
                        } catch (e) {
                            console.error('解析响应失败:', e);
                            alert('更新失败');
                        }
                    } else {
                        alert('更新失败');
                    }
                }
            };
            
            try {
                xhr.send('field=' + encodeURIComponent(field) + '&value=' + encodeURIComponent(value));
            } catch (e) {
                console.error('发送更新请求失败:', e);
                alert('更新失败');
            }
        }
    </script>
</body>
</html> 