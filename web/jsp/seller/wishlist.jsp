<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>我的心愿单</title>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/wishlist.css">
</head>
<body>
    <div class="wishlist-container">
        <div class="header">
            <h2>我的心愿单</h2>
            <a href="${pageContext.request.contextPath}/jsp/seller/index.jsp" class="back-btn">返回控制台</a>
        </div>
        <div class="product-grid" id="wishlistGrid">
            <!-- 心愿单商品将通过JavaScript动态加载 -->
        </div>
    </div>

    <script>
        // 页面加载完成后获取心愿单商品
        document.addEventListener('DOMContentLoaded', loadWishlistProducts);

        function loadWishlistProducts() {
            var xhr = new XMLHttpRequest();
            var url = '${pageContext.request.contextPath}/api/seller/product/wishlist';
            console.log('Loading wishlist from:', url);
            
            xhr.open('GET', url, true);
            xhr.setRequestHeader('Accept', 'application/json');
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    console.log('Response status:', xhr.status);
                    console.log('Response text:', xhr.responseText);
                    
                    var grid = document.getElementById('wishlistGrid');
                    if (!grid) {
                        console.error('Grid element not found');
                        return;
                    }
                    
                    if (xhr.status === 200) {
                        try {
                            var products = JSON.parse(xhr.responseText);
                            console.log('Parsed products:', products);
                            
                            grid.innerHTML = '';
                            if (!products || products.length === 0) {
                                grid.innerHTML = '<div class="empty-message">暂无心愿单商品</div>';
                                return;
                            }
                            
                            var contextPath = '${pageContext.request.contextPath}';
                            for (var i = 0; i < products.length; i++) {
                                var product = products[i];
                                var card = document.createElement('div');
                                card.className = 'product-card';
                                
                                var imageUrl;
                                if (product.image) {
                                    imageUrl = contextPath + '/' + product.image;
                                } else {
                                    imageUrl = contextPath + '/static/images/default-product.jpg';
                                }
                                
                                card.innerHTML = 
                                    '<div class="product-image-container">' +
                                    '<img src="' + imageUrl + 
                                    '" alt="' + (product.name || '未知商品') + 
                                    '" onerror="this.onerror=null; this.src=\'' + contextPath + '/static/images/default-product.jpg\';">' +
                                    '</div>' +
                                    '<h3>' + (product.name || '未知商品') + '</h3>' +
                                    '<p>' + (product.description || '暂无描述') + '</p>' +
                                    '<p>价格: ¥' + (product.price || '0.00') + '</p>' +
                                    '<button class="remove-btn" onclick="removeFromWishlist(' + product.id + ')">移除</button>';
                                grid.appendChild(card);
                            }
                        } catch (e) {
                            console.error('解析响应失败:', e);
                            grid.innerHTML = '<div class="error-message">加载心愿单失败，请稍后重试</div>';
                        }
                    } else {
                        grid.innerHTML = '<div class="error-message">加载心愿单失败，请稍后重试</div>';
                    }
                }
            };
            
            xhr.onerror = function() {
                console.error('请求发生错误');
                var grid = document.getElementById('wishlistGrid');
                if (grid) {
                    grid.innerHTML = '<div class="error-message">加载心愿单失败，请稍后重试</div>';
                }
            };
            
            xhr.send();
        }

        function removeFromWishlist(productId) {
            var xhr = new XMLHttpRequest();
            xhr.open('POST', '${pageContext.request.contextPath}/api/seller/product/wishlist/remove', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var response = JSON.parse(xhr.responseText);
                            if (response.success) {
                                loadWishlistProducts();
                            } else {
                                alert(response.message || '移除失败');
                            }
                        } catch (e) {
                            console.error('解析响应失败:', e);
                            alert('移除失败');
                        }
                    } else {
                        alert('移除失败');
                    }
                }
            };
            
            xhr.send('productId=' + encodeURIComponent(productId));
        }
    </script>
</body>
</html> 