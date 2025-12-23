<%--
  Created by IntelliJ IDEA.
  User: 22897
  Date: 2025/1/8
  Time: 15:51
  To change this template use File | Settings | File Templates.
--%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ page import="com.market.model.User" %>
<!DOCTYPE html>
<html>
<head>
    <title>商城首页</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <style>
        .main-container {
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
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 1px solid #eee;
        }
        .product-grid {
            display: grid;
            grid-template-columns: repeat(4, 1fr);
            gap: 20px;
            margin-top: 20px;
        }
        .product-card {
            border: 1px solid #eee;
            border-radius: 4px;
            padding: 15px;
            text-align: center;
        }
        .product-card img {
            width: 100%;
            height: 200px;
            object-fit: cover;
            margin-bottom: 10px;
        }
        .product-card h3 {
            margin: 10px 0;
            color: #333;
        }
        .product-card .price {
            color: #f56c6c;
            font-size: 18px;
            font-weight: bold;
            margin: 10px 0;
        }
        .product-card .btn {
            width: auto;
            padding: 8px 15px;
        }
        .dialog-overlay {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background-color: rgba(0, 0, 0, 0.5);
            z-index: 1000;
        }
        
        .dialog {
            position: fixed;
            top: 50%;
            left: 50%;
            transform: translate(-50%, -50%);
            background-color: white;
            padding: 20px;
            border-radius: 8px;
            min-width: 300px;
        }
        
        .dialog h3 {
            margin-top: 0;
        }
        
        .dialog .form-group {
            margin: 15px 0;
        }
        
        .dialog .buttons {
            display: flex;
            justify-content: flex-end;
            gap: 10px;
            margin-top: 20px;
        }
        .user-actions {
            position: absolute;
            top: 20px;
            right: 20px;
            display: flex;
            gap: 10px;
        }
        .console-btn {
            padding: 8px 15px;
            background-color: #409eff;
            color: white;
            border: none;
            border-radius: 4px;
            cursor: pointer;
        }
        .console-btn:hover {
            background-color: #66b1ff;
        }
        .logout-btn {
            padding: 8px 15px;
            background-color: #f56c6c;
            color: white;
            text-decoration: none;
            border-radius: 4px;
        }
        .logout-btn:hover {
            background-color: #f78989;
        }
    </style>
</head>
<body>
    <div class="main-container">
        <div class="header">
            <h2>商品列表</h2>
            <div class="nav-buttons">
                <% if(session.getAttribute("user") != null) { %>
                    <% User user = (User)session.getAttribute("user"); %>
                    <% if(user.getRoleType() == 2) { %>
                        <a href="${pageContext.request.contextPath}/jsp/brand/index.jsp" class="btn">品牌商控制台</a>
                    <% } else if(user.getRoleType() == 3) { %>
                        <a href="${pageContext.request.contextPath}/jsp/seller/index.jsp" class="btn">借卖方控制台</a>
                    <% } %>
                    欢迎，${user.username}
                    <a href="${pageContext.request.contextPath}/logout" class="btn" style="margin-left: 10px;">退出</a>
                <% } else { %>
                    <a href="${pageContext.request.contextPath}/jsp/login.jsp" class="btn">登录</a>
                    <a href="${pageContext.request.contextPath}/jsp/register.jsp" class="btn" style="margin-left: 10px;">注册</a>
                <% } %>
            </div>
        </div>
        <div class="product-grid">
            <!-- 商品列表将通过AJAX动态加载 -->
        </div>
    </div>
    
    <!-- 购买对话框 -->
    <div id="buyDialog" class="dialog-overlay">
        <div class="dialog">
            <h3>确认购买</h3>
            <div class="form-group">
                <label>商品名称：</label>
                <span id="buyProductName"></span>
            </div>
            <div class="form-group">
                <label>单价：</label>
                <span id="buyProductPrice"></span>
            </div>
            <div class="form-group">
                <label>数量：</label>
                <input type="number" id="buyQuantity" min="1" value="1">
            </div>
            <div class="form-group">
                <label>总价：</label>
                <span id="buyTotalPrice"></span>
            </div>
            <div class="dialog-buttons">
                <button class="btn" onclick="confirmBuy()">确认购买</button>
                <button class="btn btn-secondary" onclick="hideBuyDialog()">取消</button>
            </div>
        </div>
    </div>

    <script>
        var contextPath = '${pageContext.request.contextPath}';
        var currentProduct = null;
        var userRole = <%= session.getAttribute("user") != null ? ((User)session.getAttribute("user")).getRoleType() : 0 %>;
        
        // 加载商品列表
        function loadProducts() {
            var xhr = new XMLHttpRequest();
            xhr.open('GET', contextPath + '/product/list', true);
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var products = JSON.parse(xhr.responseText);
                            var productGrid = document.querySelector('.product-grid');
                            var html = '';
                            
                            for (var i = 0; i < products.length; i++) {
                                var product = products[i];
                                html += '<div class="product-card">' +
                                    '<img src="' + (product.image ? contextPath + '/' + product.image : contextPath + '/static/images/product-default.jpg') + '" alt="' + product.name + '">' +
                                    '<h3>' + product.name + '</h3>' +
                                    '<p>' + (product.description || '暂无描述') + '</p>' +
                                    '<div class="price">￥' + product.price + '</div>';
                                
                                // 只有非品牌商用户才显示购买按钮
                                if (userRole !== 2) {
                                    html += '<button class="btn" onclick="buyProduct(' + product.id + ')">购买</button>';
                                }
                                
                                html += '</div>';
                            }
                            
                            productGrid.innerHTML = html;
                        } catch (e) {
                            console.error('解析商品数据失败:', e);
                        }
                    } else {
                        console.error('请求失败:', xhr.status, xhr.statusText);
                    }
                }
            };
            
            xhr.onerror = function() {
                console.error('网络请求失败');
            };
            
            try {
                xhr.send();
            } catch (e) {
                console.error('发送请求失败:', e);
            }
        }

        // 购买商品
        function buyProduct(productId) {
            <% if(session.getAttribute("user") == null) { %>
                window.location.href = '${pageContext.request.contextPath}/login';
                return;
            <% } %>
            
            // 查找当前商品信息
            fetch('${pageContext.request.contextPath}/product/list')
                .then(response => response.json())
                .then(data => {
                    currentProduct = data.find(p => p.id === productId);
                    if (currentProduct) {
                        showBuyDialog(currentProduct);
                    }
                })
                .catch(error => console.error('Error:', error));
        }
        
        // 显示购买对话框
        function showBuyDialog(product) {
            document.getElementById('buyProductName').textContent = product.name;
            document.getElementById('buyProductPrice').textContent = '￥' + product.price;
            document.getElementById('buyQuantity').value = '1';
            updateTotalPrice();
            document.getElementById('buyDialog').style.display = 'block';
        }
        
        // 隐藏购买对话框
        function hideBuyDialog() {
            document.getElementById('buyDialog').style.display = 'none';
            currentProduct = null;
        }
        
        // 更新总价
        function updateTotalPrice() {
            const quantity = parseInt(document.getElementById('buyQuantity').value);
            const totalPrice = currentProduct.price * quantity;
            document.getElementById('buyTotalPrice').textContent = '￥' + totalPrice.toFixed(2);
        }
        
        // 监听数量变化
        document.getElementById('buyQuantity').addEventListener('input', updateTotalPrice);
        
        // 确认购买
        function confirmBuy() {
            const quantity = parseInt(document.getElementById('buyQuantity').value);
            
            if (quantity <= 0) {
                alert('请输入正确的购买数量');
                return;
            }
            
            if (quantity > currentProduct.stock) {
                alert('购买数量超过库存量');
                return;
            }
            
            // 发送购买请求
            fetch('${pageContext.request.contextPath}/order/create', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: `productId=${currentProduct.id}&quantity=${quantity}`
            })
            .then(response => response.json())
            .then(result => {
                if (result.success) {
                    alert('下单成功！');
                    hideBuyDialog();
                    loadProducts(); // 刷新商品列表
                } else {
                    alert(result.message || '下单失败');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('系统错误，请稍后重试');
            });
        }

        // 页面加载完成后执行
        document.addEventListener('DOMContentLoaded', function() {
            loadProducts();
        });
    </script>
</body>
</html>
