<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>商品浏览</title>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/products.css">
</head>
<body>
    <div class="products-container">
        <div class="header">
            <h2>商品浏览</h2>
            <button class="back-btn" onclick="location.href='${pageContext.request.contextPath}/jsp/seller/index.jsp'">返回控制台</button>
        </div>
        <div class="product-grid" id="productGrid">
            <!-- 商品列表将通过JavaScript动态加载 -->
        </div>
    </div>

    <script>
        // 页面加载完成后执行
        window.onload = function() {
            loadProducts();
        };

        // 加载商品列表
        function loadProducts() {
            var xhr = new XMLHttpRequest();
            xhr.open('GET', '${pageContext.request.contextPath}/api/seller/product/list', true);
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    console.log('Response status:', xhr.status);
                    if (xhr.status === 200) {
                        try {
                            var products = JSON.parse(xhr.responseText);
                            console.log('获取到商品数据:', products); // 添加调试日志
                            displayProducts(products);
                        } catch (e) {
                            console.error('解析商品数据失败:', e);
                            alert('加载商品列表失败');
                        }
                    } else {
                        console.error('请求失败:', xhr.status, xhr.responseText);
                        alert('加载商品列表失败');
                    }
                }
            };
            
            xhr.send();
        }

        // 显示商品列表
        function displayProducts(products) {
            var grid = document.getElementById('productGrid');
            grid.innerHTML = ''; // 清空现有内容
            var contextPath = '${pageContext.request.contextPath}';
            
            for (var i = 0; i < products.length; i++) {
                var product = products[i];
                var card = document.createElement('div');
                card.className = 'product-card';
                
                // 使用与主页相同的图片处理逻辑
                var imageUrl = product.image ? contextPath + '/' + product.image : contextPath + '/static/images/default-product.jpg';
                
                var html = 
                    '<img src="' + imageUrl + '" alt="' + (product.name || '未命名商品') + '" class="product-image" onerror="this.src=\'' + contextPath + '/static/images/default-product.jpg\'">' +
                    '<div class="product-info">' +
                        '<div class="product-name">' + (product.name || '未命名商品') + '</div>' +
                        '<div class="product-description">' + (product.description || '暂无描述') + '</div>' +
                        '<div class="product-price">￥' + (product.price ? product.price.toFixed(2) : '0.00') + '</div>' +
                        '<div class="product-stock">库存: ' + (product.stock || 0) + '</div>' +
                        '<div class="product-actions">' +
                            '<button class="action-btn resell-btn" onclick="resellProduct(' + product.id + ')">借卖</button>' +
                            '<button class="action-btn wishlist-btn" onclick="addToWishlist(' + product.id + ')">加入心愿单</button>' +
                        '</div>' +
                    '</div>';
                
                card.innerHTML = html;
                grid.appendChild(card);
            }
        }

        // 借卖商品
        function resellProduct(productId) {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', '${pageContext.request.contextPath}/api/seller/product/resell', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var response = JSON.parse(xhr.responseText);
                            if (response.success) {
                                alert('添加借卖成功');
                            } else {
                                alert(response.message || '添加借卖失败');
                            }
                        } catch (e) {
                            console.error('解析响应失败:', e);
                            alert('添加借卖失败');
                        }
                    }
                }
            };
            
            xhr.send('productId=' + encodeURIComponent(productId));
        }

        // 添加到心愿单
        function addToWishlist(productId) {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', '${pageContext.request.contextPath}/api/seller/product/wishlist/add', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var response = JSON.parse(xhr.responseText);
                            if (response.success) {
                                alert('添加心愿单成功');
                            } else {
                                alert(response.message || '添加心愿单失败');
                            }
                        } catch (e) {
                            console.error('解析响应失败:', e);
                            alert('添加心愿单失败');
                        }
                    }
                }
            };
            
            xhr.send('productId=' + encodeURIComponent(productId));
        }
    </script>
</body>
</html> 