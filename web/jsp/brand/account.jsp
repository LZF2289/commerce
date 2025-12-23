<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>账户管理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/brand/account.css">
</head>
<body>
    <div class="account-container">
        <div class="nav-bar">
            <h2>账户管理</h2>
            <a href="${pageContext.request.contextPath}/jsp/brand/index.jsp" class="btn" style="width: auto; padding: 5px 15px;">返回首页</a>
        </div>
        
        <div class="account-info">
            <h3>公司信息</h3>
            <div class="info-group">
                <span class="info-label">公司名称：</span>
                <span class="info-value" id="companyName"></span>
                <button class="btn" style="width: auto; padding: 5px 15px;" onclick="editCompanyName()">编辑</button>
            </div>
            <div class="info-group">
                <span class="info-label">联系电话：</span>
                <span class="info-value" id="phone"></span>
                <button class="btn" style="width: auto; padding: 5px 15px;" onclick="editPhone()">编辑</button>
            </div>
            <div class="info-group">
                <span class="info-label">电子邮箱：</span>
                <span class="info-value" id="email"></span>
                <button class="btn" style="width: auto; padding: 5px 15px;" onclick="editEmail()">编辑</button>
            </div>
            <div class="info-group">
                <span class="info-label">公司地址：</span>
                <span class="info-value" id="address"></span>
                <button class="btn" style="width: auto; padding: 5px 15px;" onclick="editAddress()">编辑</button>
            </div>
        </div>
    </div>

    <script>
        // 页面加载完成后执行
        document.addEventListener('DOMContentLoaded', function() {
            loadManufacturerInfo();
            loadWalletInfo();
        });

        // 加载品牌商信息
        function loadManufacturerInfo() {
            var xhr = new XMLHttpRequest();
            xhr.open('GET', '${pageContext.request.contextPath}/api/manufacturer/info', true);
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var info = JSON.parse(xhr.responseText);
                            document.getElementById('companyName').textContent = info.name || '未设置';
                            document.getElementById('phone').textContent = info.phone || '未设置';
                            document.getElementById('email').textContent = info.email || '未设置';
                            document.getElementById('address').textContent = info.address || '未设置';
                        } catch (e) {
                            console.error('解析品牌商信息失败:', e);
                        }
                    }
                }
            };
            
            try {
                xhr.send();
            } catch (e) {
                console.error('请求品牌商信息失败:', e);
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

        // 编辑公司信息
        function editCompanyName() {
            var newName = prompt('请输入新的公司名称：', document.getElementById('companyName').textContent);
            if (newName) {
                updateManufacturerInfo('name', newName);
            }
        }

        // 编辑联系电话
        function editPhone() {
            var newPhone = prompt('请输入新的联系电话：', document.getElementById('phone').textContent);
            if (newPhone) {
                updateManufacturerInfo('phone', newPhone);
            }
        }

        // 编辑电子邮箱
        function editEmail() {
            var newEmail = prompt('请输入新的电子邮箱：', document.getElementById('email').textContent);
            if (newEmail) {
                updateManufacturerInfo('email', newEmail);
            }
        }

        // 编辑公司地址
        function editAddress() {
            var newAddress = prompt('请输入新的公司地址：', document.getElementById('address').textContent);
            if (newAddress) {
                updateManufacturerInfo('address', newAddress);
            }
        }

        // 更新品牌商信息
        function updateManufacturerInfo(field, value) {
            if (!value.trim()) {
                alert('输入不能为空');
                return;
            }

            var xhr = new XMLHttpRequest();
            xhr.open('POST', '${pageContext.request.contextPath}/api/manufacturer/update', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var response = JSON.parse(xhr.responseText);
                            if (response.success) {
                                loadManufacturerInfo();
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

        // 显示提现对话框
        function showWithdrawDialog() {
            var amount = prompt('请输入提现金额：');
            if (amount && !isNaN(amount) && parseFloat(amount) > 0) {
                requestWithdraw(parseFloat(amount));
            } else if (amount !== null) {
                alert('请输入有效的金额');
            }
        }

        // 请求提现
        function requestWithdraw(amount) {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', '${pageContext.request.contextPath}/wallet/withdraw', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var response = JSON.parse(xhr.responseText);
                            if (response.success) {
                                alert('提现申请已提交');
                                loadWalletInfo();
                            } else {
                                alert(response.message || '提现申请失败');
                            }
                        } catch (e) {
                            console.error('解析响应失败:', e);
                            alert('提现申请失败');
                        }
                    } else {
                        alert('提现申请失败');
                    }
                }
            };
            
            try {
                xhr.send('amount=' + amount);
            } catch (e) {
                console.error('发送提现请求失败:', e);
                alert('提现申请失败');
            }
        }

        // 显示交易记录
        function showTransactionHistory() {
            window.location.href = '${pageContext.request.contextPath}/jsp/brand/transaction.jsp';
        }
    </script>
</body>
</html> 