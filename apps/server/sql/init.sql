-- ============================================================
-- 叫个飞手平台 · MySQL 8.0 初始化脚本
-- 包含：建库 + 建表(13张) + 初始数据
-- 执行方式：mysql -uroot -p < init.sql
-- ============================================================

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ------------------------------------------------------------
-- 1. 建库
-- ------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS `feishou`
  DEFAULT CHARACTER SET utf8mb4

USE `feishou`;

-- ------------------------------------------------------------
-- 2. 创建 feishou 账号（MySQL 8.0 用 mysql_native_password 兼容）
-- ------------------------------------------------------------
CREATE USER IF NOT EXISTS 'feishou'@'%' IDENTIFIED WITH mysql_native_password BY 'GPCdST34APadBFYE';
CREATE USER IF NOT EXISTS 'feishou'@'localhost' IDENTIFIED WITH mysql_native_password BY 'GPCdST34APadBFYE';
GRANT ALL PRIVILEGES ON `feishou`.* TO 'feishou'@'%';
GRANT ALL PRIVILEGES ON `feishou`.* TO 'feishou'@'localhost';
FLUSH PRIVILEGES;

-- ------------------------------------------------------------
-- 3. 建表
-- ------------------------------------------------------------

-- 管理员表
CREATE TABLE IF NOT EXISTS `admins` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `username` VARCHAR(64) NOT NULL UNIQUE,
  `password_hash` VARCHAR(255) NOT NULL,
  `nickname` VARCHAR(64) DEFAULT '超级管理员',
  `avatar` VARCHAR(512) DEFAULT NULL,
  `role` VARCHAR(32) DEFAULT 'super',
  `created_at` BIGINT UNSIGNED NOT NULL,
  `updated_at` BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 飞手表
CREATE TABLE IF NOT EXISTS `pilots` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `external_id` VARCHAR(64) UNIQUE,
  `type` VARCHAR(32) NOT NULL DEFAULT 'platformPilot',
  `name` VARCHAR(64) NOT NULL,
  `organization` VARCHAR(128),
  `pilot_organization_id` BIGINT UNSIGNED,
  `phone` VARCHAR(32),
  `certified` TINYINT NOT NULL DEFAULT 0,
  `certificates` TEXT,
  `age` INT,
  `experience_years` INT,
  `rating` VARCHAR(16) DEFAULT '4.8',
  `latitude` DOUBLE,
  `longitude` DOUBLE,
  `subtitle` VARCHAR(255),
  `tags` JSON,
  `avatar` VARCHAR(512),
  `status` TINYINT NOT NULL DEFAULT 1,
  `is_vip` TINYINT NOT NULL DEFAULT 0,
  `gender` TINYINT NOT NULL DEFAULT 0,
  `certification_apply_mode` VARCHAR(16) DEFAULT 'none',
  `certification_status` VARCHAR(32) DEFAULT 'none',
  `certification_note` VARCHAR(255),
  `certification_submitted_at` BIGINT UNSIGNED,
  `certification_reviewed_at` BIGINT UNSIGNED,
  `certification_region` VARCHAR(128),
  `certification_intro` TEXT,
  `id_card_front` VARCHAR(512),
  `id_card_back` VARCHAR(512),
  `wechat_openid` VARCHAR(128),
  `wechat_unionid` VARCHAR(128),
  `first_login_at` BIGINT UNSIGNED,
  `last_login_at` BIGINT UNSIGNED,
  `login_count` INT NOT NULL DEFAULT 0,
  `created_at` BIGINT UNSIGNED NOT NULL,
  `updated_at` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  KEY `idx_pilots_status` (`status`),
  KEY `idx_pilots_org` (`pilot_organization_id`),
  KEY `idx_pilots_wechat` (`wechat_openid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

DROP TABLE IF EXISTS `pilot_certification_requests`;

-- 飞手组织表
CREATE TABLE IF NOT EXISTS `pilot_organizations` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `org_code` VARCHAR(64) UNIQUE,
  `name` VARCHAR(128) NOT NULL,
  `intro` TEXT,
  `avatar` VARCHAR(512),
  `photos` TEXT,
  `address` VARCHAR(255),
  `business_license` VARCHAR(512),
  `contact_name` VARCHAR(64),
  `contact_phone` VARCHAR(32),
  `pilot_count` INT NOT NULL DEFAULT 0,
  `sort` INT NOT NULL DEFAULT 0,
  `status` TINYINT NOT NULL DEFAULT 1,
  `created_at` BIGINT UNSIGNED NOT NULL,
  `updated_at` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  KEY `idx_org_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 客户（需求方）表
CREATE TABLE IF NOT EXISTS `customers` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `external_id` VARCHAR(64) UNIQUE,
  `nickname` VARCHAR(64) NOT NULL,
  `phone` VARCHAR(32),
  `avatar` VARCHAR(512),
  `location` VARCHAR(255),
  `certified` TINYINT NOT NULL DEFAULT 0,
  `status` TINYINT NOT NULL DEFAULT 1,
  `gender` TINYINT NOT NULL DEFAULT 0,
  `wechat_openid` VARCHAR(128),
  `wechat_unionid` VARCHAR(128),
  `first_login_at` BIGINT UNSIGNED,
  `last_login_at` BIGINT UNSIGNED,
  `login_count` INT NOT NULL DEFAULT 0,
  `created_at` BIGINT UNSIGNED NOT NULL,
  `updated_at` BIGINT UNSIGNED NOT NULL DEFAULT 0,
  KEY `idx_customers_status` (`status`),
  KEY `idx_customers_wechat` (`wechat_openid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 订单/任务表
CREATE TABLE IF NOT EXISTS `orders` (
  `id` VARCHAR(64) PRIMARY KEY,
  `customer_id` BIGINT UNSIGNED,
  `location_id` VARCHAR(64),
  `location_name` VARCHAR(255) NOT NULL,
  `crop` VARCHAR(64) NOT NULL,
  `acreage` DOUBLE NOT NULL DEFAULT 0,
  `service_type` VARCHAR(32) NOT NULL,
  `price` DOUBLE,
  `note` TEXT,
  `status` VARCHAR(32) NOT NULL DEFAULT 'pending_quote',
  `pilot_name` VARCHAR(64),
  `pilot_id` BIGINT UNSIGNED,
  `selected_quote_price` DOUBLE,
  `quotes_count` INT NOT NULL DEFAULT 0,
  `can_edit` TINYINT NOT NULL DEFAULT 1,
  `featured` TINYINT NOT NULL DEFAULT 0,
  `created_at` BIGINT UNSIGNED NOT NULL,
  `updated_at` BIGINT UNSIGNED NOT NULL,
  `location_markers` TEXT,
  `location_polygons` TEXT,
  `customer_requirement` TEXT,
  `creator_type` VARCHAR(16) NOT NULL DEFAULT 'admin' COMMENT '发布来源(admin=平台官方发布 customer=需求方小程序发布)',
  `creator_name` VARCHAR(64) COMMENT '发布方名称',
  KEY `idx_orders_status` (`status`),
  KEY `idx_orders_customer` (`customer_id`),
  KEY `idx_orders_pilot` (`pilot_id`),
  KEY `idx_orders_featured` (`featured`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 报价表
CREATE TABLE IF NOT EXISTS `quotes` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `order_id` VARCHAR(64) NOT NULL,
  `pilot_id` BIGINT UNSIGNED,
  `pilot_name` VARCHAR(64) NOT NULL,
  `type_label` VARCHAR(64),
  `distance` VARCHAR(16),
  `score` VARCHAR(16),
  `price` DOUBLE NOT NULL,
  `arrival_hint` VARCHAR(255),
  `tags` JSON,
  `is_won` TINYINT NOT NULL DEFAULT 0,
  `created_at` BIGINT UNSIGNED NOT NULL,
  KEY `idx_quotes_order` (`order_id`),
  KEY `idx_quotes_pilot` (`pilot_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 作业报告表
CREATE TABLE IF NOT EXISTS `reports` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `order_id` VARCHAR(64) NOT NULL UNIQUE,
  `pilot_id` BIGINT UNSIGNED,
  `report_no` VARCHAR(64) UNIQUE,
  `location` VARCHAR(255) NOT NULL,
  `acreage` DOUBLE NOT NULL DEFAULT 0,
  `weather` VARCHAR(64),
  `rating` VARCHAR(16) DEFAULT '5.0',
  `tags` JSON,
  `timeline` JSON,
  `trace_grid` JSON,
  `attachments` JSON,
  `conclusion` TEXT,
  `customer_sig_url` VARCHAR(512),
  `pilot_sig_url` VARCHAR(512),
  `created_at` BIGINT UNSIGNED NOT NULL,
  KEY `idx_reports_order` (`order_id`),
  KEY `idx_reports_pilot` (`pilot_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 轮播图表
CREATE TABLE IF NOT EXISTS `banners` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `title` VARCHAR(128) NOT NULL,
  `subtitle` VARCHAR(255),
  `image_url` VARCHAR(512) NOT NULL,
  `tone` VARCHAR(16) DEFAULT 'dark',
  `target_type` VARCHAR(32) DEFAULT 'demand',
  `target_id` VARCHAR(64),
  `sort` INT NOT NULL DEFAULT 0,
  `status` TINYINT NOT NULL DEFAULT 1,
  `created_at` BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 服务类型表
CREATE TABLE IF NOT EXISTS `service_categories` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(64) NOT NULL,
  `code` VARCHAR(64) NOT NULL UNIQUE,
  `icon_name` VARCHAR(64),
  `icon_color` VARCHAR(16) DEFAULT '#19b56b',
  `sort` INT NOT NULL DEFAULT 0,
  `status` TINYINT NOT NULL DEFAULT 1,
  `created_at` BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 作物类型表
CREATE TABLE IF NOT EXISTS `crop_categories` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `name` VARCHAR(64) NOT NULL UNIQUE,
  `sort` INT NOT NULL DEFAULT 0,
  `status` TINYINT NOT NULL DEFAULT 1,
  `created_at` BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 验收记录表
CREATE TABLE IF NOT EXISTS `acceptance_records` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `order_id` VARCHAR(64) NOT NULL,
  `result` VARCHAR(16) NOT NULL,
  `comment` TEXT,
  `images` JSON,
  `created_at` BIGINT UNSIGNED NOT NULL,
  KEY `idx_acc_order` (`order_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 微信账号表
CREATE TABLE IF NOT EXISTS `wx_accounts` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `app_id` VARCHAR(64) NOT NULL,
  `openid` VARCHAR(128) NOT NULL,
  `unionid` VARCHAR(128),
  `session_key` VARCHAR(255),
  `role` VARCHAR(16) NOT NULL,
  `user_type` VARCHAR(16) NOT NULL,
  `user_id` BIGINT UNSIGNED,
  `nick_name` VARCHAR(128),
  `avatar_url` VARCHAR(512),
  `login_count` INT NOT NULL DEFAULT 0,
  `last_login_at` BIGINT UNSIGNED,
  `last_login_ip` VARCHAR(64),
  `first_login_at` BIGINT UNSIGNED,
  `created_at` BIGINT UNSIGNED NOT NULL,
  UNIQUE KEY `uniq_wx` (`app_id`, `openid`),
  KEY `idx_wx_user` (`user_type`, `user_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 微信登录日志表
CREATE TABLE IF NOT EXISTS `wx_login_logs` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `wx_account_id` BIGINT UNSIGNED,
  `app_id` VARCHAR(64) NOT NULL,
  `openid` VARCHAR(128) NOT NULL,
  `role` VARCHAR(16) NOT NULL,
  `login_ip` VARCHAR(64),
  `login_ua` VARCHAR(255),
  `login_result` VARCHAR(32) NOT NULL,
  `fail_reason` VARCHAR(255),
  `created_at` BIGINT UNSIGNED NOT NULL,
  KEY `idx_login_created` (`created_at`),
  KEY `idx_login_openid` (`openid`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- 微信手机号绑定表
CREATE TABLE IF NOT EXISTS `wx_phone_binds` (
  `id` BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  `wx_account_id` BIGINT UNSIGNED,
  `app_id` VARCHAR(64) NOT NULL,
  `openid` VARCHAR(128) NOT NULL,
  `user_type` VARCHAR(16) NOT NULL,
  `user_id` BIGINT UNSIGNED NOT NULL,
  `pure_phone` VARCHAR(32) NOT NULL DEFAULT '',
  `phone_number` VARCHAR(32) NOT NULL DEFAULT '',
  `country_code` VARCHAR(16) NOT NULL DEFAULT '',
  `watermark_appid` VARCHAR(64) NOT NULL DEFAULT '',
  `success` TINYINT NOT NULL DEFAULT 0,
  `fail_reason` VARCHAR(255),
  `created_at` BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 ;

-- ------------------------------------------------------------
-- 4. 初始数据
-- ------------------------------------------------------------

SET @now = UNIX_TIMESTAMP() * 1000;

-- 4.1 管理员（admin / admin123）
INSERT INTO `admins` (`username`, `password_hash`, `nickname`, `avatar`, `role`, `created_at`, `updated_at`) VALUES
('admin', '$2a$10$dt5Q9bW959MJpK2EOPJTV.rMiHPSQD/lmZMshyF9owH9b.2MBJUgu', '超级管理员', '', 'super', @now, @now);

-- 4.2 飞手（5 个）
INSERT INTO `pilots` (`external_id`, `type`, `name`, `organization`, `phone`, `certified`, `age`, `experience_years`, `rating`, `latitude`, `longitude`, `subtitle`, `tags`, `avatar`, `status`, `is_vip`, `created_at`) VALUES
('r1', 'platformPilot', '平台飞手·王师傅', '叫个飞手 · 三亚直营队', '13800000001', 1, 36, 8, '4.9', 18.31842, 109.6088, '距您3.2km，可飞防/播撒，30分钟内可到场', JSON_ARRAY('平台保障', '认证飞手'), '/assets/map/avatar-platform.png', 1, 1, @now),
('r2', 'socialPilot', '社会飞手·李师傅', '海棠区合作飞防队', '13800000002', 0, 41, 6, '4.8', 18.30995, 109.62241, '距您5.1km，擅长丘陵地块飞防', JSON_ARRAY('个人飞手', '有保险'), '/assets/map/avatar-social.png', 1, 0, @now),
('r3', 'platformPilot', '平台飞手·陈队长', '叫个飞手 · 海棠保障站', '13800000003', 1, 33, 9, '4.9', 18.32531, 109.63254, '距您6.4km，可测绘/巡检，团队作业', JSON_ARRAY('平台保障', '测绘经验'), '/assets/map/avatar-platform.png', 1, 0, @now),
('r4', 'socialPilot', '社会飞手·周师傅', '藤桥镇个体飞手', '13800000004', 0, 29, 4, '4.7', 18.30036, 109.59944, '距您4.4km，今日空档可接播撒', JSON_ARRAY('个人飞手', '播撒经验'), '/assets/map/avatar-social.png', 1, 0, @now),
('r5', 'platformPilot', '平台飞手·黄师傅', '叫个飞手 · 应急调度组', '13800000005', 1, 38, 11, '5.0', 18.31412, 109.64187, '距您7.2km，可吊运/植保，支持夜间响应', JSON_ARRAY('平台保障', '夜间值守'), '/assets/map/avatar-platform.png', 1, 1, @now);

-- 4.3 客户（2 个）
INSERT INTO `customers` (`external_id`, `nickname`, `phone`, `avatar`, `location`, `certified`, `status`, `created_at`) VALUES
('c-1', '海棠区种粮大户·陈先生', '13900000001', '', '三亚市海棠区藤桥镇', 1, 1, @now),
('c-2', '南田农场·黄总', '13900000002', '', '三亚市海棠区南田农场', 0, 1, @now);

-- 4.4 订单/任务（5 条）
INSERT INTO `orders` (`id`, `customer_id`, `location_id`, `location_name`, `crop`, `acreage`, `service_type`, `price`, `note`, `status`, `pilot_name`, `pilot_id`, `selected_quote_price`, `quotes_count`, `can_edit`, `featured`, `created_at`, `updated_at`) VALUES
('order-1', 1, 'loc-1', '三亚市海棠区藤桥东侧地块', '水稻', 26, '飞防', NULL, '病虫害防治，地块平整', 'pending_quote', '', NULL, NULL, 2, 1, 0, @now, @now),
('order-2', 2, 'loc-2', '海棠区南田农场东侧地块', '芒果', 18, '巡检', NULL, '需要先巡检后决定是否飞防', 'pending_quote', '', NULL, NULL, 1, 1, 0, @now, @now),
('order-3', 1, 'loc-3', '藤桥镇北侧坡地果园', '香蕉', 42, '播撒', 1280, '今天下午前到场', 'pending_pickup', '', NULL, NULL, 0, 1, 1, @now, @now),
('order-4', 1, 'loc-4', '海棠区藤海社区试验田', '玉米', 30, '飞防', NULL, '平台已安排飞手电话确认', 'pending_supplement', '平台飞手·王师傅', 1, 1120, 3, 1, 1, @now, @now),
('task-1', 1, 'loc-5', '海棠湾芒果种植示范基地', '芒果', 35, '飞防', 1450, '待接单示例任务', 'pending_quote', '', NULL, NULL, 0, 1, 1, @now, @now);

-- 4.5 报价（6 条）
INSERT INTO `quotes` (`order_id`, `pilot_id`, `pilot_name`, `type_label`, `distance`, `score`, `price`, `arrival_hint`, `tags`, `is_won`, `created_at`) VALUES
('order-1', 1, '平台保障飞手·王师傅', '优先保障', '3.2km', '4.9', 980, '预计1小时内电话确认', JSON_ARRAY('已认证', '平台保障', '2架无人机'), 0, @now),
('order-1', 2, '社会飞手·李师傅', '综合性价比', '5.1km', '4.8', 920, '预计2小时内电话确认', JSON_ARRAY('有保险', '丘陵经验'), 0, @now),
('order-2', 4, '社会飞手·周师傅', '最快响应', '4.4km', '4.7', 560, '预计30分钟内电话确认', JSON_ARRAY('个人飞手', '巡检经验'), 0, @now),
('order-4', 5, '平台飞手·黄师傅', '平台优先', '7.2km', '5.0', 1180, '平台已完成电话确认', JSON_ARRAY('平台保障', '直营队'), 0, @now),
('order-4', 1, '平台飞手·王师傅', '已回访', '3.2km', '4.9', 1120, '已等待你确认作业信息', JSON_ARRAY('已认证', '当天可开工'), 1, @now),
('order-4', 2, '社会飞手·李师傅', '备选报价', '5.1km', '4.8', 1060, '1小时内可到场', JSON_ARRAY('个人飞手', '丘陵经验'), 0, @now);

-- 4.6 作业报告（5 份）
SET @timeline = JSON_ARRAY(
  JSON_OBJECT('title', '电话回访确认', 'time', '09:10', 'desc', '联系业主陈先生，确认35亩芒果病虫害作业需求'),
  JSON_OBJECT('title', '到场签到', 'time', '10:02', 'desc', '抵达三亚海棠区示范基地，GPS 定位成功，完成现场签到'),
  JSON_OBJECT('title', '作业准备', 'time', '10:15', 'desc', '配药 60L · 电池 2 组 · 航线规划完成 · 风力 2 级符合作业条件'),
  JSON_OBJECT('title', '飞行作业', 'time', '10:32 ~ 11:48', 'desc', '飞行时长 76 分钟 · 4 架次 · 平均高度 2.2m · 覆盖率 98.6%'),
  JSON_OBJECT('title', '作业留痕与验收', 'time', '12:02', 'desc', '现场拍摄作业前后对比照片 12 张，业主确认签字通过')
);
SET @trace_grid = JSON_OBJECT('flightDuration', '76 分钟', 'distance', '12.8 km', 'sorties', '4 架次', 'altitude', '平均 2.2 m', 'dosagePerMu', '1.8 L/亩', 'coverage', '98.6%');
SET @attachments = JSON_ARRAY(
  JSON_OBJECT('title', '作业前全景', 'url', '/assets/banners/banner-3.jpg', 'type', 'before'),
  JSON_OBJECT('title', '作业后对比', 'url', '/assets/banners/banner-4.jpg', 'type', 'after'),
  JSON_OBJECT('title', '飞行航迹视频', 'url', '', 'type', 'video'),
  JSON_OBJECT('title', '航迹热力图', 'url', '/assets/banners/banner-2.jpg', 'type', 'map')
);

INSERT INTO `reports` (`order_id`, `pilot_id`, `report_no`, `location`, `acreage`, `weather`, `rating`, `tags`, `timeline`, `trace_grid`, `attachments`, `conclusion`, `created_at`) VALUES
('task-1', 1, 'NF-REP-20261012-001', '海棠湾芒果种植示范基地', 35, '晴 28℃ 风力2级', '4.9', JSON_ARRAY('平台保障', '病害防治', '满意结单'), @timeline, @trace_grid, @attachments, '本次飞防作业飞行 4 架次 76 分钟，覆盖 35 亩芒果示范基地，雾化喷洒覆盖率 98.6%，作业区域无遗漏。现场业主验收确认，平台认定本次作业质量合格。', @now),
('task-3', 5, 'NF-REP-20261012-002', '南田农场光伏巡检任务', 22, '多云 26℃', '4.8', JSON_ARRAY('巡检', '合格'), @timeline, @trace_grid, @attachments, '光伏板区巡检完成，未发现异常板件。', @now),
('h-1', 1, 'NF-REP-20261012-003', '历史单·藤桥镇水稻飞防', 66, '晴', '5.0', JSON_ARRAY('历史完成单'), @timeline, @trace_grid, @attachments, '66 亩水稻飞防作业一次完成，无漏喷。', @now),
('h-2', 2, 'NF-REP-20261012-004', '历史单·海棠区槟榔植保', 18, '多云', '4.9', JSON_ARRAY('历史完成单'), @timeline, @trace_grid, @attachments, '槟榔园 18 亩植保作业，业主评价满意。', @now),
('h-3', 4, 'NF-REP-20261012-005', '历史单·藤海社区播撒', 40, '晴', '4.8', JSON_ARRAY('历史完成单'), @timeline, @trace_grid, @attachments, '40 亩水稻种子播撒均匀。', @now);

-- 4.7 轮播图（4 条）
INSERT INTO `banners` (`title`, `subtitle`, `image_url`, `tone`, `target_type`, `target_id`, `sort`, `status`, `created_at`) VALUES
('无人机作业，一键撮合', '飞防、巡检、播撒、高空作业，快速匹配专业飞手', '/assets/banners/banner-1.jpg', 'dark', 'demand', 'task-1', 40, 1, @now),
('发一单，飞手来接单', '发布作业需求，附近专业飞手快速响应', '/assets/banners/banner-2.jpg', 'dark', 'demand', 'order-4', 30, 1, @now),
('植保作业小贴士', '作业前确认面积、作物和天气，效率更高', '/assets/banners/banner-3.jpg', 'light', 'demand', 'order-3', 20, 1, @now),
('农田飞防，快速找飞手', '面积、作物、作业时间，简单发布即可匹配', '/assets/banners/banner-4.jpg', 'light', 'demand', 'task-1', 10, 1, @now);

-- 4.8 服务类型（6 种）
INSERT INTO `service_categories` (`name`, `code`, `icon_name`, `icon_color`, `sort`, `status`, `created_at`) VALUES
('农业飞防', '飞防', 'crop', '#19b56b', 10, 1, @now),
('植保巡检', '巡检', 'inspect', '#2563eb', 20, 1, @now),
('播撒作业', '播撒', 'seed', '#ea580c', 30, 1, @now),
('农业吊运', '吊运', 'lift', '#7c3aed', 40, 1, @now),
('测绘服务', '测绘', 'map', '#0ea5e9', 50, 1, @now),
('综合植保', '植保', 'care', '#10b981', 60, 1, @now);

-- 4.9 作物类型（6 种）
INSERT INTO `crop_categories` (`name`, `sort`, `status`, `created_at`) VALUES
('水稻', 10, 1, @now),
('芒果', 20, 1, @now),
('玉米', 30, 1, @now),
('槟榔', 40, 1, @now),
('香蕉', 50, 1, @now),
('蔬菜大棚', 60, 1, @now);

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================
-- 验证
-- ============================================================
SELECT 'tables' AS section, COUNT(*) AS count FROM information_schema.tables WHERE table_schema = 'feishou';
SELECT 'admins' AS t, COUNT(*) AS n FROM `admins`
UNION ALL SELECT 'pilots', COUNT(*) FROM `pilots`
UNION ALL SELECT 'customers', COUNT(*) FROM `customers`
UNION ALL SELECT 'orders', COUNT(*) FROM `orders`
UNION ALL SELECT 'quotes', COUNT(*) FROM `quotes`
UNION ALL SELECT 'reports', COUNT(*) FROM `reports`
UNION ALL SELECT 'banners', COUNT(*) FROM `banners`
UNION ALL SELECT 'service_categories', COUNT(*) FROM `service_categories`
UNION ALL SELECT 'crop_categories', COUNT(*) FROM `crop_categories`;
