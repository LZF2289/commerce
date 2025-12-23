create table manufacturer
(
    id          int auto_increment comment '主键'
        primary key,
    name        varchar(100)      not null comment '公司名称',
    address     varchar(200)      null comment '公司地址',
    contact     varchar(50)       null comment '联系人',
    phone       varchar(20)       null comment '联系电话',
    email       varchar(100)      null comment '电子邮箱',
    description text              null comment '公司描述',
    create_time datetime          null comment '创建时间',
    update_time datetime          null comment '更新时间',
    status      tinyint default 1 not null comment '状态：0-禁用 1-启用'
)
    comment '品牌商公司表';

create table brand
(
    id              int auto_increment comment '主键'
        primary key,
    manufacturer_id int               not null comment '关联的品牌商ID',
    name            varchar(100)      not null comment '品牌名称',
    logo            varchar(200)      null comment '品牌logo路径',
    description     text              null comment '品牌描述',
    create_time     datetime          null comment '创建时间',
    update_time     datetime          null comment '更新时间',
    status          tinyint default 1 not null comment '状态：0-禁用 1-启用',
    constraint fk_brand_manufacturer
        foreign key (manufacturer_id) references manufacturer (id)
)
    comment '品牌表';

create index idx_brand_manufacturer
    on brand (manufacturer_id);

create index idx_brand_name
    on brand (name);

create definer = root@localhost trigger brand_before_insert
    before insert
    on brand
    for each row
BEGIN
    SET NEW.create_time = NOW();
    SET NEW.update_time = NOW();
END;

create definer = root@localhost trigger brand_before_update
    before update
                      on brand
                      for each row
BEGIN
    SET NEW.update_time = NOW();
END;

create index idx_manufacturer_name
    on manufacturer (name);

create definer = root@localhost trigger manufacturer_before_insert
    before insert
    on manufacturer
    for each row
BEGIN
    SET NEW.create_time = NOW();
    SET NEW.update_time = NOW();
END;

create definer = root@localhost trigger manufacturer_before_update
    before update
                      on manufacturer
                      for each row
BEGIN
    SET NEW.update_time = NOW();
END;

create table sys_user
(
    id              int auto_increment
        primary key,
    username        varchar(50)       not null comment '用户名',
    password        varchar(50)       not null comment '密码',
    role_type       tinyint           not null comment '角色类型：1-管理员 2-品牌商 3-借卖方',
    create_time     datetime          null comment '创建时间',
    update_time     datetime          null comment '更新时间',
    status          tinyint default 1 not null comment '状态：0-禁用 1-启用',
    manufacturer_id int               null comment '品牌商ID(仅role_type=2时有值)',
    constraint username
        unique (username),
    constraint fk_user_manufacturer
        foreign key (manufacturer_id) references manufacturer (id)
)
    comment '用户表';

create table product
(
    id          int auto_increment
        primary key,
    name        varchar(100)      not null comment '商品名称',
    description text              null comment '商品描述',
    image       varchar(200)      null comment '商品图片路径',
    price       decimal(10, 2)    not null comment '商品价格',
    stock       int     default 0 not null comment '库存数量',
    seller_id   int               not null comment '所属品牌商ID',
    create_time datetime          null comment '创建时间',
    update_time datetime          null comment '更新时间',
    status      tinyint default 1 not null comment '状态：0-下架 1-上架',
    constraint product_ibfk_1
        foreign key (seller_id) references sys_user (id)
)
    comment '商品表';

create table orders
(
    id           int auto_increment
        primary key,
    order_no     varchar(50)       not null comment '订单编号',
    buyer_id     int               not null comment '买家ID',
    seller_id    int               not null comment '卖家ID',
    product_id   int               not null comment '商品ID',
    quantity     int               not null comment '购买数量',
    total_amount decimal(10, 2)    not null comment '订单总额',
    create_time  datetime          null comment '创建时间',
    update_time  datetime          null comment '更新时间',
    status       tinyint default 1 not null comment '状态：1-待付款 2-待发货 3-待收货 4-已完成 5-已取消',
    constraint order_no
        unique (order_no),
    constraint orders_ibfk_1
        foreign key (buyer_id) references sys_user (id),
    constraint orders_ibfk_2
        foreign key (seller_id) references sys_user (id),
    constraint orders_ibfk_3
        foreign key (product_id) references product (id)
)
    comment '订单表';

create index buyer_id
    on orders (buyer_id);

create index product_id
    on orders (product_id);

create index seller_id
    on orders (seller_id);

create index seller_id
    on product (seller_id);

create table reseller
(
    id          int auto_increment
        primary key,
    user_id     int          null comment '关联用户ID',
    name        varchar(100) null comment '公司/个人名称',
    address     varchar(200) null comment '地址',
    contact     varchar(50)  null comment '联系人',
    phone       varchar(20)  null comment '联系电话',
    email       varchar(100) null comment '电子邮箱',
    description text         null comment '描述',
    create_time datetime     null comment '创建时间',
    update_time datetime     null comment '更新时间',
    status      tinyint      null comment '状态：0-禁用 1-启用',
    constraint uk_reseller_user_id
        unique (user_id),
    constraint user_id
        unique (user_id),
    constraint fk_reseller_user
        foreign key (user_id) references sys_user (id)
);

create table wallet
(
    id          int auto_increment
        primary key,
    user_id     int                         not null comment '用户ID',
    balance     decimal(10, 2) default 0.00 not null comment '账户余额',
    create_time datetime                    null comment '创建时间',
    update_time datetime                    null comment '更新时间',
    status      tinyint        default 1    not null comment '状态：0-冻结 1-正常',
    constraint user_id
        unique (user_id),
    constraint wallet_ibfk_1
        foreign key (user_id) references sys_user (id)
)
    comment '钱包表';

create table transaction
(
    id          int auto_increment
        primary key,
    wallet_id   int               not null comment '钱包ID',
    order_id    int               null comment '关联订单ID',
    amount      decimal(10, 2)    not null comment '交易金额',
    type        tinyint           not null comment '交易类型：1-充值 2-提现 3-收入 4-支出',
    create_time datetime          null comment '创建时间',
    status      tinyint default 1 not null comment '状态：1-成功 2-失败 3-处理中',
    constraint transaction_ibfk_1
        foreign key (wallet_id) references wallet (id),
    constraint transaction_ibfk_2
        foreign key (order_id) references orders (id)
)
    comment '交易记录表';

create index order_id
    on transaction (order_id);

create index wallet_id
    on transaction (wallet_id);

create table wishlist
(
    id          int auto_increment
        primary key,
    user_id     int                                 not null,
    product_id  int                                 not null,
    create_time timestamp default CURRENT_TIMESTAMP not null,
    constraint unique_user_product
        unique (user_id, product_id),
    constraint wishlist_ibfk_1
        foreign key (user_id) references sys_user (id),
    constraint wishlist_ibfk_2
        foreign key (product_id) references product (id)
);

create index product_id
    on wishlist (product_id);

