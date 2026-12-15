/*
 Navicat MySQL Data Transfer

 Source Server         : 本地化
 Source Server Type    : MySQL
 Source Server Version : 80046
 Source Host           : localhost:3306
 Source Schema         : feishou

 Target Server Type    : MySQL
 Target Server Version : 80046
 File Encoding         : 65001

 Date: 17/10/2026 10:37:38
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for acceptance_records
-- ----------------------------
DROP TABLE IF EXISTS `acceptance_records`;
CREATE TABLE `acceptance_records` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '验收记录主键ID',
  `order_id` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '关联订单ID',
  `result` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '验收结果',
  `comment` text COLLATE utf8mb4_general_ci COMMENT '验收说明',
  `images` json DEFAULT NULL COMMENT '验收图片JSON',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_acc_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of acceptance_records
-- ----------------------------
BEGIN;
INSERT INTO `acceptance_records` VALUES (1, 'order-1791970962120-7468', 'pass', '后台一键验收通过', '[]', 1791982857800);
INSERT INTO `acceptance_records` VALUES (2, 'order-1791983163646-2042', 'pass', '测试验收通过', '[]', 1791983163696);
INSERT INTO `acceptance_records` VALUES (3, 'order-1791983242127-7217', 'pass', '测试', '[]', 1791983242175);
INSERT INTO `acceptance_records` VALUES (4, 'order-1791983759405-7386', 'fail', '作业面积不足，喷洒不均匀', '[]', 1792032486525);
INSERT INTO `acceptance_records` VALUES (5, 'order-1791983759405-7386', 'pass', '后台验收通过', '[]', 1792032487161);
INSERT INTO `acceptance_records` VALUES (6, 'order-1791983852073-8008', 'fail', '存在漏喷，请联系客户', '[]', 1792035274512);
INSERT INTO `acceptance_records` VALUES (7, 'order-1791983820931-1346', 'pass', '后台验收通过', '[]', 1792043255640);
INSERT INTO `acceptance_records` VALUES (8, 'order-1792047006191-7687', 'pass', '后台验收通过', '[]', 1792054028201);
COMMIT;

-- ----------------------------
-- Table structure for admins
-- ----------------------------
DROP TABLE IF EXISTS `admins`;
CREATE TABLE `admins` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '管理员主键ID',
  `username` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '管理员登录账号',
  `password_hash` varchar(255) COLLATE utf8mb4_general_ci NOT NULL COMMENT '管理员密码哈希',
  `nickname` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '超级管理员' COMMENT '管理员昵称',
  `avatar` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '管理员头像地址',
  `role` varchar(32) COLLATE utf8mb4_general_ci DEFAULT 'super' COMMENT '管理员角色标识',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of admins
-- ----------------------------
BEGIN;
INSERT INTO `admins` VALUES (1, 'admin', '$2a$10$dt5Q9bW959MJpK2EOPJTV.rMiHPSQD/lmZMshyF9owH9b.2MBJUgu', '超级管理员', '', 'super', 1791803935000, 1792056227210);
COMMIT;

-- ----------------------------
-- Table structure for admins_test
-- ----------------------------
DROP TABLE IF EXISTS `admins_test`;
CREATE TABLE `admins_test` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT,
  `username` varchar(64) COLLATE utf8mb4_general_ci NOT NULL,
  `password_hash` varchar(255) COLLATE utf8mb4_general_ci NOT NULL,
  `nickname` varchar(64) COLLATE utf8mb4_general_ci DEFAULT '超级管理员',
  `avatar` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `role` varchar(32) COLLATE utf8mb4_general_ci DEFAULT 'super',
  `created_at` bigint unsigned NOT NULL,
  `updated_at` bigint unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Table structure for banners
-- ----------------------------
DROP TABLE IF EXISTS `banners`;
CREATE TABLE `banners` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '轮播图主键ID',
  `title` varchar(128) COLLATE utf8mb4_general_ci NOT NULL COMMENT '轮播标题',
  `subtitle` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '轮播副标题',
  `image_url` varchar(512) COLLATE utf8mb4_general_ci NOT NULL COMMENT '轮播图片地址',
  `tone` varchar(16) COLLATE utf8mb4_general_ci DEFAULT 'dark' COMMENT '视觉色调',
  `target_type` varchar(32) COLLATE utf8mb4_general_ci DEFAULT 'demand' COMMENT '跳转目标类型',
  `target_id` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '跳转目标ID',
  `sort` int NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态 1启用0停用',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of banners
-- ----------------------------
BEGIN;
INSERT INTO `banners` VALUES (1, '无人机作业，一键撮合', '飞防、巡检、播撒、高空作业，快速匹配专业飞手', '/assets/banners/banner-1.jpg', 'dark', 'demand', 'task-1', 40, 1, 1791803935000);
INSERT INTO `banners` VALUES (2, '发一单，飞手来接单', '发布作业需求，附近专业飞手快速响应', '/assets/banners/banner-2.jpg', 'dark', 'demand', 'order-4', 30, 1, 1791803935000);
INSERT INTO `banners` VALUES (3, '植保作业小贴士', '作业前确认面积、作物和天气，效率更高', '/assets/banners/banner-3.jpg', 'light', 'demand', 'order-3', 20, 1, 1791803935000);
INSERT INTO `banners` VALUES (4, '农田飞防，快速找飞手', '面积、作物、作业时间，简单发布即可匹配', '/assets/banners/banner-4.jpg', 'light', 'demand', 'task-1', 10, 1, 1791803935000);
COMMIT;

-- ----------------------------
-- Table structure for crop_categories
-- ----------------------------
DROP TABLE IF EXISTS `crop_categories`;
CREATE TABLE `crop_categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '作物主键ID',
  `name` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '作物名称',
  `sort` int NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态 1启用0停用',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `code` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '作物编码',
  `icon` varchar(32) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '图标标识',
  `season` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '适用季节',
  `region` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '适用区域',
  `reference_price` double DEFAULT '0' COMMENT '参考价格',
  `description` text COLLATE utf8mb4_general_ci COMMENT '作物说明',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of crop_categories
-- ----------------------------
BEGIN;
INSERT INTO `crop_categories` VALUES (1, '水稻', 10, 1, 1791803935000, 'CRP001', '🌾', '夏秋季', '南方稻区', 0, '水稻飞防作业');
INSERT INTO `crop_categories` VALUES (2, '芒果', 20, 1, 1791803935000, 'CRP002', '🥭', '全年', '海南、广西', 0, '芒果病虫害防治');
INSERT INTO `crop_categories` VALUES (3, '玉米', 30, 1, 1791803935000, 'CRP003', '🌽', '夏秋季', '东北、华北', 0, '玉米飞防作业');
INSERT INTO `crop_categories` VALUES (4, '槟榔', 40, 1, 1791803935000, 'CRP004', '🌴', '全年', '海南', 0, '槟榔病虫害防治');
INSERT INTO `crop_categories` VALUES (5, '香蕉', 50, 1, 1791803935000, 'CRP005', '🍌', '全年', '海南、广东', 0, '香蕉飞防作业');
INSERT INTO `crop_categories` VALUES (6, '蔬菜大棚', 60, 1, 1791803935000, 'CRP006', '🥬', '全年', '全国', 0, '设施蔬菜植保');
COMMIT;

-- ----------------------------
-- Table structure for customers
-- ----------------------------
DROP TABLE IF EXISTS `customers`;
CREATE TABLE `customers` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '需求方主键ID',
  `external_id` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '外部业务编码',
  `nickname` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '需求方昵称',
  `phone` varchar(32) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '联系电话',
  `avatar` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '头像地址',
  `location` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '常驻地区文本',
  `certified` tinyint NOT NULL DEFAULT '0' COMMENT '是否认证',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '账号状态 1启用0停用',
  `gender` tinyint NOT NULL DEFAULT '0' COMMENT '性别 0未知1男2女',
  `wechat_openid` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '微信OpenID',
  `wechat_unionid` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '微信UnionID',
  `first_login_at` bigint unsigned DEFAULT NULL COMMENT '首次登录时间戳',
  `last_login_at` bigint unsigned DEFAULT NULL COMMENT '最近登录时间戳',
  `login_count` int NOT NULL DEFAULT '0' COMMENT '累计登录次数',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL DEFAULT '0' COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `external_id` (`external_id`),
  KEY `idx_customers_status` (`status`),
  KEY `idx_customers_wechat` (`wechat_openid`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of customers
-- ----------------------------
BEGIN;
INSERT INTO `customers` VALUES (1, 'c-1', '海棠区种粮大户·陈先生', '13900000001', '', '三亚市海棠区藤桥镇', 1, 1, 0, NULL, NULL, NULL, NULL, 0, 1791803935000, 0);
INSERT INTO `customers` VALUES (2, 'c-2', '南田农场·黄总', '13900000002', '', '三亚市海棠区南田农场', 0, 1, 0, NULL, NULL, NULL, NULL, 0, 1791803935000, 0);
INSERT INTO `customers` VALUES (3, 'c-1791808475591-g5ye', '微信用户7cVs', '', '', '', 0, 1, 0, 'o9lpt3cEfIiGruQit3dt7Wy97cVs', NULL, 1791808475591, 1792143058232, 22, 1791808475591, 1792143058232);
COMMIT;

-- ----------------------------
-- Table structure for order_flight_tracks
-- ----------------------------
DROP TABLE IF EXISTS `order_flight_tracks`;
CREATE TABLE `order_flight_tracks` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '飞行轨迹主键ID',
  `order_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '关联订单ID',
  `flight_time` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞行时间',
  `work_location` varchar(256) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '作业地点',
  `drone_name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '无人机名称',
  `work_method` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '作业方式',
  `acreage` decimal(12,4) DEFAULT NULL COMMENT '作业面积',
  `total_amount` decimal(12,4) DEFAULT NULL COMMENT '总药量或总量',
  `dosage_per_mu` decimal(12,4) DEFAULT NULL COMMENT '亩均用量',
  `flight_duration` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞行时长',
  `work_target` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '作业对象',
  `pilot_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞手姓名',
  `team_name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '团队名称',
  `field_name` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '地块名称',
  `record_no` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞行记录编号',
  `start_battery` int DEFAULT NULL COMMENT '起始电量',
  `end_battery` int DEFAULT NULL COMMENT '结束电量',
  `battery_sn` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '电池序列号',
  `speed` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞行速度',
  `altitude` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞行高度',
  `row_spacing` decimal(12,4) DEFAULT NULL COMMENT '行距',
  `body_code` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '机身码',
  `field_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '地块ID',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_oft_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=182 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of order_flight_tracks
-- ----------------------------
BEGIN;
INSERT INTO `order_flight_tracks` VALUES (122, 'order-1792047006191-7687', '2026-10-02 18:02:55-18:03:36', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.1200, 3.1400, 26.1800, '00:40', '其它', '张李保', '默认团队', NULL, 'R4140808312', 50, 45, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (123, 'order-1792047006191-7687', '2026-10-02 18:02:46-18:02:55', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.3500, 3.0500, 8.7000, '00:09', '其它', '张李保', '默认团队', NULL, 'R4040695577', 51, 50, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (124, 'order-1792047006191-7687', '2026-10-02 18:02:17-18:02:46', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.3900, 7.3800, 18.9200, '00:28', '其它', '张李保', '默认团队', NULL, 'R3960605389', 56, 51, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (125, 'order-1792047006191-7687', '2026-10-02 18:01:58-18:02:17', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.1600, 4.0900, 25.5400, '00:18', '其它', '张李保', '默认团队', NULL, 'R3860492654', 59, 56, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (126, 'order-1792047006191-7687', '2026-10-02 18:01:38-18:01:58', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.1600, 3.5100, 21.9400, '00:19', '其它', '张李保', '默认团队', NULL, 'R3800425013', 63, 59, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (127, 'order-1792047006191-7687', '2026-10-02 18:01:23-18:01:38', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.3600, 5.1600, 14.3300, '00:15', '其它', '张李保', '默认团队', NULL, 'R3760379919', 66, 63, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (128, 'order-1792047006191-7687', '2026-10-02 18:01:16-18:01:23', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.0200, 1.1300, 56.5000, '00:06', '其它', '张李保', '默认团队', NULL, 'R3680289731', 68, 66, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (129, 'order-1792047006191-7687', '2026-10-02 18:00:44-18:01:16', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.3500, 6.9600, 19.8800, '00:32', '其它', '张李保', '默认团队', NULL, 'R3640244637', 76, 68, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (130, 'order-1792047006191-7687', '2026-10-02 18:00:27-18:00:44', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.1400, 2.0400, 14.5800, '00:16', '其它', '张李保', '默认团队', NULL, 'R3600199543', 80, 76, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (131, 'order-1792047006191-7687', '2026-10-02 18:00:19-18:00:27', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.1100, 2.0400, 18.5600, '00:07', '其它', '张李保', '默认团队', NULL, 'R3540131902', 82, 80, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (132, 'order-1792047006191-7687', '2026-10-02 18:00:07-18:00:19', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.1300, 1.6100, 12.3500, '00:12', '其它', '张李保', '默认团队', NULL, 'R3480064261', 86, 82, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (133, 'order-1792047006191-7687', '2026-10-02 17:59:16-18:00:07', '海南省乐东黎族自治县千家镇835县道', '发财二号T60', '喷洒', 0.1600, 3.3100, 20.6700, '00:51', '其它', '张李保', '默认团队', NULL, 'R3419996620', 99, 86, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (134, 'order-1792047006191-7687', '2026-10-02 11:15:36-11:16:24', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.0000, 0.0000, NULL, '00:48', '其它', '张李保', '默认团队', NULL, 'R4098777963', 41, 34, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (135, 'order-1792047006191-7687', '2026-10-02 11:14:25-11:15:26', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.5400, 5.4100, 10.0200, '01:01', '其它', '张李保', '默认团队', NULL, 'R2094082390', 51, 41, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (136, 'order-1792047006191-7687', '2026-10-02 11:13:32-11:14:25', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.7300, 8.6200, 11.8100, '00:52', '其它', '张李保', '默认团队', NULL, 'R2054037296', 61, 51, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (137, 'order-1792047006191-7687', '2026-10-02 11:13:15-11:13:32', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.5100, 4.4700, 8.7700, '00:16', '其它', '张李保', '默认团队', NULL, 'R2013992202', 65, 61, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (138, 'order-1792047006191-7687', '2026-10-02 11:12:47-11:13:15', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.0100, 1.1100, 110.7000, '00:27', '其它', '张李保', '默认团队', NULL, 'R1953924561', 72, 65, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (139, 'order-1792047006191-7687', '2026-10-02 11:11:07-11:12:47', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.4300, 6.0200, 14.0000, '01:40', '其它', '张李保', '默认团队', NULL, 'R1893856920', 92, 72, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (140, 'order-1792047006191-7687', '2026-10-02 11:08:09-11:09:01', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.0400, 6.1800, 5.9400, '00:52', '其它', '张李保', '默认团队', NULL, 'R3662197177', 22, 9, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (141, 'order-1792047006191-7687', '2026-10-02 11:07:55-11:08:09', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.1900, 2.5400, 13.3800, '00:13', '其它', '张李保', '默认团队', NULL, 'R3542061895', 25, 22, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (142, 'order-1792047006191-7687', '2026-10-02 11:06:38-11:07:55', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.7300, 11.0700, 15.1600, '01:16', '其它', '张李保', '默认团队', NULL, 'R3441949160', 48, 25, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (143, 'order-1792047006191-7687', '2026-10-02 11:06:02-11:06:38', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.1100, 2.0200, 18.3700, '00:36', '其它', '张李保', '默认团队', NULL, 'R3281768784', 59, 48, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (144, 'order-1792047006191-7687', '2026-10-02 11:05:17-11:06:02', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.1200, 3.0200, 25.1700, '00:44', '其它', '张李保', '默认团队', NULL, 'R3161633502', 73, 59, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (145, 'order-1792047006191-7687', '2026-10-02 11:04:31-11:05:17', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.0400, 1.5200, 38.0000, '00:46', '其它', '张李保', '默认团队', NULL, 'R3041498220', 86, 74, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (146, 'order-1792047006191-7687', '2026-10-02 10:59:35-11:00:09', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.0000, 0.3700, NULL, '00:33', '其它', '张李保', '默认团队', NULL, 'R3146505015', 47, 43, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (147, 'order-1792047006191-7687', '2026-10-02 10:59:20-10:59:35', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.3100, 4.6800, 15.1000, '00:15', '其它', '张李保', '默认团队', NULL, 'R3086437374', 50, 47, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (148, 'order-1792047006191-7687', '2026-10-02 10:58:14-10:59:20', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.3200, 6.1600, 19.2500, '01:05', '其它', '张李保', '默认团队', NULL, 'R3046392280', 60, 50, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (149, 'order-1792047006191-7687', '2026-10-02 10:57:06-10:58:14', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.9800, 12.9600, 13.2300, '01:08', '其它', '张李保', '默认团队', NULL, 'R3026369733', 72, 60, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (150, 'order-1792047006191-7687', '2026-10-02 10:55:05-10:57:06', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.5000, 18.9600, 12.6400, '02:01', '其它', '张李保', '默认团队', NULL, 'R2946279545', 100, 72, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (151, 'order-1792047006191-7687', '2026-10-02 10:51:57-10:53:04', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.6600, 6.8400, 10.3600, '01:07', '其它', '张李保', '默认团队', NULL, 'R2881825721', 55, 43, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (152, 'order-1792047006191-7687', '2026-10-02 10:51:28-10:51:57', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.7300, 7.6200, 10.4300, '00:28', '其它', '张李保', '默认团队', NULL, 'R2821758080', 61, 55, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (153, 'order-1792047006191-7687', '2026-10-02 10:50:56-10:51:28', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.8300, 12.3200, 14.8400, '00:32', '其它', '张李保', '默认团队', NULL, 'R2761690439', 70, 61, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (154, 'order-1792047006191-7687', '2026-10-02 10:49:35-10:50:56', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.7500, 17.6500, 10.0900, '01:21', '其它', '张李保', '默认团队', NULL, 'R2701622798', 93, 70, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (155, 'order-1792047006191-7687', '2026-10-02 10:45:46-10:47:37', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.7300, 27.1000, 15.6700, '01:51', '其它', '张李保', '默认团队', NULL, 'R2702118361', 54, 32, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (156, 'order-1792047006191-7687', '2026-10-02 10:43:43-10:45:46', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.4400, 21.5400, 14.9600, '02:03', '其它', '张李保', '默认团队', NULL, 'R2642050720', 93, 54, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (157, 'order-1792047006191-7687', '2026-10-02 10:30:36-10:32:31', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 3.1500, 31.4200, 9.9700, '01:55', '其它', '张李保', '默认团队', NULL, 'R0548492593', 73, 55, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (158, 'order-1792047006191-7687', '2026-10-02 10:28:44-10:30:36', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.8200, 12.7100, 15.5000, '01:52', '其它', '张李保', '默认团队', NULL, 'R0488424952', 100, 74, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (159, 'order-1792047006191-7687', '2026-10-02 10:25:22-10:26:01', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.3600, 2.8400, 7.8900, '00:39', '其它', '张李保', '默认团队', NULL, 'R6779419958', 14, 6, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (160, 'order-1792047006191-7687', '2026-10-02 10:24:48-10:25:22', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.5800, 4.8000, 8.2800, '00:33', '其它', '张李保', '默认团队', NULL, 'R6719352317', 22, 14, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (161, 'order-1792047006191-7687', '2026-10-02 10:24:16-10:24:48', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.6600, 7.6900, 11.6400, '00:31', '其它', '张李保', '默认团队', NULL, 'R6579194488', 30, 22, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (162, 'order-1792047006191-7687', '2026-10-02 10:23:20-10:24:16', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.8000, 9.8400, 12.3000, '00:56', '其它', '张李保', '默认团队', NULL, 'R6499104300', 47, 30, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (163, 'order-1792047006191-7687', '2026-10-02 10:20:56-10:23:19', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.5500, 13.3500, 8.6100, '02:23', '其它', '张李保', '默认团队', NULL, 'R6479081753', 100, 47, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (164, 'order-1792047006191-7687', '2026-10-02 10:15:50-10:17:07', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.6700, 14.1000, 8.4400, '01:17', '其它', '张李保', '默认团队', NULL, 'R0649113205', 27, 14, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (165, 'order-1792047006191-7687', '2026-10-02 10:14:52-10:15:49', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.9000, 8.1700, 9.0800, '00:57', '其它', '张李保', '默认团队', NULL, 'R0549000470', 41, 27, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (166, 'order-1792047006191-7687', '2026-10-02 10:14:14-10:14:52', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.5700, 14.9600, 9.5300, '00:38', '其它', '张李保', '默认团队', NULL, 'R0428865188', 51, 41, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (167, 'order-1792047006191-7687', '2026-10-02 10:13:33-10:14:13', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.3500, 3.7600, 10.7500, '00:40', '其它', '张李保', '默认团队', NULL, 'R0348775000', 65, 51, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (168, 'order-1792047006191-7687', '2026-10-02 10:12:14-10:13:33', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.7800, 7.8400, 10.0500, '01:19', '其它', '张李保', '默认团队', NULL, 'R0248662265', 91, 65, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (169, 'order-1792047006191-7687', '2026-10-02 10:08:41-10:09:30', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.7700, 4.5000, 5.8500, '00:48', '其它', '张李保', '默认团队', NULL, 'R6368734591', 54, 48, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (170, 'order-1792047006191-7687', '2026-10-02 10:08:11-10:08:41', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.4700, 3.6700, 7.8200, '00:30', '其它', '张李保', '默认团队', NULL, 'R6288644403', 59, 54, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (171, 'order-1792047006191-7687', '2026-10-02 10:06:52-10:08:11', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 4.7500, 33.5900, 7.0700, '01:19', '其它', '张李保', '默认团队', NULL, 'R6228576762', 75, 59, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (172, 'order-1792047006191-7687', '2026-10-02 10:06:38-10:06:52', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.1200, 2.2400, 18.6300, '00:13', '其它', '张李保', '默认团队', NULL, 'R6148486574', 79, 75, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (173, 'order-1792047006191-7687', '2026-10-02 10:05:19-10:06:38', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.2200, 4.0500, 18.4300, '01:19', '其它', '张李保', '默认团队', NULL, 'R6108441480', 100, 79, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (174, 'order-1792047006191-7687', '2026-10-02 09:59:39-10:00:51', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.0000, 0.0000, NULL, '01:12', '其它', '张李保', '默认团队', NULL, 'R6745755613', 68, 56, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (175, 'order-1792047006191-7687', '2026-10-02 09:24:55-09:27:24', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.1700, 13.8900, 11.8700, '02:29', '其它', '张李保', '默认团队', NULL, 'R2526412447', 100, 71, '78FPM1AHA003VD', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (176, 'order-1792047006191-7687', '2026-10-02 09:21:30-09:22:16', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.4200, 4.6300, 11.0200, '00:46', '其它', '张李保', '默认团队', NULL, 'R4124313273', 35, 29, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (177, 'order-1792047006191-7687', '2026-10-02 09:20:34-09:21:30', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.5100, 6.3300, 12.4100, '00:55', '其它', '张李保', '默认团队', NULL, 'R4044223085', 44, 35, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (178, 'order-1792047006191-7687', '2026-10-02 09:19:47-09:20:34', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 1.4600, 13.4200, 9.1900, '00:46', '其它', '张李保', '默认团队', NULL, 'R4004177991', 52, 44, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (179, 'order-1792047006191-7687', '2026-10-02 09:19:13-09:19:47', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.5100, 5.3100, 10.4100, '00:33', '其它', '张李保', '默认团队', NULL, 'R3924087803', 60, 52, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (180, 'order-1792047006191-7687', '2026-10-02 09:17:00-09:19:13', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 2.3200, 18.9000, 8.1400, '02:13', '其它', '张李保', '默认团队', NULL, 'R3803952521', 93, 60, '78FPM4RJA11ZJE', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
INSERT INTO `order_flight_tracks` VALUES (181, 'order-1792047006191-7687', '2026-10-02 09:12:10-09:13:03', '海南省三亚市崖州区崖州区直辖119乡道', '发财二号T60', '喷洒', 0.6200, 4.3800, 7.0600, '00:52', '其它', '张李保', '默认团队', NULL, 'R3747316879', 35, 27, '78FKM5CKG239MZ', NULL, NULL, 0.0000, '78KBMAV003006N', NULL, 1792054008752, 1792054008752);
COMMIT;

-- ----------------------------
-- Table structure for order_preparations
-- ----------------------------
DROP TABLE IF EXISTS `order_preparations`;
CREATE TABLE `order_preparations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '订单准备项主键ID',
  `order_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '关联订单ID',
  `title` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '准备项标题',
  `check_types` json DEFAULT NULL COMMENT '检查类型JSON',
  `sort` int NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '完成状态 0未完成1已完成',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_op_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=10 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of order_preparations
-- ----------------------------
BEGIN;
INSERT INTO `order_preparations` VALUES (1, 'order-1791983759405-7386', '确认到达客户指定作业点', '[\"location\"]', 1, 1, 1791989845533, 1791989866730);
INSERT INTO `order_preparations` VALUES (2, 'order-1791983852073-8008', '到达客户指定现场', '[\"location\"]', 1, 1, 1791990656712, 1791990705706);
INSERT INTO `order_preparations` VALUES (3, 'order-1791983852073-8008', '作业前拍照', '[\"photo\"]', 2, 1, 1791990686135, 1791990742953);
INSERT INTO `order_preparations` VALUES (4, 'order-1791983759405-7386', '测试准备项', '[\"location\", \"photo\"]', 1, 0, 1792035771975, 1792035771975);
INSERT INTO `order_preparations` VALUES (7, 'order-1791983820931-1346', '客户指定地点', '[\"location\"]', 1, 1, 1792036775710, 1792038533684);
INSERT INTO `order_preparations` VALUES (8, 'order-1791983820931-1346', '开工前拍照', '[\"photo\"]', 2, 1, 1792036787052, 1792038538997);
INSERT INTO `order_preparations` VALUES (9, 'order-1792047006191-7687', '确认到达客户指定作业地点', '[\"location\", \"photo\"]', 1, 1, 1792053644271, 1792053784519);
COMMIT;

-- ----------------------------
-- Table structure for order_work_data
-- ----------------------------
DROP TABLE IF EXISTS `order_work_data`;
CREATE TABLE `order_work_data` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '作业数据主键ID',
  `order_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '关联订单ID',
  `title` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '数据标题',
  `data_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'image' COMMENT '数据类型',
  `value` text COLLATE utf8mb4_unicode_ci COMMENT '数据值',
  `sort` int NOT NULL DEFAULT '0' COMMENT '排序值',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_owd_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=65 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of order_work_data
-- ----------------------------
BEGIN;
INSERT INTO `order_work_data` VALUES (1, 'order-1791983820931-1346', '作业航迹图', 'image', '/uploads/work/test.jpg', 1, 1792044287435, 1792044287435);
INSERT INTO `order_work_data` VALUES (2, 'order-1791983820931-1346', '飞行数据平台', 'link', 'https://example.com/data/123', 2, 1792044287690, 1792044287690);
INSERT INTO `order_work_data` VALUES (4, 'order-1791983759405-7386', '数据行 2', 'data', '{\"飞行时间\":\"2026-10-02 18:02:46-18:02:55\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.35,\"总量(升/公斤)\":3.05,\"亩用量(升/公斤/亩)\":8.7,\"飞行时长（分:秒）\":\"00:09\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R4040695577\",\"起始电量\":51,\"结束电量\":50,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 2, 1792047294146, 1792047294146);
INSERT INTO `order_work_data` VALUES (5, 'order-1791983759405-7386', '数据行 3', 'data', '{\"飞行时间\":\"2026-10-02 18:02:17-18:02:46\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.39,\"总量(升/公斤)\":7.38,\"亩用量(升/公斤/亩)\":18.92,\"飞行时长（分:秒）\":\"00:28\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3960605389\",\"起始电量\":56,\"结束电量\":51,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 3, 1792047294168, 1792047294168);
INSERT INTO `order_work_data` VALUES (6, 'order-1791983759405-7386', '数据行 4', 'data', '{\"飞行时间\":\"2026-10-02 18:01:58-18:02:17\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.16,\"总量(升/公斤)\":4.09,\"亩用量(升/公斤/亩)\":25.54,\"飞行时长（分:秒）\":\"00:18\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3860492654\",\"起始电量\":59,\"结束电量\":56,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 4, 1792047294185, 1792047294185);
INSERT INTO `order_work_data` VALUES (7, 'order-1791983759405-7386', '数据行 5', 'data', '{\"飞行时间\":\"2026-10-02 18:01:38-18:01:58\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.16,\"总量(升/公斤)\":3.51,\"亩用量(升/公斤/亩)\":21.94,\"飞行时长（分:秒）\":\"00:19\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3800425013\",\"起始电量\":63,\"结束电量\":59,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 5, 1792047294203, 1792047294203);
INSERT INTO `order_work_data` VALUES (8, 'order-1791983759405-7386', '数据行 6', 'data', '{\"飞行时间\":\"2026-10-02 18:01:23-18:01:38\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.36,\"总量(升/公斤)\":5.16,\"亩用量(升/公斤/亩)\":14.33,\"飞行时长（分:秒）\":\"00:15\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3760379919\",\"起始电量\":66,\"结束电量\":63,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 6, 1792047294219, 1792047294219);
INSERT INTO `order_work_data` VALUES (9, 'order-1791983759405-7386', '数据行 7', 'data', '{\"飞行时间\":\"2026-10-02 18:01:16-18:01:23\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.02,\"总量(升/公斤)\":1.13,\"亩用量(升/公斤/亩)\":56.5,\"飞行时长（分:秒）\":\"00:06\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3680289731\",\"起始电量\":68,\"结束电量\":66,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 7, 1792047294236, 1792047294236);
INSERT INTO `order_work_data` VALUES (10, 'order-1791983759405-7386', '数据行 8', 'data', '{\"飞行时间\":\"2026-10-02 18:00:44-18:01:16\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.35,\"总量(升/公斤)\":6.96,\"亩用量(升/公斤/亩)\":19.88,\"飞行时长（分:秒）\":\"00:32\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3640244637\",\"起始电量\":76,\"结束电量\":68,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 8, 1792047294252, 1792047294252);
INSERT INTO `order_work_data` VALUES (11, 'order-1791983759405-7386', '数据行 9', 'data', '{\"飞行时间\":\"2026-10-02 18:00:27-18:00:44\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.14,\"总量(升/公斤)\":2.04,\"亩用量(升/公斤/亩)\":14.58,\"飞行时长（分:秒）\":\"00:16\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3600199543\",\"起始电量\":80,\"结束电量\":76,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 9, 1792047294271, 1792047294271);
INSERT INTO `order_work_data` VALUES (12, 'order-1791983759405-7386', '数据行 10', 'data', '{\"飞行时间\":\"2026-10-02 18:00:19-18:00:27\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.11,\"总量(升/公斤)\":2.04,\"亩用量(升/公斤/亩)\":18.56,\"飞行时长（分:秒）\":\"00:07\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3540131902\",\"起始电量\":82,\"结束电量\":80,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 10, 1792047294287, 1792047294287);
INSERT INTO `order_work_data` VALUES (13, 'order-1791983759405-7386', '数据行 11', 'data', '{\"飞行时间\":\"2026-10-02 18:00:07-18:00:19\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.13,\"总量(升/公斤)\":1.61,\"亩用量(升/公斤/亩)\":12.35,\"飞行时长（分:秒）\":\"00:12\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3480064261\",\"起始电量\":86,\"结束电量\":82,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 11, 1792047294311, 1792047294311);
INSERT INTO `order_work_data` VALUES (14, 'order-1791983759405-7386', '数据行 12', 'data', '{\"飞行时间\":\"2026-10-02 17:59:16-18:00:07\",\"作业地点\":\"海南省乐东黎族自治县千家镇835县道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.16,\"总量(升/公斤)\":3.31,\"亩用量(升/公斤/亩)\":20.67,\"飞行时长（分:秒）\":\"00:51\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3419996620\",\"起始电量\":99,\"结束电量\":86,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 12, 1792047294672, 1792047294672);
INSERT INTO `order_work_data` VALUES (15, 'order-1791983759405-7386', '数据行 13', 'data', '{\"飞行时间\":\"2026-10-02 11:15:36-11:16:24\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0,\"总量(升/公斤)\":0,\"亩用量(升/公斤/亩)\":\"\",\"飞行时长（分:秒）\":\"00:48\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R4098777963\",\"起始电量\":41,\"结束电量\":34,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 13, 1792047294688, 1792047294688);
INSERT INTO `order_work_data` VALUES (16, 'order-1791983759405-7386', '数据行 14', 'data', '{\"飞行时间\":\"2026-10-02 11:14:25-11:15:26\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.54,\"总量(升/公斤)\":5.41,\"亩用量(升/公斤/亩)\":10.02,\"飞行时长（分:秒）\":\"01:01\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2094082390\",\"起始电量\":51,\"结束电量\":41,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 14, 1792047294705, 1792047294705);
INSERT INTO `order_work_data` VALUES (17, 'order-1791983759405-7386', '数据行 15', 'data', '{\"飞行时间\":\"2026-10-02 11:13:32-11:14:25\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.73,\"总量(升/公斤)\":8.62,\"亩用量(升/公斤/亩)\":11.81,\"飞行时长（分:秒）\":\"00:52\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2054037296\",\"起始电量\":61,\"结束电量\":51,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 15, 1792047294722, 1792047294722);
INSERT INTO `order_work_data` VALUES (18, 'order-1791983759405-7386', '数据行 16', 'data', '{\"飞行时间\":\"2026-10-02 11:13:15-11:13:32\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.51,\"总量(升/公斤)\":4.47,\"亩用量(升/公斤/亩)\":8.77,\"飞行时长（分:秒）\":\"00:16\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2013992202\",\"起始电量\":65,\"结束电量\":61,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 16, 1792047294739, 1792047294739);
INSERT INTO `order_work_data` VALUES (19, 'order-1791983759405-7386', '数据行 17', 'data', '{\"飞行时间\":\"2026-10-02 11:12:47-11:13:15\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.01,\"总量(升/公斤)\":1.11,\"亩用量(升/公斤/亩)\":110.7,\"飞行时长（分:秒）\":\"00:27\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R1953924561\",\"起始电量\":72,\"结束电量\":65,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 17, 1792047294755, 1792047294755);
INSERT INTO `order_work_data` VALUES (20, 'order-1791983759405-7386', '数据行 18', 'data', '{\"飞行时间\":\"2026-10-02 11:11:07-11:12:47\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.43,\"总量(升/公斤)\":6.02,\"亩用量(升/公斤/亩)\":14,\"飞行时长（分:秒）\":\"01:40\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R1893856920\",\"起始电量\":92,\"结束电量\":72,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 18, 1792047294774, 1792047294774);
INSERT INTO `order_work_data` VALUES (21, 'order-1791983759405-7386', '数据行 19', 'data', '{\"飞行时间\":\"2026-10-02 11:08:09-11:09:01\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.04,\"总量(升/公斤)\":6.18,\"亩用量(升/公斤/亩)\":5.94,\"飞行时长（分:秒）\":\"00:52\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3662197177\",\"起始电量\":22,\"结束电量\":9,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 19, 1792047295101, 1792047295101);
INSERT INTO `order_work_data` VALUES (22, 'order-1791983759405-7386', '数据行 20', 'data', '{\"飞行时间\":\"2026-10-02 11:07:55-11:08:09\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.19,\"总量(升/公斤)\":2.54,\"亩用量(升/公斤/亩)\":13.38,\"飞行时长（分:秒）\":\"00:13\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3542061895\",\"起始电量\":25,\"结束电量\":22,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 20, 1792047295121, 1792047295121);
INSERT INTO `order_work_data` VALUES (23, 'order-1791983759405-7386', '数据行 21', 'data', '{\"飞行时间\":\"2026-10-02 11:06:38-11:07:55\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.73,\"总量(升/公斤)\":11.07,\"亩用量(升/公斤/亩)\":15.16,\"飞行时长（分:秒）\":\"01:16\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3441949160\",\"起始电量\":48,\"结束电量\":25,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 21, 1792047295140, 1792047295140);
INSERT INTO `order_work_data` VALUES (24, 'order-1791983759405-7386', '数据行 22', 'data', '{\"飞行时间\":\"2026-10-02 11:06:02-11:06:38\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.11,\"总量(升/公斤)\":2.02,\"亩用量(升/公斤/亩)\":18.37,\"飞行时长（分:秒）\":\"00:36\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3281768784\",\"起始电量\":59,\"结束电量\":48,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 22, 1792047295160, 1792047295160);
INSERT INTO `order_work_data` VALUES (25, 'order-1791983759405-7386', '数据行 23', 'data', '{\"飞行时间\":\"2026-10-02 11:05:17-11:06:02\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.12,\"总量(升/公斤)\":3.02,\"亩用量(升/公斤/亩)\":25.17,\"飞行时长（分:秒）\":\"00:44\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3161633502\",\"起始电量\":73,\"结束电量\":59,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 23, 1792047295183, 1792047295183);
INSERT INTO `order_work_data` VALUES (26, 'order-1791983759405-7386', '数据行 24', 'data', '{\"飞行时间\":\"2026-10-02 11:04:31-11:05:17\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.04,\"总量(升/公斤)\":1.52,\"亩用量(升/公斤/亩)\":38,\"飞行时长（分:秒）\":\"00:46\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3041498220\",\"起始电量\":86,\"结束电量\":74,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 24, 1792047295202, 1792047295202);
INSERT INTO `order_work_data` VALUES (27, 'order-1791983759405-7386', '数据行 25', 'data', '{\"飞行时间\":\"2026-10-02 10:59:35-11:00:09\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0,\"总量(升/公斤)\":0.37,\"亩用量(升/公斤/亩)\":\"\",\"飞行时长（分:秒）\":\"00:33\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3146505015\",\"起始电量\":47,\"结束电量\":43,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 25, 1792047295220, 1792047295220);
INSERT INTO `order_work_data` VALUES (28, 'order-1791983759405-7386', '数据行 26', 'data', '{\"飞行时间\":\"2026-10-02 10:59:20-10:59:35\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.31,\"总量(升/公斤)\":4.68,\"亩用量(升/公斤/亩)\":15.1,\"飞行时长（分:秒）\":\"00:15\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3086437374\",\"起始电量\":50,\"结束电量\":47,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 26, 1792047295237, 1792047295237);
INSERT INTO `order_work_data` VALUES (29, 'order-1791983759405-7386', '数据行 27', 'data', '{\"飞行时间\":\"2026-10-02 10:58:14-10:59:20\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.32,\"总量(升/公斤)\":6.16,\"亩用量(升/公斤/亩)\":19.25,\"飞行时长（分:秒）\":\"01:05\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3046392280\",\"起始电量\":60,\"结束电量\":50,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 27, 1792047295255, 1792047295255);
INSERT INTO `order_work_data` VALUES (30, 'order-1791983759405-7386', '数据行 28', 'data', '{\"飞行时间\":\"2026-10-02 10:57:06-10:58:14\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.98,\"总量(升/公斤)\":12.96,\"亩用量(升/公斤/亩)\":13.23,\"飞行时长（分:秒）\":\"01:08\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3026369733\",\"起始电量\":72,\"结束电量\":60,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 28, 1792047295272, 1792047295272);
INSERT INTO `order_work_data` VALUES (31, 'order-1791983759405-7386', '数据行 29', 'data', '{\"飞行时间\":\"2026-10-02 10:55:05-10:57:06\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.5,\"总量(升/公斤)\":18.96,\"亩用量(升/公斤/亩)\":12.64,\"飞行时长（分:秒）\":\"02:01\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2946279545\",\"起始电量\":100,\"结束电量\":72,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 29, 1792047295288, 1792047295288);
INSERT INTO `order_work_data` VALUES (32, 'order-1791983759405-7386', '数据行 30', 'data', '{\"飞行时间\":\"2026-10-02 10:51:57-10:53:04\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.66,\"总量(升/公斤)\":6.84,\"亩用量(升/公斤/亩)\":10.36,\"飞行时长（分:秒）\":\"01:07\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2881825721\",\"起始电量\":55,\"结束电量\":43,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 30, 1792047295305, 1792047295305);
INSERT INTO `order_work_data` VALUES (33, 'order-1791983759405-7386', '数据行 31', 'data', '{\"飞行时间\":\"2026-10-02 10:51:28-10:51:57\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.73,\"总量(升/公斤)\":7.62,\"亩用量(升/公斤/亩)\":10.43,\"飞行时长（分:秒）\":\"00:28\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2821758080\",\"起始电量\":61,\"结束电量\":55,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 31, 1792047295322, 1792047295322);
INSERT INTO `order_work_data` VALUES (34, 'order-1791983759405-7386', '数据行 32', 'data', '{\"飞行时间\":\"2026-10-02 10:50:56-10:51:28\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.83,\"总量(升/公斤)\":12.32,\"亩用量(升/公斤/亩)\":14.84,\"飞行时长（分:秒）\":\"00:32\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2761690439\",\"起始电量\":70,\"结束电量\":61,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 32, 1792047295691, 1792047295691);
INSERT INTO `order_work_data` VALUES (35, 'order-1791983759405-7386', '数据行 33', 'data', '{\"飞行时间\":\"2026-10-02 10:49:35-10:50:56\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.75,\"总量(升/公斤)\":17.65,\"亩用量(升/公斤/亩)\":10.09,\"飞行时长（分:秒）\":\"01:21\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2701622798\",\"起始电量\":93,\"结束电量\":70,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 33, 1792047295709, 1792047295709);
INSERT INTO `order_work_data` VALUES (36, 'order-1791983759405-7386', '数据行 34', 'data', '{\"飞行时间\":\"2026-10-02 10:45:46-10:47:37\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.73,\"总量(升/公斤)\":27.1,\"亩用量(升/公斤/亩)\":15.67,\"飞行时长（分:秒）\":\"01:51\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2702118361\",\"起始电量\":54,\"结束电量\":32,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 34, 1792047295726, 1792047295726);
INSERT INTO `order_work_data` VALUES (37, 'order-1791983759405-7386', '数据行 35', 'data', '{\"飞行时间\":\"2026-10-02 10:43:43-10:45:46\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.44,\"总量(升/公斤)\":21.54,\"亩用量(升/公斤/亩)\":14.96,\"飞行时长（分:秒）\":\"02:03\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2642050720\",\"起始电量\":93,\"结束电量\":54,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 35, 1792047295743, 1792047295743);
INSERT INTO `order_work_data` VALUES (38, 'order-1791983759405-7386', '数据行 36', 'data', '{\"飞行时间\":\"2026-10-02 10:30:36-10:32:31\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":3.15,\"总量(升/公斤)\":31.42,\"亩用量(升/公斤/亩)\":9.97,\"飞行时长（分:秒）\":\"01:55\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R0548492593\",\"起始电量\":73,\"结束电量\":55,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 36, 1792047295760, 1792047295760);
INSERT INTO `order_work_data` VALUES (39, 'order-1791983759405-7386', '数据行 37', 'data', '{\"飞行时间\":\"2026-10-02 10:28:44-10:30:36\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.82,\"总量(升/公斤)\":12.71,\"亩用量(升/公斤/亩)\":15.5,\"飞行时长（分:秒）\":\"01:52\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R0488424952\",\"起始电量\":100,\"结束电量\":74,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 37, 1792047295776, 1792047295776);
INSERT INTO `order_work_data` VALUES (40, 'order-1791983759405-7386', '数据行 38', 'data', '{\"飞行时间\":\"2026-10-02 10:25:22-10:26:01\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.36,\"总量(升/公斤)\":2.84,\"亩用量(升/公斤/亩)\":7.89,\"飞行时长（分:秒）\":\"00:39\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6779419958\",\"起始电量\":14,\"结束电量\":6,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 38, 1792047295798, 1792047295798);
INSERT INTO `order_work_data` VALUES (41, 'order-1791983759405-7386', '数据行 39', 'data', '{\"飞行时间\":\"2026-10-02 10:24:48-10:25:22\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.58,\"总量(升/公斤)\":4.8,\"亩用量(升/公斤/亩)\":8.28,\"飞行时长（分:秒）\":\"00:33\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6719352317\",\"起始电量\":22,\"结束电量\":14,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 39, 1792047295827, 1792047295827);
INSERT INTO `order_work_data` VALUES (42, 'order-1791983759405-7386', '数据行 40', 'data', '{\"飞行时间\":\"2026-10-02 10:24:16-10:24:48\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.66,\"总量(升/公斤)\":7.69,\"亩用量(升/公斤/亩)\":11.64,\"飞行时长（分:秒）\":\"00:31\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6579194488\",\"起始电量\":30,\"结束电量\":22,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 40, 1792047295846, 1792047295846);
INSERT INTO `order_work_data` VALUES (43, 'order-1791983759405-7386', '数据行 41', 'data', '{\"飞行时间\":\"2026-10-02 10:23:20-10:24:16\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.8,\"总量(升/公斤)\":9.84,\"亩用量(升/公斤/亩)\":12.3,\"飞行时长（分:秒）\":\"00:56\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6499104300\",\"起始电量\":47,\"结束电量\":30,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 41, 1792047295864, 1792047295864);
INSERT INTO `order_work_data` VALUES (44, 'order-1791983759405-7386', '数据行 42', 'data', '{\"飞行时间\":\"2026-10-02 10:20:56-10:23:19\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.55,\"总量(升/公斤)\":13.35,\"亩用量(升/公斤/亩)\":8.61,\"飞行时长（分:秒）\":\"02:23\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6479081753\",\"起始电量\":100,\"结束电量\":47,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 42, 1792047295881, 1792047295881);
INSERT INTO `order_work_data` VALUES (45, 'order-1791983759405-7386', '数据行 43', 'data', '{\"飞行时间\":\"2026-10-02 10:15:50-10:17:07\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.67,\"总量(升/公斤)\":14.1,\"亩用量(升/公斤/亩)\":8.44,\"飞行时长（分:秒）\":\"01:17\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R0649113205\",\"起始电量\":27,\"结束电量\":14,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 43, 1792047295902, 1792047295902);
INSERT INTO `order_work_data` VALUES (46, 'order-1791983759405-7386', '数据行 44', 'data', '{\"飞行时间\":\"2026-10-02 10:14:52-10:15:49\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.9,\"总量(升/公斤)\":8.17,\"亩用量(升/公斤/亩)\":9.08,\"飞行时长（分:秒）\":\"00:57\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R0549000470\",\"起始电量\":41,\"结束电量\":27,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 44, 1792047295919, 1792047295919);
INSERT INTO `order_work_data` VALUES (47, 'order-1791983759405-7386', '数据行 45', 'data', '{\"飞行时间\":\"2026-10-02 10:14:14-10:14:52\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.57,\"总量(升/公斤)\":14.96,\"亩用量(升/公斤/亩)\":9.53,\"飞行时长（分:秒）\":\"00:38\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R0428865188\",\"起始电量\":51,\"结束电量\":41,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 45, 1792047295938, 1792047295938);
INSERT INTO `order_work_data` VALUES (48, 'order-1791983759405-7386', '数据行 46', 'data', '{\"飞行时间\":\"2026-10-02 10:13:33-10:14:13\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.35,\"总量(升/公斤)\":3.76,\"亩用量(升/公斤/亩)\":10.75,\"飞行时长（分:秒）\":\"00:40\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R0348775000\",\"起始电量\":65,\"结束电量\":51,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 46, 1792047295955, 1792047295955);
INSERT INTO `order_work_data` VALUES (49, 'order-1791983759405-7386', '数据行 47', 'data', '{\"飞行时间\":\"2026-10-02 10:12:14-10:13:33\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.78,\"总量(升/公斤)\":7.84,\"亩用量(升/公斤/亩)\":10.05,\"飞行时长（分:秒）\":\"01:19\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R0248662265\",\"起始电量\":91,\"结束电量\":65,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 47, 1792047295972, 1792047295972);
INSERT INTO `order_work_data` VALUES (50, 'order-1791983759405-7386', '数据行 48', 'data', '{\"飞行时间\":\"2026-10-02 10:08:41-10:09:30\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.77,\"总量(升/公斤)\":4.5,\"亩用量(升/公斤/亩)\":5.85,\"飞行时长（分:秒）\":\"00:48\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6368734591\",\"起始电量\":54,\"结束电量\":48,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 48, 1792047295990, 1792047295990);
INSERT INTO `order_work_data` VALUES (51, 'order-1791983759405-7386', '数据行 49', 'data', '{\"飞行时间\":\"2026-10-02 10:08:11-10:08:41\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.47,\"总量(升/公斤)\":3.67,\"亩用量(升/公斤/亩)\":7.82,\"飞行时长（分:秒）\":\"00:30\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6288644403\",\"起始电量\":59,\"结束电量\":54,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 49, 1792047296008, 1792047296008);
INSERT INTO `order_work_data` VALUES (52, 'order-1791983759405-7386', '数据行 50', 'data', '{\"飞行时间\":\"2026-10-02 10:06:52-10:08:11\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":4.75,\"总量(升/公斤)\":33.59,\"亩用量(升/公斤/亩)\":7.07,\"飞行时长（分:秒）\":\"01:19\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6228576762\",\"起始电量\":75,\"结束电量\":59,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 50, 1792047296025, 1792047296025);
INSERT INTO `order_work_data` VALUES (53, 'order-1791983759405-7386', '数据行 51', 'data', '{\"飞行时间\":\"2026-10-02 10:06:38-10:06:52\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.12,\"总量(升/公斤)\":2.24,\"亩用量(升/公斤/亩)\":18.63,\"飞行时长（分:秒）\":\"00:13\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6148486574\",\"起始电量\":79,\"结束电量\":75,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 51, 1792047296041, 1792047296041);
INSERT INTO `order_work_data` VALUES (54, 'order-1791983759405-7386', '数据行 52', 'data', '{\"飞行时间\":\"2026-10-02 10:05:19-10:06:38\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.22,\"总量(升/公斤)\":4.05,\"亩用量(升/公斤/亩)\":18.43,\"飞行时长（分:秒）\":\"01:19\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6108441480\",\"起始电量\":100,\"结束电量\":79,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 52, 1792047296058, 1792047296058);
INSERT INTO `order_work_data` VALUES (55, 'order-1791983759405-7386', '数据行 53', 'data', '{\"飞行时间\":\"2026-10-02 09:59:39-10:00:51\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0,\"总量(升/公斤)\":0,\"亩用量(升/公斤/亩)\":\"\",\"飞行时长（分:秒）\":\"01:12\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R6745755613\",\"起始电量\":68,\"结束电量\":56,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 53, 1792047296074, 1792047296074);
INSERT INTO `order_work_data` VALUES (56, 'order-1791983759405-7386', '数据行 54', 'data', '{\"飞行时间\":\"2026-10-02 09:24:55-09:27:24\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.17,\"总量(升/公斤)\":13.89,\"亩用量(升/公斤/亩)\":11.87,\"飞行时长（分:秒）\":\"02:29\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R2526412447\",\"起始电量\":100,\"结束电量\":71,\"电池SN\":\"78FPM1AHA003VD\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 54, 1792047296093, 1792047296093);
INSERT INTO `order_work_data` VALUES (57, 'order-1791983759405-7386', '数据行 55', 'data', '{\"飞行时间\":\"2026-10-02 09:21:30-09:22:16\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.42,\"总量(升/公斤)\":4.63,\"亩用量(升/公斤/亩)\":11.02,\"飞行时长（分:秒）\":\"00:46\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R4124313273\",\"起始电量\":35,\"结束电量\":29,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 55, 1792047296110, 1792047296110);
INSERT INTO `order_work_data` VALUES (58, 'order-1791983759405-7386', '数据行 56', 'data', '{\"飞行时间\":\"2026-10-02 09:20:34-09:21:30\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.51,\"总量(升/公斤)\":6.33,\"亩用量(升/公斤/亩)\":12.41,\"飞行时长（分:秒）\":\"00:55\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R4044223085\",\"起始电量\":44,\"结束电量\":35,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 56, 1792047296127, 1792047296127);
INSERT INTO `order_work_data` VALUES (59, 'order-1791983759405-7386', '数据行 57', 'data', '{\"飞行时间\":\"2026-10-02 09:19:47-09:20:34\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":1.46,\"总量(升/公斤)\":13.42,\"亩用量(升/公斤/亩)\":9.19,\"飞行时长（分:秒）\":\"00:46\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R4004177991\",\"起始电量\":52,\"结束电量\":44,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 57, 1792047296143, 1792047296143);
INSERT INTO `order_work_data` VALUES (60, 'order-1791983759405-7386', '数据行 58', 'data', '{\"飞行时间\":\"2026-10-02 09:19:13-09:19:47\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.51,\"总量(升/公斤)\":5.31,\"亩用量(升/公斤/亩)\":10.41,\"飞行时长（分:秒）\":\"00:33\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3924087803\",\"起始电量\":60,\"结束电量\":52,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 58, 1792047296162, 1792047296162);
INSERT INTO `order_work_data` VALUES (61, 'order-1791983759405-7386', '数据行 59', 'data', '{\"飞行时间\":\"2026-10-02 09:17:00-09:19:13\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":2.32,\"总量(升/公斤)\":18.9,\"亩用量(升/公斤/亩)\":8.14,\"飞行时长（分:秒）\":\"02:13\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3803952521\",\"起始电量\":93,\"结束电量\":60,\"电池SN\":\"78FPM4RJA11ZJE\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 59, 1792047296178, 1792047296178);
INSERT INTO `order_work_data` VALUES (62, 'order-1791983759405-7386', '数据行 60', 'data', '{\"飞行时间\":\"2026-10-02 09:12:10-09:13:03\",\"作业地点\":\"海南省三亚市崖州区崖州区直辖119乡道\",\"植保机名称\":\"发财二号T60\",\"作业方式\":\"喷洒\",\"作业面积\":0.62,\"总量(升/公斤)\":4.38,\"亩用量(升/公斤/亩)\":7.06,\"飞行时长（分:秒）\":\"00:52\",\"作业对象\":\"其它\",\"飞手名称\":\"张李保\",\"团队名称\":\"默认团队\",\"地块名称\":\"\",\"飞行记录编号\":\"R3747316879\",\"起始电量\":35,\"结束电量\":27,\"电池SN\":\"78FKM5CKG239MZ\",\"速度\":\"\",\"高度\":\"\",\"行距\":0,\"机身码\":\"78KBMAV003006N\",\"地块ID\":\"\"}', 60, 1792047296196, 1792047296196);
INSERT INTO `order_work_data` VALUES (64, 'order-1792047006191-7687', '轨迹图', 'image', '/uploads/work/1792053958857-58a1d56c4c1b7d8b.png', 0, 1792053960543, 1792053960543);
COMMIT;

-- ----------------------------
-- Table structure for orders
-- ----------------------------
DROP TABLE IF EXISTS `orders`;
CREATE TABLE `orders` (
  `id` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '订单ID',
  `customer_id` bigint unsigned DEFAULT NULL COMMENT '需求方ID',
  `location_id` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '位置或地块ID',
  `location_name` varchar(255) COLLATE utf8mb4_general_ci NOT NULL COMMENT '作业地点名称',
  `crop` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '作物名称',
  `acreage` double NOT NULL DEFAULT '0' COMMENT '作业面积',
  `service_type` varchar(32) COLLATE utf8mb4_general_ci NOT NULL COMMENT '服务类型',
  `price` double DEFAULT NULL COMMENT '订单价格或单价',
  `note` text COLLATE utf8mb4_general_ci COMMENT '订单备注',
  `status` varchar(32) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'pending_quote' COMMENT '订单状态',
  `pilot_name` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '飞手姓名',
  `pilot_id` bigint unsigned DEFAULT NULL COMMENT '飞手ID',
  `selected_quote_price` double DEFAULT NULL COMMENT '中标报价金额',
  `quotes_count` int NOT NULL DEFAULT '0' COMMENT '报价人数',
  `can_edit` tinyint NOT NULL DEFAULT '1' COMMENT '是否允许需求方编辑',
  `featured` tinyint NOT NULL DEFAULT '0' COMMENT '是否平台推荐',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL COMMENT '更新时间戳',
  `location_markers` text COLLATE utf8mb4_general_ci COMMENT '地图标记点JSON',
  `location_polygons` text COLLATE utf8mb4_general_ci COMMENT '地图区域JSON',
  `location_lng` decimal(10,7) DEFAULT NULL COMMENT '作业位置经度',
  `location_lat` decimal(10,7) DEFAULT NULL COMMENT '作业位置纬度',
  `location_polygon` text COLLATE utf8mb4_general_ci COMMENT '框选作业区域多边形坐标(JSON)',
  `customer_requirement` text COLLATE utf8mb4_general_ci COMMENT '客户补充要求',
  `creator_type` varchar(16) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'admin' COMMENT '发布来源(admin=平台官方发布 customer=需求方小程序发布)',
  `creator_name` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '发布方名称',
  PRIMARY KEY (`id`),
  KEY `idx_orders_status` (`status`),
  KEY `idx_orders_customer` (`customer_id`),
  KEY `idx_orders_pilot` (`pilot_id`),
  KEY `idx_orders_featured` (`featured`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of orders
-- ----------------------------
BEGIN;
INSERT INTO `orders` VALUES ('order-1791983163646-2042', 1, 'loc-1017', '测试地块', '水稻', 26, '飞防', 95, '', 'completed', '飞手7cVs', 6, NULL, 0, 1, 0, 1791983163646, 1791983163698, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1791983242127-7217', 1, 'loc-4859', '报告测试地块', '玉米', 42, '播撒', 88, '', 'completed', '飞手7cVs', 6, NULL, 0, 1, 0, 1791983242127, 1791983242177, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1791983759405-7386', 3, 'loc-1460', '三亚崖州区', '水稻', 22, '农业飞防', 220, '一口价，先到先得', 'completed', '飞手7cVs', 6, 220, 1, 0, 0, 1791983759405, 1792032487162, '', '', NULL, NULL, NULL, '准时抵达，准时作业', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1791983820931-1346', 1, 'loc-8279', '三亚市吉阳区', '芒果', 10, '农业吊运', 2000, '正常作业', 'completed', '飞手7cVs', 6, 2000, 0, 0, 1, 1791983820931, 1792043255642, '', '', NULL, NULL, NULL, '正常作业', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1791983852073-8008', 3, 'loc-2420', '三亚市天涯区', '香蕉', 500, '植保巡检', NULL, '价低者的', 'pending_start', '飞手7cVs', 6, 6.7, 1, 0, 0, 1791983852073, 1792069526599, '', '', NULL, NULL, NULL, '价低者的', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792046896158-9769', 3, 'loc-7290', '三亚市崖州区水街地块', '玉米', 870, '播撒作业', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792046896158, 1792046896158, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792047006191-7687', 3, 'loc-5566', '临高县美郎村附近', '芒果', 300, '农业飞防', 2400, '', 'completed', '飞手7cVs', 6, 2400, 1, 0, 0, 1792047006191, 1792054028202, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792077541413-9315', 3, 'loc-6976', '大厂地区', '水稻', 100, '农业飞防', NULL, '低价接', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792077541413, 1792077541413, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792078293738-5575', 3, 'loc-8225', '小厂地区', '玉米', 1110, '播撒作业', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792078293738, 1792078293738, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792079305097-6162', 3, 'loc-3906', '小地块', '槟榔', 10, '植保巡检', 500, '', 'pending_quote', '', NULL, NULL, 1, 1, 0, 1792079305097, 1792079323224, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792121813459-1249', 3, 'loc-1335', '三亚崖州区', '槟榔', 100, '播撒作业', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792121813459, 1792121813459, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792121964130-4474', NULL, 'loc-3515', '陵水土桥洋地区高标准农田', '芒果', 320, '播撒作业', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792121964130, 1792125775991, '[]', '[[[109.470166,18.3008724],[109.4703376,18.3000372],[109.4735134,18.3005872],[109.4734597,18.3014327]]]', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792137137846-7349', NULL, 'loc-2734', '新订单', '芒果', 101, '农业飞防', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792137137846, 1792137137846, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792137205205-7574', NULL, 'loc-5187', '测试', '玉米', 10, '农业飞防', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792137205205, 1792137205205, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792142007481-1145', NULL, 'loc-7958', '三亚崖州', '水稻', 10, '农业飞防', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792142007481, 1792142007481, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
INSERT INTO `orders` VALUES ('order-1792142042352-4261', NULL, 'loc-1269', '三亚市吉阳区', '水稻', 100, '植保巡检', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792142042352, 1792142042352, '', '', NULL, NULL, NULL, '', 'admin', '官方发布');
COMMIT;

-- ----------------------------
-- Table structure for pilot_organizations
-- ----------------------------
DROP TABLE IF EXISTS `pilot_organizations`;
CREATE TABLE `pilot_organizations` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '飞手组织主键ID',
  `org_code` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '组织业务编码',
  `name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '组织名称',
  `intro` text COLLATE utf8mb4_unicode_ci COMMENT '组织简介',
  `avatar` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '组织头像或封面',
  `photos` text COLLATE utf8mb4_unicode_ci COMMENT '组织图片JSON或文本',
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '组织地址',
  `business_license` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '营业执照图片',
  `contact_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '联系人姓名',
  `contact_phone` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '联系人电话',
  `pilot_count` int NOT NULL DEFAULT '0' COMMENT '关联飞手数量',
  `sort` int NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '组织状态 1启用0停用',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL DEFAULT '0' COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `org_code` (`org_code`),
  KEY `idx_org_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of pilot_organizations
-- ----------------------------
BEGIN;
INSERT INTO `pilot_organizations` VALUES (1, 'ORG682640', '绿野飞手合作社', '专注东北大田植保', '', '[]', '黑龙江哈尔滨', '', '王总', '13800000001', 2, 1, 1, 1791974682640, 1792077681851);
INSERT INTO `pilot_organizations` VALUES (2, 'ORG191688', '测试组织', '组织简介', '/uploads/general/1791975165540-aef4865257781b4f.jpeg', '[\"/uploads/general/1791975176265-6c33884795684fb9.jpeg\"]', '海南三亚崖州区', '/uploads/general/1791975172765-02651e23da62406e.jpeg', '孙亮', '18136228372', 1, 0, 1, 1791975191688, 1791975234372);
COMMIT;

-- ----------------------------
-- Table structure for pilots
-- ----------------------------
DROP TABLE IF EXISTS `pilots`;
CREATE TABLE `pilots` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '飞手主键ID',
  `external_id` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '外部业务编码',
  `type` varchar(32) COLLATE utf8mb4_general_ci NOT NULL DEFAULT 'platformPilot' COMMENT '飞手类型',
  `name` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '飞手姓名',
  `organization` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '组织备注或组织名称',
  `pilot_organization_id` bigint unsigned DEFAULT NULL COMMENT '关联飞手组织ID',
  `phone` varchar(32) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '联系电话',
  `certified` tinyint NOT NULL DEFAULT '0' COMMENT '是否已认证',
  `certificates` text COLLATE utf8mb4_general_ci COMMENT '证书图片及类型JSON',
  `age` int DEFAULT NULL COMMENT '年龄',
  `experience_years` int DEFAULT NULL COMMENT '从业经验年数',
  `rating` varchar(16) COLLATE utf8mb4_general_ci DEFAULT '4.8' COMMENT '飞手评分',
  `latitude` double DEFAULT NULL COMMENT '常驻纬度',
  `longitude` double DEFAULT NULL COMMENT '常驻经度',
  `subtitle` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '飞手简介副标题',
  `tags` json DEFAULT NULL COMMENT '飞手标签JSON',
  `avatar` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '飞手头像地址',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '账号状态 1启用0停用',
  `is_vip` tinyint NOT NULL DEFAULT '0' COMMENT '是否VIP飞手',
  `gender` tinyint NOT NULL DEFAULT '0' COMMENT '性别 0未知1男2女',
  `certification_apply_mode` varchar(16) COLLATE utf8mb4_general_ci DEFAULT 'none' COMMENT '认证申请方式',
  `certification_status` varchar(32) COLLATE utf8mb4_general_ci DEFAULT 'none' COMMENT '认证审核状态',
  `certification_note` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '认证备注或审核说明',
  `certification_submitted_at` bigint unsigned DEFAULT NULL COMMENT '认证提交时间戳',
  `certification_reviewed_at` bigint unsigned DEFAULT NULL COMMENT '认证审核时间戳',
  `certification_region` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '常驻地区文本',
  `certification_intro` text COLLATE utf8mb4_general_ci COMMENT '认证资料中的个人简介',
  `id_card_front` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '身份证正面图片',
  `id_card_back` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '身份证反面图片',
  `wechat_openid` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '微信OpenID',
  `wechat_unionid` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '微信UnionID',
  `first_login_at` bigint unsigned DEFAULT NULL COMMENT '首次登录时间戳',
  `last_login_at` bigint unsigned DEFAULT NULL COMMENT '最近登录时间戳',
  `login_count` int NOT NULL DEFAULT '0' COMMENT '累计登录次数',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL DEFAULT '0' COMMENT '更新时间戳',
  `location` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external_id` (`external_id`),
  KEY `idx_pilots_status` (`status`),
  KEY `idx_pilots_wechat` (`wechat_openid`),
  KEY `idx_pilots_org` (`pilot_organization_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of pilots
-- ----------------------------
BEGIN;
INSERT INTO `pilots` VALUES (1, 'r1', 'platformPilot', '平台飞手·王师傅', '叫个飞手 · 三亚直营队', NULL, '13800000001', 1, NULL, 36, 8, '4.9', 18.31842, 109.6088, '距您3.2km，可飞防/播撒，30分钟内可到场', '[\"平台保障\", \"认证飞手\"]', '/assets/map/avatar-platform.png', 1, 1, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 0, NULL);
INSERT INTO `pilots` VALUES (2, 'r2', 'orgPilot', '社会飞手·李师傅', '海棠区合作飞防队', 1, '13800000002', 0, '[{\"type\":\"caac\",\"url\":\"https://example.com/caac.jpg\"},{\"type\":\"djisdk\",\"url\":\"https://example.com/dji.jpg\"}]', 41, 6, '4.8', 18.30995, 109.62241, '距您5.1km，擅长丘陵地块飞防', '[\"个人飞手\", \"有保险\"]', '/assets/map/avatar-social.png', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 1791974694273, NULL);
INSERT INTO `pilots` VALUES (3, 'r3', 'platformPilot', '平台飞手·陈队长', '叫个飞手 · 海棠保障站', NULL, '13800000003', 1, NULL, 33, 9, '4.9', 18.32531, 109.63254, '距您6.4km，可测绘/巡检，团队作业', '[\"平台保障\", \"测绘经验\"]', '/assets/map/avatar-platform.png', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 0, NULL);
INSERT INTO `pilots` VALUES (4, 'r4', 'socialPilot', '社会飞手·周师傅', '藤桥镇个体飞手', NULL, '13800000004', 0, NULL, 29, 4, '4.7', 18.30036, 109.59944, '距您4.4km，今日空档可接播撒', '[\"个人飞手\", \"播撒经验\"]', '/assets/map/avatar-social.png', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 0, NULL);
INSERT INTO `pilots` VALUES (5, 'r5', 'platformPilot', '平台飞手·黄师傅', '叫个飞手 · 应急调度组', NULL, '13800000005', 1, NULL, 38, 11, '5.0', 18.31412, 109.64187, '距您7.2km，可吊运/植保，支持夜间响应', '[\"平台保障\", \"夜间值守\"]', '/assets/map/avatar-platform.png', 1, 1, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 0, NULL);
INSERT INTO `pilots` VALUES (8, 'p-1792075582884-1ko6', 'socialPilot', '飞手7cVs', '绿野飞手合作社', 1, '18136228372', 1, '[{\"type\":\"other\",\"url\":\"/uploads/general/1792075635314-c396fde84ce3d00e.jpeg\",\"name\":\"\"},{\"type\":\"other\",\"url\":\"/uploads/general/1792075635338-f3463bbeee420fcf.jpg\",\"name\":\"\"}]', 18, 1, '4.8', NULL, NULL, '认证资料待审核，请耐心等待电话通知', '[]', 'http://tmp/gHHapgr9ED4l7ad56b7a164896b6ed737c5de22a6d7c.jpeg', 1, 0, 0, 'self', 'approved', '飞手自行认证资料已提交，等待人工审查', 1792077655719, NULL, '北京市 北京市 东城区', '', '/uploads/general/1792077647041-f0fdaad362375063.jpg', '/uploads/general/1792077651376-6b95b8582860e70d.jpeg', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', '', 1792075582884, 1792143088214, 49, 1792075582884, 1792143088214, '');
COMMIT;

-- ----------------------------
-- Table structure for prep_check_records
-- ----------------------------
DROP TABLE IF EXISTS `prep_check_records`;
CREATE TABLE `prep_check_records` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '准备检查记录主键ID',
  `order_preparation_id` bigint unsigned NOT NULL COMMENT '订单准备项ID',
  `order_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '订单ID',
  `pilot_id` bigint unsigned DEFAULT NULL COMMENT '飞手ID',
  `check_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '检查类型',
  `result` json DEFAULT NULL COMMENT '检查结果JSON',
  `status` tinyint NOT NULL DEFAULT '0' COMMENT '记录状态',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_pcr_op` (`order_preparation_id`),
  KEY `idx_pcr_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of prep_check_records
-- ----------------------------
BEGIN;
INSERT INTO `prep_check_records` VALUES (1, 1, 'order-1791983759405-7386', NULL, 'location', '{\"address\": \"三亚市崖州区\", \"latitude\": 18.25, \"longitude\": 109.5}', 1, 1791989866730, 1791989866730);
INSERT INTO `prep_check_records` VALUES (2, 2, 'order-1791983852073-8008', 6, 'location', '{\"address\": \"经纬度 109.17186,18.35753\", \"latitude\": 18.35753, \"longitude\": 109.17186}', 1, 1791990705706, 1791990705706);
INSERT INTO `prep_check_records` VALUES (3, 3, 'order-1791983852073-8008', 6, 'photo', '{\"url\": \"/uploads/prep/1791990742906-3687de1594d1c753.jpeg\"}', 1, 1791990742953, 1791990742953);
INSERT INTO `prep_check_records` VALUES (4, 7, 'order-1791983820931-1346', 6, 'location', '{\"address\": \"经纬度 109.17186,18.35753\", \"latitude\": 18.35753, \"longitude\": 109.17186}', 1, 1792038533684, 1792038533684);
INSERT INTO `prep_check_records` VALUES (5, 8, 'order-1791983820931-1346', 6, 'photo', '{\"url\": \"/uploads/prep/1792038538948-de2df205a577060a.jpeg\"}', 1, 1792038538997, 1792038538997);
INSERT INTO `prep_check_records` VALUES (6, 9, 'order-1792047006191-7687', 6, 'location', '{\"address\": \"经纬度 109.17186,18.35753\", \"latitude\": 18.35753, \"longitude\": 109.17186}', 1, 1792053774823, 1792053774823);
INSERT INTO `prep_check_records` VALUES (7, 9, 'order-1792047006191-7687', 6, 'photo', '{\"url\": \"/uploads/prep/1792053784483-4a7c94108cbb0717.jpeg\"}', 1, 1792053784519, 1792053784519);
COMMIT;

-- ----------------------------
-- Table structure for prep_templates
-- ----------------------------
DROP TABLE IF EXISTS `prep_templates`;
CREATE TABLE `prep_templates` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '准备模板主键ID',
  `title` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '准备项标题',
  `description` text COLLATE utf8mb4_unicode_ci COMMENT '准备项说明',
  `check_types` json DEFAULT NULL COMMENT '检查类型JSON',
  `sort` int NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态 1启用0停用',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for quotes
-- ----------------------------
DROP TABLE IF EXISTS `quotes`;
CREATE TABLE `quotes` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '报价主键ID',
  `order_id` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '关联订单ID',
  `pilot_id` bigint unsigned DEFAULT NULL COMMENT '飞手ID',
  `pilot_name` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '飞手姓名',
  `type_label` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '报价类型说明',
  `distance` varchar(16) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '距离提示',
  `score` varchar(16) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '飞手评分快照',
  `price` double NOT NULL COMMENT '报价金额',
  `arrival_hint` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '到场说明',
  `tags` json DEFAULT NULL COMMENT '报价标签JSON',
  `is_won` tinyint NOT NULL DEFAULT '0' COMMENT '是否中标',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_quotes_order` (`order_id`),
  KEY `idx_quotes_pilot` (`pilot_id`)
) ENGINE=InnoDB AUTO_INCREMENT=17 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of quotes
-- ----------------------------
BEGIN;
INSERT INTO `quotes` VALUES (1, 'order-1', 1, '平台保障飞手·王师傅', '优先保障', '3.2km', '4.9', 980, '预计1小时内电话确认', '[\"已认证\", \"平台保障\", \"2架无人机\"]', 0, 1791803935000);
INSERT INTO `quotes` VALUES (2, 'order-1', 2, '社会飞手·李师傅', '综合性价比', '5.1km', '4.8', 920, '预计2小时内电话确认', '[\"有保险\", \"丘陵经验\"]', 0, 1791803935000);
INSERT INTO `quotes` VALUES (3, 'order-2', 4, '社会飞手·周师傅', '最快响应', '4.4km', '4.7', 560, '预计30分钟内电话确认', '[\"个人飞手\", \"巡检经验\"]', 0, 1791803935000);
INSERT INTO `quotes` VALUES (4, 'order-4', 5, '平台飞手·黄师傅', '平台优先', '7.2km', '5.0', 1180, '平台已完成电话确认', '[\"平台保障\", \"直营队\"]', 0, 1791803935000);
INSERT INTO `quotes` VALUES (5, 'order-4', 1, '平台飞手·王师傅', '已回访', '3.2km', '4.9', 1120, '已等待你确认作业信息', '[\"已认证\", \"当天可开工\"]', 1, 1791803935000);
INSERT INTO `quotes` VALUES (6, 'order-4', 2, '社会飞手·李师傅', '备选报价', '5.1km', '4.8', 1060, '1小时内可到场', '[\"个人飞手\", \"丘陵经验\"]', 0, 1791803935000);
INSERT INTO `quotes` VALUES (7, 'order-1791968391719-4714', 1, '测试飞手', '报价', '', '4.8', 8.5, '', '[]', 0, 1791976636716);
INSERT INTO `quotes` VALUES (8, 'order-3', 6, '飞手7cVs', '一口价抢单', '', '4.8', 1280, '', '[]', 1, 1791976744164);
INSERT INTO `quotes` VALUES (9, 'order-1791970850273-1912', 6, '飞手7cVs', '报价', '', '4.8', 3, '', '[]', 0, 1791976767361);
INSERT INTO `quotes` VALUES (10, 'order-3', 6, '飞手7cVs', '一口价抢单', '', '4.8', 1280, '', '[]', 0, 1791979331429);
INSERT INTO `quotes` VALUES (11, 'order-3', 6, '飞手7cVs', '一口价抢单', '', '4.8', 1280, '', '[]', 0, 1791983510880);
INSERT INTO `quotes` VALUES (12, 'order-1791968391719-4714', 6, '飞手7cVs', '一口价抢单', '', '4.8', 1000, '', '[]', 0, 1791983593450);
INSERT INTO `quotes` VALUES (13, 'order-1791983759405-7386', 6, '飞手7cVs', '一口价抢单', '', '4.8', 220, '', '[]', 1, 1791983968247);
INSERT INTO `quotes` VALUES (14, 'order-1791983852073-8008', 6, '飞手7cVs', '报价', '', '4.8', 6.7, '', '[]', 1, 1791984360690);
INSERT INTO `quotes` VALUES (15, 'order-1792047006191-7687', 6, '飞手7cVs', '一口价抢单', '', '4.8', 2400, '', '[]', 1, 1792053420274);
INSERT INTO `quotes` VALUES (16, 'order-1792079305097-6162', 8, '飞手7cVs', '一口价抢单', '', '4.8', 500, '', '[]', 0, 1792079323219);
COMMIT;

-- ----------------------------
-- Table structure for reports
-- ----------------------------
DROP TABLE IF EXISTS `reports`;
CREATE TABLE `reports` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '报告主键ID',
  `order_id` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '关联订单ID',
  `pilot_id` bigint unsigned DEFAULT NULL COMMENT '飞手ID',
  `report_no` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '报告编号',
  `location` varchar(255) COLLATE utf8mb4_general_ci NOT NULL COMMENT '作业地点',
  `acreage` double NOT NULL DEFAULT '0' COMMENT '作业面积',
  `weather` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '天气情况',
  `rating` varchar(16) COLLATE utf8mb4_general_ci DEFAULT '5.0' COMMENT '作业评分',
  `tags` json DEFAULT NULL COMMENT '报告标签JSON',
  `timeline` json DEFAULT NULL COMMENT '时间线JSON',
  `trace_grid` json DEFAULT NULL COMMENT '轨迹网格JSON',
  `attachments` json DEFAULT NULL COMMENT '附件JSON',
  `conclusion` text COLLATE utf8mb4_general_ci COMMENT '结论说明',
  `customer_sig_url` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '客户签名图片',
  `pilot_sig_url` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '飞手签名图片',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_id` (`order_id`),
  UNIQUE KEY `report_no` (`report_no`),
  KEY `idx_reports_order` (`order_id`),
  KEY `idx_reports_pilot` (`pilot_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of reports
-- ----------------------------
BEGIN;
INSERT INTO `reports` VALUES (1, 'task-1', 1, 'NF-REP-20261012-001', '海棠湾芒果种植示范基地', 35, '晴 28℃ 风力2级', '4.9', '[\"平台保障\", \"病害防治\", \"满意结单\"]', '[{\"desc\": \"联系业主陈先生，确认35亩芒果病虫害作业需求\", \"time\": \"09:10\", \"title\": \"电话回访确认\"}, {\"desc\": \"抵达三亚海棠区示范基地，GPS 定位成功，完成现场签到\", \"time\": \"10:02\", \"title\": \"到场签到\"}, {\"desc\": \"配药 60L · 电池 2 组 · 航线规划完成 · 风力 2 级符合作业条件\", \"time\": \"10:15\", \"title\": \"作业准备\"}, {\"desc\": \"飞行时长 76 分钟 · 4 架次 · 平均高度 2.2m · 覆盖率 98.6%\", \"time\": \"10:32 ~ 11:48\", \"title\": \"飞行作业\"}, {\"desc\": \"现场拍摄作业前后对比照片 12 张，业主确认签字通过\", \"time\": \"12:02\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"4 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.6%\", \"distance\": \"12.8 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"76 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前全景\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后对比\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"飞行航迹视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹热力图\"}]', '本次飞防作业飞行 4 架次 76 分钟，覆盖 35 亩芒果示范基地，雾化喷洒覆盖率 98.6%，作业区域无遗漏。现场业主验收确认，平台认定本次作业质量合格。', NULL, NULL, 1791803935000);
INSERT INTO `reports` VALUES (2, 'task-3', 5, 'NF-REP-20261012-002', '南田农场光伏巡检任务', 22, '多云 26℃', '4.8', '[\"巡检\", \"合格\"]', '[{\"desc\": \"联系业主陈先生，确认35亩芒果病虫害作业需求\", \"time\": \"09:10\", \"title\": \"电话回访确认\"}, {\"desc\": \"抵达三亚海棠区示范基地，GPS 定位成功，完成现场签到\", \"time\": \"10:02\", \"title\": \"到场签到\"}, {\"desc\": \"配药 60L · 电池 2 组 · 航线规划完成 · 风力 2 级符合作业条件\", \"time\": \"10:15\", \"title\": \"作业准备\"}, {\"desc\": \"飞行时长 76 分钟 · 4 架次 · 平均高度 2.2m · 覆盖率 98.6%\", \"time\": \"10:32 ~ 11:48\", \"title\": \"飞行作业\"}, {\"desc\": \"现场拍摄作业前后对比照片 12 张，业主确认签字通过\", \"time\": \"12:02\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"4 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.6%\", \"distance\": \"12.8 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"76 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前全景\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后对比\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"飞行航迹视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹热力图\"}]', '光伏板区巡检完成，未发现异常板件。', NULL, NULL, 1791803935000);
INSERT INTO `reports` VALUES (3, 'h-1', 1, 'NF-REP-20261012-003', '历史单·藤桥镇水稻飞防', 66, '晴', '5.0', '[\"历史完成单\"]', '[{\"desc\": \"联系业主陈先生，确认35亩芒果病虫害作业需求\", \"time\": \"09:10\", \"title\": \"电话回访确认\"}, {\"desc\": \"抵达三亚海棠区示范基地，GPS 定位成功，完成现场签到\", \"time\": \"10:02\", \"title\": \"到场签到\"}, {\"desc\": \"配药 60L · 电池 2 组 · 航线规划完成 · 风力 2 级符合作业条件\", \"time\": \"10:15\", \"title\": \"作业准备\"}, {\"desc\": \"飞行时长 76 分钟 · 4 架次 · 平均高度 2.2m · 覆盖率 98.6%\", \"time\": \"10:32 ~ 11:48\", \"title\": \"飞行作业\"}, {\"desc\": \"现场拍摄作业前后对比照片 12 张，业主确认签字通过\", \"time\": \"12:02\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"4 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.6%\", \"distance\": \"12.8 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"76 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前全景\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后对比\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"飞行航迹视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹热力图\"}]', '66 亩水稻飞防作业一次完成，无漏喷。', NULL, NULL, 1791803935000);
INSERT INTO `reports` VALUES (4, 'h-2', 2, 'NF-REP-20261012-004', '历史单·海棠区槟榔植保', 18, '多云', '4.9', '[\"历史完成单\"]', '[{\"desc\": \"联系业主陈先生，确认35亩芒果病虫害作业需求\", \"time\": \"09:10\", \"title\": \"电话回访确认\"}, {\"desc\": \"抵达三亚海棠区示范基地，GPS 定位成功，完成现场签到\", \"time\": \"10:02\", \"title\": \"到场签到\"}, {\"desc\": \"配药 60L · 电池 2 组 · 航线规划完成 · 风力 2 级符合作业条件\", \"time\": \"10:15\", \"title\": \"作业准备\"}, {\"desc\": \"飞行时长 76 分钟 · 4 架次 · 平均高度 2.2m · 覆盖率 98.6%\", \"time\": \"10:32 ~ 11:48\", \"title\": \"飞行作业\"}, {\"desc\": \"现场拍摄作业前后对比照片 12 张，业主确认签字通过\", \"time\": \"12:02\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"4 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.6%\", \"distance\": \"12.8 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"76 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前全景\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后对比\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"飞行航迹视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹热力图\"}]', '槟榔园 18 亩植保作业，业主评价满意。', NULL, NULL, 1791803935000);
INSERT INTO `reports` VALUES (5, 'h-3', 4, 'NF-REP-20261012-005', '历史单·藤海社区播撒', 40, '晴', '4.8', '[\"历史完成单\"]', '[{\"desc\": \"联系业主陈先生，确认35亩芒果病虫害作业需求\", \"time\": \"09:10\", \"title\": \"电话回访确认\"}, {\"desc\": \"抵达三亚海棠区示范基地，GPS 定位成功，完成现场签到\", \"time\": \"10:02\", \"title\": \"到场签到\"}, {\"desc\": \"配药 60L · 电池 2 组 · 航线规划完成 · 风力 2 级符合作业条件\", \"time\": \"10:15\", \"title\": \"作业准备\"}, {\"desc\": \"飞行时长 76 分钟 · 4 架次 · 平均高度 2.2m · 覆盖率 98.6%\", \"time\": \"10:32 ~ 11:48\", \"title\": \"飞行作业\"}, {\"desc\": \"现场拍摄作业前后对比照片 12 张，业主确认签字通过\", \"time\": \"12:02\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"4 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.6%\", \"distance\": \"12.8 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"76 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前全景\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后对比\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"飞行航迹视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹热力图\"}]', '40 亩水稻种子播撒均匀。', NULL, NULL, 1791803935000);
INSERT INTO `reports` VALUES (6, 'order-1791970962120-7468', 6, 'NF-REP-1791982857804-9222', '1 号地', 10, '晴 28℃ 风力2级', '4.9', '[]', '[{\"desc\": \"与业主确认1 号地作业需求\", \"time\": \"业主预约确认\", \"title\": \"电话回访确认\"}, {\"desc\": \"飞手现场签到完成\", \"time\": \"按预约到达\", \"title\": \"到场签到\"}, {\"desc\": \"准备工作完成\", \"time\": \"航线+配药\", \"title\": \"作业准备\"}, {\"desc\": \"飞行作业全流程完成\", \"time\": \"面积 10 亩\", \"title\": \"飞行作业\"}, {\"desc\": \"业主验收通过，平台确认归档\", \"time\": \"验收通过\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"1 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.5%\", \"distance\": \"3.5 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"20 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹\"}]', '业主验收通过，平台认定本次作业质量合格，自动生成归档报告', NULL, NULL, 1791982857804);
INSERT INTO `reports` VALUES (7, 'order-1791983163646-2042', 6, 'NF-REP-1791983163700-6250', '测试地块', 26, '晴 28℃ 风力2级', '4.9', '[]', '[{\"desc\": \"与业主确认测试地块作业需求\", \"time\": \"业主预约确认\", \"title\": \"电话回访确认\"}, {\"desc\": \"飞手现场签到完成\", \"time\": \"按预约到达\", \"title\": \"到场签到\"}, {\"desc\": \"准备工作完成\", \"time\": \"航线+配药\", \"title\": \"作业准备\"}, {\"desc\": \"飞行作业全流程完成\", \"time\": \"面积 26 亩\", \"title\": \"飞行作业\"}, {\"desc\": \"业主验收通过，平台确认归档\", \"time\": \"验收通过\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"3 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.5%\", \"distance\": \"9.1 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"52 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹\"}]', '业主验收通过，平台认定本次作业质量合格，自动生成归档报告', NULL, NULL, 1791983163700);
INSERT INTO `reports` VALUES (8, 'order-1791983242127-7217', 6, 'NF-REP-1791983242179-8833', '报告测试地块', 42, '晴 28℃ 风力2级', '4.9', '[]', '[{\"desc\": \"与业主确认报告测试地块作业需求\", \"time\": \"业主预约确认\", \"title\": \"电话回访确认\"}, {\"desc\": \"飞手现场签到完成\", \"time\": \"按预约到达\", \"title\": \"到场签到\"}, {\"desc\": \"准备工作完成\", \"time\": \"航线+配药\", \"title\": \"作业准备\"}, {\"desc\": \"飞行作业全流程完成\", \"time\": \"面积 42 亩\", \"title\": \"飞行作业\"}, {\"desc\": \"业主验收通过，平台确认归档\", \"time\": \"验收通过\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"4 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.5%\", \"distance\": \"14.7 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"84 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹\"}]', '业主验收通过，平台认定本次作业质量合格，自动生成归档报告', NULL, NULL, 1791983242179);
INSERT INTO `reports` VALUES (9, 'order-1791983759405-7386', 6, 'NF-REP-1792032487164-8919', '三亚崖州区', 22, '晴 28℃ 风力2级', '4.9', '[]', '[{\"desc\": \"与业主确认三亚崖州区作业需求\", \"time\": \"业主预约确认\", \"title\": \"电话回访确认\"}, {\"desc\": \"飞手现场签到完成\", \"time\": \"按预约到达\", \"title\": \"到场签到\"}, {\"desc\": \"准备工作完成\", \"time\": \"航线+配药\", \"title\": \"作业准备\"}, {\"desc\": \"飞行作业全流程完成\", \"time\": \"面积 22 亩\", \"title\": \"飞行作业\"}, {\"desc\": \"业主验收通过，平台确认归档\", \"time\": \"验收通过\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"2 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.5%\", \"distance\": \"7.7 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"44 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹\"}]', '业主验收通过，平台认定本次作业质量合格，自动生成归档报告', NULL, NULL, 1792032487164);
INSERT INTO `reports` VALUES (10, 'order-1791983820931-1346', 6, 'NF-REP-1792043255645-6566', '三亚市吉阳区', 10, '晴 28℃ 风力2级', '4.9', '[]', '[{\"desc\": \"与业主确认三亚市吉阳区作业需求\", \"time\": \"业主预约确认\", \"title\": \"电话回访确认\"}, {\"desc\": \"飞手现场签到完成\", \"time\": \"按预约到达\", \"title\": \"到场签到\"}, {\"desc\": \"准备工作完成\", \"time\": \"航线+配药\", \"title\": \"作业准备\"}, {\"desc\": \"飞行作业全流程完成\", \"time\": \"面积 10 亩\", \"title\": \"飞行作业\"}, {\"desc\": \"业主验收通过，平台确认归档\", \"time\": \"验收通过\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"1 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.5%\", \"distance\": \"3.5 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"20 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹\"}]', '业主验收通过，平台认定本次作业质量合格，自动生成归档报告', NULL, NULL, 1792043255645);
INSERT INTO `reports` VALUES (11, 'order-1792047006191-7687', 6, 'NF-REP-1792054028204-1353', '临高县美郎村附近', 300, '晴 28℃ 风力2级', '4.9', '[]', '[{\"desc\": \"与业主确认临高县美郎村附近作业需求\", \"time\": \"业主预约确认\", \"title\": \"电话回访确认\"}, {\"desc\": \"飞手现场签到完成\", \"time\": \"按预约到达\", \"title\": \"到场签到\"}, {\"desc\": \"准备工作完成\", \"time\": \"航线+配药\", \"title\": \"作业准备\"}, {\"desc\": \"飞行作业全流程完成\", \"time\": \"面积 300 亩\", \"title\": \"飞行作业\"}, {\"desc\": \"业主验收通过，平台确认归档\", \"time\": \"验收通过\", \"title\": \"作业留痕与验收\"}]', '{\"sorties\": \"25 架次\", \"altitude\": \"平均 2.2 m\", \"coverage\": \"98.5%\", \"distance\": \"105.0 km\", \"dosagePerMu\": \"1.8 L/亩\", \"flightDuration\": \"600 分钟\"}', '[{\"url\": \"/assets/banners/banner-3.jpg\", \"type\": \"before\", \"title\": \"作业前\"}, {\"url\": \"/assets/banners/banner-4.jpg\", \"type\": \"after\", \"title\": \"作业后\"}, {\"url\": \"\", \"type\": \"video\", \"title\": \"视频\"}, {\"url\": \"/assets/banners/banner-2.jpg\", \"type\": \"map\", \"title\": \"航迹\"}]', '业主验收通过，平台认定本次作业质量合格，自动生成归档报告', NULL, NULL, 1792054028204);
COMMIT;

-- ----------------------------
-- Table structure for service_categories
-- ----------------------------
DROP TABLE IF EXISTS `service_categories`;
CREATE TABLE `service_categories` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '服务类型主键ID',
  `name` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '服务名称',
  `code` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '服务编码',
  `icon_name` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL,
  `icon_color` varchar(16) COLLATE utf8mb4_general_ci DEFAULT '#19b56b',
  `sort` int NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint NOT NULL DEFAULT '1' COMMENT '状态 1启用0停用',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  `category` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '服务分类',
  `icon` varchar(32) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '图标标识',
  `unit` varchar(16) COLLATE utf8mb4_general_ci DEFAULT '亩' COMMENT '计价单位',
  `description` text COLLATE utf8mb4_general_ci COMMENT '服务说明',
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of service_categories
-- ----------------------------
BEGIN;
INSERT INTO `service_categories` VALUES (1, '农业飞防', 'SV001', 'crop', '#19b56b', 10, 1, 1791803935000, NULL, NULL, '亩', NULL);
INSERT INTO `service_categories` VALUES (2, '植保巡检', 'SV002', 'inspect', '#2563eb', 20, 1, 1791803935000, NULL, NULL, '亩', NULL);
INSERT INTO `service_categories` VALUES (3, '播撒作业', 'SV003', 'seed', '#ea580c', 30, 1, 1791803935000, NULL, NULL, '亩', NULL);
INSERT INTO `service_categories` VALUES (4, '农业吊运', 'SV004', 'lift', '#7c3aed', 40, 1, 1791803935000, NULL, NULL, '亩', NULL);
INSERT INTO `service_categories` VALUES (5, '测绘服务', 'SV005', 'map', '#0ea5e9', 50, 1, 1791803935000, NULL, NULL, '亩', NULL);
INSERT INTO `service_categories` VALUES (6, '综合植保', 'SV006', 'care', '#10b981', 60, 1, 1791803935000, NULL, NULL, '亩', NULL);
COMMIT;

-- ----------------------------
-- Table structure for wx_accounts
-- ----------------------------
DROP TABLE IF EXISTS `wx_accounts`;
CREATE TABLE `wx_accounts` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '微信账号主键ID',
  `app_id` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '微信应用AppID',
  `openid` varchar(128) COLLATE utf8mb4_general_ci NOT NULL COMMENT '微信OpenID',
  `unionid` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '微信UnionID',
  `session_key` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '微信会话密钥',
  `role` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '小程序端角色',
  `user_type` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '关联业务用户类型',
  `user_id` bigint unsigned DEFAULT NULL COMMENT '关联业务用户ID',
  `nick_name` varchar(128) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '微信昵称',
  `avatar_url` varchar(512) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '微信头像地址',
  `login_count` int NOT NULL DEFAULT '0' COMMENT '累计登录次数',
  `last_login_at` bigint unsigned DEFAULT NULL COMMENT '最近登录时间戳',
  `last_login_ip` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '最近登录IP',
  `first_login_at` bigint unsigned DEFAULT NULL COMMENT '首次登录时间戳',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_wx` (`app_id`,`openid`),
  KEY `idx_wx_user` (`user_type`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of wx_accounts
-- ----------------------------
BEGIN;
INSERT INTO `wx_accounts` VALUES (1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', NULL, 'Q3j4b9biDPpXcOJUBwCZbA==', 'pilot', 'pilot', 8, '飞手7cVs', '', 172, 1792143088214, '127.0.0.1', 1791808380851, 1791808380851);
COMMIT;

-- ----------------------------
-- Table structure for wx_login_logs
-- ----------------------------
DROP TABLE IF EXISTS `wx_login_logs`;
CREATE TABLE `wx_login_logs` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '微信登录日志主键ID',
  `wx_account_id` bigint unsigned DEFAULT NULL COMMENT '微信账号ID',
  `app_id` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '微信应用AppID',
  `openid` varchar(128) COLLATE utf8mb4_general_ci NOT NULL COMMENT '微信OpenID',
  `role` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '登录角色',
  `login_ip` varchar(64) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '登录IP',
  `login_ua` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '登录UA',
  `login_result` varchar(32) COLLATE utf8mb4_general_ci NOT NULL COMMENT '登录结果',
  `fail_reason` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '失败原因',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_login_created` (`created_at`),
  KEY `idx_login_openid` (`openid`)
) ENGINE=InnoDB AUTO_INCREMENT=68 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of wx_login_logs
-- ----------------------------
BEGIN;
INSERT INTO `wx_login_logs` VALUES (1, NULL, 'wx735e9a0ee1368fa0', '', 'customer', '127.0.0.1', 'curl/8.7.1', 'fail_code_invalid', '微信登录失败：40029 invalid code, rid: 6accc860-2882b229-3b4ca864', 1791805535930);
INSERT INTO `wx_login_logs` VALUES (2, NULL, 'wx735e9a0ee1368fa0', '', 'customer', '127.0.0.1', 'curl/8.7.1', 'fail_code_invalid', '微信登录失败：40029 invalid code, rid: 6acccbe6-7f137eb2-72da5296', 1791806438478);
INSERT INTO `wx_login_logs` VALUES (3, NULL, 'wx735e9a0ee1368fa0', '', 'customer', '10.30.21.168', 'curl/8.7.1', 'fail_code_invalid', '微信登录失败：40029 invalid code, rid: 6accce1c-276b55fd-7c7d7efc', 1791807004931);
INSERT INTO `wx_login_logs` VALUES (4, NULL, 'wx735e9a0ee1368fa0', '', 'customer', '10.30.21.168', 'curl/8.7.1', 'fail_code_invalid', '微信登录失败：40029 invalid code, rid: 6accce97-6f6fc0d9-4defc016', 1791807127141);
INSERT INTO `wx_login_logs` VALUES (5, NULL, 'wx735e9a0ee1368fa0', '', 'customer', '10.30.21.168', 'curl/8.7.1', 'fail_code_invalid', '微信登录失败：40029 invalid code, rid: 6accd009-61070bc2-05466483', 1791807497711);
INSERT INTO `wx_login_logs` VALUES (6, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791808380851);
INSERT INTO `wx_login_logs` VALUES (7, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791808833738);
INSERT INTO `wx_login_logs` VALUES (8, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791808946800);
INSERT INTO `wx_login_logs` VALUES (9, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791808948052);
INSERT INTO `wx_login_logs` VALUES (10, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791808954335);
INSERT INTO `wx_login_logs` VALUES (11, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791808956434);
INSERT INTO `wx_login_logs` VALUES (12, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791808959684);
INSERT INTO `wx_login_logs` VALUES (13, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809160146);
INSERT INTO `wx_login_logs` VALUES (14, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809201140);
INSERT INTO `wx_login_logs` VALUES (15, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809202349);
INSERT INTO `wx_login_logs` VALUES (16, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809328940);
INSERT INTO `wx_login_logs` VALUES (17, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809426599);
INSERT INTO `wx_login_logs` VALUES (18, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809435765);
INSERT INTO `wx_login_logs` VALUES (19, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809437093);
INSERT INTO `wx_login_logs` VALUES (20, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809445958);
INSERT INTO `wx_login_logs` VALUES (21, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809449668);
INSERT INTO `wx_login_logs` VALUES (22, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791809723751);
INSERT INTO `wx_login_logs` VALUES (23, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791948373172);
INSERT INTO `wx_login_logs` VALUES (24, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791948377823);
INSERT INTO `wx_login_logs` VALUES (25, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1791949362483);
INSERT INTO `wx_login_logs` VALUES (26, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079227652);
INSERT INTO `wx_login_logs` VALUES (27, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079228700);
INSERT INTO `wx_login_logs` VALUES (28, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079235385);
INSERT INTO `wx_login_logs` VALUES (29, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079266897);
INSERT INTO `wx_login_logs` VALUES (30, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079268957);
INSERT INTO `wx_login_logs` VALUES (31, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079327701);
INSERT INTO `wx_login_logs` VALUES (32, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079450479);
INSERT INTO `wx_login_logs` VALUES (33, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079458386);
INSERT INTO `wx_login_logs` VALUES (34, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079460816);
INSERT INTO `wx_login_logs` VALUES (35, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079485961);
INSERT INTO `wx_login_logs` VALUES (36, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079502299);
INSERT INTO `wx_login_logs` VALUES (37, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079504617);
INSERT INTO `wx_login_logs` VALUES (38, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079514492);
INSERT INTO `wx_login_logs` VALUES (39, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792079534456);
INSERT INTO `wx_login_logs` VALUES (40, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121240849);
INSERT INTO `wx_login_logs` VALUES (41, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121809510);
INSERT INTO `wx_login_logs` VALUES (42, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121864735);
INSERT INTO `wx_login_logs` VALUES (43, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121878452);
INSERT INTO `wx_login_logs` VALUES (44, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121881844);
INSERT INTO `wx_login_logs` VALUES (45, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121924710);
INSERT INTO `wx_login_logs` VALUES (46, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121925677);
INSERT INTO `wx_login_logs` VALUES (47, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121932678);
INSERT INTO `wx_login_logs` VALUES (48, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121934873);
INSERT INTO `wx_login_logs` VALUES (49, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121954533);
INSERT INTO `wx_login_logs` VALUES (50, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792121966664);
INSERT INTO `wx_login_logs` VALUES (51, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792125795005);
INSERT INTO `wx_login_logs` VALUES (52, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792125800187);
INSERT INTO `wx_login_logs` VALUES (53, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792125802552);
INSERT INTO `wx_login_logs` VALUES (54, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792125808368);
INSERT INTO `wx_login_logs` VALUES (55, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792136980662);
INSERT INTO `wx_login_logs` VALUES (56, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792137017697);
INSERT INTO `wx_login_logs` VALUES (57, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792137021206);
INSERT INTO `wx_login_logs` VALUES (58, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792137029495);
INSERT INTO `wx_login_logs` VALUES (59, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792137112261);
INSERT INTO `wx_login_logs` VALUES (60, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792141985771);
INSERT INTO `wx_login_logs` VALUES (61, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792141987365);
INSERT INTO `wx_login_logs` VALUES (62, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792141991171);
INSERT INTO `wx_login_logs` VALUES (63, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792141995171);
INSERT INTO `wx_login_logs` VALUES (64, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792141999970);
INSERT INTO `wx_login_logs` VALUES (65, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792142007295);
INSERT INTO `wx_login_logs` VALUES (66, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792142014414);
INSERT INTO `wx_login_logs` VALUES (67, 1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '10.30.21.135', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1792142025286);
COMMIT;

-- ----------------------------
-- Table structure for wx_phone_binds
-- ----------------------------
DROP TABLE IF EXISTS `wx_phone_binds`;
CREATE TABLE `wx_phone_binds` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '微信手机号绑定主键ID',
  `wx_account_id` bigint unsigned DEFAULT NULL COMMENT '微信账号ID',
  `app_id` varchar(64) COLLATE utf8mb4_general_ci NOT NULL COMMENT '微信应用AppID',
  `openid` varchar(128) COLLATE utf8mb4_general_ci NOT NULL COMMENT '微信OpenID',
  `user_type` varchar(16) COLLATE utf8mb4_general_ci NOT NULL COMMENT '业务用户类型',
  `user_id` bigint unsigned NOT NULL COMMENT '业务用户ID',
  `pure_phone` varchar(32) COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '纯手机号',
  `phone_number` varchar(32) COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '完整手机号',
  `country_code` varchar(16) COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '国家区号',
  `watermark_appid` varchar(64) COLLATE utf8mb4_general_ci NOT NULL DEFAULT '' COMMENT '水印AppID',
  `success` tinyint NOT NULL DEFAULT '0' COMMENT '是否成功',
  `fail_reason` varchar(255) COLLATE utf8mb4_general_ci DEFAULT NULL COMMENT '失败原因',
  `created_at` bigint unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ----------------------------
-- Records of wx_phone_binds
-- ----------------------------
BEGIN;
INSERT INTO `wx_phone_binds` VALUES (1, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', 6, '18136228372', '18136228372', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792074084547);
INSERT INTO `wx_phone_binds` VALUES (2, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', 6, '18136228372', '18136228372', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792074288635);
INSERT INTO `wx_phone_binds` VALUES (3, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', 6, '18136228372', '18136228372', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792074994215);
INSERT INTO `wx_phone_binds` VALUES (4, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', 7, '18136228372', '18136228372', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792075508345);
INSERT INTO `wx_phone_binds` VALUES (5, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', 8, '18136228372', '18136228372', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792075627896);
COMMIT;

-- ----------------------------
-- Table structure for wx_subscribe_grants
-- ----------------------------
DROP TABLE IF EXISTS `wx_subscribe_grants`;
CREATE TABLE `wx_subscribe_grants` (
  `id` bigint unsigned NOT NULL AUTO_INCREMENT COMMENT '订阅授权记录主键ID',
  `app_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '微信应用AppID',
  `openid` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '微信OpenID',
  `user_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pilot' COMMENT '业务用户类型',
  `user_id` bigint unsigned DEFAULT NULL COMMENT '业务用户ID',
  `template_id` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '订阅消息模板ID',
  `remain_count` int NOT NULL DEFAULT '0' COMMENT '剩余可推送条数',
  `accepted_count` int NOT NULL DEFAULT '0' COMMENT '累计授权次数',
  `last_accepted_at` bigint unsigned DEFAULT NULL COMMENT '最近授权时间戳',
  `updated_at` bigint unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_sub` (`app_id`,`openid`,`template_id`),
  KEY `idx_sub_user` (`user_type`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of wx_subscribe_grants
-- ----------------------------
BEGIN;
INSERT INTO `wx_subscribe_grants` VALUES (1, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', 8, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 0, 3, 1792141969576, 1792142008075);
COMMIT;

SET FOREIGN_KEY_CHECKS = 1;
