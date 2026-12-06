-- =============================================================================
--  物流管理系統資料庫  logistics_db
--  適用：MySQL 8.0 以上（InnoDB / utf8mb4）
--
--  七大模組 → 16 張資料表
--    ① 用戶資料    user、employee、customer
--    ② 訂單管理    orders、order_item
--    ③ 倉儲管理    warehouse、product、inventory
--    ④ 運輸管理    carrier、shipment
--    ⑤ 逆向物流    return_request、return_item
--    ⑥ 結算與財務  invoice、payment
--    ⑦ 異常與客服  ticket、exception_record
--
--  檔案內容：Part 1 建表 → Part 2 範例資料 → Part 3 常用查詢
-- =============================================================================

CREATE DATABASE IF NOT EXISTS logistics_db
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE logistics_db;

-- 依外鍵相依順序反向刪除，方便重複執行本檔
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS exception_record;
DROP TABLE IF EXISTS ticket;
DROP TABLE IF EXISTS payment;
DROP TABLE IF EXISTS invoice;
DROP TABLE IF EXISTS return_item;
DROP TABLE IF EXISTS return_request;
DROP TABLE IF EXISTS shipment;
DROP TABLE IF EXISTS order_item;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS inventory;
DROP TABLE IF EXISTS product;
DROP TABLE IF EXISTS warehouse;
DROP TABLE IF EXISTS carrier;
DROP TABLE IF EXISTS customer;
DROP TABLE IF EXISTS employee;
DROP TABLE IF EXISTS `user`;
SET FOREIGN_KEY_CHECKS = 1;


-- =============================================================================
-- Part 1  建立資料表
-- =============================================================================

-- -----------------------------------------------------------------------------
-- ① 用戶資料模組
-- -----------------------------------------------------------------------------

-- 登入帳號：員工與顧客共用一張帳密表，避免兩邊各存一份帳號密碼
CREATE TABLE `user` (
    user_id       INT           AUTO_INCREMENT PRIMARY KEY COMMENT '帳號編號（主鍵）',
    UserName      VARCHAR(50)   NOT NULL UNIQUE             COMMENT '登入帳號，例如 EMP001／CUS0001',
    Password      VARCHAR(255)  NOT NULL                    COMMENT '登入密碼（作業示範用明文；正式系統應存雜湊）',
    user_type     ENUM('employee','customer')
                                NOT NULL                    COMMENT '帳號類型：員工／顧客',
    status        ENUM('active','suspended','closed')
                                NOT NULL DEFAULT 'active'   COMMENT '帳號狀態：可登入／停權／關閉',
    last_login_at DATETIME                                  COMMENT '最後登入時間',
    created_at    DATETIME      NOT NULL                    COMMENT '建立時間'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='登入帳號表：UserName + Password，employee 與 customer 共用';

-- 員工：整個系統的操作者。客服接單、倉管揀貨、財務收款、運輸調度都由這張表的人負責
--       登入帳密不在這裡，而是連到 user 表
CREATE TABLE employee (
    employee_id  INT           AUTO_INCREMENT PRIMARY KEY COMMENT '員工編號（主鍵）',
    user_id      INT           NOT NULL UNIQUE             COMMENT '登入帳號（對應 user）',
    emp_name     VARCHAR(50)   NOT NULL                    COMMENT '姓名',
    job_role     ENUM('admin','customer_service','warehouse','finance','transport')
                               NOT NULL                    COMMENT '職務：管理員／客服／倉管／財務／運輸',
    phone        VARCHAR(20)                              COMMENT '聯絡電話',
    email        VARCHAR(100)                             COMMENT '電子郵件',
    hire_date    DATE                                     COMMENT '到職日',
    status       ENUM('active','leave','resigned')
                               NOT NULL DEFAULT 'active'   COMMENT '在職狀態：在職／留停／離職',
    CONSTRAINT fk_employee_user
        FOREIGN KEY (user_id) REFERENCES `user` (user_id)
        ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='員工資料表：系統操作人員主檔（帳密在 user）';

-- 顧客：下單的人。個人戶與企業戶共用一張表；登入帳密同樣連到 user（訪客可為 NULL）
CREATE TABLE customer (
    customer_id   INT           AUTO_INCREMENT PRIMARY KEY COMMENT '顧客編號（主鍵）',
    user_id       INT           UNIQUE                     COMMENT '登入帳號（對應 user）；訪客下單為 NULL',
    customer_name VARCHAR(100)  NOT NULL                   COMMENT '顧客名稱（人名或公司名）',
    customer_type ENUM('individual','company')
                                NOT NULL DEFAULT 'individual' COMMENT '顧客類型：個人／企業',
    phone         VARCHAR(20)                              COMMENT '聯絡電話',
    email         VARCHAR(100)                             COMMENT '電子郵件',
    address       VARCHAR(255)                             COMMENT '預設收貨地址',
    member_level  ENUM('normal','silver','gold')
                                NOT NULL DEFAULT 'normal'  COMMENT '會員等級，用於折扣與權益',
    credit_limit  DECIMAL(12,2) NOT NULL DEFAULT 0         COMMENT '信用額度（企業戶月結用）',
    register_date DATETIME      NOT NULL                   COMMENT '註冊時間',
    CONSTRAINT fk_customer_user
        FOREIGN KEY (user_id) REFERENCES `user` (user_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='顧客資料表：個人與企業客戶主檔（帳密在 user）';

-- -----------------------------------------------------------------------------
-- ③ 倉儲管理模組（warehouse / product 需先建立，後續模組都會引用）
-- -----------------------------------------------------------------------------

-- 倉庫：發貨與存貨的實體據點
CREATE TABLE warehouse (
    warehouse_id   INT           AUTO_INCREMENT PRIMARY KEY COMMENT '倉庫編號（主鍵）',
    warehouse_code VARCHAR(20)   NOT NULL UNIQUE            COMMENT '倉庫代碼，例如 WH-SH-01',
    warehouse_name VARCHAR(100)  NOT NULL                   COMMENT '倉庫名稱',
    address        VARCHAR(255)  NOT NULL                   COMMENT '倉庫地址',
    manager_id     INT                                      COMMENT '倉庫主管（對應 employee）',
    capacity_m3    DECIMAL(10,2)                            COMMENT '倉庫容積（立方公尺）',
    status         ENUM('active','inactive')
                                 NOT NULL DEFAULT 'active'  COMMENT '營運狀態',
    CONSTRAINT fk_warehouse_manager
        FOREIGN KEY (manager_id) REFERENCES employee (employee_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='倉庫資料表：各倉儲據點主檔';

-- 商品：所有訂單、庫存、退貨都會引用這張表的 SKU
CREATE TABLE product (
    product_id     INT           AUTO_INCREMENT PRIMARY KEY COMMENT '商品編號（主鍵）',
    sku            VARCHAR(50)   NOT NULL UNIQUE            COMMENT '商品料號 SKU',
    product_name   VARCHAR(150)  NOT NULL                   COMMENT '商品名稱',
    category       VARCHAR(50)                              COMMENT '商品分類，例如 3C數碼／食品飲料',
    brand          VARCHAR(50)                              COMMENT '品牌',
    unit_price     DECIMAL(10,2) NOT NULL DEFAULT 0         COMMENT '售價（元）',
    cost_price     DECIMAL(10,2) NOT NULL DEFAULT 0         COMMENT '進貨成本（元），算毛利用',
    weight_kg      DECIMAL(8,3)  NOT NULL DEFAULT 0         COMMENT '單品重量（公斤），算運費用',
    shelf_life_days INT                                     COMMENT '保存天數（食品用，非食品為 NULL）',
    status         ENUM('on_sale','off_shelf','discontinued')
                                 NOT NULL DEFAULT 'on_sale' COMMENT '商品狀態：上架／下架／停產'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='商品資料表：SKU 主檔';

-- 庫存：以「商品 × 倉庫」為一列，記錄現有量、已保留量與安全庫存
CREATE TABLE inventory (
    inventory_id   INT           AUTO_INCREMENT PRIMARY KEY COMMENT '庫存編號（主鍵）',
    product_id     INT           NOT NULL                   COMMENT '商品編號（對應 product）',
    warehouse_id   INT           NOT NULL                   COMMENT '所在倉庫（對應 warehouse）',
    location_code  VARCHAR(30)                              COMMENT '儲位代碼，例如 A-01-03',
    quantity       INT           NOT NULL DEFAULT 0         COMMENT '現有庫存量',
    reserved_qty   INT           NOT NULL DEFAULT 0         COMMENT '已被訂單保留、尚未出庫的數量',
    safety_stock   INT           NOT NULL DEFAULT 0         COMMENT '安全庫存，低於此值要補貨',
    updated_at     DATETIME      NOT NULL                   COMMENT '最後異動時間',
    UNIQUE KEY uk_inventory_product_warehouse (product_id, warehouse_id),
    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id) REFERENCES product (product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_inventory_warehouse
        FOREIGN KEY (warehouse_id) REFERENCES warehouse (warehouse_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_inventory_qty     CHECK (quantity >= 0),
    CONSTRAINT ck_inventory_reserve CHECK (reserved_qty >= 0 AND reserved_qty <= quantity)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='庫存資料表：各倉各商品的可售數量';

-- -----------------------------------------------------------------------------
-- ② 訂單管理模組
-- -----------------------------------------------------------------------------

-- 訂單：交易主檔。收件資訊直接快照在訂單上，顧客日後改地址不影響歷史單
CREATE TABLE orders (
    order_id       INT           AUTO_INCREMENT PRIMARY KEY COMMENT '訂單編號（主鍵）',
    order_no       VARCHAR(30)   NOT NULL UNIQUE            COMMENT '訂單單號，例如 SO20261121001',
    customer_id    INT           NOT NULL                   COMMENT '下單顧客（對應 customer）',
    warehouse_id   INT                                      COMMENT '負責出貨的倉庫（對應 warehouse）',
    order_date     DATETIME      NOT NULL                   COMMENT '下單時間',
    status         ENUM('pending','confirmed','picking','shipped','completed','cancelled')
                                 NOT NULL DEFAULT 'pending' COMMENT '訂單狀態：待確認→已確認→揀貨中→已出貨→已完成／已取消',
    payment_status ENUM('unpaid','paid','refunded')
                                 NOT NULL DEFAULT 'unpaid'  COMMENT '付款狀態：未付／已付／已退款',
    total_amount   DECIMAL(12,2) NOT NULL DEFAULT 0         COMMENT '訂單總金額（商品小計＋運費）',
    receiver_name  VARCHAR(50)   NOT NULL                   COMMENT '收件人姓名（下單當下快照）',
    receiver_phone VARCHAR(20)   NOT NULL                   COMMENT '收件人電話',
    receiver_addr  VARCHAR(255)  NOT NULL                   COMMENT '收件地址',
    remark         VARCHAR(255)                             COMMENT '備註',
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_orders_warehouse
        FOREIGN KEY (warehouse_id) REFERENCES warehouse (warehouse_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT ck_orders_amount CHECK (total_amount >= 0),
    KEY idx_orders_customer (customer_id),
    KEY idx_orders_status   (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='訂單主檔：一筆交易一張單';

-- 訂單明細：一張訂單買了哪些商品、幾個、多少錢
CREATE TABLE order_item (
    item_id        INT           AUTO_INCREMENT PRIMARY KEY COMMENT '明細編號（主鍵）',
    order_id       INT           NOT NULL                   COMMENT '所屬訂單（對應 orders）',
    product_id     INT           NOT NULL                   COMMENT '商品編號（對應 product）',
    quantity       INT           NOT NULL                   COMMENT '購買數量',
    unit_price     DECIMAL(10,2) NOT NULL                   COMMENT '成交單價（下單當下價格快照）',
    amount         DECIMAL(12,2) NOT NULL                   COMMENT '小計 = 數量 × 單價',
    CONSTRAINT fk_item_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_item_product
        FOREIGN KEY (product_id) REFERENCES product (product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_item_qty    CHECK (quantity > 0),
    CONSTRAINT ck_item_amount CHECK (amount >= 0),
    KEY idx_item_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='訂單明細表：一張訂單有多筆商品';

-- -----------------------------------------------------------------------------
-- ④ 運輸管理模組
-- -----------------------------------------------------------------------------

-- 承運商：實際送貨的物流公司（順豐、京東…）
CREATE TABLE carrier (
    carrier_id     INT           AUTO_INCREMENT PRIMARY KEY COMMENT '承運商編號（主鍵）',
    carrier_code   VARCHAR(20)   NOT NULL UNIQUE            COMMENT '承運商代碼，例如 SF',
    carrier_name   VARCHAR(100)  NOT NULL                   COMMENT '承運商名稱',
    contact_phone  VARCHAR(20)                              COMMENT '客服電話',
    service_type   ENUM('express','freight','same_day')
                                 NOT NULL DEFAULT 'express' COMMENT '服務型態：快遞／貨運／同城即時',
    status         ENUM('active','suspended')
                                 NOT NULL DEFAULT 'active'  COMMENT '合作狀態'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='承運商資料表：第三方物流公司';

-- 運單：一張訂單出貨後產生一張運單，記錄包裹與簽收結果
CREATE TABLE shipment (
    shipment_id    INT           AUTO_INCREMENT PRIMARY KEY COMMENT '運單編號（主鍵）',
    shipment_no    VARCHAR(30)   NOT NULL UNIQUE            COMMENT '運單單號',
    order_id       INT           NOT NULL                   COMMENT '對應訂單（對應 orders）',
    carrier_id     INT           NOT NULL                   COMMENT '承運商（對應 carrier）',
    tracking_no    VARCHAR(50)                              COMMENT '物流追蹤號',
    ship_date      DATETIME                                 COMMENT '出貨時間',
    delivery_date  DATETIME                                 COMMENT '簽收時間（未簽收為 NULL）',
    status         ENUM('created','in_transit','delivered','failed','returned')
                                 NOT NULL DEFAULT 'created' COMMENT '運送狀態：已建單→運送中→已簽收／配送失敗／退回',
    freight_fee    DECIMAL(10,2) NOT NULL DEFAULT 0         COMMENT '這筆運單付給承運商的運費（成本）',
    weight_kg      DECIMAL(8,3)  NOT NULL DEFAULT 0         COMMENT '包裹實際重量',
    signed_by      VARCHAR(50)                              COMMENT '簽收人',
    CONSTRAINT fk_shipment_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_shipment_carrier
        FOREIGN KEY (carrier_id) REFERENCES carrier (carrier_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    KEY idx_shipment_order   (order_id),
    KEY idx_shipment_carrier (carrier_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='運單資料表：出貨與配送結果';

-- -----------------------------------------------------------------------------
-- ⑤ 逆向物流模組
-- -----------------------------------------------------------------------------

-- 退貨單：顧客申請退貨／換貨的主單，記錄原因與審核結果
CREATE TABLE return_request (
    return_id      INT           AUTO_INCREMENT PRIMARY KEY COMMENT '退貨單編號（主鍵）',
    return_no      VARCHAR(30)   NOT NULL UNIQUE            COMMENT '退貨單號，例如 RMA20261121001',
    order_id       INT           NOT NULL                   COMMENT '原訂單（對應 orders）',
    customer_id    INT           NOT NULL                   COMMENT '申請顧客（對應 customer）',
    return_type    ENUM('refund','exchange','repair')
                                 NOT NULL DEFAULT 'refund'  COMMENT '退貨類型：退款／換貨／維修',
    reason         ENUM('damaged','wrong_item','quality','late_delivery','changed_mind','other')
                                 NOT NULL                   COMMENT '退貨原因',
    status         ENUM('requested','approved','received','completed','rejected')
                                 NOT NULL DEFAULT 'requested' COMMENT '處理狀態：申請→審核通過→已收貨→完成／駁回',
    request_date   DATETIME      NOT NULL                   COMMENT '申請時間',
    received_date  DATETIME                                 COMMENT '倉庫收到退回商品的時間',
    refund_amount  DECIMAL(12,2) NOT NULL DEFAULT 0         COMMENT '實際退款金額',
    handler_id     INT                                      COMMENT '處理人員（對應 employee）',
    CONSTRAINT fk_return_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_return_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_return_handler
        FOREIGN KEY (handler_id) REFERENCES employee (employee_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT ck_return_refund CHECK (refund_amount >= 0),
    KEY idx_return_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='退貨申請表：逆向物流的主單';

-- 退貨明細：一張退貨單可能退回多項商品，記錄數量與後續處置
CREATE TABLE return_item (
    return_item_id INT           AUTO_INCREMENT PRIMARY KEY COMMENT '退貨明細編號（主鍵）',
    return_id      INT           NOT NULL                   COMMENT '所屬退貨單（對應 return_request）',
    product_id     INT           NOT NULL                   COMMENT '退回商品（對應 product）',
    quantity       INT           NOT NULL                   COMMENT '退回數量',
    unit_refund    DECIMAL(10,2) NOT NULL DEFAULT 0         COMMENT '單件退款金額',
    disposition    ENUM('pending','restock','repair','scrap','liquidate')
                                 NOT NULL DEFAULT 'pending' COMMENT '商品處置：待處理／重新上架／維修／報廢／低價出清',
    CONSTRAINT fk_return_item_return
        FOREIGN KEY (return_id) REFERENCES return_request (return_id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_return_item_product
        FOREIGN KEY (product_id) REFERENCES product (product_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_return_item_qty CHECK (quantity > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='退貨明細表：退哪些商品、怎麼處置';

-- -----------------------------------------------------------------------------
-- ⑥ 結算與財務模組
-- -----------------------------------------------------------------------------

-- 發票：對顧客開立的應收憑證，一張訂單對應一張發票
CREATE TABLE invoice (
    invoice_id     INT           AUTO_INCREMENT PRIMARY KEY COMMENT '發票編號（主鍵）',
    invoice_no     VARCHAR(30)   NOT NULL UNIQUE            COMMENT '發票號碼',
    order_id       INT           NOT NULL                   COMMENT '對應訂單（對應 orders）',
    issue_date     DATE          NOT NULL                   COMMENT '開立日期',
    due_date       DATE                                     COMMENT '付款到期日（月結客戶用）',
    amount         DECIMAL(12,2) NOT NULL                   COMMENT '未稅金額',
    tax            DECIMAL(12,2) NOT NULL DEFAULT 0         COMMENT '稅額',
    total_amount   DECIMAL(12,2) NOT NULL                   COMMENT '含稅總額 = amount + tax',
    status         ENUM('issued','paid','void')
                                 NOT NULL DEFAULT 'issued'  COMMENT '發票狀態：已開立／已收款／作廢',
    CONSTRAINT fk_invoice_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_invoice_amount CHECK (amount >= 0 AND tax >= 0),
    KEY idx_invoice_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='發票資料表：應收帳款來源';

-- 收款：實際收到的錢。一張發票可分批收款，所以 invoice 1：N payment
CREATE TABLE payment (
    payment_id     INT           AUTO_INCREMENT PRIMARY KEY COMMENT '收款編號（主鍵）',
    payment_no     VARCHAR(30)   NOT NULL UNIQUE            COMMENT '收款單號',
    invoice_id     INT           NOT NULL                   COMMENT '對應發票（對應 invoice）',
    payment_date   DATETIME      NOT NULL                   COMMENT '收款時間',
    amount         DECIMAL(12,2) NOT NULL                   COMMENT '收款金額',
    method         ENUM('credit_card','bank_transfer','mobile_pay','cash','cod')
                                 NOT NULL                   COMMENT '付款方式',
    status         ENUM('success','failed','refunded')
                                 NOT NULL DEFAULT 'success' COMMENT '收款狀態：成功／失敗／已退款',
    transaction_ref VARCHAR(100)                            COMMENT '金流商交易編號，對帳用',
    CONSTRAINT fk_payment_invoice
        FOREIGN KEY (invoice_id) REFERENCES invoice (invoice_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT ck_payment_amount CHECK (amount > 0),
    KEY idx_payment_invoice (invoice_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='收款資料表：實際入帳紀錄';

-- -----------------------------------------------------------------------------
-- ⑦ 異常與客服模組
-- -----------------------------------------------------------------------------

-- 客服工單：顧客進線的問題單，記錄分類、優先級、處理人與滿意度
CREATE TABLE ticket (
    ticket_id      INT           AUTO_INCREMENT PRIMARY KEY COMMENT '工單編號（主鍵）',
    ticket_no      VARCHAR(30)   NOT NULL UNIQUE            COMMENT '工單單號',
    customer_id    INT           NOT NULL                   COMMENT '來電顧客（對應 customer）',
    order_id       INT                                      COMMENT '相關訂單（可空，對應 orders）',
    category       ENUM('order','delivery','product','payment','return','other')
                                 NOT NULL DEFAULT 'other'   COMMENT '問題分類',
    priority       ENUM('low','medium','high','urgent')
                                 NOT NULL DEFAULT 'medium'  COMMENT '優先級，決定 SLA 時效',
    status         ENUM('open','processing','resolved','closed')
                                 NOT NULL DEFAULT 'open'    COMMENT '工單狀態',
    subject        VARCHAR(200)  NOT NULL                   COMMENT '問題主旨',
    description    TEXT                                     COMMENT '問題描述',
    assignee_id    INT                                      COMMENT '處理客服（對應 employee）',
    created_at     DATETIME      NOT NULL                   COMMENT '進線時間',
    resolved_at    DATETIME                                 COMMENT '結案時間',
    satisfaction   TINYINT                                  COMMENT '滿意度 1～5 分',
    CONSTRAINT fk_ticket_customer
        FOREIGN KEY (customer_id) REFERENCES customer (customer_id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_ticket_assignee
        FOREIGN KEY (assignee_id) REFERENCES employee (employee_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT ck_ticket_score CHECK (satisfaction IS NULL OR satisfaction BETWEEN 1 AND 5),
    KEY idx_ticket_customer (customer_id),
    KEY idx_ticket_status   (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='客服工單表：顧客問題追蹤';

-- 異常事件：營運端的例外（延遲、破損、遺失、帳料不符…），由系統或人員登錄
CREATE TABLE exception_record (
    exception_id   INT           AUTO_INCREMENT PRIMARY KEY COMMENT '異常編號（主鍵）',
    exception_no   VARCHAR(30)   NOT NULL UNIQUE            COMMENT '異常單號',
    exception_type ENUM('delivery_failed','damaged','lost','delay','inventory_shortage','payment_failed')
                                 NOT NULL                   COMMENT '異常類型',
    severity       ENUM('low','medium','high')
                                 NOT NULL DEFAULT 'medium'  COMMENT '嚴重程度',
    status         ENUM('open','investigating','resolved','closed')
                                 NOT NULL DEFAULT 'open'    COMMENT '處理狀態',
    source_type    ENUM('order','shipment','return','inventory')
                                 NOT NULL                   COMMENT '異常來源模組',
    source_id      INT                                      COMMENT '來源單據編號（多型關聯）',
    order_id       INT                                      COMMENT '相關訂單（可空，方便跨模組查詢）',
    description    VARCHAR(500)                             COMMENT '異常描述',
    handler_id     INT                                      COMMENT '處理人（對應 employee）',
    occurred_at    DATETIME      NOT NULL                   COMMENT '發生時間',
    resolved_at    DATETIME                                 COMMENT '解決時間',
    cost_impact    DECIMAL(12,2) NOT NULL DEFAULT 0         COMMENT '造成的損失或賠償金額',
    CONSTRAINT fk_exception_order
        FOREIGN KEY (order_id) REFERENCES orders (order_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_exception_handler
        FOREIGN KEY (handler_id) REFERENCES employee (employee_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT ck_exception_cost CHECK (cost_impact >= 0),
    KEY idx_exception_status (status),
    KEY idx_exception_order  (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='異常事件表：營運例外與處理紀錄';


-- =============================================================================
-- Part 2  Sample data（可直接用來 demo 查詢）
-- =============================================================================

-- 注意：Password 存的是「示範用明文」，只是為了讓登入查詢
--       select UserName from user where UserName = ? and Password = ?
--       可以直接跑。正式系統請改存雜湊（bcrypt／argon2），並在程式中把輸入雜湊後再比對。
INSERT INTO `user` (user_id, UserName, Password, user_type, status, last_login_at, created_at) VALUES
(1, 'EMP001', 'Demo@2026', 'employee', 'active', '2026-11-21 08:30:00', '2022-03-01 09:00:00'),
(2, 'EMP002', 'Demo@2026', 'employee', 'active', '2026-11-22 09:05:00', '2023-01-10 09:00:00'),
(3, 'EMP003', 'Demo@2026', 'employee', 'active', '2026-11-22 07:40:00', '2022-07-15 09:00:00'),
(4, 'EMP004', 'Demo@2026', 'employee', 'active', '2026-11-21 16:20:00', '2023-05-20 09:00:00'),
(5, 'EMP005', 'Demo@2026', 'employee', 'active', '2026-11-22 06:15:00', '2024-02-01 09:00:00'),
(6, 'CUS0001', 'Demo@2026', 'customer', 'active', '2026-11-21 21:10:00', '2024-03-11 10:25:00'),
(7, 'CUS0002', 'Demo@2026', 'customer', 'active', '2026-11-20 19:45:00', '2024-08-02 14:10:00'),
(8, 'CUS0004', 'Demo@2026', 'customer', 'active', '2026-11-22 10:00:00', '2023-11-06 11:05:00'),
(9, 'CUS0006', 'Demo@2026', 'customer', 'active', '2026-11-18 15:30:00', '2024-05-30 13:20:00');

INSERT INTO employee (employee_id, user_id, emp_name, job_role, phone, email, hire_date, status) VALUES
(1, 1, 'Chan Chi Ming',   'admin',            '+852 9012 0001', 'ming@logi.com.hk', '2022-03-01', 'active'),
(2, 2, 'Lam Suk Fun',     'customer_service', '+852 9012 0002', 'fen@logi.com.hk',  '2023-01-10', 'active'),
(3, 3, 'Wong Kin Ho',     'warehouse',        '+852 9012 0003', 'hao@logi.com.hk',  '2022-07-15', 'active'),
(4, 4, 'Cheung Nga Ting', 'finance',          '+852 9012 0004', 'ting@logi.com.hk', '2023-05-20', 'active'),
(5, 5, 'Chow Chun Wang',  'transport',        '+852 9012 0005', 'hung@logi.com.hk', '2024-02-01', 'active');

-- 訪客（CUS0003、CUS0005）沒有帳號，user_id 為 NULL
INSERT INTO customer (customer_id, user_id, customer_name, customer_type, phone, email, address, member_level, credit_limit, register_date) VALUES
(1, 6,    'Wong Siu Ming', 'individual', '+852 9123 4567', 'wong@mail.com', 'Flat A, 12/F, Kam Wah Building, 88 Nathan Road, Mong Kok, Kowloon', 'gold', 0, '2024-03-11 10:20:00'),
(2, 7,    'Lee Mei Wah', 'individual', '+852 9234 5678', 'li@mail.com', 'Room 1802, 25 Harbour Road, Wan Chai, Hong Kong', 'silver', 0, '2024-08-02 14:05:00'),
(3, NULL, 'Chan Tai Man', 'individual', '+852 9345 6789', 'chen@mail.com', 'Flat 5, 8/F, Sun Yee Building, 12 Sha Tsui Road, Tsuen Wan, New Territories', 'normal', 0, '2025-01-19 09:30:00'),
(4, 8,    'Aurora Technology Ltd.', 'company', '+852 2555 8000', 'buyer@aurora-tech.com', 'Unit 1203, 88 Hoi Yuen Road, Kwun Tong, Kowloon', 'gold', 50000, '2023-11-06 11:00:00'),
(5, NULL, 'Chow Nga Man', 'individual', '+852 9456 7890', 'chou@mail.com', 'Flat B, 3/F, 12 Shing Mun Road, Tsuen Wan, New Territories', 'normal', 0, '2025-06-25 16:40:00'),
(6, 9,    'Shanlin Creative Co., Ltd.', 'company', '+852 2888 6000', 'order@shanlin.com', 'Unit 701, 66 Mok Cheong Street, To Kwa Wan, Kowloon', 'silver', 30000, '2024-05-30 13:15:00');

INSERT INTO carrier (carrier_id, carrier_code, carrier_name, contact_phone, service_type, status) VALUES
(1, 'SF',  'SF Express',    '2730 0273', 'express',  'active'),
(2, 'KER', 'Kerry Express', '2410 8888', 'express',  'active'),
(3, 'DHL', 'DHL Express',   '2400 3388', 'express',  'active'),
(4, 'LLM', 'Lalamove',      '3700 8888', 'same_day', 'active');

INSERT INTO warehouse (warehouse_id, warehouse_code, warehouse_name, address, manager_id, capacity_m3, status) VALUES
(1, 'WH-KC-01', 'Kwai Chung Distribution Centre', '3 Chun Kwong Street, Kwai Chung, New Territories',   3,    12000.00, 'active'),
(2, 'WH-ST-01', 'Sha Tin Fulfilment Hub',         '18 Siu Lek Yuen Road, Sha Tin, New Territories',     3,    8000.00,  'active'),
(3, 'WH-TM-01', 'Tuen Mun Forward Warehouse',     '5 Kin Fung Street, Tuen Mun, New Territories',       NULL, 1500.00,  'active');

INSERT INTO product (product_id, sku, product_name, category, brand, unit_price, cost_price, weight_kg, shelf_life_days, status) VALUES
(1,  'SKU-3C-001', 'Wireless Bluetooth Earphones Pro', 'Electronics',            'AURORA',   2990.00, 1500.00, 0.250, NULL, 'on_sale'),
(2,  'SKU-3C-002', '65W GaN Charger',                  'Electronics',            'AURORA',    890.00,  400.00, 0.120, NULL, 'on_sale'),
(3,  'SKU-HM-001', 'Ergonomic Memory Foam Pillow',     'Home & Living',          'HOMELY',   1290.00,  600.00, 0.800, NULL, 'on_sale'),
(4,  'SKU-HM-002', 'Cotton Bedding Set (Queen)',       'Home & Living',          'HOMELY',   2680.00, 1200.00, 1.800, NULL, 'on_sale'),
(5,  'SKU-KT-001', 'Stainless Steel Wok 30cm',         'Kitchen',                'COOKWELL', 1580.00,  700.00, 1.500, NULL, 'on_sale'),
(6,  'SKU-FD-001', 'Pour-over Coffee Beans 250g',      'Food & Beverage',        'ROAST',     480.00,  200.00, 0.250,  180, 'on_sale'),
(7,  'SKU-FD-002', 'Mixed Nuts Gift Box',              'Food & Beverage',        'NUTRI',     680.00,  300.00, 0.500,  120, 'on_sale'),
(8,  'SKU-AP-001', 'Windproof Hooded Jacket',          'Apparel',                'URBAN',    1990.00,  800.00, 0.600, NULL, 'on_sale'),
(9,  'SKU-BT-001', 'Hyaluronic Acid Serum 30ml',       'Beauty & Personal Care', 'GLOW',     1280.00,  450.00, 0.100,  730, 'on_sale'),
(10, 'SKU-SP-001', 'TPE Double-sided Yoga Mat',        'Sports & Outdoors',      'PEAK',      890.00,  350.00, 1.200, NULL, 'on_sale');

INSERT INTO inventory (inventory_id, product_id, warehouse_id, location_code, quantity, reserved_qty, safety_stock, updated_at) VALUES
(1,  1, 1, 'A-01-01', 320, 0, 50,  '2026-11-20 09:00:00'),
(2,  2, 1, 'A-01-02', 540, 0, 80,  '2026-11-20 09:00:00'),
(3,  3, 1, 'B-02-01', 210, 1, 40,  '2026-11-21 14:02:00'),
(4,  4, 1, 'B-02-02', 130, 0, 20,  '2026-11-20 09:00:00'),
(5,  5, 1, 'C-03-01',  95, 0, 15,  '2026-11-20 09:00:00'),
(6,  5, 2, 'A-01-05',  60, 0, 10,  '2026-11-20 09:00:00'),
(7,  6, 1, 'D-01-01', 400, 0, 60,  '2026-11-20 09:00:00'),
(8,  7, 1, 'D-01-02', 180, 0, 30,  '2026-11-20 09:00:00'),
(9,  8, 2, 'B-01-03', 240, 0, 30,  '2026-11-20 09:00:00'),
(10, 9, 2, 'B-01-04', 310, 0, 40,  '2026-11-20 09:00:00'),
(11, 10, 2, 'C-02-01', 150, 0, 20, '2026-11-20 09:00:00'),
(12, 3, 3, 'A-01-01',  40, 0, 50,  '2026-11-20 09:00:00'),
(13, 6, 3, 'A-01-02',  70, 0, 15,  '2026-11-20 09:00:00'),
(14, 1, 3, 'A-01-03',  25, 0, 30,  '2026-11-20 09:00:00'),
(15, 7, 2, 'C-02-02', 110, 0, 20,  '2026-11-20 09:00:00');

INSERT INTO orders (order_id, order_no, customer_id, warehouse_id, order_date, status, payment_status, total_amount, receiver_name, receiver_phone, receiver_addr, remark) VALUES
(1, 'SO20261101001', 1, 1, '2026-11-01 10:15:00', 'completed', 'paid',   3880.00, 'Wong Siu Ming',     '+852 9123 4567', 'Flat A, 12/F, Kam Wah Building, 88 Nathan Road, Mong Kok, Kowloon', 'Deliver on weekdays'),
(2, 'SO20261105002', 4, 1, '2026-11-05 09:40:00', 'completed', 'paid',   6800.00, 'Aurora Technology', '+852 2555 8000', 'Unit 1203, 88 Hoi Yuen Road, Kwun Tong, Kowloon',                   'Corporate purchase, invoice required'),
(3, 'SO20261110003', 2, 2, '2026-11-10 15:20:00', 'completed', 'paid',   4670.00, 'Lee Mei Wah',       '+852 9234 5678', 'Room 1802, 25 Harbour Road, Wan Chai, Hong Kong',                   NULL),
(4, 'SO20261115004', 3, 2, '2026-11-15 11:05:00', 'shipped',   'unpaid', 2570.00, 'Chan Tai Man',      '+852 9345 6789', 'Flat 5, 8/F, Sun Yee Building, 12 Sha Tsui Road, Tsuen Wan, NT',    NULL),
(5, 'SO20261118005', 5, 3, '2026-11-18 20:30:00', 'shipped',   'unpaid', 2660.00, 'Chow Nga Man',      '+852 9456 7890', 'Flat B, 3/F, 12 Shing Mun Road, Tsuen Wan, New Territories',       'Prefer weekend delivery'),
(6, 'SO20261120006', 6, 1, '2026-11-20 08:50:00', 'cancelled', 'unpaid', 3400.00, 'Shanlin Creative',  '+852 2888 6000', 'Unit 701, 66 Mok Cheong Street, To Kwa Wan, Kowloon',              'Cancelled by customer: duplicate order'),
(7, 'SO20261121007', 5, 1, '2026-11-21 09:10:00', 'pending',   'unpaid', 1780.00, 'Chow Nga Man',      '+852 9456 7890', 'Flat B, 3/F, 12 Shing Mun Road, Tsuen Wan, New Territories',       NULL),
(8, 'SO20261121008', 1, 1, '2026-11-21 14:00:00', 'picking',   'unpaid', 1290.00, 'Wong Siu Ming',     '+852 9123 4567', 'Flat A, 12/F, Kam Wah Building, 88 Nathan Road, Mong Kok, Kowloon', 'Deliver before the weekend');

INSERT INTO order_item (item_id, order_id, product_id, quantity, unit_price, amount) VALUES
(1,  1, 1, 1, 2990.00, 2990.00),
(2,  1, 2, 1,  890.00,  890.00),
(3,  2, 4, 2, 2680.00, 5360.00),
(4,  2, 6, 3,  480.00, 1440.00),
(5,  3, 8, 1, 1990.00, 1990.00),
(6,  3, 9, 2, 1280.00, 2560.00),
(7,  4, 5, 1, 1580.00, 1580.00),
(8,  4, 10, 1,  890.00,  890.00),
(9,  5, 3, 2, 1290.00, 2580.00),
(10, 6, 7, 5,  680.00, 3400.00),
(11, 7, 2, 2,  890.00, 1780.00),
(12, 8, 3, 1, 1290.00, 1290.00);

INSERT INTO shipment (shipment_id, shipment_no, order_id, carrier_id, tracking_no, ship_date, delivery_date, status, freight_fee, weight_kg, signed_by) VALUES
(1, 'SHIP20261101001', 1, 1, 'SF1234567890HK', '2026-11-01 18:00:00', '2026-11-02 14:20:00', 'delivered',  28.00, 1.20, 'Self'),
(2, 'SHIP20261105002', 2, 1, 'SF1234567891HK', '2026-11-05 17:30:00', '2026-11-06 11:05:00', 'delivered',  62.00, 6.90, 'Reception desk'),
(3, 'SHIP20261110003', 3, 2, 'KER9876543210',  '2026-11-11 09:10:00', '2026-11-12 16:45:00', 'delivered',  36.00, 2.70, 'Building manager'),
(4, 'SHIP20261115004', 4, 3, 'DHL5556667778',  '2026-11-15 20:00:00', NULL,                  'failed',     55.00, 2.40, NULL),
(5, 'SHIP20261118005', 5, 4, 'LLM20261118005', '2026-11-19 10:30:00', NULL,                  'in_transit', 45.00, 1.70, NULL);

INSERT INTO return_request (return_id, return_no, order_id, customer_id, return_type, reason, status, request_date, received_date, refund_amount, handler_id) VALUES
(1, 'RMA20261103001', 1, 1, 'refund',   'damaged',    'completed', '2026-11-03 09:00:00', '2026-11-05 10:00:00', 2990.00, 2),
(2, 'RMA20261113002', 3, 2, 'exchange', 'wrong_item', 'received',  '2026-11-13 14:30:00', '2026-11-16 09:20:00',    0.00, 2),
(3, 'RMA20261117003', 2, 4, 'refund',   'quality',    'approved',  '2026-11-17 16:10:00', NULL,                  480.00, 2);

INSERT INTO return_item (return_item_id, return_id, product_id, quantity, unit_refund, disposition) VALUES
(1, 1, 1, 1, 2990.00, 'scrap'),
(2, 2, 8, 1,    0.00, 'restock'),
(3, 3, 6, 1,  480.00, 'pending');

INSERT INTO invoice (invoice_id, invoice_no, order_id, issue_date, due_date, amount, tax, total_amount, status) VALUES
(1, 'INV2026110001', 1, '2026-11-01', '2026-12-01', 3880.00, 0.00, 3880.00, 'paid'),
(2, 'INV2026110002', 2, '2026-11-05', '2026-12-05', 6800.00, 0.00, 6800.00, 'paid'),
(3, 'INV2026110003', 3, '2026-11-10', '2026-12-10', 4670.00, 0.00, 4670.00, 'paid'),
(4, 'INV2026110004', 4, '2026-11-15', '2026-12-15', 2570.00, 0.00, 2570.00, 'issued');

INSERT INTO payment (payment_id, payment_no, invoice_id, payment_date, amount, method, status, transaction_ref) VALUES
(1, 'PAY20261101001', 1, '2026-11-01 10:16:00', 3880.00, 'mobile_pay',    'success', 'PAYME20261101093001'),
(2, 'PAY20261105002', 2, '2026-11-05 09:41:00', 6800.00, 'bank_transfer', 'success', 'FPS2026110500123'),
(3, 'PAY20261110003', 3, '2026-11-10 15:21:00', 4670.00, 'credit_card',   'success', 'CARD2026111000881');

INSERT INTO ticket (ticket_id, ticket_no, customer_id, order_id, category, priority, status, subject, description, assignee_id, created_at, resolved_at, satisfaction) VALUES
(1, 'T20261103001', 1, 1, 'delivery', 'high',   'resolved',   'Outer carton damaged on arrival',     'The earphone box was crushed when delivered to Mong Kok. Requesting a return.', 2, '2026-11-03 08:50:00', '2026-11-03 12:00:00', 4),
(2, 'T20261113002', 2, 3, 'order',    'medium', 'resolved',   'Wrong colour delivered',              'Ordered black but received grey. Requesting an exchange.',                    2, '2026-11-13 14:20:00', '2026-11-14 10:30:00', 5),
(3, 'T20261116003', 3, 4, 'payment',  'high',   'open',       'Paid but order still shows unpaid',   'The bank has debited the amount but the order status is unpaid.',             2, '2026-11-16 09:05:00', NULL,                  NULL),
(4, 'T20261119004', 5, 5, 'delivery', 'urgent', 'processing', 'Delivery time did not match promise', 'Agreed on weekend delivery but it was dispatched on a weekday.',              2, '2026-11-19 11:40:00', NULL,                  NULL);

INSERT INTO exception_record (exception_id, exception_no, exception_type, severity, status, source_type, source_id, order_id, description, handler_id, occurred_at, resolved_at, cost_impact) VALUES
(1, 'EX20261115001', 'delivery_failed',    'high',   'investigating', 'shipment',  4, 4,    'No one at the Tsuen Wan address, so the carrier returned the parcel to the Kwai Chung hub.', 5, '2026-11-16 09:00:00', NULL,                  0.00),
(2, 'EX20261103001', 'damaged',            'medium', 'resolved',      'return',    1, 1,    'Outer packaging crushed and the item was cosmetically damaged, so it was refunded.',         2, '2026-11-03 09:10:00', '2026-11-05 11:00:00', 2990.00),
(3, 'EX20261120001', 'inventory_shortage', 'low',    'open',          'inventory', 5, NULL, 'Stocktake at Kwai Chung found a 3-unit discrepancy for the stainless steel wok.',            3, '2026-11-20 15:00:00', NULL,                  0.00);

-- =============================================================================
-- Part 3  常用查詢範例（做報告可直接貼）
-- =============================================================================

-- Q1 訂單總覽：顧客、金額、出貨狀態
SELECT o.order_no, c.customer_name, o.order_date, o.status, o.payment_status,
       o.total_amount, s.status AS shipment_status, s.tracking_no
FROM orders o
JOIN customer c   ON c.customer_id = o.customer_id
LEFT JOIN shipment s ON s.order_id = o.order_id
ORDER BY o.order_date DESC;

-- Q2 某張訂單買了什麼（含小計驗算）
SELECT o.order_no, p.product_name, i.quantity, i.unit_price, i.amount
FROM order_item i
JOIN orders o  ON o.order_id = i.order_id
JOIN product p ON p.product_id = i.product_id
WHERE o.order_no = 'SO20261105002';

-- Q3 低於安全庫存的商品（補貨清單）
SELECT p.sku, p.product_name, w.warehouse_name,
       i.quantity, i.reserved_qty, i.quantity - i.reserved_qty AS available, i.safety_stock
FROM inventory i
JOIN product p   ON p.product_id = i.product_id
JOIN warehouse w ON w.warehouse_id = i.warehouse_id
WHERE i.quantity - i.reserved_qty < i.safety_stock;

-- Q4 各承運商配送準時率
SELECT c.carrier_name,
       COUNT(s.shipment_id) AS total,
       SUM(s.status = 'delivered') AS delivered,
       ROUND(100 * SUM(s.delivery_date IS NOT NULL AND s.delivery_date <= DATE_ADD(s.ship_date, INTERVAL 2 DAY))
             / COUNT(s.shipment_id), 1) AS on_time_rate_pct
FROM shipment s
JOIN carrier c ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_id, c.carrier_name;

-- Q5 各商品退貨率（逆向物流）
SELECT p.sku, p.product_name,
       (SELECT COALESCE(SUM(oi.quantity), 0) FROM order_item oi
         WHERE oi.product_id = p.product_id)                       AS sold_qty,
       (SELECT COALESCE(SUM(ri.quantity), 0) FROM return_item ri
         WHERE ri.product_id = p.product_id)                       AS returned_qty,
       ROUND(100.0 * (SELECT COALESCE(SUM(ri.quantity), 0) FROM return_item ri
                       WHERE ri.product_id = p.product_id)
             / NULLIF((SELECT SUM(oi.quantity) FROM order_item oi
                        WHERE oi.product_id = p.product_id), 0), 1) AS return_rate_pct
FROM product p
ORDER BY return_rate_pct DESC;

-- Q6 應收帳款：已開票未收款的訂單
SELECT i.invoice_no, c.customer_name, i.total_amount, i.issue_date, i.due_date, i.status
FROM invoice i
JOIN orders o   ON o.order_id = i.order_id
JOIN customer c ON c.customer_id = o.customer_id
WHERE i.status <> 'paid'
ORDER BY i.due_date;

-- Q7 客服工單處理狀況
SELECT e.emp_name AS agent, t.priority, t.status, COUNT(*) AS ticket_count
FROM ticket t
LEFT JOIN employee e ON e.employee_id = t.assignee_id
GROUP BY e.emp_name, t.priority, t.status
ORDER BY COUNT(*) DESC;
