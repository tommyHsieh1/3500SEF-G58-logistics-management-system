CREATE DATABASE IF NOT EXISTS logistics_db
    DEFAULT CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE logistics_db;

SET FOREIGN_KEY_CHECKS = 0;
DROP VIEW  IF EXISTS v_shipment_track;
DROP VIEW  IF EXISTS v_shipment_list;
DROP TABLE IF EXISTS exception_record;
DROP TABLE IF EXISTS shipment_event;
DROP TABLE IF EXISTS shipment;
DROP TABLE IF EXISTS batch;
DROP TABLE IF EXISTS supplier;
DROP TABLE IF EXISTS transporter;
DROP TABLE IF EXISTS `user`;
SET FOREIGN_KEY_CHECKS = 1;


CREATE TABLE `user` (
    user_id       INT           AUTO_INCREMENT PRIMARY KEY COMMENT '帳號編號',
    UserName      VARCHAR(50)   NOT NULL UNIQUE             COMMENT '登入帳號',
    Password      VARCHAR(255)  NOT NULL                    COMMENT '登入密碼（示範用明文）',
    user_type     ENUM('transporter','supplier')
                                NOT NULL                    COMMENT '帳號類型（register.jsp role 單選）',
    status        ENUM('active','suspended','closed')
                                NOT NULL DEFAULT 'active'   COMMENT '帳號狀態',
    last_login_at DATETIME                                  COMMENT '最後登入時間（Login.java 更新）',
    created_at    DATETIME      NOT NULL                    COMMENT '建立時間'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='登入帳號表：員工與顧客共用';

CREATE TABLE transporter (
    transporter_id  INT           AUTO_INCREMENT PRIMARY KEY COMMENT '員工編號',
    user_id      INT           NOT NULL UNIQUE             COMMENT '登入帳號（對應 user）',
    emp_name     VARCHAR(50)                               COMMENT '姓名',
    job_role     ENUM('admin','supplier_service','warehouse','finance','transport','driver')
                               NOT NULL DEFAULT 'warehouse' COMMENT '職務',
    phone        VARCHAR(20)                                COMMENT '聯絡電話',
    email        VARCHAR(100)                               COMMENT '電子郵件',
    hire_date    DATE                                       COMMENT '到職日',
    status       ENUM('active','leave','resigned')
                               NOT NULL DEFAULT 'active'    COMMENT '在職狀態',
    CONSTRAINT fk_transporter_user
        FOREIGN KEY (user_id) REFERENCES `user` (user_id)
        ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='員工資料表：操作人員主檔（帳密在 user）';

CREATE TABLE supplier (
    supplier_id   INT           AUTO_INCREMENT PRIMARY KEY COMMENT '顧客編號',
    user_id       INT           UNIQUE                     COMMENT '登入帳號（訪客可為 NULL）',
    supplier_name VARCHAR(100)                             COMMENT '顧客名稱（人名或公司名）',
    supplier_type ENUM('individual','company')
                                NOT NULL DEFAULT 'individual' COMMENT '顧客類型',
    phone         VARCHAR(20)                               COMMENT '聯絡電話',
    email         VARCHAR(100)                              COMMENT '電子郵件',
    address       VARCHAR(255)                              COMMENT '預設寄件地址',
    register_date DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '註冊時間',
    CONSTRAINT fk_supplier_user
        FOREIGN KEY (user_id) REFERENCES `user` (user_id)
        ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='顧客資料表：寄件方主檔';


CREATE TABLE batch (
    batch_no         VARCHAR(32)  NOT NULL PRIMARY KEY      COMMENT '批次號（BatchBean.batchNo）',
    dest_city        VARCHAR(20)  NOT NULL                  COMMENT '派送地區（sort.jsp area）',
    driver           VARCHAR(50)                            COMMENT '司機姓名（sort.jsp driverName）',
    vehicle          VARCHAR(20)                            COMMENT '車牌（sort.jsp vehicleNo）',
    shipment_count   INT          NOT NULL DEFAULT 0        COMMENT '本批運單數',
    pieces           INT          NOT NULL DEFAULT 0        COMMENT '本批總件數',
    planned_dispatch DATETIME                               COMMENT '計畫發車（plannedDepartAt）',
    dispatched_at    DATETIME                               COMMENT '實際發車',
    status           ENUM('PENDING','DISPATCHED','COMPLETED','CANCELLED')
                                 NOT NULL DEFAULT 'PENDING' COMMENT '批次狀態',
    note             VARCHAR(300)                           COMMENT '備註',
    created_by       INT                                    COMMENT '建立人（對應 transporter）',
    created_at       DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_batch_creator
        FOREIGN KEY (created_by) REFERENCES transporter (transporter_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    KEY idx_batch_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='派件批次表：一次發車 = 一個地區 + 一個司機 + 一台車';

CREATE TABLE shipment (
    shipment_id     INT           AUTO_INCREMENT PRIMARY KEY COMMENT '運單編號',
    tracking_no     VARCHAR(32)   NOT NULL UNIQUE           COMMENT '運單號 HK+10（Track.java 查詢條件）',
    supplier_id     INT                                     COMMENT '寄件客戶（對應 supplier）',
    sender_name     VARCHAR(50)                             COMMENT '寄件人（inbound.jsp「Sender」欄）',
    receiver_name   VARCHAR(50)   NOT NULL                  COMMENT '收件人（CargoBean.receiverName）',
    receiver_phone  VARCHAR(20)   NOT NULL                  COMMENT '收件電話（CargoBean.receiverPhone）',
    dest_city       VARCHAR(20)   NOT NULL                  COMMENT '派送地區（CargoBean.destCity）',
    address         VARCHAR(255)  NOT NULL                  COMMENT '派送地址（CargoBean.address）',
    pieces          INT           NOT NULL DEFAULT 1        COMMENT '件數（CargoBean.pieces）',
    weight_kg       DECIMAL(8,2)                            COMMENT '重量 kg（CargoBean.weightKg）',
    note            VARCHAR(300)                            COMMENT '備註（CargoBean.note）',
    status          ENUM('PENDING','RECEIVED','SORTED','IN_TRANSIT','DELIVERED','EXCEPTION','CLOSED')
                                 NOT NULL DEFAULT 'PENDING' COMMENT '當前狀態（列表頁 tab + 七種 badge）',
    batch_no        VARCHAR(32)                             COMMENT '所屬批次（sort.jsp 勾選建批）',
    created_at      DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '建單時間（「Created」欄）',
    received_at     DATETIME                                COMMENT '入庫時間（inbound 狀態 RECEIVED）',
    ship_date       DATETIME                                COMMENT '出庫時間（Track.java ship_date）',
    delivery_date   DATETIME                                COMMENT '簽收時間（Track.java delivery_date）',
    signed_by       VARCHAR(60)                             COMMENT '簽收人（track.jsp receiver）',
    package_ok      TINYINT(1)    NOT NULL DEFAULT 1        COMMENT '簽收時外箱完好（receive.jsp packageOk）',
    sign_note       VARCHAR(200)                            COMMENT '簽收備註（track.jsp note）',
    CONSTRAINT fk_shipment_supplier
        FOREIGN KEY (supplier_id) REFERENCES supplier (supplier_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    CONSTRAINT fk_shipment_batch
        FOREIGN KEY (batch_no) REFERENCES batch (batch_no)
        ON DELETE SET NULL ON UPDATE CASCADE,
    KEY idx_shipment_status (status),
    KEY idx_shipment_batch  (batch_no),
    KEY idx_shipment_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='運單主表：一行一個包裹，含簽收結果';

CREATE TABLE shipment_event (
    event_id    INT           AUTO_INCREMENT PRIMARY KEY COMMENT '軌跡編號',
    tracking_no VARCHAR(32)   NOT NULL                   COMMENT '運單號（對應 shipment）',
    status      ENUM('PENDING','RECEIVED','SORTED','IN_TRANSIT','DELIVERED','EXCEPTION','CLOSED')
                              NOT NULL                   COMMENT '這一步之後的狀態',
    operator_id INT                                      COMMENT '操作員工（對應 transporter）',
    location    VARCHAR(50)                              COMMENT '發生地點（例：旺角倉 / 司機車上）',
    event_at    DATETIME      NOT NULL                   COMMENT '發生時間',
    remark      VARCHAR(255)                             COMMENT '備註',
    CONSTRAINT fk_event_shipment
        FOREIGN KEY (tracking_no) REFERENCES shipment (tracking_no)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_event_operator
        FOREIGN KEY (operator_id) REFERENCES transporter (transporter_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    KEY idx_event_ship_time (tracking_no, event_at),
    KEY idx_event_time      (event_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='運單軌跡表：狀態歷史，供時間軸與當日作業量統計';

CREATE TABLE exception_record (
    exception_no  VARCHAR(32)   NOT NULL PRIMARY KEY       COMMENT '異常單號（ExceptionBean.exceptionNo）',
    tracking_no   VARCHAR(32)   NOT NULL                   COMMENT '相關運單號',
    type          ENUM('DAMAGED','LOST','WRONG_ADDRESS','NO_RECIPIENT','REFUSED','OTHER')
                                NOT NULL                   COMMENT '異常類型（exception.jsp 六個選項）',
    stage         ENUM('RECEIVE','SORT','TRANSIT','OTHER')
                                NOT NULL                   COMMENT '發現環節',
    receiver      VARCHAR(60)                              COMMENT '現場對接人',
    description   VARCHAR(500)  NOT NULL                   COMMENT '異常描述（maxlength=500）',
    resolution    ENUM('REPACK','REDELIVER','RETURN','CLAIM','PENDING')
                                NOT NULL DEFAULT 'PENDING' COMMENT '處理方式',
    photo         VARCHAR(255)                             COMMENT '照片路徑（單一檔案輸入）',
    reported_at   DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '上報時間',
    reported_by   INT                                      COMMENT '上報員工（對應 transporter）',
    status        ENUM('OPEN','IN_PROGRESS','RESOLVED','CLOSED')
                                NOT NULL DEFAULT 'OPEN'    COMMENT '處理狀態',
    resolved_at   DATETIME                                 COMMENT '結案時間',
    CONSTRAINT fk_exception_shipment
        FOREIGN KEY (tracking_no) REFERENCES shipment (tracking_no)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_exception_reporter
        FOREIGN KEY (reported_by) REFERENCES transporter (transporter_id)
        ON DELETE SET NULL ON UPDATE CASCADE,
    KEY idx_exception_status (status),
    KEY idx_exception_report (reported_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COMMENT='異常記錄表：掛在運單上的問題單';


INSERT INTO `user` (user_id, UserName, Password, user_type, status, last_login_at, created_at) VALUES
(1, 'test acc 001', 'pass123', 'supplier', 'active', '2026-11-17 09:00:00', '2026-11-01 09:00:00'),
(2, 'test acc 002', 'pass123', 'transporter', 'active', '2026-11-17 08:30:00', '2026-11-01 09:05:00'),
(3, 'EMP003',       'emp123',  'transporter', 'active', '2026-11-17 07:55:00', '2026-11-01 09:10:00'),
(4, 'CUS0001',      'cus123',  'supplier', 'active', '2026-11-16 21:10:00', '2026-11-02 11:30:00');

INSERT INTO transporter (transporter_id, user_id, emp_name, job_role, phone, email, hire_date, status) VALUES
(1, 2, '李嘉欣', 'warehouse', '9123 0002', 'wh@hklogi.example', '2023-06-12', 'active'),
(2, 3, '黃志強', 'transport', '9123 0003', 'dispatch@hklogi.example', '2024-02-19', 'active');

INSERT INTO supplier (supplier_id, user_id, supplier_name, supplier_type, phone, email, address, register_date) VALUES
(1, 1, 'test acc 001', 'individual', '9876 5432', 'ming@example.com', 'Flat A, 8/F, 12 Sai Yeung Choi St, Mong Kok',  '2026-11-01 09:00:00'),
(2, 4, '陳小明',       'individual', '9876 1111', 'ming2@example.com', 'Flat 3, 12/F, 700 Nathan Rd, Mong Kok',        '2026-11-02 11:30:00');

INSERT INTO batch (batch_no, dest_city, driver, vehicle, shipment_count, pieces, planned_dispatch, dispatched_at, status, note, created_by) VALUES
('B20261117-01', 'Mong Kok',  'Tai Man Chan',  'KA 1234', 2, 3, '2026-11-17 09:00:00', '2026-11-17 08:30:00', 'DISPATCHED', '急件先送', 2),
('B20261117-02', 'Kwun Tong', 'Ka Yan Wong',   'PH 5678', 1, 1, '2026-11-17 09:30:00', NULL,                  'PENDING',    NULL,       2),
('B20261116-05', 'Sha Tin',   'Chi Keung Lee', 'SE 8899', 0, 0, '2026-11-16 14:00:00', '2026-11-16 13:50:00', 'COMPLETED',  NULL,       2);

INSERT INTO shipment (tracking_no, supplier_id, sender_name, receiver_name, receiver_phone, dest_city, address, pieces, weight_kg, note, status, batch_no, created_at, received_at, ship_date, delivery_date, signed_by, package_ok, sign_note) VALUES
('HK202611170001', 2, '陳小明', 'Tai Man Chan',  '9123 4567', 'Mong Kok',   'Flat 3, 12/F, 700 Nathan Rd, Mong Kok',      1, 2.50, '易碎品，請輕放', 'DELIVERED',   'B20261117-01', '2026-11-15 10:20:00', '2026-11-16 07:10:00', '2026-11-17 08:30:00', '2026-11-17 15:40:00', 'Tai Man Chan', 1, '本人簽收，外箱完好'),
('HK202611170002', 1, 'test acc 001', 'Ka Yan Wong', '9876 1122', 'Mong Kok', 'Unit B, 5/F, 33 Hoi Yuen Rd, Kwun Tong', 2, 3.80, NULL,            'IN_TRANSIT',  'B20261117-01', '2026-11-15 11:05:00', '2026-11-16 07:25:00', '2026-11-17 08:45:00', NULL,                  NULL,           1, NULL),
('HK202611170003', 2, '陳小明', 'Chi Keung Lee', '6234 8899', 'Sha Tin',    'Room 1201, 18 Pak Hok Ting St, Sha Tin',  1, 8.00, '送到門口要簽收', 'SORTED',      'B20261116-05', '2026-11-16 09:30:00', '2026-11-17 07:00:00', NULL,                  NULL,                  NULL,           1, NULL),
('HK202611170004', 2, '陳小明', 'Chi Yuen Lam',  '6111 2233', 'Tung Chung', 'Block 3, 8/F, 2 Tat Tung Rd, Tung Chung', 1, 5.50, NULL,            'EXCEPTION',   'B20261117-02', '2026-11-16 14:00:00', '2026-11-17 06:20:00', NULL,                  NULL,                  NULL,           0, NULL),
('HK202611170005', NULL, '訪客', 'Wong Siu Ming', '9555 6677', 'Causeway Bay', 'Shop 12, G/F, 500 Hennessy Rd, Causeway Bay', 1, 0.80, NULL,     'RECEIVED',    NULL,           '2026-11-17 04:10:00', '2026-11-17 06:30:00', NULL,                  NULL,                  NULL,           1, NULL);

INSERT INTO shipment_event (tracking_no, status, operator_id, location, event_at, remark) VALUES
('HK202611170001', 'PENDING',    NULL, NULL,         '2026-11-15 10:20:00', '客戶線上下單'),
('HK202611170001', 'RECEIVED',   1,    '旺角倉',     '2026-11-16 07:10:00', '掃碼入庫'),
('HK202611170001', 'SORTED',     1,    '旺角倉',     '2026-11-16 09:40:00', '按地區分揀完成'),
('HK202611170001', 'IN_TRANSIT', 2,    '旺角倉',     '2026-11-17 08:30:00', '交付司機 Tai Man Chan'),
('HK202611170001', 'DELIVERED',  2,    'Mong Kok',   '2026-11-17 15:40:00', '簽收人：Tai Man Chan'),
('HK202611170002', 'PENDING',    NULL, NULL,         '2026-11-15 11:05:00', '客戶線上下單'),
('HK202611170002', 'RECEIVED',   1,    '旺角倉',     '2026-11-16 07:25:00', '掃碼入庫'),
('HK202611170002', 'IN_TRANSIT', 2,    '旺角倉',     '2026-11-17 08:45:00', '交付司機 Ka Yan Wong'),
('HK202611170004', 'RECEIVED',   1,    '東涌中轉點', '2026-11-17 06:20:00', '收件時發現外箱破損'),
('HK202611170004', 'EXCEPTION',  1,    '東涌中轉點', '2026-11-17 06:25:00', '轉異常處理');

INSERT INTO exception_record (exception_no, tracking_no, type, stage, receiver, description, resolution, photo, reported_at, reported_by, status, resolved_at) VALUES
('EX20261117001', 'HK202611170004', 'DAMAGED', 'RECEIVE', '倉務員 李嘉欣',
 '外箱右下角被压破，内部包装完好，已拍照存证。', 'REPACK',
 '/uploads/exception/EX20261117001.jpg', '2026-11-17 06:25:00', 1, 'IN_PROGRESS', NULL);


CREATE VIEW v_shipment_list AS
SELECT s.tracking_no, s.supplier_id, s.status, s.sender_name, s.receiver_name, s.receiver_phone,
       s.dest_city, s.address, s.pieces, s.weight_kg, s.created_at, s.received_at, s.note,
       s.batch_no,
       (SELECT COUNT(*) FROM shipment_event e WHERE e.tracking_no = s.tracking_no) AS event_count,
       (SELECT COUNT(*) FROM shipment s2 WHERE s2.supplier_id = s.supplier_id) AS shipment_count
FROM shipment s;

CREATE VIEW v_shipment_track AS
SELECT s.tracking_no, e.event_at, s.status, e.location, e.remark, s.sender_name, s.signed_by, s.sign_note, 
       s.note, s.received_at, s.ship_date, s.delivery_date, s.weight_kg, s.pieces, s.receiver_name,
       emp.emp_name AS operator_name
FROM shipment s
LEFT JOIN shipment_event e ON s.tracking_no = e.tracking_no
         LEFT JOIN transporter emp ON emp.transporter_id = e.operator_id;
