<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <title>商品管理</title>
    <meta charset="UTF-8">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/brand/product.css">
</head>
<body>
    <div class="main-container">
        <div class="nav-bar">
            <h2>商品管理</h2>
            <div class="nav-buttons">
                <button class="add-btn" onclick="showAddForm()">添加商品</button>
                <a href="${pageContext.request.contextPath}/jsp/brand/index.jsp" class="back-btn">返回控制台</a>
            </div>
        </div>
        
        <div id="productForm" class="product-form" style="display: none;">
            <h3 id="formTitle">添加商品</h3>
            <form id="productFormElement" enctype="multipart/form-data" onsubmit="return saveProduct(event)">
                <input type="hidden" id="productId" name="id">
                <div class="form-group">
                    <label>商品名称</label>
                    <input type="text" id="productName" name="name" required>
                </div>
                <div class="form-group">
                    <label>商品图片</label>
                    <input type="file" id="productImage" name="image" accept="image/*" onchange="previewImage(event)">
                    <img id="imagePreview" src="" alt="商品图片预览" style="display: none; max-width: 200px; margin-top: 10px;">
                </div>
                <div class="form-group">
                    <label>商品描述</label>
                    <textarea id="productDescription" name="description" required></textarea>
                </div>
                <div class="form-group">
                    <label>价格</label>
                    <input type="number" id="productPrice" name="price" step="0.01" required>
                </div>
                <div class="form-group">
                    <label>库存</label>
                    <input type="number" id="productStock" name="stock" required>
                </div>
                <div class="form-group">
                    <button type="submit" class="btn">保存</button>
                    <button type="button" class="btn" onclick="hideForm()">取消</button>
                </div>
            </form>
        </div>

        <div id="productList" class="product-list">
            <!-- 商品列表将通过AJAX加载 -->
        </div>
    </div>

    <script>
        var contextPath = '${pageContext.request.contextPath}';
        
        // 加载商品列表
        function loadProducts() {
            var xhr = new XMLHttpRequest();
            xhr.open('GET', contextPath + '/product/manage/list', true);
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var products = JSON.parse(xhr.responseText);
                            console.log('获取到商品数据:', products); // 添加调试日志
                            
                            if (!Array.isArray(products)) {
                                console.error('返回的数据不是数组:', products);
                                alert('数据格式错误');
                                return;
                            }
                            
                            var html = '';
                            for (var i = 0; i < products.length; i++) {
                                var product = products[i];
                                html += '<div class="product-item">' +
                                    '<img src="' + (product.image ? contextPath + '/' + product.image : contextPath + '/static/images/default-product.png') + '"' +
                                    ' class="product-image"' +
                                    ' alt="' + product.name + '">' +
                                    '<div class="product-info">' +
                                        '<h3>' + product.name + '</h3>' +
                                        '<p>' + (product.description || '暂无描述') + '</p>' +
                                        '<p>价格: ￥' + product.price + '</p>' +
                                        '<p>库存: ' + product.stock + '</p>' +
                                    '</div>' +
                                    '<div class="product-actions">' +
                                        '<button class="btn" onclick="editProduct(' + product.id + ')">编辑</button>' +
                                        '<button class="btn ' + (product.status == 1 ? 'btn-danger' : 'btn-success') + '"' +
                                        ' onclick="toggleStatus(' + product.id + ', ' + product.status + ')">' +
                                        (product.status == 1 ? '下架' : '上架') +
                                        '</button>' +
                                    '</div>' +
                                '</div>';
                            }
                            
                            document.getElementById('productList').innerHTML = html;
                        } catch (e) {
                            console.error('解析商品数据失败:', e);
                            alert('加载商品列表失败，请稍后重试');
                        }
                    } else {
                        console.error('请求失败:', xhr.status, xhr.statusText);
                        console.error('响应内容:', xhr.responseText);
                        alert('加载商品列表失败，请稍后重试');
                    }
                }
            };
            
            xhr.onerror = function() {
                console.error('网络请求失败');
                alert('网络错误，请检查网络连接');
            };
            
            try {
                xhr.send();
            } catch (e) {
                console.error('发送请求失败:', e);
                alert('发送请求失败，请稍后重试');
            }
        }

        // 切换商品状态
        function toggleStatus(id, currentStatus) {
            if (!id) {
                alert('参数错误');
                return;
            }
            
            var xhr = new XMLHttpRequest();
            xhr.open('POST', contextPath + '/product/manage/status', true);
            xhr.setRequestHeader('Content-Type', 'application/x-www-form-urlencoded');
            
            xhr.onreadystatechange = function() {
                if (xhr.readyState === 4) {
                    if (xhr.status === 200) {
                        try {
                            var result = JSON.parse(xhr.responseText);
                            if (result.success) {
                                loadProducts();
                            } else {
                                alert(result.message || '操作失败');
                            }
                        } catch (e) {
                            console.error('解析响应数据失败:', e);
                            alert('操作失败，请稍后重试');
                        }
                    } else {
                        console.error('请求失败:', xhr.status, xhr.statusText);
                        alert('操作失败，请稍后重试');
                    }
                }
            };
            
            xhr.onerror = function() {
                console.error('网络请求失败');
                alert('网络错误，请检查网络连接');
            };
            
            try {
                var newStatus = currentStatus == 1 ? 0 : 1;
                xhr.send('id=' + id + '&status=' + newStatus);
            } catch (e) {
                console.error('发送请求失败:', e);
                alert('发送请求失败，请稍后重试');
            }
        }

        // 页面加载完成后执行
        document.addEventListener('DOMContentLoaded', function() {
            console.log('页面加载完成，准备加载商品列表...');
            loadProducts();
        });

        // 显示添加表单
        function showAddForm() {
            document.getElementById('formTitle').textContent = '添加商品';
            document.getElementById('productFormElement').reset();
            document.getElementById('productId').value = '';
            document.getElementById('productForm').style.display = 'block';
        }

        // 隐藏表单
        function hideForm() {
            document.getElementById('productForm').style.display = 'none';
        }

        // 编辑商品
        function editProduct(id) {
            if (!id) {
                alert('参数错误');
                return;
            }
            fetch(`${pageContext.request.contextPath}/product/manage/detail?id=${id}`)
                .then(response => response.json())
                .then(product => {
                    document.getElementById('formTitle').textContent = '编辑商品';
                    document.getElementById('productId').value = product.id;
                    document.getElementById('productName').value = product.name;
                    document.getElementById('productDescription').value = product.description || '';
                    document.getElementById('productPrice').value = product.price;
                    document.getElementById('productStock').value = product.stock;
                    
                    // 显示现有图片
                    const preview = document.getElementById('imagePreview');
                    if (product.image) {
                        preview.src = '${pageContext.request.contextPath}/' + product.image;
                        preview.style.display = 'block';
                    } else {
                        preview.style.display = 'none';
                    }
                    
                    document.getElementById('productForm').style.display = 'block';
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('获取商品信息失败，请稍后重试');
                });
        }

        // 保存商品
        function saveProduct(event) {
            event.preventDefault();
            const formData = new FormData(event.target);
            const productId = formData.get('id');
            const url = productId ? 
                '${pageContext.request.contextPath}/product/manage/update' : 
                '${pageContext.request.contextPath}/product/manage/add';

            // 添加表单验证
            if (!formData.get('name').trim()) {
                alert('请输入商品名称');
                return false;
            }

            fetch(url, {
                method: 'POST',
                body: formData
            })
            .then(response => {
                if (!response.ok) {
                    throw new Error('Network response was not ok');
                }
                return response.json();
            })
            .then(result => {
                if (result.success) {
                    alert(result.message || '保存成功');
                    hideForm();
                    loadProducts();
                } else {
                    alert(result.message || '保存失败');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('系统错误，请稍后重试');
            });

            return false;
        }

        // 添加图片预览功能
        function previewImage(event) {
            const file = event.target.files[0];
            const preview = document.getElementById('imagePreview');
            
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    preview.src = e.target.result;
                    preview.style.display = 'block';
                };
                reader.readAsDataURL(file);
            } else {
                preview.style.display = 'none';
            }
        }
    </script>
</body>
</html> 