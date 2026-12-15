/*
 Navicat MySQL Data Transfer

 Source Server         : 121.41
 Source Server Type    : MySQL
 Source Server Version : 50744
 Source Host           : 121.41.15.234:3307
 Source Schema         : feishou

 Target Server Type    : MySQL
 Target Server Version : 50744
 File Encoding         : 65001

 Date: 17/11/2026 14:41:22
*/

SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------
-- Table structure for acceptance_records
-- ----------------------------
DROP TABLE IF EXISTS `acceptance_records`;
CREATE TABLE `acceptance_records` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '验收记录主键ID',
  `order_id` varchar(64) NOT NULL COMMENT '关联订单ID',
  `result` varchar(16) NOT NULL COMMENT '验收结果',
  `comment` text COMMENT '验收说明',
  `images` json DEFAULT NULL COMMENT '验收图片JSON',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_acc_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4;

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
INSERT INTO `acceptance_records` VALUES (9, 'order-1792378167687-6223', 'fail', '存在漏喷', '[]', 1792378734005);
INSERT INTO `acceptance_records` VALUES (10, 'order-1792221107955-5166', 'fail', '喷洒均匀度不够', '[]', 1793269503580);
COMMIT;

-- ----------------------------
-- Table structure for admins
-- ----------------------------
DROP TABLE IF EXISTS `admins`;
CREATE TABLE `admins` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '管理员主键ID',
  `username` varchar(64) NOT NULL COMMENT '管理员登录账号',
  `password_hash` varchar(255) NOT NULL COMMENT '管理员密码哈希',
  `nickname` varchar(64) DEFAULT '超级管理员' COMMENT '管理员昵称',
  `avatar` varchar(512) DEFAULT NULL COMMENT '管理员头像地址',
  `role` varchar(32) DEFAULT 'super' COMMENT '管理员角色标识',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Records of admins
-- ----------------------------
BEGIN;
INSERT INTO `admins` VALUES (1, 'admin', '$2a$10$dt5Q9bW959MJpK2EOPJTV.rMiHPSQD/lmZMshyF9owH9b.2MBJUgu', '超级管理员', '', 'super', 1791803935000, 1794883235501);
COMMIT;

-- ----------------------------
-- Table structure for admins_test
-- ----------------------------
DROP TABLE IF EXISTS `admins_test`;
CREATE TABLE `admins_test` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `username` varchar(64) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `nickname` varchar(64) DEFAULT '超级管理员',
  `avatar` varchar(512) DEFAULT NULL,
  `role` varchar(32) DEFAULT 'super',
  `created_at` bigint(20) unsigned NOT NULL,
  `updated_at` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Table structure for banners
-- ----------------------------
DROP TABLE IF EXISTS `banners`;
CREATE TABLE `banners` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '轮播图主键ID',
  `title` varchar(128) NOT NULL COMMENT '轮播标题',
  `subtitle` varchar(255) DEFAULT NULL COMMENT '轮播副标题',
  `image_url` varchar(512) NOT NULL COMMENT '轮播图片地址',
  `tone` varchar(16) DEFAULT 'dark' COMMENT '视觉色调',
  `target_type` varchar(32) DEFAULT 'demand' COMMENT '跳转目标类型',
  `target_id` varchar(64) DEFAULT NULL COMMENT '跳转目标ID',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '状态 1启用0停用',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4;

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
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '作物主键ID',
  `name` varchar(64) NOT NULL COMMENT '作物名称',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '状态 1启用0停用',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `code` varchar(64) DEFAULT NULL COMMENT '作物编码',
  `icon` varchar(32) DEFAULT NULL COMMENT '图标标识',
  `season` varchar(64) DEFAULT NULL COMMENT '适用季节',
  `region` varchar(128) DEFAULT NULL COMMENT '适用区域',
  `reference_price` double DEFAULT '0' COMMENT '参考价格',
  `description` text COMMENT '作物说明',
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4;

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
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '需求方主键ID',
  `external_id` varchar(64) DEFAULT NULL COMMENT '外部业务编码',
  `nickname` varchar(64) NOT NULL COMMENT '需求方昵称',
  `phone` varchar(32) DEFAULT NULL COMMENT '联系电话',
  `avatar` varchar(512) DEFAULT NULL COMMENT '头像地址',
  `location` varchar(255) DEFAULT NULL COMMENT '常驻地区文本',
  `certified` tinyint(4) NOT NULL DEFAULT '0' COMMENT '是否认证',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '账号状态 1启用0停用',
  `gender` tinyint(4) NOT NULL DEFAULT '0' COMMENT '性别 0未知1男2女',
  `wechat_openid` varchar(128) DEFAULT NULL COMMENT '微信OpenID',
  `wechat_unionid` varchar(128) DEFAULT NULL COMMENT '微信UnionID',
  `first_login_at` bigint(20) unsigned DEFAULT NULL COMMENT '首次登录时间戳',
  `last_login_at` bigint(20) unsigned DEFAULT NULL COMMENT '最近登录时间戳',
  `login_count` int(11) NOT NULL DEFAULT '0' COMMENT '累计登录次数',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL DEFAULT '0' COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `external_id` (`external_id`),
  KEY `idx_customers_status` (`status`),
  KEY `idx_customers_wechat` (`wechat_openid`)
) ENGINE=InnoDB AUTO_INCREMENT=32 DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Records of customers
-- ----------------------------
BEGIN;
INSERT INTO `customers` VALUES (1, 'c-1', '海棠区种粮大户·陈先生', '13900000001', '', '三亚市海棠区藤桥镇', 1, 1, 0, NULL, NULL, NULL, NULL, 0, 1791803935000, 0);
INSERT INTO `customers` VALUES (2, 'c-2', '南田农场·黄总', '13900000002', '', '三亚市海棠区南田农场', 0, 1, 0, NULL, NULL, NULL, NULL, 0, 1791803935000, 0);
INSERT INTO `customers` VALUES (4, 'c-1792216378921-d5gq', '微信用户7cVs', '18136228372', '', '', 0, 1, 0, 'o9lpt3cEfIiGruQit3dt7Wy97cVs', NULL, 1792216378921, 1794828244873, 23, 1792216378921, 1794828244873);
INSERT INTO `customers` VALUES (5, 'c-1792217081662-ke8o', '微信用户qsRI', '', '', '', 0, 1, 0, 'o9lpt3Wj70U2IWRb0vLJyKmTqsRI', NULL, 1792217081662, 1792217081662, 1, 1792217081662, 0);
INSERT INTO `customers` VALUES (6, 'c-1792217093071-2xl7', '微信用户eyOg', '', '', '', 0, 1, 0, 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', NULL, 1792217093071, 1794324402589, 5, 1792217093071, 1794324402589);
INSERT INTO `customers` VALUES (7, 'c-1792217095699-ycxx', '微信用户SSCc', '', '', '', 0, 1, 0, 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', NULL, 1792217095699, 1794324401530, 2, 1792217095699, 1794324401530);
INSERT INTO `customers` VALUES (8, 'c-1792221709100-msk7', '微信用户-v64', '', '', '', 0, 1, 0, 'o9lpt3QQdlAvF4gSP47owe27-v64', NULL, 1792221709100, 1792221709100, 1, 1792221709100, 0);
INSERT INTO `customers` VALUES (9, 'c-1792221720688-a11x', '微信用户cvNY', '', '', '', 0, 1, 0, 'o9lpt3e-H_KglgYuA6hDg1l8cvNY', NULL, 1792221720688, 1792221720688, 1, 1792221720688, 0);
INSERT INTO `customers` VALUES (10, 'c-1792236321941-go1o', '微信用户jNSg', '', '', '', 0, 1, 0, 'o9lpt3SP_-P4S_0g9yL0cuq6jNSg', NULL, 1792236321941, 1792236333693, 2, 1792236321941, 1792236333693);
INSERT INTO `customers` VALUES (11, 'c-1792293424495-hg1i', '微信用户m5So', '', '', '', 0, 1, 0, 'o9lpt3Y9GIZ4nqnKGhI5SBsim5So', NULL, 1792293424495, 1792293424495, 1, 1792293424495, 0);
INSERT INTO `customers` VALUES (12, 'c-1792512562318-cg1b', '微信用户tcw0', '', '', '', 0, 1, 0, 'o9lpt3SvpvEQ6IrYm_KlQX7Qtcw0', NULL, 1792512562318, 1792512562318, 1, 1792512562318, 0);
INSERT INTO `customers` VALUES (13, 'c-1792547690594-70z3', '微信用户nUC8', '13150831357', '', '', 0, 1, 0, 'o9lpt3THNp_XVz1RjND18iBCnUC8', NULL, 1792547690594, 1794472024364, 72, 1792547690594, 1794472024364);
INSERT INTO `customers` VALUES (14, 'c-1792650286010-b7pf', '微信用户l1lo', '18889770899', '', '', 0, 1, 0, 'o9lpt3eEBCCewasZNh0zhgL8l1lo', NULL, 1792650286010, 1792650286010, 2, 1792650286010, 1792650286121);
INSERT INTO `customers` VALUES (15, 'c-1792651158078-c3c2', '微信用户mPmg', '18789161652', '', '', 0, 1, 0, 'o9lpt3TiMVOQ6R3iHNFtxOU0mPmg', NULL, 1792651158078, 1792651180588, 6, 1792651158078, 1792651180684);
INSERT INTO `customers` VALUES (16, 'c-1792652490295-7ul6', '微信用户J-cY', '13907692649', '', '', 0, 1, 0, 'o9lpt3Zb3dwxI3Wy2zt6Jz0wJ-cY', NULL, 1792652490295, 1792652598411, 8, 1792652490295, 1792652598576);
INSERT INTO `customers` VALUES (17, 'c-1792679302868-pth7', '微信用户Ph9Q', '15203671272', '', '', 0, 1, 0, 'o9lpt3WV3aJiamoLyxiibjdlPh9Q', NULL, 1792679302868, 1792679382468, 4, 1792679302868, 1792679382547);
INSERT INTO `customers` VALUES (18, 'c-1792722422154-uxp0', '微信用户RNo8', '19298951138', '', '', 0, 1, 0, 'o9lpt3aMJU99CiaUR2-hLD3uRNo8', NULL, 1792722422154, 1792767605682, 4, 1792722422154, 1792767605781);
INSERT INTO `customers` VALUES (19, 'c-1792722460120-reo8', '微信用户v_yw', '18684945588', '', '', 0, 1, 0, 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', NULL, 1792722460120, 1794882286373, 19, 1792722460120, 1794882286501);
INSERT INTO `customers` VALUES (20, 'c-1792990430642-22f1', '微信用户TqKo', '19943236560', '', '', 0, 1, 0, 'o9lpt3fab5YUNuOZQDdhHx7STqKo', NULL, 1792990430642, 1793168308529, 7, 1792990430642, 1793168308529);
INSERT INTO `customers` VALUES (21, 'c-1793001469842-zy0l', '微信用户a5DE', '18251830588', '', '', 0, 1, 0, 'o9lpt3abmURUPxZV2qDS9W8Ua5DE', NULL, 1793001469842, 1793001469842, 2, 1793001469842, 1793001469921);
INSERT INTO `customers` VALUES (22, 'c-1793254100399-x9ad', '微信用户jzhg', '', '', '', 0, 1, 0, 'o9lpt3VRby4qQnQwUg6Qqokxjzhg', NULL, 1793254100399, 1793254125154, 2, 1793254100399, 1793254125154);
INSERT INTO `customers` VALUES (23, 'c-1793604443510-mmg6', '微信用户jl5g', '17327787828', '', '', 0, 1, 0, 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', NULL, 1793604443510, 1793604443510, 2, 1793604443510, 1793604443598);
INSERT INTO `customers` VALUES (24, 'c-1793673491860-bke2', '微信用户aKgQ', '15607528600', '', '', 0, 1, 0, 'o9lpt3YyaTyN4uF_uSS-kkOnaKgQ', NULL, 1793673491860, 1793673491860, 2, 1793673491860, 1793673491981);
INSERT INTO `customers` VALUES (25, 'c-1793878327470-rr0o', '微信用户svwQ', '', '', '', 0, 1, 0, 'o9lpt3fvsfnLvRj9niZLTXgSsvwQ', NULL, 1793878327470, 1793878334639, 3, 1793878327470, 1793878334639);
INSERT INTO `customers` VALUES (26, 'c-1794065966473-jinv', '微信用户iaz8', '15103024241', '', '', 0, 1, 0, 'o9lpt3cOx3teX1L8GvzdmPI7iaz8', NULL, 1794065966473, 1794065976231, 4, 1794065966473, 1794065976301);
INSERT INTO `customers` VALUES (27, 'c-1794324389448-5ry8', '微信用户5RgU', '', '', '', 0, 1, 0, 'o9lpt3ZpkmCg5n8EWM4b_U4r5RgU', NULL, 1794324389448, 1794324389448, 1, 1794324389448, 0);
INSERT INTO `customers` VALUES (28, 'c-1794369402461-3v4c', '微信用户H8xI', '18889935437', '', '', 0, 1, 0, 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', NULL, 1794369402461, 1794369423860, 4, 1794369402461, 1794369423986);
INSERT INTO `customers` VALUES (29, 'c-1794454693196-kdh8', '微信用户EMBE', '18389437762', '', '', 0, 1, 0, 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', NULL, 1794454693196, 1794797731539, 6, 1794454693196, 1794797762346);
INSERT INTO `customers` VALUES (30, 'c-1794817548800-9z00', '微信用户vle8', '15501797330', '', '', 0, 1, 0, 'o9lpt3cfEU37AV08ZdZZJi24vle8', NULL, 1794817548800, 1794817557366, 4, 1794817548800, 1794817557521);
INSERT INTO `customers` VALUES (31, 'c-1794884016784-ka1k', '微信用户2X1U', '18558881314', '', '', 0, 1, 0, 'o9lpt3SC4kBV8468nuQWsy0j2X1U', NULL, 1794884016784, 1794884016784, 2, 1794884016784, 1794884016878);
COMMIT;

-- ----------------------------
-- Table structure for order_flight_tracks
-- ----------------------------
DROP TABLE IF EXISTS `order_flight_tracks`;
CREATE TABLE `order_flight_tracks` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '飞行轨迹主键ID',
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
  `start_battery` int(11) DEFAULT NULL COMMENT '起始电量',
  `end_battery` int(11) DEFAULT NULL COMMENT '结束电量',
  `battery_sn` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '电池序列号',
  `speed` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞行速度',
  `altitude` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞行高度',
  `row_spacing` decimal(12,4) DEFAULT NULL COMMENT '行距',
  `body_code` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '机身码',
  `field_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '地块ID',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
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
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '订单准备项主键ID',
  `order_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '关联订单ID',
  `title` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '准备项标题',
  `check_types` json DEFAULT NULL COMMENT '检查类型JSON',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '完成状态 0未完成1已完成',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_op_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
INSERT INTO `order_preparations` VALUES (10, 'order-1792378167687-6223', '作业准备', '[\"location\", \"photo\"]', 1, 1, 1792378608040, 1792378762458);
INSERT INTO `order_preparations` VALUES (11, 'order-1792221107955-5166', '抵达现场', '[\"location\", \"photo\"]', 1, 0, 1793269217333, 1793269503580);
COMMIT;

-- ----------------------------
-- Table structure for order_work_data
-- ----------------------------
DROP TABLE IF EXISTS `order_work_data`;
CREATE TABLE `order_work_data` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '作业数据主键ID',
  `order_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '关联订单ID',
  `title` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '数据标题',
  `data_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'image' COMMENT '数据类型',
  `value` text COLLATE utf8mb4_unicode_ci COMMENT '数据值',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序值',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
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
  `id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '订单ID',
  `customer_id` bigint(20) unsigned DEFAULT NULL COMMENT '需求方ID',
  `location_id` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '位置或地块ID',
  `location_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '作业地点名称',
  `crop` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '作物名称',
  `acreage` double NOT NULL DEFAULT '0' COMMENT '作业面积',
  `service_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '服务类型',
  `price` double DEFAULT NULL COMMENT '订单价格或单价',
  `note` text COLLATE utf8mb4_unicode_ci COMMENT '订单备注',
  `status` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pending_quote' COMMENT '订单状态',
  `pilot_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '飞手姓名',
  `pilot_id` bigint(20) unsigned DEFAULT NULL COMMENT '飞手ID',
  `selected_quote_price` double DEFAULT NULL COMMENT '中标报价金额',
  `quotes_count` int(11) NOT NULL DEFAULT '0' COMMENT '报价人数',
  `can_edit` tinyint(4) NOT NULL DEFAULT '1' COMMENT '是否允许需求方编辑',
  `featured` tinyint(4) NOT NULL DEFAULT '0' COMMENT '是否平台推荐',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
  `location_markers` text COLLATE utf8mb4_unicode_ci COMMENT '地图标记点JSON',
  `location_polygons` text COLLATE utf8mb4_unicode_ci COMMENT '地图区域JSON',
  `location_lng` decimal(10,7) DEFAULT NULL COMMENT '作业位置经度',
  `location_lat` decimal(10,7) DEFAULT NULL COMMENT '作业位置纬度',
  `location_polygon` text COLLATE utf8mb4_unicode_ci COMMENT '框选作业区域多边形坐标(JSON)',
  `customer_requirement` text COLLATE utf8mb4_unicode_ci COMMENT '客户补充要求',
  `creator_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'admin' COMMENT '发布来源(admin=平台官方发布 customer=需求方小程序发布)',
  `creator_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '发布方名称',
  `service_organization_id` bigint(20) unsigned DEFAULT NULL,
  `contracting_pilot_id` bigint(20) unsigned DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_orders_status` (`status`),
  KEY `idx_orders_customer` (`customer_id`),
  KEY `idx_orders_pilot` (`pilot_id`),
  KEY `idx_orders_featured` (`featured`),
  KEY `idx_service_organization_id` (`service_organization_id`),
  KEY `idx_contracting_pilot_id` (`contracting_pilot_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of orders
-- ----------------------------
BEGIN;
INSERT INTO `orders` VALUES ('order-1791983163646-2042', 1, 'loc-1017', '测试地块', '水稻', 26, '飞防', 95, '', 'completed', '飞手7cVs', 6, NULL, 0, 1, 0, 1791983163646, 1791983163698, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1791983242127-7217', 1, 'loc-4859', '报告测试地块', '玉米', 42, '播撒', 88, '', 'completed', '飞手7cVs', 6, NULL, 0, 1, 0, 1791983242127, 1791983242177, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1791983759405-7386', 3, 'loc-1460', '三亚崖州区', '水稻', 22, '农业飞防', 220, '一口价，先到先得', 'completed', '飞手7cVs', 6, 220, 1, 0, 0, 1791983759405, 1792032487162, '', '', NULL, NULL, NULL, '准时抵达，准时作业', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1791983820931-1346', 1, 'loc-8279', '三亚市吉阳区', '芒果', 10, '农业吊运', 2000, '正常作业', 'completed', '飞手7cVs', 6, 2000, 0, 0, 1, 1791983820931, 1792043255642, '', '', NULL, NULL, NULL, '正常作业', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792046896158-9769', 3, 'loc-7290', '三亚市崖州区水街地块', '玉米', 870, '播撒作业', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792046896158, 1792046896158, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792047006191-7687', 3, 'loc-5566', '临高县美郎村附近', '芒果', 300, '农业飞防', 2400, '', 'completed', '飞手7cVs', 6, 2400, 1, 0, 0, 1792047006191, 1792054028202, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792077541413-9315', 3, 'loc-6976', '大厂地区', '水稻', 100, '农业飞防', NULL, '低价接', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792077541413, 1792077541413, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792078293738-5575', 3, 'loc-8225', '小厂地区', '玉米', 1110, '播撒作业', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792078293738, 1792078293738, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792079305097-6162', 3, 'loc-3906', '小地块', '槟榔', 10, '植保巡检', 500, '', 'pending_quote', '', NULL, NULL, 1, 1, 0, 1792079305097, 1792079323224, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792121813459-1249', 3, 'loc-1335', '三亚崖州区', '槟榔', 100, '播撒作业', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792121813459, 1792121813459, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792121964130-4474', NULL, 'loc-3515', '陵水土桥洋地区高标准农田', '芒果', 320, '播撒作业', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792121964130, 1792125775991, '[]', '[[[109.470166,18.3008724],[109.4703376,18.3000372],[109.4735134,18.3005872],[109.4734597,18.3014327]]]', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792137137846-7349', NULL, 'loc-2734', '新订单', '芒果', 101, '农业飞防', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792137137846, 1792137137846, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792137205205-7574', NULL, 'loc-5187', '测试', '玉米', 10, '农业飞防', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792137205205, 1792137205205, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792142007481-1145', NULL, 'loc-7958', '三亚崖州', '水稻', 10, '农业飞防', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792142007481, 1792142007481, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792142042352-4261', NULL, 'loc-1269', '三亚市吉阳区', '水稻', 100, '植保巡检', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792142042352, 1792142042352, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792211930653-4575', NULL, 'loc-9945', '三亚', '水稻', 100, '植保巡检', NULL, '', 'pending_quote', '', NULL, NULL, 0, 1, 0, 1792211930653, 1792211930653, '', '', NULL, NULL, NULL, '', 'admin', '官方发布', NULL, NULL);
INSERT INTO `orders` VALUES ('order-1792211993355-9103', NULL, 'loc-4117', '三亚天涯区', '水稻', 100, '农业飞防', NULL, '', 'pending_supplement', 'Msjsll', 49, 11, 1, 0, 0, 1792211993355, 1794827344979, '[]', '[[[109.5334017,18.26375],[109.5347428,18.2619568],[109.5352793,18.2617836],[109.5356762,18.2614678],[109.5362771,18.261478],[109.5370173,18.2620078],[109.5371246,18.2627515],[109.5363414,18.2640353],[109.5355046,18.264239],[109.5355046,18.2642492],[109.5355046,18.2642445]]]', NULL, NULL, NULL, '', 'admin', '官方发布', 2, 49);
COMMIT;

-- ----------------------------
-- Table structure for organization_captains
-- ----------------------------
DROP TABLE IF EXISTS `organization_captains`;
CREATE TABLE `organization_captains` (
  `pilot_id` bigint(20) unsigned NOT NULL,
  `organization_id` bigint(20) unsigned NOT NULL,
  `can_manage_members` tinyint(4) NOT NULL DEFAULT '1',
  `can_dispatch` tinyint(4) NOT NULL DEFAULT '1',
  `created_at` bigint(20) unsigned NOT NULL,
  `updated_at` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`pilot_id`),
  KEY `idx_captain_org` (`organization_id`),
  CONSTRAINT `organization_captains_ibfk_1` FOREIGN KEY (`pilot_id`) REFERENCES `pilots` (`id`) ON DELETE CASCADE,
  CONSTRAINT `organization_captains_ibfk_2` FOREIGN KEY (`organization_id`) REFERENCES `pilot_organizations` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of organization_captains
-- ----------------------------
BEGIN;
INSERT INTO `organization_captains` VALUES (49, 2, 1, 1, 1794824807106, 1794835758491);
COMMIT;

-- ----------------------------
-- Table structure for organization_dispatches
-- ----------------------------
DROP TABLE IF EXISTS `organization_dispatches`;
CREATE TABLE `organization_dispatches` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT,
  `order_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `organization_id` bigint(20) unsigned NOT NULL,
  `captain_id` bigint(20) unsigned NOT NULL,
  `pilot_id` bigint(20) unsigned NOT NULL,
  `captain_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `pilot_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` bigint(20) unsigned NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `idx_dispatch_order` (`order_id`),
  KEY `idx_dispatch_org` (`organization_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for pilot_organizations
-- ----------------------------
DROP TABLE IF EXISTS `pilot_organizations`;
CREATE TABLE `pilot_organizations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '飞手组织主键ID',
  `org_code` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '组织业务编码',
  `name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '组织名称',
  `intro` text COLLATE utf8mb4_unicode_ci COMMENT '组织简介',
  `avatar` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '组织头像或封面',
  `photos` text COLLATE utf8mb4_unicode_ci COMMENT '组织图片JSON或文本',
  `address` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '组织地址',
  `business_license` varchar(512) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '营业执照图片',
  `contact_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '联系人姓名',
  `contact_phone` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL COMMENT '联系人电话',
  `pilot_count` int(11) NOT NULL DEFAULT '0' COMMENT '关联飞手数量',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '组织状态 1启用0停用',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL DEFAULT '0' COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `org_code` (`org_code`),
  KEY `idx_org_status` (`status`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of pilot_organizations
-- ----------------------------
BEGIN;
INSERT INTO `pilot_organizations` VALUES (1, 'ORG682640', '绿野飞手合作社', '专注东北大田植保', '', '[]', '黑龙江哈尔滨', '', '王总', '13800000001', 2, 1, 1, 1791974682640, 1792077681851);
INSERT INTO `pilot_organizations` VALUES (2, 'ORG191688', '测试组织', '组织简介', '/uploads/general/1791975165540-aef4865257781b4f.jpeg', '[\"/uploads/general/1791975176265-6c33884795684fb9.jpeg\"]', '海南三亚崖州区', '/uploads/general/1791975172765-02651e23da62406e.jpeg', '孙亮', '18136228372', 1, 0, 1, 1791975191688, 1794824795258);
INSERT INTO `pilot_organizations` VALUES (3, 'ORG837292', '东方农服', '', '', '[]', '', '', '华哥', '18684945588', 1, 0, 1, 1794882837292, 1794883341043);
COMMIT;

-- ----------------------------
-- Table structure for pilots
-- ----------------------------
DROP TABLE IF EXISTS `pilots`;
CREATE TABLE `pilots` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '飞手主键ID',
  `external_id` varchar(64) DEFAULT NULL COMMENT '外部业务编码',
  `type` varchar(32) NOT NULL DEFAULT 'platformPilot' COMMENT '飞手类型',
  `name` varchar(64) NOT NULL COMMENT '飞手姓名',
  `organization` varchar(128) DEFAULT NULL COMMENT '组织备注或组织名称',
  `pilot_organization_id` bigint(20) unsigned DEFAULT NULL COMMENT '关联飞手组织ID',
  `phone` varchar(32) DEFAULT NULL COMMENT '联系电话',
  `certified` tinyint(4) NOT NULL DEFAULT '0' COMMENT '是否已认证',
  `certificates` text COMMENT '证书图片及类型JSON',
  `age` int(11) DEFAULT NULL COMMENT '年龄',
  `experience_years` int(11) DEFAULT NULL COMMENT '从业经验年数',
  `rating` varchar(16) DEFAULT '4.8' COMMENT '飞手评分',
  `latitude` double DEFAULT NULL COMMENT '常驻纬度',
  `longitude` double DEFAULT NULL COMMENT '常驻经度',
  `subtitle` varchar(255) DEFAULT NULL COMMENT '飞手简介副标题',
  `tags` json DEFAULT NULL COMMENT '飞手标签JSON',
  `avatar` varchar(512) DEFAULT NULL COMMENT '飞手头像地址',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '账号状态 1启用0停用',
  `is_vip` tinyint(4) NOT NULL DEFAULT '0' COMMENT '是否VIP飞手',
  `gender` tinyint(4) NOT NULL DEFAULT '0' COMMENT '性别 0未知1男2女',
  `certification_apply_mode` varchar(16) DEFAULT 'none' COMMENT '认证申请方式',
  `certification_status` varchar(32) DEFAULT 'none' COMMENT '认证审核状态',
  `certification_note` varchar(255) DEFAULT NULL COMMENT '认证备注或审核说明',
  `certification_submitted_at` bigint(20) unsigned DEFAULT NULL COMMENT '认证提交时间戳',
  `certification_reviewed_at` bigint(20) unsigned DEFAULT NULL COMMENT '认证审核时间戳',
  `certification_region` varchar(128) DEFAULT NULL COMMENT '常驻地区文本',
  `certification_intro` text COMMENT '认证资料中的个人简介',
  `id_card_front` varchar(512) DEFAULT NULL COMMENT '身份证正面图片',
  `id_card_back` varchar(512) DEFAULT NULL COMMENT '身份证反面图片',
  `wechat_openid` varchar(128) DEFAULT NULL COMMENT '微信OpenID',
  `wechat_unionid` varchar(128) DEFAULT NULL COMMENT '微信UnionID',
  `first_login_at` bigint(20) unsigned DEFAULT NULL COMMENT '首次登录时间戳',
  `last_login_at` bigint(20) unsigned DEFAULT NULL COMMENT '最近登录时间戳',
  `login_count` int(11) NOT NULL DEFAULT '0' COMMENT '累计登录次数',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL DEFAULT '0' COMMENT '更新时间戳',
  `location` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `external_id` (`external_id`),
  KEY `idx_pilots_status` (`status`),
  KEY `idx_pilots_wechat` (`wechat_openid`),
  KEY `idx_pilots_org` (`pilot_organization_id`)
) ENGINE=InnoDB AUTO_INCREMENT=59 DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Records of pilots
-- ----------------------------
BEGIN;
INSERT INTO `pilots` VALUES (1, 'r1', 'platformPilot', '平台飞手·王师傅', '叫个飞手 · 三亚直营队', NULL, '13800000001', 1, NULL, 36, 8, '4.9', 18.31842, 109.6088, '距您3.2km，可飞防/播撒，30分钟内可到场', '[\"平台保障\", \"认证飞手\"]', '/assets/map/avatar-platform.png', 1, 1, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 0, NULL);
INSERT INTO `pilots` VALUES (2, 'r2', 'orgPilot', '社会飞手·李师傅', '海棠区合作飞防队', 1, '13800000002', 0, '[{\"type\":\"caac\",\"url\":\"https://example.com/caac.jpg\"},{\"type\":\"djisdk\",\"url\":\"https://example.com/dji.jpg\"}]', 41, 6, '4.8', 18.30995, 109.62241, '距您5.1km，擅长丘陵地块飞防', '[\"个人飞手\", \"有保险\"]', '/assets/map/avatar-social.png', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 1791974694273, NULL);
INSERT INTO `pilots` VALUES (3, 'r3', 'platformPilot', '平台飞手·陈队长', '叫个飞手 · 海棠保障站', NULL, '13800000003', 1, NULL, 33, 9, '4.9', 18.32531, 109.63254, '距您6.4km，可测绘/巡检，团队作业', '[\"平台保障\", \"测绘经验\"]', '/assets/map/avatar-platform.png', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 0, NULL);
INSERT INTO `pilots` VALUES (4, 'r4', 'socialPilot', '社会飞手·周师傅', '藤桥镇个体飞手', NULL, '13800000004', 0, NULL, 29, 4, '4.7', 18.30036, 109.59944, '距您4.4km，今日空档可接播撒', '[\"个人飞手\", \"播撒经验\"]', '/assets/map/avatar-social.png', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 0, NULL);
INSERT INTO `pilots` VALUES (5, 'r5', 'platformPilot', '平台飞手·黄师傅', '叫个飞手 · 应急调度组', NULL, '13800000005', 1, NULL, 38, 11, '5.0', 18.31412, 109.64187, '距您7.2km，可吊运/植保，支持夜间响应', '[\"平台保障\", \"夜间值守\"]', '/assets/map/avatar-platform.png', 1, 1, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 1791803935000, 0, NULL);
INSERT INTO `pilots` VALUES (11, 'p-1792217090838-7mck', 'socialPilot', '飞手qsRI', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3Wj70U2IWRb0vLJyKmTqsRI', NULL, 1792217090838, 1792217093760, 2, 1792217090838, 1792217093760, '');
INSERT INTO `pilots` VALUES (12, 'p-1792217092522-867p', 'socialPilot', '飞手X4zM', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3aBpXy9pJ9XthRBeydkX4zM', NULL, 1792217092522, 1792217207676, 3, 1792217092522, 1792217207676, '');
INSERT INTO `pilots` VALUES (13, 'p-1792217106076-5pyh', 'socialPilot', '飞手eyOg', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', NULL, 1792217106076, 1794827777535, 6, 1792217106076, 1794827777535, '');
INSERT INTO `pilots` VALUES (14, 'p-1792217108564-blv9', 'socialPilot', '飞手SSCc', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', NULL, 1792217108564, 1794827777576, 5, 1792217108564, 1794827777576, '');
INSERT INTO `pilots` VALUES (15, 'p-1792220428526-b29e', 'socialPilot', '飞手m5So', '', NULL, '18761652455', 0, NULL, NULL, 0, '4.8', NULL, NULL, '协助认证申请已提交，请注意接听电话', '[]', '', 1, 0, 0, 'assist', 'pending', '用户申请协助认证，请回拨 177 开头海南号码完成飞手认证沟通', 1792220495113, NULL, NULL, NULL, NULL, NULL, 'o9lpt3Y9GIZ4nqnKGhI5SBsim5So', NULL, 1792220428526, 1794326179431, 16, 1792220428526, 1794326179431, '');
INSERT INTO `pilots` VALUES (16, 'p-1792221718340-yzvu', 'socialPilot', '飞手-v64', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3QQdlAvF4gSP47owe27-v64', NULL, 1792221718340, 1792221722509, 2, 1792221718340, 1792221722509, '');
INSERT INTO `pilots` VALUES (17, 'p-1792221718348-j4qy', 'socialPilot', '飞手R2CY', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3SvqtnB9-4D17UdggCvR2CY', NULL, 1792221718348, 1792221830762, 3, 1792221718348, 1792221830762, '');
INSERT INTO `pilots` VALUES (18, 'p-1792221733635-zf8b', 'socialPilot', '飞手cvNY', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3e-H_KglgYuA6hDg1l8cvNY', NULL, 1792221733635, 1792221733635, 1, 1792221733635, 0, '');
INSERT INTO `pilots` VALUES (19, 'p-1792233043486-f5m8', 'socialPilot', '飞手mpuM', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3RgbLsXg8f6fIVCEgq3mpuM', NULL, 1792233043486, 1792233043486, 1, 1792233043486, 0, '');
INSERT INTO `pilots` VALUES (20, 'p-1792236333008-zhos', 'socialPilot', '飞手jNSg', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3SP_-P4S_0g9yL0cuq6jNSg', NULL, 1792236333008, 1792236348419, 3, 1792236333008, 1792236348419, '');
INSERT INTO `pilots` VALUES (21, 'p-1792236336883-g4aw', 'socialPilot', '飞手IQuo', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3VtxUGSREckSZq-1P31IQuo', NULL, 1792236336883, 1792236455066, 3, 1792236336883, 1792236455066, '');
INSERT INTO `pilots` VALUES (22, 'p-1792251108637-apag', 'platformPilot', '张老机长', '无组织', NULL, '13150831357', 1, '[{\"url\":\"/uploads/general/1793604819667-69b13c8b638eb86d.jpg\"}]', 31, 0, '4.8', NULL, NULL, '认证资料待审核，请耐心等待电话通知', '[]', '', 1, 0, 0, 'self', 'approved', '飞手自行认证资料已提交，等待人工审查', 1793604885738, 1794376601965, '海南省 三亚市 崖州区', '', '/uploads/general/1793604849657-e23ce7bb0304e773.jpg', '/uploads/general/1793604859256-ca9ee69af00461b5.jpg', 'o9lpt3THNp_XVz1RjND18iBCnUC8', NULL, 1792251108637, 1794364485660, 86, 1792251108637, 1794376601965, '');
INSERT INTO `pilots` VALUES (23, 'p-1792512577196-rrrp', 'socialPilot', '飞手tcw0', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3SvpvEQ6IrYm_KlQX7Qtcw0', NULL, 1792512577196, 1792512577196, 1, 1792512577196, 0, '');
INSERT INTO `pilots` VALUES (24, 'p-1792554891647-e9wp', 'socialPilot', '飞手jie', '无组织', NULL, '19373842976', 1, '[{\"url\":\"/uploads/general/1794376446146-f3645ca67fd43ab2.jpg\"}]', 22, 5, '4.8', NULL, NULL, '认证资料待审核，请耐心等待电话通知', '[]', '', 1, 0, 0, 'self', 'approved', '飞手自行认证资料已提交，等待人工审查', 1794376533988, 1794376555340, '海南省 省直辖县级行政区划 乐东黎族自治县', '', '/uploads/general/1794376516264-bade15f6643ea7e2.jpg', '/uploads/general/1794376521451-9c52db21127d1147.jpg', 'o9lpt3UR3vNylrPpjAwKYW8qPXOI', NULL, 1792554891647, 1794376578949, 15, 1792554891647, 1794376578949, '');
INSERT INTO `pilots` VALUES (25, 'p-1792559133615-xb1c', 'socialPilot', '飞手iaz8', '无组织', NULL, '15103024241', 0, '[{\"url\":\"/uploads/general/1794066241455-46d03a312dfcbe05.jpg\"}]', 38, 2, '4.8', NULL, NULL, '认证资料待审核，请耐心等待电话通知', '[]', '', 1, 0, 0, 'self', 'pending', '飞手自行认证资料已提交，等待人工审查', 1794066334905, NULL, '海南省 省直辖县级行政区划 屯昌县', '', '/uploads/general/1794066297810-9c615bb48559505d.jpg', '/uploads/general/1794066315676-63d7bc603dcc67b2.jpg', 'o9lpt3cOx3teX1L8GvzdmPI7iaz8', NULL, 1792559133615, 1794066372661, 56, 1792559133615, 1794464908330, '');
INSERT INTO `pilots` VALUES (26, 'p-1792573417454-qtjr', 'socialPilot', '飞手pyBo', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3ZxbMCD9eGY4rIdOjVupyBo', NULL, 1792573417454, 1792573484962, 4, 1792573417454, 1792573484962, '');
INSERT INTO `pilots` VALUES (27, 'p-1792650290909-4k17', 'socialPilot', '飞手l1lo', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3eEBCCewasZNh0zhgL8l1lo', NULL, 1792650290909, 1792650428453, 2, 1792650290909, 1792650428453, '');
INSERT INTO `pilots` VALUES (28, 'p-1792651186992-hz7w', 'socialPilot', '飞手mPmg', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3TiMVOQ6R3iHNFtxOU0mPmg', NULL, 1792651186992, 1792651250512, 4, 1792651186992, 1792651250512, '');
INSERT INTO `pilots` VALUES (29, 'p-1792652433700-fcrm', 'socialPilot', '飞手J-cY', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3Zb3dwxI3Wy2zt6Jz0wJ-cY', NULL, 1792652433700, 1792652571033, 2, 1792652433700, 1792652571033, '');
INSERT INTO `pilots` VALUES (30, 'p-1792723923745-cxdl', 'socialPilot', '飞手v_yw', '', 3, '18684945588', 0, '[]', NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 1, 0, 'none', 'none', '', NULL, NULL, '', '', '', '', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', '', 1792723923745, 1794895885204, 33, 1792723923745, 1794895885204, '');
INSERT INTO `pilots` VALUES (31, 'p-1792850315122-4ie3', 'socialPilot', '飞手0bRg', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', NULL, 1792850315122, 1792850418686, 8, 1792850315122, 1792850418686, '');
INSERT INTO `pilots` VALUES (32, 'p-1792990325234-8kx5', 'socialPilot', '飞手TqKo', '', NULL, '19943236560', 0, NULL, NULL, 0, '4.8', NULL, NULL, '协助认证申请已提交，请注意接听电话', '[]', '', 1, 0, 0, 'assist', 'pending', '用户申请协助认证，请回拨 177 开头海南号码完成飞手认证沟通', 1793089457253, NULL, NULL, NULL, NULL, NULL, 'o9lpt3fab5YUNuOZQDdhHx7STqKo', NULL, 1792990325234, 1793602309721, 14, 1792990325234, 1793602309721, '');
INSERT INTO `pilots` VALUES (33, 'p-1793030015491-hvjd', 'socialPilot', '飞手jzhg', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3VRby4qQnQwUg6Qqokxjzhg', NULL, 1793030015491, 1794144203946, 5, 1793030015491, 1794144203946, '');
INSERT INTO `pilots` VALUES (34, 'p-1793093022622-l09c', 'socialPilot', '飞手ijGw', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3UZitu5US7Pq5_T58X8ijGw', NULL, 1793093022622, 1793176496138, 19, 1793093022622, 1793176496138, '');
INSERT INTO `pilots` VALUES (35, 'p-1793154577206-43nb', 'socialPilot', '飞手svwQ', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3fvsfnLvRj9niZLTXgSsvwQ', NULL, 1793154577206, 1793878341613, 2, 1793154577206, 1793878341613, '');
INSERT INTO `pilots` VALUES (36, 'p-1793261969714-u4zn', 'socialPilot', '飞手jl5g', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', NULL, 1793261969714, 1793604484584, 5, 1793261969714, 1793604484584, '');
INSERT INTO `pilots` VALUES (37, 'p-1793294709087-stn9', 'socialPilot', '飞手X__Q', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3fuZek4spB93f0HoAFNX__Q', NULL, 1793294709087, 1793294709087, 1, 1793294709087, 0, '');
INSERT INTO `pilots` VALUES (38, 'p-1793310255687-gerv', 'socialPilot', '飞手h2Gk', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3eHfhZ4Q4G0uijOj5r-h2Gk', NULL, 1793310255687, 1793310255687, 1, 1793310255687, 0, '');
INSERT INTO `pilots` VALUES (39, 'p-1793325681009-m12x', 'socialPilot', '飞手CEFM', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3RJmV2nbFgIaKioG53-CEFM', NULL, 1793325681009, 1793924367141, 3, 1793325681009, 1793924367141, '');
INSERT INTO `pilots` VALUES (40, 'p-1793401300617-qykc', 'socialPilot', '海南智航无人机运营服务有限公司', '无组织', NULL, '17784621320', 0, '[{\"url\":\"/uploads/general/1793403228372-18430056dc011ada.jpg\"}]', 36, 3, '4.8', NULL, NULL, '认证资料待审核，请耐心等待电话通知', '[]', '/uploads/general/1793403411376-58a30018f806c35e.jpg', 1, 0, 0, 'self', 'pending', '飞手自行认证资料已提交，等待人工审查', 1793403411476, NULL, '海南省 三亚市 天涯区', '从事农业10多年。无人机植保6年，无人机吊运三年。无人机相关证件都有。提供无人机的各种方案与套餐。', '/uploads/general/1793403395531-b2e75f13da849287.jpg', '/uploads/general/1793403408454-b17d95672ece3637.jpg', 'o9lpt3T97Kypq9472WniSOnNKq-U', NULL, 1793401300617, 1794640851591, 13, 1793401300617, 1794640851591, '');
INSERT INTO `pilots` VALUES (41, 'p-1793620822558-za00', 'socialPilot', '飞手shJ4', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3fJ0H_BTeSC5HI7khcdshJ4', NULL, 1793620822558, 1794756434019, 3, 1793620822558, 1794756434019, '');
INSERT INTO `pilots` VALUES (42, 'p-1793627273461-bpm8', 'socialPilot', '飞手Wc70', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3ec84k5WusyGmv7fkdMWc70', NULL, 1793627273461, 1793627314762, 4, 1793627273461, 1793627314762, '');
INSERT INTO `pilots` VALUES (43, 'p-1793673341045-a64x', 'socialPilot', '飞手aKgQ', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3YyaTyN4uF_uSS-kkOnaKgQ', NULL, 1793673341045, 1793674406319, 16, 1793673341045, 1793674406319, '');
INSERT INTO `pilots` VALUES (44, 'p-1793674336259-7r9o', 'socialPilot', '飞手Y6VE', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3SyQf3rDh2zrku1lOSpY6VE', NULL, 1793674336259, 1793844493857, 7, 1793674336259, 1793844493857, '');
INSERT INTO `pilots` VALUES (47, 'p-1793945334651-ckg7', 'socialPilot', '飞手YjPU', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3UcKu_kglWB1BMsHtkHYjPU', NULL, 1793945334651, 1793945353291, 2, 1793945334651, 1794320930358, '');
INSERT INTO `pilots` VALUES (49, 'p-1794320500070-akj0', 'socialPilot', 'Msjsll', '无组织', 2, '18136228372', 1, '[{\"type\":\"other\",\"url\":\"/uploads/general/1794320521902-8046657e20639464.jpg\",\"name\":\"\"}]', 36, 3, '4.8', NULL, NULL, '认证资料待审核，请耐心等待电话通知', '[]', '/uploads/general/1794321294746-e1b69b8baee40932.jpg', 1, 0, 0, 'self', 'approved', '飞手自行认证资料已提交，等待人工审查', 1794321294818, 1794323941445, '北京市 北京市 东城区', '可以', '/uploads/general/1794321286083-a957865f84ed6c30.jpg', '/uploads/general/1794321289732-4302a8caa9419906.jpg', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', '', 1794320500070, 1794896419436, 22, 1794320500070, 1794896419436, '');
INSERT INTO `pilots` VALUES (50, 'p-1794324400474-3myb', 'socialPilot', '飞手5RgU', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3ZpkmCg5n8EWM4b_U4r5RgU', NULL, 1794324400474, 1794324402769, 2, 1794324400474, 1794324402769, '');
INSERT INTO `pilots` VALUES (51, 'p-1794324404951-8zmq', 'socialPilot', '飞手-6iM', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3QSSZ-9TAG4JQTHYZGr-6iM', NULL, 1794324404951, 1794324525046, 3, 1794324404951, 1794324525046, '');
INSERT INTO `pilots` VALUES (52, 'p-1794364218845-jk47', 'socialPilot', '飞手ivls', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3Y3LJqKPGVws4fa25qjivls', NULL, 1794364218845, 1794364218845, 1, 1794364218845, 0, '');
INSERT INTO `pilots` VALUES (53, 'p-1794369290151-huf4', 'socialPilot', '飞手H8xI', '', NULL, '18889935437', 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', NULL, 1794369290151, 1794369556450, 7, 1794369290151, 1794369556450, '');
INSERT INTO `pilots` VALUES (54, 'p-1794388373251-3lyg', 'socialPilot', '飞手Mcg8', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3Y2ZAQ4lIdM5vMpis-rMcg8', NULL, 1794388373251, 1794388401211, 3, 1794388373251, 1794388401211, '');
INSERT INTO `pilots` VALUES (55, 'p-1794450693888-fdj7', 'socialPilot', '飞手N8OU', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3d4_05nP7N06BFa7PjZN8OU', NULL, 1794450693888, 1794450693888, 1, 1794450693888, 0, '');
INSERT INTO `pilots` VALUES (56, 'p-1794454596498-kruw', 'socialPilot', '飞手EMBE', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', NULL, 1794454596498, 1794454727604, 8, 1794454596498, 1794454727604, '');
INSERT INTO `pilots` VALUES (57, 'p-1794797762965-396g', 'socialPilot', '飞手fFiw', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3cZJMmVLECAHL0Jsx3YfFiw', NULL, 1794797762965, 1794805244490, 6, 1794797762965, 1794805244490, '');
INSERT INTO `pilots` VALUES (58, 'p-1794827766653-m4mn', 'socialPilot', '飞手3Bj4', '', NULL, NULL, 0, NULL, NULL, 0, '4.8', NULL, NULL, '新注册飞手，请完善资料', '[]', '', 1, 0, 0, 'none', 'none', NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'o9lpt3VVLAFdupou7sjgqTYF3Bj4', NULL, 1794827766653, 1794827899414, 3, 1794827766653, 1794827899414, '');
COMMIT;

-- ----------------------------
-- Table structure for platform_operations
-- ----------------------------
DROP TABLE IF EXISTS `platform_operations`;
CREATE TABLE `platform_operations` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '平台运营主键ID',
  `pilot_settled_count` int(11) NOT NULL DEFAULT '22' COMMENT '平台展示的飞手入驻数量',
  `operation_manager_openids` text COLLATE utf8mb4_unicode_ci COMMENT '运营管理人员微信openid列表(JSON数组字符串)',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of platform_operations
-- ----------------------------
BEGIN;
INSERT INTO `platform_operations` VALUES (1, 35, '[\"o9lpt3Y9GIZ4nqnKGhI5SBsim5So\",\"o9lpt3cEfIiGruQit3dt7Wy97cVs\",\"o9lpt3THNp_XVz1RjND18iBCnUC8\",\"o9lpt3ThvoZQjQ6ubBasJWckv_yw\"]', 1792226252986, 1794883537688);
COMMIT;

-- ----------------------------
-- Table structure for prep_check_records
-- ----------------------------
DROP TABLE IF EXISTS `prep_check_records`;
CREATE TABLE `prep_check_records` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '准备检查记录主键ID',
  `order_preparation_id` bigint(20) unsigned NOT NULL COMMENT '订单准备项ID',
  `order_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '订单ID',
  `pilot_id` bigint(20) unsigned DEFAULT NULL COMMENT '飞手ID',
  `check_type` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '检查类型',
  `result` json DEFAULT NULL COMMENT '检查结果JSON',
  `status` tinyint(4) NOT NULL DEFAULT '0' COMMENT '记录状态',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_pcr_op` (`order_preparation_id`),
  KEY `idx_pcr_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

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
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '准备模板主键ID',
  `title` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '准备项标题',
  `description` text COLLATE utf8mb4_unicode_ci COMMENT '准备项说明',
  `check_types` json DEFAULT NULL COMMENT '检查类型JSON',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '状态 1启用0停用',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Table structure for quotes
-- ----------------------------
DROP TABLE IF EXISTS `quotes`;
CREATE TABLE `quotes` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '报价主键ID',
  `order_id` varchar(64) NOT NULL COMMENT '关联订单ID',
  `pilot_id` bigint(20) unsigned DEFAULT NULL COMMENT '飞手ID',
  `pilot_name` varchar(64) NOT NULL COMMENT '飞手姓名',
  `type_label` varchar(64) DEFAULT NULL COMMENT '报价类型说明',
  `distance` varchar(16) DEFAULT NULL COMMENT '距离提示',
  `score` varchar(16) DEFAULT NULL COMMENT '飞手评分快照',
  `price` double NOT NULL COMMENT '报价金额',
  `arrival_hint` varchar(255) DEFAULT NULL COMMENT '到场说明',
  `tags` json DEFAULT NULL COMMENT '报价标签JSON',
  `is_won` tinyint(4) NOT NULL DEFAULT '0' COMMENT '是否中标',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_quotes_order` (`order_id`),
  KEY `idx_quotes_pilot` (`pilot_id`)
) ENGINE=InnoDB AUTO_INCREMENT=20 DEFAULT CHARSET=utf8mb4;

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
INSERT INTO `quotes` VALUES (19, 'order-1792211993355-9103', 49, 'Msjsll', '报价', '', '4.8', 11, '', '[]', 1, 1794827182529);
COMMIT;

-- ----------------------------
-- Table structure for reports
-- ----------------------------
DROP TABLE IF EXISTS `reports`;
CREATE TABLE `reports` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '报告主键ID',
  `order_id` varchar(64) NOT NULL COMMENT '关联订单ID',
  `pilot_id` bigint(20) unsigned DEFAULT NULL COMMENT '飞手ID',
  `report_no` varchar(64) DEFAULT NULL COMMENT '报告编号',
  `location` varchar(255) NOT NULL COMMENT '作业地点',
  `acreage` double NOT NULL DEFAULT '0' COMMENT '作业面积',
  `weather` varchar(64) DEFAULT NULL COMMENT '天气情况',
  `rating` varchar(16) DEFAULT '5.0' COMMENT '作业评分',
  `tags` json DEFAULT NULL COMMENT '报告标签JSON',
  `timeline` json DEFAULT NULL COMMENT '时间线JSON',
  `trace_grid` json DEFAULT NULL COMMENT '轨迹网格JSON',
  `attachments` json DEFAULT NULL COMMENT '附件JSON',
  `conclusion` text COMMENT '结论说明',
  `customer_sig_url` varchar(512) DEFAULT NULL COMMENT '客户签名图片',
  `pilot_sig_url` varchar(512) DEFAULT NULL COMMENT '飞手签名图片',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_id` (`order_id`),
  UNIQUE KEY `report_no` (`report_no`),
  KEY `idx_reports_order` (`order_id`),
  KEY `idx_reports_pilot` (`pilot_id`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4;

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
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '服务类型主键ID',
  `name` varchar(64) NOT NULL COMMENT '服务名称',
  `code` varchar(64) NOT NULL COMMENT '服务编码',
  `icon_name` varchar(64) DEFAULT NULL,
  `icon_color` varchar(16) DEFAULT '#19b56b',
  `sort` int(11) NOT NULL DEFAULT '0' COMMENT '排序值',
  `status` tinyint(4) NOT NULL DEFAULT '1' COMMENT '状态 1启用0停用',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  `category` varchar(64) DEFAULT NULL COMMENT '服务分类',
  `icon` varchar(32) DEFAULT NULL COMMENT '图标标识',
  `unit` varchar(16) DEFAULT '亩' COMMENT '计价单位',
  `description` text COMMENT '服务说明',
  PRIMARY KEY (`id`),
  UNIQUE KEY `code` (`code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4;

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
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '微信账号主键ID',
  `app_id` varchar(64) NOT NULL COMMENT '微信应用AppID',
  `openid` varchar(128) NOT NULL COMMENT '微信OpenID',
  `unionid` varchar(128) DEFAULT NULL COMMENT '微信UnionID',
  `session_key` varchar(255) DEFAULT NULL COMMENT '微信会话密钥',
  `role` varchar(16) NOT NULL COMMENT '小程序端角色',
  `user_type` varchar(16) NOT NULL COMMENT '关联业务用户类型',
  `user_id` bigint(20) unsigned DEFAULT NULL COMMENT '关联业务用户ID',
  `nick_name` varchar(128) DEFAULT NULL COMMENT '微信昵称',
  `avatar_url` varchar(512) DEFAULT NULL COMMENT '微信头像地址',
  `login_count` int(11) NOT NULL DEFAULT '0' COMMENT '累计登录次数',
  `last_login_at` bigint(20) unsigned DEFAULT NULL COMMENT '最近登录时间戳',
  `last_login_ip` varchar(64) DEFAULT NULL COMMENT '最近登录IP',
  `first_login_at` bigint(20) unsigned DEFAULT NULL COMMENT '首次登录时间戳',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_wx` (`app_id`,`openid`),
  KEY `idx_wx_user` (`user_type`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=58 DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Records of wx_accounts
-- ----------------------------
BEGIN;
INSERT INTO `wx_accounts` VALUES (5, 'wx735e9a0ee1368fa0', 'o9lpt3Wj70U2IWRb0vLJyKmTqsRI', NULL, 'CNQkr4BZg8STnWp58miSYQ==', 'pilot', 'pilot', 11, '微信用户qsRI', '', 3, 1792217093760, '124.220.124.244', 1792217081662, 1792217081662);
INSERT INTO `wx_accounts` VALUES (6, 'wx735e9a0ee1368fa0', 'o9lpt3aBpXy9pJ9XthRBeydkX4zM', NULL, 'ATtW5kRkq6ftTdK/MyMY8A==', 'pilot', 'pilot', 12, '飞手X4zM', '', 3, 1792217207676, '119.84.150.102', 1792217092522, 1792217092522);
INSERT INTO `wx_accounts` VALUES (7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', NULL, 'I7rTWVRUyp2TsA0gPk1c5w==', 'pilot', 'pilot', 13, '微信用户eyOg', '', 11, 1794827777535, '124.220.124.244', 1792217093071, 1792217093071);
INSERT INTO `wx_accounts` VALUES (8, 'wx735e9a0ee1368fa0', 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', NULL, 'oemDWYrf6zAE0ZpKdsKx7A==', 'pilot', 'pilot', 14, '微信用户SSCc', '', 7, 1794827777576, '124.220.124.159', 1792217095699, 1792217095699);
INSERT INTO `wx_accounts` VALUES (9, 'wx735e9a0ee1368fa0', 'o9lpt3Y9GIZ4nqnKGhI5SBsim5So', NULL, 'UEIJ6n6PJezUX3VHOJ85Aw==', 'pilot', 'pilot', 15, '飞手m5So', '', 16, 1794326179431, '36.1.26.19', 1792220428526, 1792220428526);
INSERT INTO `wx_accounts` VALUES (10, 'wx735e9a0ee1368fa0', 'o9lpt3QQdlAvF4gSP47owe27-v64', NULL, '/aiV2S/UebzbBzGQ3/A0+g==', 'pilot', 'pilot', 16, '微信用户-v64', '', 3, 1792221722509, '124.220.124.159', 1792221709100, 1792221709100);
INSERT INTO `wx_accounts` VALUES (11, 'wx735e9a0ee1368fa0', 'o9lpt3SvqtnB9-4D17UdggCvR2CY', NULL, 'e1Pqs2kWXsJQikxmTdcEfA==', 'pilot', 'pilot', 17, '飞手R2CY', '', 3, 1792221830762, '119.84.150.100', 1792221718348, 1792221718348);
INSERT INTO `wx_accounts` VALUES (12, 'wx735e9a0ee1368fa0', 'o9lpt3e-H_KglgYuA6hDg1l8cvNY', NULL, 'BxBUNZeYuH8M9GHu6Mq4LA==', 'pilot', 'pilot', 18, '微信用户cvNY', '', 2, 1792221733635, '124.220.126.5', 1792221720688, 1792221720688);
INSERT INTO `wx_accounts` VALUES (13, 'wx735e9a0ee1368fa0', 'o9lpt3RgbLsXg8f6fIVCEgq3mpuM', NULL, 'T0RRApkcfdh+Hmbx8Mwg/Q==', 'pilot', 'pilot', 19, '飞手mpuM', '', 1, 1792233043486, '119.84.150.113', 1792233043486, 1792233043486);
INSERT INTO `wx_accounts` VALUES (14, 'wx735e9a0ee1368fa0', 'o9lpt3SP_-P4S_0g9yL0cuq6jNSg', NULL, 'Dv7nOH25fnheCD9P1azgDA==', 'pilot', 'pilot', 20, '微信用户jNSg', '', 5, 1792236348419, '124.220.124.159', 1792236321941, 1792236321941);
INSERT INTO `wx_accounts` VALUES (15, 'wx735e9a0ee1368fa0', 'o9lpt3VtxUGSREckSZq-1P31IQuo', NULL, 'SGM4N3ATzNnGOeGGHEkuEw==', 'pilot', 'pilot', 21, '飞手IQuo', '', 3, 1792236455066, '119.84.150.105', 1792236336883, 1792236336883);
INSERT INTO `wx_accounts` VALUES (16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', NULL, 'gfPa3i0oCcZS61ZLOtPIug==', 'customer', 'customer', 13, '飞手nUC8', '', 148, 1794472024364, '183.255.191.11', 1792251108637, 1792251108637);
INSERT INTO `wx_accounts` VALUES (17, 'wx735e9a0ee1368fa0', 'o9lpt3SvpvEQ6IrYm_KlQX7Qtcw0', NULL, 'foA0Y8r/DDiMWhU7F2hHww==', 'pilot', 'pilot', 23, '微信用户tcw0', '', 2, 1792512577196, '124.220.126.5', 1792512562318, 1792512562318);
INSERT INTO `wx_accounts` VALUES (18, 'wx735e9a0ee1368fa0', 'o9lpt3UR3vNylrPpjAwKYW8qPXOI', NULL, 'kZ0shYe0QKlvirwgIvbUxg==', 'pilot', 'pilot', 24, '飞手PXOI', '', 14, 1794376578949, '36.1.32.214', 1792554891647, 1792554891647);
INSERT INTO `wx_accounts` VALUES (19, 'wx735e9a0ee1368fa0', 'o9lpt3cOx3teX1L8GvzdmPI7iaz8', NULL, 'gr8jZpHj9kxJp00szCwP2w==', 'pilot', 'pilot', 25, '飞手iaz8', '', 57, 1794066372661, '183.254.19.250', 1792559133615, 1792559133615);
INSERT INTO `wx_accounts` VALUES (20, 'wx735e9a0ee1368fa0', 'o9lpt3ZxbMCD9eGY4rIdOjVupyBo', NULL, 'kpiZ1shOun3Ra3CP7qCjQQ==', 'pilot', 'pilot', 26, '飞手pyBo', '', 4, 1792573484962, '36.101.136.132', 1792573417454, 1792573417454);
INSERT INTO `wx_accounts` VALUES (21, 'wx735e9a0ee1368fa0', 'o9lpt3eEBCCewasZNh0zhgL8l1lo', NULL, 'y1s/5+7VaFlEkc+NUHonPQ==', 'pilot', 'pilot', 27, '微信用户l1lo', '', 3, 1792650428453, '211.97.97.31', 1792650286010, 1792650286010);
INSERT INTO `wx_accounts` VALUES (22, 'wx735e9a0ee1368fa0', 'o9lpt3TiMVOQ6R3iHNFtxOU0mPmg', NULL, '2Yr/uHt/zX6oMmS5tARFpw==', 'pilot', 'pilot', 28, '微信用户mPmg', '', 7, 1792651250512, '36.101.226.64', 1792651158078, 1792651158078);
INSERT INTO `wx_accounts` VALUES (23, 'wx735e9a0ee1368fa0', 'o9lpt3Zb3dwxI3Wy2zt6Jz0wJ-cY', NULL, 'csjMerFpco7APjRCX5mpdw==', 'customer', 'customer', 16, '飞手J-cY', '', 6, 1792652598411, '111.29.75.101', 1792652433700, 1792652433700);
INSERT INTO `wx_accounts` VALUES (24, 'wx735e9a0ee1368fa0', 'o9lpt3WV3aJiamoLyxiibjdlPh9Q', NULL, 'SGVYtJ/qjDXlQZq3nGb0eQ==', 'customer', 'customer', 17, '微信用户Ph9Q', '', 2, 1792679382468, '223.104.79.193', 1792679302868, 1792679302868);
INSERT INTO `wx_accounts` VALUES (25, 'wx735e9a0ee1368fa0', 'o9lpt3aMJU99CiaUR2-hLD3uRNo8', NULL, 'eEAlbpD/GdfKocVHI3juuw==', 'customer', 'customer', 18, '微信用户RNo8', '', 2, 1792767605682, '223.160.237.98', 1792722422154, 1792722422154);
INSERT INTO `wx_accounts` VALUES (26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', NULL, '3ZT3Nh+dVm2h+Pw6wu3IoQ==', 'pilot', 'pilot', 30, '微信用户v_yw', '', 44, 1794895885204, '220.200.108.62', 1792722460120, 1792722460120);
INSERT INTO `wx_accounts` VALUES (27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', NULL, 'AfVI8E0Gk+8cUGgUp2znAA==', 'pilot', 'pilot', 31, '飞手0bRg', '', 8, 1792850418686, '183.199.94.183', 1792850315122, 1792850315122);
INSERT INTO `wx_accounts` VALUES (28, 'wx735e9a0ee1368fa0', 'o9lpt3fab5YUNuOZQDdhHx7STqKo', NULL, 'YT/S610QQVpGVMMmgK0IwQ==', 'pilot', 'pilot', 32, '飞手TqKo', '', 18, 1793602309721, '183.255.191.58', 1792990325234, 1792990325234);
INSERT INTO `wx_accounts` VALUES (29, 'wx735e9a0ee1368fa0', 'o9lpt3abmURUPxZV2qDS9W8Ua5DE', NULL, 'tkCM3LTIIFfcM4wy7U6Kew==', 'customer', 'customer', 21, '微信用户a5DE', '', 1, 1793001469842, '223.104.4.122', 1793001469842, 1793001469842);
INSERT INTO `wx_accounts` VALUES (30, 'wx735e9a0ee1368fa0', 'o9lpt3VRby4qQnQwUg6Qqokxjzhg', NULL, 'S/JPQSYASVX3jZQQCpP8tA==', 'pilot', 'pilot', 33, '飞手jzhg', '', 7, 1794144203946, '175.153.140.150', 1793030015491, 1793030015491);
INSERT INTO `wx_accounts` VALUES (31, 'wx735e9a0ee1368fa0', 'o9lpt3UZitu5US7Pq5_T58X8ijGw', NULL, 'nL/hKi9Jkq92kHwtOvrMKg==', 'pilot', 'pilot', 34, '飞手ijGw', '', 19, 1793176496138, '223.160.237.188', 1793093022622, 1793093022622);
INSERT INTO `wx_accounts` VALUES (32, 'wx735e9a0ee1368fa0', 'o9lpt3fvsfnLvRj9niZLTXgSsvwQ', NULL, 'YtESHPYWM1kOW+ldeOFZ/Q==', 'pilot', 'pilot', 35, '飞手svwQ', '', 5, 1793878341613, '122.96.33.255', 1793154577206, 1793154577206);
INSERT INTO `wx_accounts` VALUES (33, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', NULL, '41NKmfI94OXdxymLlYOZkg==', 'pilot', 'pilot', 36, '飞手jl5g', '', 6, 1793604484584, '183.255.191.30', 1793261969714, 1793261969714);
INSERT INTO `wx_accounts` VALUES (34, 'wx735e9a0ee1368fa0', 'o9lpt3fuZek4spB93f0HoAFNX__Q', NULL, 'mtnhW7JFxg4hN7Wc3xmNNA==', 'pilot', 'pilot', 37, '飞手X__Q', '', 1, 1793294709087, '106.60.106.92', 1793294709087, 1793294709087);
INSERT INTO `wx_accounts` VALUES (35, 'wx735e9a0ee1368fa0', 'o9lpt3eHfhZ4Q4G0uijOj5r-h2Gk', NULL, 'q7Ko+pNIrC9DbIxV7oQu4g==', 'pilot', 'pilot', 38, '飞手h2Gk', '', 1, 1793310255687, '183.220.249.126', 1793310255687, 1793310255687);
INSERT INTO `wx_accounts` VALUES (36, 'wx735e9a0ee1368fa0', 'o9lpt3RJmV2nbFgIaKioG53-CEFM', NULL, 'irkRujU/zxmwlywPRoOk5A==', 'pilot', 'pilot', 39, '飞手CEFM', '', 3, 1793924367141, '220.197.21.78', 1793325681009, 1793325681009);
INSERT INTO `wx_accounts` VALUES (37, 'wx735e9a0ee1368fa0', 'o9lpt3T97Kypq9472WniSOnNKq-U', NULL, 'jsyFFSil6zvOu1hMYKDwog==', 'pilot', 'pilot', 40, '飞手Kq-U', '', 13, 1794640851591, '36.1.193.156', 1793401300617, 1793401300617);
INSERT INTO `wx_accounts` VALUES (38, 'wx735e9a0ee1368fa0', 'o9lpt3fJ0H_BTeSC5HI7khcdshJ4', NULL, 'OhiJi35BUMr8ZkS9LnBIEg==', 'pilot', 'pilot', 41, '飞手shJ4', '', 3, 1794756434019, '117.189.232.224', 1793620822558, 1793620822558);
INSERT INTO `wx_accounts` VALUES (39, 'wx735e9a0ee1368fa0', 'o9lpt3ec84k5WusyGmv7fkdMWc70', NULL, '6s/O7/yKG7a1Hj9wCRdekA==', 'pilot', 'pilot', 42, '飞手Wc70', '', 4, 1793627314762, '111.29.232.39', 1793627273461, 1793627273461);
INSERT INTO `wx_accounts` VALUES (40, 'wx735e9a0ee1368fa0', 'o9lpt3YyaTyN4uF_uSS-kkOnaKgQ', NULL, 'MUHEMRau8Pl7uZFICnccFA==', 'pilot', 'pilot', 43, '飞手aKgQ', '', 17, 1793674406319, '36.101.142.230', 1793673341045, 1793673341045);
INSERT INTO `wx_accounts` VALUES (41, 'wx735e9a0ee1368fa0', 'o9lpt3SyQf3rDh2zrku1lOSpY6VE', NULL, 'jQVZHXiNRh75BBVCd824OA==', 'pilot', 'pilot', 44, '飞手Y6VE', '', 7, 1793844493857, '36.101.146.33', 1793674336259, 1793674336259);
INSERT INTO `wx_accounts` VALUES (44, 'wx735e9a0ee1368fa0', 'o9lpt3UcKu_kglWB1BMsHtkHYjPU', NULL, 'JmXWvHAmilavZW5LSOe1PQ==', 'pilot', 'pilot', 47, '飞手YjPU', '', 2, 1793945353291, '58.213.23.74', 1793945334651, 1793945334651);
INSERT INTO `wx_accounts` VALUES (46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', NULL, 'zMZ8WczbMblpi+C1IEZZXQ==', 'pilot', 'pilot', 49, '飞手7cVs', '', 25, 1794896419436, '183.255.191.11', 1794320500070, 1794320500070);
INSERT INTO `wx_accounts` VALUES (47, 'wx735e9a0ee1368fa0', 'o9lpt3ZpkmCg5n8EWM4b_U4r5RgU', NULL, 'DLzwAc7z/xiJa+/fveQ6Pw==', 'pilot', 'pilot', 50, '微信用户5RgU', '', 3, 1794324402769, '124.220.124.159', 1794324389448, 1794324389448);
INSERT INTO `wx_accounts` VALUES (48, 'wx735e9a0ee1368fa0', 'o9lpt3QSSZ-9TAG4JQTHYZGr-6iM', NULL, 'GP4amXTpUXgRsdJO8gFCUQ==', 'pilot', 'pilot', 51, '飞手-6iM', '', 3, 1794324525046, '119.84.150.105', 1794324404951, 1794324404951);
INSERT INTO `wx_accounts` VALUES (49, 'wx735e9a0ee1368fa0', 'o9lpt3Y3LJqKPGVws4fa25qjivls', NULL, '2N180BspQbgsM8cF78bAKg==', 'pilot', 'pilot', 52, '飞手ivls', '', 1, 1794364218845, '223.198.90.237', 1794364218845, 1794364218845);
INSERT INTO `wx_accounts` VALUES (50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', NULL, 'DUMCtuTybapRQEh8igsMFw==', 'pilot', 'pilot', 53, '飞手H8xI', '', 8, 1794369556450, '111.55.160.31', 1794369290151, 1794369290151);
INSERT INTO `wx_accounts` VALUES (51, 'wx735e9a0ee1368fa0', 'o9lpt3Y2ZAQ4lIdM5vMpis-rMcg8', NULL, '+2JXbSJMOwsyZH3VcxIRvw==', 'pilot', 'pilot', 54, '飞手Mcg8', '', 3, 1794388401211, '180.143.73.133', 1794388373251, 1794388373251);
INSERT INTO `wx_accounts` VALUES (52, 'wx735e9a0ee1368fa0', 'o9lpt3d4_05nP7N06BFa7PjZN8OU', NULL, 'EsWK25OqSLr0yeDBD8H7yw==', 'pilot', 'pilot', 55, '飞手N8OU', '', 1, 1794450693888, '111.55.160.16', 1794450693888, 1794450693888);
INSERT INTO `wx_accounts` VALUES (53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', NULL, '6eFs/0qZLwgjt7NtBMdyRg==', 'customer', 'customer', 29, '飞手EMBE', '', 11, 1794797731539, '39.144.69.103', 1794454596498, 1794454596498);
INSERT INTO `wx_accounts` VALUES (54, 'wx735e9a0ee1368fa0', 'o9lpt3cZJMmVLECAHL0Jsx3YfFiw', NULL, 'NmkKGTUd5np0HHlntk07wA==', 'pilot', 'pilot', 57, '飞手fFiw', '', 6, 1794805244490, '183.255.226.57', 1794797762965, 1794797762965);
INSERT INTO `wx_accounts` VALUES (55, 'wx735e9a0ee1368fa0', 'o9lpt3cfEU37AV08ZdZZJi24vle8', NULL, '7olirmnLtRIJt5d+mrMP3Q==', 'customer', 'customer', 30, '微信用户vle8', '', 2, 1794817557366, '111.55.160.102', 1794817548800, 1794817548800);
INSERT INTO `wx_accounts` VALUES (56, 'wx735e9a0ee1368fa0', 'o9lpt3VVLAFdupou7sjgqTYF3Bj4', NULL, 'mGxVWAuEzgz/ajtR2IO9Xw==', 'pilot', 'pilot', 58, '飞手3Bj4', '', 3, 1794827899414, '119.84.150.105', 1794827766653, 1794827766653);
INSERT INTO `wx_accounts` VALUES (57, 'wx735e9a0ee1368fa0', 'o9lpt3SC4kBV8468nuQWsy0j2X1U', NULL, '2AwI9K2tPYXZrdTQsy98tA==', 'customer', 'customer', 31, '微信用户2X1U', '', 1, 1794884016784, '220.200.111.167', 1794884016784, 1794884016784);
COMMIT;

-- ----------------------------
-- Table structure for wx_login_logs
-- ----------------------------
DROP TABLE IF EXISTS `wx_login_logs`;
CREATE TABLE `wx_login_logs` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '微信登录日志主键ID',
  `wx_account_id` bigint(20) unsigned DEFAULT NULL COMMENT '微信账号ID',
  `app_id` varchar(64) NOT NULL COMMENT '微信应用AppID',
  `openid` varchar(128) NOT NULL COMMENT '微信OpenID',
  `role` varchar(16) NOT NULL COMMENT '登录角色',
  `login_ip` varchar(64) DEFAULT NULL COMMENT '登录IP',
  `login_ua` varchar(255) DEFAULT NULL COMMENT '登录UA',
  `login_result` varchar(32) NOT NULL COMMENT '登录结果',
  `fail_reason` varchar(255) DEFAULT NULL COMMENT '失败原因',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`),
  KEY `idx_login_created` (`created_at`),
  KEY `idx_login_openid` (`openid`)
) ENGINE=InnoDB AUTO_INCREMENT=444 DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Records of wx_login_logs
-- ----------------------------
BEGIN;
INSERT INTO `wx_login_logs` VALUES (88, 5, 'wx735e9a0ee1368fa0', 'o9lpt3Wj70U2IWRb0vLJyKmTqsRI', 'customer', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792217081662);
INSERT INTO `wx_login_logs` VALUES (89, 5, 'wx735e9a0ee1368fa0', 'o9lpt3Wj70U2IWRb0vLJyKmTqsRI', 'pilot', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792217090838);
INSERT INTO `wx_login_logs` VALUES (90, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'customer', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792217093071);
INSERT INTO `wx_login_logs` VALUES (91, 5, 'wx735e9a0ee1368fa0', 'o9lpt3Wj70U2IWRb0vLJyKmTqsRI', 'pilot', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792217093760);
INSERT INTO `wx_login_logs` VALUES (92, 8, 'wx735e9a0ee1368fa0', 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', 'customer', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792217095699);
INSERT INTO `wx_login_logs` VALUES (93, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'pilot', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792217106076);
INSERT INTO `wx_login_logs` VALUES (94, 8, 'wx735e9a0ee1368fa0', 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', 'pilot', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792217108564);
INSERT INTO `wx_login_logs` VALUES (95, NULL, 'wx735e9a0ee1368fa0', '', 'customer', '106.55.202.118', 'Tencent Security Team, more information: https://developers.weixin.qq.com/community/minihome/doc/0008ea401c89c02cff2d1345051001 (6ad3109bdf1c27bb9e836e232a96) f6a6', 'fail_code_invalid', '微信登录失败：40163 code been used, rid: 6ad310ac-3c50fd64-22fef2de', 1792217260812);
INSERT INTO `wx_login_logs` VALUES (99, 10, 'wx735e9a0ee1368fa0', 'o9lpt3QQdlAvF4gSP47owe27-v64', 'customer', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792221709100);
INSERT INTO `wx_login_logs` VALUES (100, 10, 'wx735e9a0ee1368fa0', 'o9lpt3QQdlAvF4gSP47owe27-v64', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792221718340);
INSERT INTO `wx_login_logs` VALUES (101, 12, 'wx735e9a0ee1368fa0', 'o9lpt3e-H_KglgYuA6hDg1l8cvNY', 'customer', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792221720688);
INSERT INTO `wx_login_logs` VALUES (102, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'customer', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792221721077);
INSERT INTO `wx_login_logs` VALUES (103, 10, 'wx735e9a0ee1368fa0', 'o9lpt3QQdlAvF4gSP47owe27-v64', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792221722509);
INSERT INTO `wx_login_logs` VALUES (104, 12, 'wx735e9a0ee1368fa0', 'o9lpt3e-H_KglgYuA6hDg1l8cvNY', 'pilot', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792221733635);
INSERT INTO `wx_login_logs` VALUES (105, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'pilot', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792221733848);
INSERT INTO `wx_login_logs` VALUES (129, 14, 'wx735e9a0ee1368fa0', 'o9lpt3SP_-P4S_0g9yL0cuq6jNSg', 'customer', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792236321941);
INSERT INTO `wx_login_logs` VALUES (130, 14, 'wx735e9a0ee1368fa0', 'o9lpt3SP_-P4S_0g9yL0cuq6jNSg', 'pilot', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792236333008);
INSERT INTO `wx_login_logs` VALUES (131, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'customer', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792236333414);
INSERT INTO `wx_login_logs` VALUES (132, 14, 'wx735e9a0ee1368fa0', 'o9lpt3SP_-P4S_0g9yL0cuq6jNSg', 'customer', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792236333693);
INSERT INTO `wx_login_logs` VALUES (133, 14, 'wx735e9a0ee1368fa0', 'o9lpt3SP_-P4S_0g9yL0cuq6jNSg', 'pilot', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792236335397);
INSERT INTO `wx_login_logs` VALUES (134, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'pilot', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792236348270);
INSERT INTO `wx_login_logs` VALUES (135, 14, 'wx735e9a0ee1368fa0', 'o9lpt3SP_-P4S_0g9yL0cuq6jNSg', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792236348419);
INSERT INTO `wx_login_logs` VALUES (141, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '36.101.132.22', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2b) NetType/WIFI Language/zh_CN', 'success', NULL, 1792251108637);
INSERT INTO `wx_login_logs` VALUES (144, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.64', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2c) NetType/WIFI Language/zh_CN', 'success', NULL, 1792378282869);
INSERT INTO `wx_login_logs` VALUES (145, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'customer', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792512562296);
INSERT INTO `wx_login_logs` VALUES (146, 17, 'wx735e9a0ee1368fa0', 'o9lpt3SvpvEQ6IrYm_KlQX7Qtcw0', 'customer', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792512562318);
INSERT INTO `wx_login_logs` VALUES (147, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792512577051);
INSERT INTO `wx_login_logs` VALUES (148, 17, 'wx735e9a0ee1368fa0', 'o9lpt3SvpvEQ6IrYm_KlQX7Qtcw0', 'pilot', '124.220.126.5', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1792512577196);
INSERT INTO `wx_login_logs` VALUES (149, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2e) NetType/WIFI Language/zh_CN', 'success', NULL, 1792547690594);
INSERT INTO `wx_login_logs` VALUES (150, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/WIFI Language/zh_CN', 'success', NULL, 1792565965859);
INSERT INTO `wx_login_logs` VALUES (151, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '220.200.105.146', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/4G Language/zh_CN', 'success', NULL, 1792572562756);
INSERT INTO `wx_login_logs` VALUES (152, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.105.146', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/4G Language/zh_CN', 'success', NULL, 1792572571790);
INSERT INTO `wx_login_logs` VALUES (153, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.105.146', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/4G Language/zh_CN', 'success', NULL, 1792572972329);
INSERT INTO `wx_login_logs` VALUES (154, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.105.146', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/4G Language/zh_CN', 'success', NULL, 1792572985588);
INSERT INTO `wx_login_logs` VALUES (155, 20, 'wx735e9a0ee1368fa0', 'o9lpt3ZxbMCD9eGY4rIdOjVupyBo', 'pilot', '36.101.136.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_5_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2e) NetType/WIFI Language/zh_CN', 'success', NULL, 1792573417454);
INSERT INTO `wx_login_logs` VALUES (156, 20, 'wx735e9a0ee1368fa0', 'o9lpt3ZxbMCD9eGY4rIdOjVupyBo', 'pilot', '36.101.136.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_5_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2e) NetType/WIFI Language/zh_CN', 'success', NULL, 1792573453723);
INSERT INTO `wx_login_logs` VALUES (157, 20, 'wx735e9a0ee1368fa0', 'o9lpt3ZxbMCD9eGY4rIdOjVupyBo', 'pilot', '36.101.136.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_5_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2e) NetType/WIFI Language/zh_CN', 'success', NULL, 1792573464262);
INSERT INTO `wx_login_logs` VALUES (158, 20, 'wx735e9a0ee1368fa0', 'o9lpt3ZxbMCD9eGY4rIdOjVupyBo', 'pilot', '36.101.136.132', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_5_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2e) NetType/WIFI Language/zh_CN', 'success', NULL, 1792573484962);
INSERT INTO `wx_login_logs` VALUES (159, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '220.200.105.146', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/4G Language/zh_CN', 'success', NULL, 1792575536870);
INSERT INTO `wx_login_logs` VALUES (160, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.105.146', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/4G Language/zh_CN', 'success', NULL, 1792575541109);
INSERT INTO `wx_login_logs` VALUES (161, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.105.146', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/4G Language/zh_CN', 'success', NULL, 1792575544300);
INSERT INTO `wx_login_logs` VALUES (162, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.105.146', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f2f) NetType/4G Language/zh_CN', 'success', NULL, 1792575565579);
INSERT INTO `wx_login_logs` VALUES (163, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '220.200.106.68', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f30) NetType/4G Language/zh_CN', 'success', NULL, 1792649432297);
INSERT INTO `wx_login_logs` VALUES (164, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.106.68', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f30) NetType/4G Language/zh_CN', 'success', NULL, 1792649444251);
INSERT INTO `wx_login_logs` VALUES (165, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.106.68', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f30) NetType/4G Language/zh_CN', 'success', NULL, 1792652382707);
INSERT INTO `wx_login_logs` VALUES (166, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '43.250.244.248', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792722460120);
INSERT INTO `wx_login_logs` VALUES (167, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '43.250.244.248', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792723923745);
INSERT INTO `wx_login_logs` VALUES (168, 27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', '183.199.94.183', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792850315122);
INSERT INTO `wx_login_logs` VALUES (169, 27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', '183.199.94.183', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792850336635);
INSERT INTO `wx_login_logs` VALUES (170, 27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', '183.199.94.183', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792850340219);
INSERT INTO `wx_login_logs` VALUES (171, 27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', '183.199.94.183', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792850370790);
INSERT INTO `wx_login_logs` VALUES (172, 27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', '183.199.94.183', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792850377119);
INSERT INTO `wx_login_logs` VALUES (173, 27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', '183.199.94.183', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792850393648);
INSERT INTO `wx_login_logs` VALUES (174, 27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', '183.199.94.183', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792850398727);
INSERT INTO `wx_login_logs` VALUES (175, 27, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', '183.199.94.183', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1792850418686);
INSERT INTO `wx_login_logs` VALUES (176, 29, 'wx735e9a0ee1368fa0', 'o9lpt3abmURUPxZV2qDS9W8Ua5DE', 'customer', '223.104.4.122', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f32) NetType/4G Language/zh_CN', 'success', NULL, 1793001469842);
INSERT INTO `wx_login_logs` VALUES (177, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.106.90', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f32) NetType/4G Language/zh_CN', 'success', NULL, 1793068585033);
INSERT INTO `wx_login_logs` VALUES (178, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.109.150', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1793154298777);
INSERT INTO `wx_login_logs` VALUES (179, 32, 'wx735e9a0ee1368fa0', 'o9lpt3fvsfnLvRj9niZLTXgSsvwQ', 'pilot', '122.96.36.148', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_7_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f32) NetType/4G Language/zh_CN', 'success', NULL, 1793154577206);
INSERT INTO `wx_login_logs` VALUES (180, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.16', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f33) NetType/WIFI Language/zh_CN', 'success', NULL, 1793168298904);
INSERT INTO `wx_login_logs` VALUES (181, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.45', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f33) NetType/WIFI Language/zh_CN', 'success', NULL, 1793237031099);
INSERT INTO `wx_login_logs` VALUES (182, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.45', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f33) NetType/WIFI Language/zh_CN', 'success', NULL, 1793237035575);
INSERT INTO `wx_login_logs` VALUES (183, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.45', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f33) NetType/WIFI Language/zh_CN', 'success', NULL, 1793237205139);
INSERT INTO `wx_login_logs` VALUES (184, 30, 'wx735e9a0ee1368fa0', 'o9lpt3VRby4qQnQwUg6Qqokxjzhg', 'customer', '116.169.232.162', 'Mozilla/5.0 Chrome/120', 'success', NULL, 1793254100399);
INSERT INTO `wx_login_logs` VALUES (185, 30, 'wx735e9a0ee1368fa0', 'o9lpt3VRby4qQnQwUg6Qqokxjzhg', 'customer', '116.169.232.162', 'Mozilla/5.0 Chrome/120', 'success', NULL, 1793254125154);
INSERT INTO `wx_login_logs` VALUES (186, 33, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', 'pilot', '183.255.191.30', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f33) NetType/WIFI Language/zh_CN', 'success', NULL, 1793261969714);
INSERT INTO `wx_login_logs` VALUES (187, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.105.253', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1793268930767);
INSERT INTO `wx_login_logs` VALUES (188, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.105.253', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1793268933908);
INSERT INTO `wx_login_logs` VALUES (189, 33, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', 'pilot', '121.58.25.5', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f33) NetType/4G Language/zh_CN', 'success', NULL, 1793330174734);
INSERT INTO `wx_login_logs` VALUES (190, 33, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', 'pilot', '121.58.25.5', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f33) NetType/4G Language/zh_CN', 'success', NULL, 1793330181809);
INSERT INTO `wx_login_logs` VALUES (191, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600380779);
INSERT INTO `wx_login_logs` VALUES (192, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600391777);
INSERT INTO `wx_login_logs` VALUES (193, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600403032);
INSERT INTO `wx_login_logs` VALUES (194, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600405002);
INSERT INTO `wx_login_logs` VALUES (195, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600406971);
INSERT INTO `wx_login_logs` VALUES (196, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600409201);
INSERT INTO `wx_login_logs` VALUES (197, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600411919);
INSERT INTO `wx_login_logs` VALUES (198, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600437923);
INSERT INTO `wx_login_logs` VALUES (199, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600444151);
INSERT INTO `wx_login_logs` VALUES (200, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600494953);
INSERT INTO `wx_login_logs` VALUES (201, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600502122);
INSERT INTO `wx_login_logs` VALUES (202, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600527150);
INSERT INTO `wx_login_logs` VALUES (203, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600533458);
INSERT INTO `wx_login_logs` VALUES (204, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793600689571);
INSERT INTO `wx_login_logs` VALUES (205, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601904119);
INSERT INTO `wx_login_logs` VALUES (206, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601925378);
INSERT INTO `wx_login_logs` VALUES (207, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601930254);
INSERT INTO `wx_login_logs` VALUES (208, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601932946);
INSERT INTO `wx_login_logs` VALUES (209, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601983294);
INSERT INTO `wx_login_logs` VALUES (210, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601986433);
INSERT INTO `wx_login_logs` VALUES (211, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601988518);
INSERT INTO `wx_login_logs` VALUES (212, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601991554);
INSERT INTO `wx_login_logs` VALUES (213, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793601999332);
INSERT INTO `wx_login_logs` VALUES (214, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793602092900);
INSERT INTO `wx_login_logs` VALUES (215, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793602095799);
INSERT INTO `wx_login_logs` VALUES (216, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793602099676);
INSERT INTO `wx_login_logs` VALUES (217, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793602241489);
INSERT INTO `wx_login_logs` VALUES (218, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793602363290);
INSERT INTO `wx_login_logs` VALUES (219, 33, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', 'customer', '183.255.191.30', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793604443510);
INSERT INTO `wx_login_logs` VALUES (220, 33, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', 'pilot', '183.255.191.30', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793604452998);
INSERT INTO `wx_login_logs` VALUES (221, 33, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', 'pilot', '183.255.191.30', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793604484584);
INSERT INTO `wx_login_logs` VALUES (222, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793604730968);
INSERT INTO `wx_login_logs` VALUES (223, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793604754401);
INSERT INTO `wx_login_logs` VALUES (224, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793604758045);
INSERT INTO `wx_login_logs` VALUES (225, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793604912109);
INSERT INTO `wx_login_logs` VALUES (226, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793605598967);
INSERT INTO `wx_login_logs` VALUES (227, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793605615982);
INSERT INTO `wx_login_logs` VALUES (228, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.17', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793605632985);
INSERT INTO `wx_login_logs` VALUES (229, 38, 'wx735e9a0ee1368fa0', 'o9lpt3fJ0H_BTeSC5HI7khcdshJ4', 'pilot', '117.189.231.178', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1793620822558);
INSERT INTO `wx_login_logs` VALUES (230, 39, 'wx735e9a0ee1368fa0', 'o9lpt3ec84k5WusyGmv7fkdMWc70', 'pilot', '111.29.232.39', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1793627273461);
INSERT INTO `wx_login_logs` VALUES (231, 39, 'wx735e9a0ee1368fa0', 'o9lpt3ec84k5WusyGmv7fkdMWc70', 'pilot', '111.29.232.39', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1793627295652);
INSERT INTO `wx_login_logs` VALUES (232, 39, 'wx735e9a0ee1368fa0', 'o9lpt3ec84k5WusyGmv7fkdMWc70', 'pilot', '111.29.232.39', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1793627308550);
INSERT INTO `wx_login_logs` VALUES (233, 39, 'wx735e9a0ee1368fa0', 'o9lpt3ec84k5WusyGmv7fkdMWc70', 'pilot', '111.29.232.39', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.22.39(0xf3801627) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1793627314762);
INSERT INTO `wx_login_logs` VALUES (234, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793668615680);
INSERT INTO `wx_login_logs` VALUES (235, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793668620949);
INSERT INTO `wx_login_logs` VALUES (236, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793668649829);
INSERT INTO `wx_login_logs` VALUES (237, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793763201632);
INSERT INTO `wx_login_logs` VALUES (238, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793763229374);
INSERT INTO `wx_login_logs` VALUES (239, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793763238278);
INSERT INTO `wx_login_logs` VALUES (240, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793763254994);
INSERT INTO `wx_login_logs` VALUES (241, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793763283553);
INSERT INTO `wx_login_logs` VALUES (242, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793763286219);
INSERT INTO `wx_login_logs` VALUES (243, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.64', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793860476622);
INSERT INTO `wx_login_logs` VALUES (244, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.64', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793860616184);
INSERT INTO `wx_login_logs` VALUES (245, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.64', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793860620820);
INSERT INTO `wx_login_logs` VALUES (246, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.64', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793860624771);
INSERT INTO `wx_login_logs` VALUES (247, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.64', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793860642900);
INSERT INTO `wx_login_logs` VALUES (250, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.64', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793872065675);
INSERT INTO `wx_login_logs` VALUES (251, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.64', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793872086375);
INSERT INTO `wx_login_logs` VALUES (252, 32, 'wx735e9a0ee1368fa0', 'o9lpt3fvsfnLvRj9niZLTXgSsvwQ', 'customer', '122.96.33.255', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_7_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x1800502d) NetType/4G Language/zh_CN', 'success', NULL, 1793878327470);
INSERT INTO `wx_login_logs` VALUES (253, 32, 'wx735e9a0ee1368fa0', 'o9lpt3fvsfnLvRj9niZLTXgSsvwQ', 'customer', '122.96.33.255', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_7_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x1800502d) NetType/4G Language/zh_CN', 'success', NULL, 1793878329382);
INSERT INTO `wx_login_logs` VALUES (254, 32, 'wx735e9a0ee1368fa0', 'o9lpt3fvsfnLvRj9niZLTXgSsvwQ', 'customer', '122.96.33.255', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_7_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x1800502d) NetType/4G Language/zh_CN', 'success', NULL, 1793878334639);
INSERT INTO `wx_login_logs` VALUES (255, 32, 'wx735e9a0ee1368fa0', 'o9lpt3fvsfnLvRj9niZLTXgSsvwQ', 'pilot', '122.96.33.255', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_7_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x1800502d) NetType/4G Language/zh_CN', 'success', NULL, 1793878341613);
INSERT INTO `wx_login_logs` VALUES (256, 36, 'wx735e9a0ee1368fa0', 'o9lpt3RJmV2nbFgIaKioG53-CEFM', 'pilot', '220.197.21.78', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x1800502d) NetType/4G Language/zh_CN', 'success', NULL, 1793924354054);
INSERT INTO `wx_login_logs` VALUES (257, 36, 'wx735e9a0ee1368fa0', 'o9lpt3RJmV2nbFgIaKioG53-CEFM', 'pilot', '220.197.21.78', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x1800502d) NetType/4G Language/zh_CN', 'success', NULL, 1793924367141);
INSERT INTO `wx_login_logs` VALUES (258, 44, 'wx735e9a0ee1368fa0', 'o9lpt3UcKu_kglWB1BMsHtkHYjPU', 'pilot', '58.213.23.74', 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x1800502f) NetType/WIFI Language/zh_CN', 'success', NULL, 1793945334651);
INSERT INTO `wx_login_logs` VALUES (259, 44, 'wx735e9a0ee1368fa0', 'o9lpt3UcKu_kglWB1BMsHtkHYjPU', 'pilot', '58.213.23.74', 'Mozilla/5.0 (iPhone; CPU iPhone OS 18_7 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x1800502f) NetType/WIFI Language/zh_CN', 'success', NULL, 1793945353291);
INSERT INTO `wx_login_logs` VALUES (260, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793945633132);
INSERT INTO `wx_login_logs` VALUES (261, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793945638387);
INSERT INTO `wx_login_logs` VALUES (262, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793945646970);
INSERT INTO `wx_login_logs` VALUES (263, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793945866278);
INSERT INTO `wx_login_logs` VALUES (265, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956312392);
INSERT INTO `wx_login_logs` VALUES (266, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956324752);
INSERT INTO `wx_login_logs` VALUES (267, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956353229);
INSERT INTO `wx_login_logs` VALUES (268, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956377262);
INSERT INTO `wx_login_logs` VALUES (269, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956391639);
INSERT INTO `wx_login_logs` VALUES (270, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956419072);
INSERT INTO `wx_login_logs` VALUES (271, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956420899);
INSERT INTO `wx_login_logs` VALUES (272, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956425438);
INSERT INTO `wx_login_logs` VALUES (273, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956438693);
INSERT INTO `wx_login_logs` VALUES (274, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956440607);
INSERT INTO `wx_login_logs` VALUES (275, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956446190);
INSERT INTO `wx_login_logs` VALUES (276, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956450979);
INSERT INTO `wx_login_logs` VALUES (277, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956457416);
INSERT INTO `wx_login_logs` VALUES (278, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956463438);
INSERT INTO `wx_login_logs` VALUES (279, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956486442);
INSERT INTO `wx_login_logs` VALUES (280, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956763762);
INSERT INTO `wx_login_logs` VALUES (281, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956783782);
INSERT INTO `wx_login_logs` VALUES (282, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793956792002);
INSERT INTO `wx_login_logs` VALUES (283, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957285962);
INSERT INTO `wx_login_logs` VALUES (284, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957705921);
INSERT INTO `wx_login_logs` VALUES (285, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957780824);
INSERT INTO `wx_login_logs` VALUES (286, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957783546);
INSERT INTO `wx_login_logs` VALUES (287, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957788076);
INSERT INTO `wx_login_logs` VALUES (288, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957795892);
INSERT INTO `wx_login_logs` VALUES (289, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957803583);
INSERT INTO `wx_login_logs` VALUES (290, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957807872);
INSERT INTO `wx_login_logs` VALUES (291, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957830887);
INSERT INTO `wx_login_logs` VALUES (292, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957836756);
INSERT INTO `wx_login_logs` VALUES (293, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957980202);
INSERT INTO `wx_login_logs` VALUES (294, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793957985583);
INSERT INTO `wx_login_logs` VALUES (295, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793958049896);
INSERT INTO `wx_login_logs` VALUES (296, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793958113865);
INSERT INTO `wx_login_logs` VALUES (297, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793958125779);
INSERT INTO `wx_login_logs` VALUES (298, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1793958905739);
INSERT INTO `wx_login_logs` VALUES (299, 30, 'wx735e9a0ee1368fa0', 'o9lpt3VRby4qQnQwUg6Qqokxjzhg', 'pilot', '175.153.140.150', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) MicroMessenger/8.0.50 miniProgram', 'success', NULL, 1794142905912);
INSERT INTO `wx_login_logs` VALUES (300, 30, 'wx735e9a0ee1368fa0', 'o9lpt3VRby4qQnQwUg6Qqokxjzhg', 'pilot', '175.153.140.150', 'Mozilla/5.0 MicroMessenger/8.0.50 miniProgram', 'success', NULL, 1794144203946);
INSERT INTO `wx_login_logs` VALUES (301, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1794207737374);
INSERT INTO `wx_login_logs` VALUES (302, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1794207741853);
INSERT INTO `wx_login_logs` VALUES (303, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '183.255.191.50', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1794207785700);
INSERT INTO `wx_login_logs` VALUES (330, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794320500070);
INSERT INTO `wx_login_logs` VALUES (331, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794320740845);
INSERT INTO `wx_login_logs` VALUES (332, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/JfgKBGUzpw', 'success', NULL, 1794321132363);
INSERT INTO `wx_login_logs` VALUES (333, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794321270384);
INSERT INTO `wx_login_logs` VALUES (334, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794321276127);
INSERT INTO `wx_login_logs` VALUES (335, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794322011347);
INSERT INTO `wx_login_logs` VALUES (336, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/JfgKBGUzpw', 'success', NULL, 1794323957464);
INSERT INTO `wx_login_logs` VALUES (337, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/JfgKBGUzpw', 'success', NULL, 1794323959150);
INSERT INTO `wx_login_logs` VALUES (338, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794324181405);
INSERT INTO `wx_login_logs` VALUES (339, 47, 'wx735e9a0ee1368fa0', 'o9lpt3ZpkmCg5n8EWM4b_U4r5RgU', 'customer', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794324389448);
INSERT INTO `wx_login_logs` VALUES (340, 47, 'wx735e9a0ee1368fa0', 'o9lpt3ZpkmCg5n8EWM4b_U4r5RgU', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794324400474);
INSERT INTO `wx_login_logs` VALUES (341, 8, 'wx735e9a0ee1368fa0', 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', 'customer', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794324401530);
INSERT INTO `wx_login_logs` VALUES (342, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'customer', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794324402589);
INSERT INTO `wx_login_logs` VALUES (343, 47, 'wx735e9a0ee1368fa0', 'o9lpt3ZpkmCg5n8EWM4b_U4r5RgU', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794324402769);
INSERT INTO `wx_login_logs` VALUES (344, 8, 'wx735e9a0ee1368fa0', 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794324416236);
INSERT INTO `wx_login_logs` VALUES (345, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794324417512);
INSERT INTO `wx_login_logs` VALUES (346, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794325749888);
INSERT INTO `wx_login_logs` VALUES (347, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/JfgKBGUzpw', 'success', NULL, 1794325805867);
INSERT INTO `wx_login_logs` VALUES (348, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794326442005);
INSERT INTO `wx_login_logs` VALUES (349, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794326606143);
INSERT INTO `wx_login_logs` VALUES (350, 37, 'wx735e9a0ee1368fa0', 'o9lpt3T97Kypq9472WniSOnNKq-U', 'pilot', '119.41.219.249', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794363396716);
INSERT INTO `wx_login_logs` VALUES (351, 49, 'wx735e9a0ee1368fa0', 'o9lpt3Y3LJqKPGVws4fa25qjivls', 'pilot', '223.198.90.237', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_5_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794364218845);
INSERT INTO `wx_login_logs` VALUES (352, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794364231408);
INSERT INTO `wx_login_logs` VALUES (353, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794364262877);
INSERT INTO `wx_login_logs` VALUES (354, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794364285773);
INSERT INTO `wx_login_logs` VALUES (355, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794364379187);
INSERT INTO `wx_login_logs` VALUES (356, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794364401176);
INSERT INTO `wx_login_logs` VALUES (357, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794364474238);
INSERT INTO `wx_login_logs` VALUES (358, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794364483563);
INSERT INTO `wx_login_logs` VALUES (359, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', '220.200.107.131', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/4G Language/zh_CN', 'success', NULL, 1794364485660);
INSERT INTO `wx_login_logs` VALUES (360, 50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'pilot', '111.55.160.31', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/4G Language/zh_CN', 'success', NULL, 1794369290151);
INSERT INTO `wx_login_logs` VALUES (361, 50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'pilot', '111.55.160.31', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/4G Language/zh_CN', 'success', NULL, 1794369343743);
INSERT INTO `wx_login_logs` VALUES (362, 50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'customer', '111.55.160.31', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/4G Language/zh_CN', 'success', NULL, 1794369402461);
INSERT INTO `wx_login_logs` VALUES (363, 50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'customer', '111.55.160.31', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/4G Language/zh_CN', 'success', NULL, 1794369423860);
INSERT INTO `wx_login_logs` VALUES (364, 50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'pilot', '111.55.160.31', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/4G Language/zh_CN', 'success', NULL, 1794369443458);
INSERT INTO `wx_login_logs` VALUES (365, 50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'pilot', '111.55.160.31', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/4G Language/zh_CN', 'success', NULL, 1794369456376);
INSERT INTO `wx_login_logs` VALUES (366, 50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'pilot', '111.55.160.31', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/4G Language/zh_CN', 'success', NULL, 1794369502232);
INSERT INTO `wx_login_logs` VALUES (367, 50, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'pilot', '111.55.160.31', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_6_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/4G Language/zh_CN', 'success', NULL, 1794369556450);
INSERT INTO `wx_login_logs` VALUES (368, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '116.162.232.211', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794397845744);
INSERT INTO `wx_login_logs` VALUES (369, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '116.162.232.211', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794397858135);
INSERT INTO `wx_login_logs` VALUES (370, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '116.162.232.211', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794397948680);
INSERT INTO `wx_login_logs` VALUES (371, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '116.162.232.211', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794397954326);
INSERT INTO `wx_login_logs` VALUES (372, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454596498);
INSERT INTO `wx_login_logs` VALUES (373, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454608711);
INSERT INTO `wx_login_logs` VALUES (374, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454622760);
INSERT INTO `wx_login_logs` VALUES (375, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454634073);
INSERT INTO `wx_login_logs` VALUES (376, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454640592);
INSERT INTO `wx_login_logs` VALUES (377, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454660547);
INSERT INTO `wx_login_logs` VALUES (378, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'customer', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454693196);
INSERT INTO `wx_login_logs` VALUES (379, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'customer', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454706122);
INSERT INTO `wx_login_logs` VALUES (380, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454713615);
INSERT INTO `wx_login_logs` VALUES (381, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', '111.28.162.52', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005033) NetType/WIFI Language/zh_CN', 'success', NULL, 1794454727604);
INSERT INTO `wx_login_logs` VALUES (382, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1794472009497);
INSERT INTO `wx_login_logs` VALUES (383, 16, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_2_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.79(0x18004f35) NetType/WIFI Language/zh_CN', 'success', NULL, 1794472024364);
INSERT INTO `wx_login_logs` VALUES (384, 37, 'wx735e9a0ee1368fa0', 'o9lpt3T97Kypq9472WniSOnNKq-U', 'pilot', '36.1.193.156', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794640834714);
INSERT INTO `wx_login_logs` VALUES (385, 37, 'wx735e9a0ee1368fa0', 'o9lpt3T97Kypq9472WniSOnNKq-U', 'pilot', '36.1.193.156', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794640836254);
INSERT INTO `wx_login_logs` VALUES (386, 37, 'wx735e9a0ee1368fa0', 'o9lpt3T97Kypq9472WniSOnNKq-U', 'pilot', '36.1.193.156', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794640851591);
INSERT INTO `wx_login_logs` VALUES (387, 38, 'wx735e9a0ee1368fa0', 'o9lpt3fJ0H_BTeSC5HI7khcdshJ4', 'pilot', '117.189.232.224', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794756377511);
INSERT INTO `wx_login_logs` VALUES (388, 38, 'wx735e9a0ee1368fa0', 'o9lpt3fJ0H_BTeSC5HI7khcdshJ4', 'pilot', '117.189.232.224', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794756434019);
INSERT INTO `wx_login_logs` VALUES (389, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794792002045);
INSERT INTO `wx_login_logs` VALUES (390, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794792003770);
INSERT INTO `wx_login_logs` VALUES (391, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794792012755);
INSERT INTO `wx_login_logs` VALUES (392, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794792044217);
INSERT INTO `wx_login_logs` VALUES (393, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794792066374);
INSERT INTO `wx_login_logs` VALUES (394, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794792106187);
INSERT INTO `wx_login_logs` VALUES (395, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794792119311);
INSERT INTO `wx_login_logs` VALUES (396, 53, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'customer', '39.144.69.103', 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_1_2 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005037) NetType/4G Language/zh_CN', 'success', NULL, 1794797731539);
INSERT INTO `wx_login_logs` VALUES (397, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '36.1.88.2', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/4G Language/zh_CN', 'success', NULL, 1794816013673);
INSERT INTO `wx_login_logs` VALUES (398, 55, 'wx735e9a0ee1368fa0', 'o9lpt3cfEU37AV08ZdZZJi24vle8', 'customer', '111.55.160.102', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794817548800);
INSERT INTO `wx_login_logs` VALUES (399, 55, 'wx735e9a0ee1368fa0', 'o9lpt3cfEU37AV08ZdZZJi24vle8', 'customer', '111.55.160.102', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.34(0xf3801722) Weixin NetType/WIFI Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794817557366);
INSERT INTO `wx_login_logs` VALUES (400, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/cftqkvfGsJ', 'success', NULL, 1794824052196);
INSERT INTO `wx_login_logs` VALUES (401, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/cftqkvfGsJ', 'success', NULL, 1794827042334);
INSERT INTO `wx_login_logs` VALUES (402, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.44', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/cftqkvfGsJ', 'success', NULL, 1794827076093);
INSERT INTO `wx_login_logs` VALUES (403, 8, 'wx735e9a0ee1368fa0', 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794827762292);
INSERT INTO `wx_login_logs` VALUES (404, 8, 'wx735e9a0ee1368fa0', 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794827765064);
INSERT INTO `wx_login_logs` VALUES (405, 7, 'wx735e9a0ee1368fa0', 'o9lpt3TxSvyjHGje7LWHgdnCeyOg', 'pilot', '124.220.124.244', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794827777535);
INSERT INTO `wx_login_logs` VALUES (406, 8, 'wx735e9a0ee1368fa0', 'o9lpt3aMg_4JQYZcRYEnmvPwSSCc', 'pilot', '124.220.124.159', 'Mozilla/5.0 (Windows NT 10.0; WOW64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/98.0.4758.102 Safari/537.36 MicroMessenger/7.0.20.1781(0x6700143B) NetType/WIFI MiniProgramEnv/Windows WindowsWechat/WMPF XWEB/1000/Tencent Security Team', 'success', NULL, 1794827777576);
INSERT INTO `wx_login_logs` VALUES (407, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794828223181);
INSERT INTO `wx_login_logs` VALUES (408, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794828225204);
INSERT INTO `wx_login_logs` VALUES (409, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794828233615);
INSERT INTO `wx_login_logs` VALUES (410, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'customer', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794828244873);
INSERT INTO `wx_login_logs` VALUES (411, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794828251779);
INSERT INTO `wx_login_logs` VALUES (412, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794828258813);
INSERT INTO `wx_login_logs` VALUES (413, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '36.101.190.38', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/cftqkvfGsJ', 'success', NULL, 1794834720156);
INSERT INTO `wx_login_logs` VALUES (414, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '36.101.191.251', 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1 wechatdevtools/2.01.2510290 MicroMessenger/8.0.5 Language/zh_CN webview/ hash/1371150700 sid/cftqkvfGsJ', 'success', NULL, 1794849536720);
INSERT INTO `wx_login_logs` VALUES (415, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794873410125);
INSERT INTO `wx_login_logs` VALUES (416, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794873423500);
INSERT INTO `wx_login_logs` VALUES (417, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794873425742);
INSERT INTO `wx_login_logs` VALUES (418, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794880044589);
INSERT INTO `wx_login_logs` VALUES (419, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794880046527);
INSERT INTO `wx_login_logs` VALUES (420, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794880068077);
INSERT INTO `wx_login_logs` VALUES (421, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794880085290);
INSERT INTO `wx_login_logs` VALUES (422, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/WIFI Language/zh_CN', 'success', NULL, 1794881076223);
INSERT INTO `wx_login_logs` VALUES (423, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794881414313);
INSERT INTO `wx_login_logs` VALUES (424, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794881452395);
INSERT INTO `wx_login_logs` VALUES (425, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794881464227);
INSERT INTO `wx_login_logs` VALUES (426, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794881471954);
INSERT INTO `wx_login_logs` VALUES (427, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794881558768);
INSERT INTO `wx_login_logs` VALUES (428, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794881577945);
INSERT INTO `wx_login_logs` VALUES (429, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794881583140);
INSERT INTO `wx_login_logs` VALUES (430, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794881625498);
INSERT INTO `wx_login_logs` VALUES (431, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794882164574);
INSERT INTO `wx_login_logs` VALUES (432, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794882171879);
INSERT INTO `wx_login_logs` VALUES (433, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794882223612);
INSERT INTO `wx_login_logs` VALUES (434, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794882263611);
INSERT INTO `wx_login_logs` VALUES (435, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794882269508);
INSERT INTO `wx_login_logs` VALUES (436, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794882286373);
INSERT INTO `wx_login_logs` VALUES (437, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794882872549);
INSERT INTO `wx_login_logs` VALUES (438, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794882878305);
INSERT INTO `wx_login_logs` VALUES (439, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794883450683);
INSERT INTO `wx_login_logs` VALUES (440, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794883456825);
INSERT INTO `wx_login_logs` VALUES (441, 57, 'wx735e9a0ee1368fa0', 'o9lpt3SC4kBV8468nuQWsy0j2X1U', 'customer', '220.200.111.167', 'Mozilla/5.0 (iPhone; CPU iPhone OS 27_0_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.80(0x18005037) NetType/4G Language/zh_CN', 'success', NULL, 1794884016784);
INSERT INTO `wx_login_logs` VALUES (442, 26, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', '220.200.108.62', 'Mozilla/5.0 (Phone; OpenHarmony 7.0) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/132.0.0.0 Safari/537.36 ArkWeb/6.0.0.46SP3 Mobile MicroMessenger/8.0.23.37(0xf3801725) Weixin NetType/4G Language/zh_CN MiniProgramEnv/ohos', 'success', NULL, 1794895885204);
INSERT INTO `wx_login_logs` VALUES (443, 46, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', '183.255.191.11', 'Mozilla/5.0 (iPhone; CPU iPhone OS 26_1 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Mobile/15E148 MicroMessenger/8.0.75(0x18004b66) NetType/4G Language/zh_CN', 'success', NULL, 1794896419436);
COMMIT;

-- ----------------------------
-- Table structure for wx_phone_binds
-- ----------------------------
DROP TABLE IF EXISTS `wx_phone_binds`;
CREATE TABLE `wx_phone_binds` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '微信手机号绑定主键ID',
  `wx_account_id` bigint(20) unsigned DEFAULT NULL COMMENT '微信账号ID',
  `app_id` varchar(64) NOT NULL COMMENT '微信应用AppID',
  `openid` varchar(128) NOT NULL COMMENT '微信OpenID',
  `user_type` varchar(16) NOT NULL COMMENT '业务用户类型',
  `user_id` bigint(20) unsigned NOT NULL COMMENT '业务用户ID',
  `pure_phone` varchar(32) NOT NULL DEFAULT '' COMMENT '纯手机号',
  `phone_number` varchar(32) NOT NULL DEFAULT '' COMMENT '完整手机号',
  `country_code` varchar(16) NOT NULL DEFAULT '' COMMENT '国家区号',
  `watermark_appid` varchar(64) NOT NULL DEFAULT '' COMMENT '水印AppID',
  `success` tinyint(4) NOT NULL DEFAULT '0' COMMENT '是否成功',
  `fail_reason` varchar(255) DEFAULT NULL COMMENT '失败原因',
  `created_at` bigint(20) unsigned NOT NULL COMMENT '创建时间戳',
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=61 DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- Records of wx_phone_binds
-- ----------------------------
BEGIN;
INSERT INTO `wx_phone_binds` VALUES (8, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3Y9GIZ4nqnKGhI5SBsim5So', 'pilot', 15, '18761652455', '18761652455', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792220494412);
INSERT INTO `wx_phone_binds` VALUES (10, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3eEBCCewasZNh0zhgL8l1lo', 'customer', 14, '18889770899', '18889770899', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792650286121);
INSERT INTO `wx_phone_binds` VALUES (11, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3TiMVOQ6R3iHNFtxOU0mPmg', 'customer', 15, '18789161652', '18789161652', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792651158159);
INSERT INTO `wx_phone_binds` VALUES (12, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3TiMVOQ6R3iHNFtxOU0mPmg', 'customer', 15, '18789161652', '18789161652', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792651170718);
INSERT INTO `wx_phone_binds` VALUES (13, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3TiMVOQ6R3iHNFtxOU0mPmg', 'customer', 15, '18789161652', '18789161652', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792651180684);
INSERT INTO `wx_phone_binds` VALUES (14, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3Zb3dwxI3Wy2zt6Jz0wJ-cY', 'customer', 16, '13907692649', '13907692649', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792652490427);
INSERT INTO `wx_phone_binds` VALUES (15, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3Zb3dwxI3Wy2zt6Jz0wJ-cY', 'customer', 16, '13907692649', '13907692649', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792652504860);
INSERT INTO `wx_phone_binds` VALUES (16, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3Zb3dwxI3Wy2zt6Jz0wJ-cY', 'customer', 16, '13907692649', '13907692649', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792652540354);
INSERT INTO `wx_phone_binds` VALUES (17, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3Zb3dwxI3Wy2zt6Jz0wJ-cY', 'customer', 16, '13907692649', '13907692649', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792652598576);
INSERT INTO `wx_phone_binds` VALUES (18, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3WV3aJiamoLyxiibjdlPh9Q', 'customer', 17, '15203671272', '15203671272', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792679302942);
INSERT INTO `wx_phone_binds` VALUES (19, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3WV3aJiamoLyxiibjdlPh9Q', 'customer', 17, '15203671272', '15203671272', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792679382547);
INSERT INTO `wx_phone_binds` VALUES (20, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3aMJU99CiaUR2-hLD3uRNo8', 'customer', 18, '19298951138', '19298951138', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792722422260);
INSERT INTO `wx_phone_binds` VALUES (21, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', 19, '18684945588', '18684945588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792722460268);
INSERT INTO `wx_phone_binds` VALUES (22, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3aMJU99CiaUR2-hLD3uRNo8', 'customer', 18, '19298951138', '19298951138', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792767605781);
INSERT INTO `wx_phone_binds` VALUES (23, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3fab5YUNuOZQDdhHx7STqKo', 'customer', 20, '19943236560', '19943236560', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1792990430795);
INSERT INTO `wx_phone_binds` VALUES (24, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3abmURUPxZV2qDS9W8Ua5DE', 'customer', 21, '18251830588', '18251830588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793001469921);
INSERT INTO `wx_phone_binds` VALUES (25, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3fab5YUNuOZQDdhHx7STqKo', 'customer', 20, '19943236560', '19943236560', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793089394325);
INSERT INTO `wx_phone_binds` VALUES (26, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3fab5YUNuOZQDdhHx7STqKo', 'pilot', 32, '19943236560', '19943236560', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793089456954);
INSERT INTO `wx_phone_binds` VALUES (27, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793168298972);
INSERT INTO `wx_phone_binds` VALUES (28, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793237205216);
INSERT INTO `wx_phone_binds` VALUES (29, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', 'customer', 23, '17327787828', '17327787828', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793604443598);
INSERT INTO `wx_phone_binds` VALUES (30, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793668615751);
INSERT INTO `wx_phone_binds` VALUES (31, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3YyaTyN4uF_uSS-kkOnaKgQ', 'customer', 24, '15607528600', '15607528600', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793673491981);
INSERT INTO `wx_phone_binds` VALUES (32, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793860642974);
INSERT INTO `wx_phone_binds` VALUES (33, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793956451085);
INSERT INTO `wx_phone_binds` VALUES (34, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1793956457486);
INSERT INTO `wx_phone_binds` VALUES (35, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cOx3teX1L8GvzdmPI7iaz8', 'customer', 26, '15103024241', '15103024241', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794065966548);
INSERT INTO `wx_phone_binds` VALUES (36, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cOx3teX1L8GvzdmPI7iaz8', 'customer', 26, '15103024241', '15103024241', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794065976301);
INSERT INTO `wx_phone_binds` VALUES (37, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cOx3teX1L8GvzdmPI7iaz8', 'pilot', 25, '15103024241', '15103024241', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794066033487);
INSERT INTO `wx_phone_binds` VALUES (38, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794207737461);
INSERT INTO `wx_phone_binds` VALUES (40, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', 49, '18136228372', '18136228372', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794320515580);
INSERT INTO `wx_phone_binds` VALUES (41, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794364262962);
INSERT INTO `wx_phone_binds` VALUES (42, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794364285852);
INSERT INTO `wx_phone_binds` VALUES (43, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'customer', 13, '13150831357', '13150831357', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794364379277);
INSERT INTO `wx_phone_binds` VALUES (44, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3UR3vNylrPpjAwKYW8qPXOI', 'pilot', 24, '19373842976', '19373842976', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794368214645);
INSERT INTO `wx_phone_binds` VALUES (45, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'customer', 28, '18889935437', '18889935437', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794369402601);
INSERT INTO `wx_phone_binds` VALUES (46, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'customer', 28, '18889935437', '18889935437', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794369423986);
INSERT INTO `wx_phone_binds` VALUES (47, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3Q5Hkhdd5TVMVWrW2XWH8xI', 'pilot', 53, '18889935437', '18889935437', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794369468540);
INSERT INTO `wx_phone_binds` VALUES (48, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', 30, '18684945588', '18684945588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794397900330);
INSERT INTO `wx_phone_binds` VALUES (49, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', 19, '18684945588', '18684945588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794397948823);
INSERT INTO `wx_phone_binds` VALUES (50, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', 19, '18684945588', '18684945588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794398910307);
INSERT INTO `wx_phone_binds` VALUES (51, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'customer', 29, '18389437762', '18389437762', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794454693504);
INSERT INTO `wx_phone_binds` VALUES (52, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'customer', 29, '18389437762', '18389437762', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794454706213);
INSERT INTO `wx_phone_binds` VALUES (53, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'customer', 29, '18389437762', '18389437762', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794797762346);
INSERT INTO `wx_phone_binds` VALUES (54, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cfEU37AV08ZdZZJi24vle8', 'customer', 30, '15501797330', '15501797330', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794817548971);
INSERT INTO `wx_phone_binds` VALUES (55, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3cfEU37AV08ZdZZJi24vle8', 'customer', 30, '15501797330', '15501797330', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794817557521);
INSERT INTO `wx_phone_binds` VALUES (56, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', 19, '18684945588', '18684945588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794880077208);
INSERT INTO `wx_phone_binds` VALUES (57, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', 19, '18684945588', '18684945588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794880085423);
INSERT INTO `wx_phone_binds` VALUES (58, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', 19, '18684945588', '18684945588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794881452523);
INSERT INTO `wx_phone_binds` VALUES (59, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'customer', 19, '18684945588', '18684945588', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794882286501);
INSERT INTO `wx_phone_binds` VALUES (60, NULL, 'wx735e9a0ee1368fa0', 'o9lpt3SC4kBV8468nuQWsy0j2X1U', 'customer', 31, '18558881314', '18558881314', '86', 'wx735e9a0ee1368fa0', 1, NULL, 1794884016878);
COMMIT;

-- ----------------------------
-- Table structure for wx_subscribe_grants
-- ----------------------------
DROP TABLE IF EXISTS `wx_subscribe_grants`;
CREATE TABLE `wx_subscribe_grants` (
  `id` bigint(20) unsigned NOT NULL AUTO_INCREMENT COMMENT '订阅授权记录主键ID',
  `app_id` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '微信应用AppID',
  `openid` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '微信OpenID',
  `user_type` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'pilot' COMMENT '业务用户类型',
  `user_id` bigint(20) unsigned DEFAULT NULL COMMENT '业务用户ID',
  `template_id` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL COMMENT '订阅消息模板ID',
  `remain_count` int(11) NOT NULL DEFAULT '0' COMMENT '剩余可推送条数',
  `accepted_count` int(11) NOT NULL DEFAULT '0' COMMENT '累计授权次数',
  `last_accepted_at` bigint(20) unsigned DEFAULT NULL COMMENT '最近授权时间戳',
  `updated_at` bigint(20) unsigned NOT NULL COMMENT '更新时间戳',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_sub` (`app_id`,`openid`,`template_id`),
  KEY `idx_sub_user` (`user_type`,`user_id`)
) ENGINE=InnoDB AUTO_INCREMENT=31 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------
-- Records of wx_subscribe_grants
-- ----------------------------
BEGIN;
INSERT INTO `wx_subscribe_grants` VALUES (10, 'wx735e9a0ee1368fa0', 'o9lpt3Y9GIZ4nqnKGhI5SBsim5So', 'pilot', 15, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 3, 1792404035530, 1792404035530);
INSERT INTO `wx_subscribe_grants` VALUES (12, 'wx735e9a0ee1368fa0', 'o9lpt3THNp_XVz1RjND18iBCnUC8', 'pilot', 22, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 2, 1792378269654, 1792378269654);
INSERT INTO `wx_subscribe_grants` VALUES (17, 'wx735e9a0ee1368fa0', 'o9lpt3UR3vNylrPpjAwKYW8qPXOI', 'pilot', 24, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1792554897619, 1792554897619);
INSERT INTO `wx_subscribe_grants` VALUES (18, 'wx735e9a0ee1368fa0', 'o9lpt3cOx3teX1L8GvzdmPI7iaz8', 'pilot', 25, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1792559206047, 1792559206047);
INSERT INTO `wx_subscribe_grants` VALUES (19, 'wx735e9a0ee1368fa0', 'o9lpt3Zb3dwxI3Wy2zt6Jz0wJ-cY', 'pilot', 29, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1792652444307, 1792652444307);
INSERT INTO `wx_subscribe_grants` VALUES (20, 'wx735e9a0ee1368fa0', 'o9lpt3ThvoZQjQ6ubBasJWckv_yw', 'pilot', 30, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1792723929019, 1792723929019);
INSERT INTO `wx_subscribe_grants` VALUES (21, 'wx735e9a0ee1368fa0', 'o9lpt3QIFivGD2fC3lRviCJQ0bRg', 'pilot', 31, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1792850319813, 1792850319813);
INSERT INTO `wx_subscribe_grants` VALUES (22, 'wx735e9a0ee1368fa0', 'o9lpt3fab5YUNuOZQDdhHx7STqKo', 'pilot', 32, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1792990396266, 1792990396266);
INSERT INTO `wx_subscribe_grants` VALUES (23, 'wx735e9a0ee1368fa0', 'o9lpt3U1EHAd9FjW-LfBosLcjl5g', 'pilot', 36, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1793261975807, 1793261975807);
INSERT INTO `wx_subscribe_grants` VALUES (24, 'wx735e9a0ee1368fa0', 'o9lpt3fuZek4spB93f0HoAFNX__Q', 'pilot', 37, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1793294714783, 1793294714783);
INSERT INTO `wx_subscribe_grants` VALUES (25, 'wx735e9a0ee1368fa0', 'o9lpt3T97Kypq9472WniSOnNKq-U', 'pilot', 40, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1793401313016, 1793401313016);
INSERT INTO `wx_subscribe_grants` VALUES (26, 'wx735e9a0ee1368fa0', 'o9lpt3YyaTyN4uF_uSS-kkOnaKgQ', 'pilot', 43, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1793673346997, 1793673346997);
INSERT INTO `wx_subscribe_grants` VALUES (27, 'wx735e9a0ee1368fa0', 'o9lpt3cEfIiGruQit3dt7Wy97cVs', 'pilot', 10, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1794320492693, 1794320492693);
INSERT INTO `wx_subscribe_grants` VALUES (28, 'wx735e9a0ee1368fa0', 'o9lpt3Y3LJqKPGVws4fa25qjivls', 'pilot', 52, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1794364331137, 1794364331137);
INSERT INTO `wx_subscribe_grants` VALUES (29, 'wx735e9a0ee1368fa0', 'o9lpt3ZUWvpTH-7R0BPmnh8FEMBE', 'pilot', 56, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1794454604779, 1794454604779);
INSERT INTO `wx_subscribe_grants` VALUES (30, 'wx735e9a0ee1368fa0', 'o9lpt3fJ0H_BTeSC5HI7khcdshJ4', 'pilot', 41, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8', 1, 1, 1794756384061, 1794756384061);
COMMIT;

SET FOREIGN_KEY_CHECKS = 1;
