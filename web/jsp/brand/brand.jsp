<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>品牌管理</title>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/common.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/static/css/brand/brand.css">
</head>
<body>
    <div class="form-overlay" id="formOverlay"></div>
    <div class="container">
        <div class="header">
            <h2>品牌管理</h2>
            <a href="${pageContext.request.contextPath}/jsp/brand/index.jsp" class="back-btn">返回控制台</a>
        </div>
        <button onclick="showAddForm()" class="add-btn">新增品牌</button>
        
        <div id="brandList" class="brand-list">
            <!-- 品牌列表将通过AJAX加载 -->
        </div>

        <div id="brandForm" class="brand-form" style="display: none;">
            <h3 id="formTitle">新增品牌</h3>
            <form id="brandFormContent" enctype="multipart/form-data">
                <input type="hidden" id="brandId" name="id">
                <div class="form-group">
                    <label>品牌名称</label>
                    <input type="text" id="brandName" name="name" required>
                </div>
                <div class="form-group">
                    <label>品牌描述</label>
                    <textarea id="brandDescription" name="description"></textarea>
                </div>
                <div class="form-group">
                    <label>品牌Logo</label>
                    <input type="file" id="brandLogo" name="logo" accept="image/*" onchange="previewImage(this)">
                    <img id="previewLogo" style="display: none; max-width: 200px; margin-top: 10px;">
                </div>
                <div class="form-group">
                    <button type="submit" class="btn">保存</button>
                    <button type="button" class="btn" onclick="hideForm()">取消</button>
                </div>
            </form>
        </div>
    </div>

    <script>
        // 加载品牌列表
        function loadBrands() {
            const contextPath = '${pageContext.request.contextPath}';
            fetch(contextPath + '/brand/manage/list')
                .then(response => response.json())
                .then(brands => {
                    const brandList = document.getElementById('brandList');
                    brandList.innerHTML = brands.map(brand => {
                        // 确保 brand.id 存在且为数字
                        const brandId = parseInt(brand.id);
                        if (isNaN(brandId)) {
                            console.error('Invalid brand id:', brand);
                            return '';
                        }
                        
                        return '<div class="brand-item">' +
                            '<div class="brand-header">' +
                                '<h3>' + brand.name + '</h3>' +
                                '<div class="brand-actions">' +
                                    '<button class="btn" onclick="editBrand(' + brandId + ')">编辑</button>' +
                                    '<button class="btn ' + (brand.status == 1 ? 'btn-danger' : 'btn-success') + '"' +
                                            ' onclick="toggleStatus(' + brandId + ', ' + brand.status + ')">' +
                                        (brand.status == 1 ? '禁用' : '启用') +
                                    '</button>' +
                                '</div>' +
                            '</div>' +
                            '<div class="brand-content">' +
                                (brand.logo ? 
                                    '<img src="' + contextPath + '/' + brand.logo + '" class="brand-logo" alt="' + brand.name + '">' 
                                    : '') +
                                '<p>' + (brand.description || '暂无描述') + '</p>' +
                            '</div>' +
                        '</div>';
                    }).join('');
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('加载品牌列表失败，请稍后重试');
                });
        }

        // 显示新增表单
        function showAddForm() {
            document.getElementById('formTitle').textContent = '新增品牌';
            document.getElementById('brandFormContent').reset();
            document.getElementById('brandId').value = '';
            document.getElementById('previewLogo').style.display = 'none';
            document.getElementById('brandForm').style.display = 'block';
            document.getElementById('formOverlay').style.display = 'block';
        }

        // 隐藏表单
        function hideForm() {
            document.getElementById('brandForm').style.display = 'none';
            document.getElementById('formOverlay').style.display = 'none';
        }

        // 编辑品牌
        function editBrand(id) {
            const contextPath = '${pageContext.request.contextPath}';
            if (!id) {
                alert('参数错误');
                return;
            }
            
            // 获取品牌详情
            fetch(contextPath + '/brand/manage/detail?id=' + id)
                .then(response => {
                    if (!response.ok) {
                        throw new Error('Network response was not ok');
                    }
                    return response.json();
                })
                .then(result => {
                    if (result.success) {
                        const brand = result.data;
                        // 填充表单
                        document.getElementById('formTitle').textContent = '编辑品牌';
                        document.getElementById('brandId').value = brand.id;
                        document.getElementById('brandName').value = brand.name;
                        document.getElementById('brandDescription').value = brand.description || '';
                        
                        // 如果有logo，显示预览
                        const previewLogo = document.getElementById('previewLogo');
                        if (brand.logo) {
                            previewLogo.src = contextPath + '/' + brand.logo;
                            previewLogo.style.display = 'block';
                        } else {
                            previewLogo.style.display = 'none';
                        }
                        
                        // 显示表单
                        document.getElementById('brandForm').style.display = 'block';
                        document.getElementById('formOverlay').style.display = 'block';
                    } else {
                        alert(result.message || '获取品牌信息失败');
                    }
                })
                .catch(error => {
                    console.error('Error:', error);
                    alert('系统错误，请稍后重试');
                });
        }

        // 切换品牌状态
        function toggleStatus(id, currentStatus) {
            if (id === undefined || currentStatus === undefined) {
                alert('参数错误');
                return;
            }
            
            const newStatus = currentStatus == 1 ? 0 : 1;
            const formData = new URLSearchParams();
            formData.append('id', id);
            formData.append('status', newStatus);
            
            fetch('${pageContext.request.contextPath}/brand/manage/status', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded'
                },
                body: formData.toString()
            })
            .then(response => response.json())
            .then(result => {
                if (result.success) {
                    loadBrands();
                } else {
                    alert(result.message || '操作失败');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('系统错误，请稍后重试');
            });
        }

        // Logo预览
        document.getElementById('brandLogo').onchange = function(e) {
            const file = e.target.files[0];
            if (file) {
                const reader = new FileReader();
                reader.onload = function(e) {
                    const previewLogo = document.getElementById('previewLogo');
                    previewLogo.src = e.target.result;
                    previewLogo.style.display = 'block';
                };
                reader.readAsDataURL(file);
            }
        };

        // 表单提交
        document.getElementById('brandFormContent').onsubmit = function(e) {
            e.preventDefault();
            const formData = new FormData(this);
            
            fetch('${pageContext.request.contextPath}/brand/manage/save', {
                method: 'POST',
                body: formData
            })
            .then(response => response.json())
            .then(result => {
                if (result.success) {
                    hideForm();
                    loadBrands();
                } else {
                    alert(result.message || '保存失败');
                }
            })
            .catch(error => {
                console.error('Error:', error);
                alert('系统错误，请稍后重试');
            });
            
            return false;
        };

        // 点击遮罩关闭表单
        document.getElementById('formOverlay').onclick = hideForm;

        // 页面加载时获取品牌列表
        document.addEventListener('DOMContentLoaded', loadBrands);
    </script>
</body>
</html> 