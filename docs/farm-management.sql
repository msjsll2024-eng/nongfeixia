-- Farm and parcel management schema.
-- Existing-install upgrade: run once after the original farm_lands table exists.
-- The server also applies this migration automatically on startup.

CREATE TABLE IF NOT EXISTS farms (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id BIGINT UNSIGNED NOT NULL COMMENT '所属农户ID',
  name VARCHAR(128) NOT NULL COMMENT '农场名称',
  acreage DOUBLE NOT NULL DEFAULT 0 COMMENT '农场登记总面积(亩)',
  province VARCHAR(64) NULL COMMENT '省',
  city VARCHAR(64) NULL COMMENT '市',
  district VARCHAR(64) NULL COMMENT '区/县',
  town VARCHAR(64) NULL COMMENT '镇/乡',
  village VARCHAR(64) NULL COMMENT '村',
  address VARCHAR(255) NULL COMMENT '详细地址',
  location_name VARCHAR(255) NULL COMMENT '位置名称',
  latitude DOUBLE NULL COMMENT '农场中心纬度',
  longitude DOUBLE NULL COMMENT '农场中心经度',
  contact_name VARCHAR(64) NULL COMMENT '农场联系人',
  contact_phone VARCHAR(32) NULL COMMENT '联系电话',
  remark TEXT NULL COMMENT '农场备注',
  status TINYINT NOT NULL DEFAULT 1 COMMENT '1正常 0停用',
  created_at BIGINT UNSIGNED NOT NULL,
  updated_at BIGINT UNSIGNED NOT NULL,
  deleted_at BIGINT UNSIGNED NULL COMMENT '软删除时间',
  PRIMARY KEY (id),
  KEY idx_farms_customer (customer_id),
  KEY idx_farms_location (latitude, longitude),
  KEY idx_farms_created (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Run once for an existing installation. The app migration handles this
-- conditionally, so do not run this ALTER again after the server has migrated.
ALTER TABLE farm_lands
  ADD COLUMN farm_id BIGINT UNSIGNED NULL COMMENT '所属农场ID' AFTER id,
  ADD COLUMN boundary JSON NULL COMMENT '地块边界坐标点数组',
  ADD COLUMN area_calc DOUBLE NULL COMMENT '边界计算面积(亩)',
  ADD COLUMN soil_type VARCHAR(64) NULL COMMENT '土壤类型',
  ADD COLUMN irrigation VARCHAR(64) NULL COMMENT '灌溉条件',
  ADD COLUMN terrain VARCHAR(64) NULL COMMENT '地形',
  ADD COLUMN obstacles TEXT NULL COMMENT '障碍物描述';

-- Keep all existing parcels: group unassigned legacy parcels into one default
-- farm per customer. Existing farm data is preserved if already present.
INSERT INTO farms (
  customer_id, name, acreage, province, city, district, town, village,
  latitude, longitude, status, created_at, updated_at
)
SELECT
  l.customer_id,
  '默认农场',
  COALESCE(SUM(l.acreage), 0),
  MAX(l.province),
  MAX(l.city),
  MAX(l.district),
  MAX(l.town),
  MAX(l.village),
  MIN(l.latitude),
  MIN(l.longitude),
  1,
  CAST(UNIX_TIMESTAMP(CURRENT_TIMESTAMP(3)) * 1000 AS UNSIGNED),
  CAST(UNIX_TIMESTAMP(CURRENT_TIMESTAMP(3)) * 1000 AS UNSIGNED)
FROM farm_lands l
WHERE l.farm_id IS NULL
  AND NOT EXISTS (
    SELECT 1 FROM farms f
    WHERE f.customer_id = l.customer_id AND f.deleted_at IS NULL
  )
GROUP BY l.customer_id;

UPDATE farm_lands l
JOIN (
  SELECT customer_id, MIN(id) AS farm_id
  FROM farms
  WHERE deleted_at IS NULL
  GROUP BY customer_id
) f ON f.customer_id = l.customer_id
SET l.farm_id = f.farm_id
WHERE l.farm_id IS NULL;

ALTER TABLE farm_lands
  MODIFY COLUMN farm_id BIGINT UNSIGNED NOT NULL COMMENT '所属农场ID',
  ADD KEY idx_fl_farm (farm_id);

-- farm_lands.boundary stores an array like:
-- [{"latitude":18.25,"longitude":109.51}, ...]
-- acreage and area_calc are calculated from this polygon in the API;
-- 1 亩 = 2000/3 square metres.
