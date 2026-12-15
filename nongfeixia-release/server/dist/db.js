"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.Cache = exports.db = void 0;
const config_1 = __importDefault(require("./config.js"));
const fs_1 = __importDefault(require("fs"));
const path_1 = __importDefault(require("path"));
const promise_1 = __importDefault(require("mysql2/promise"));
const ioredis_1 = __importDefault(require("ioredis"));
const bcryptjs_1 = __importDefault(require("bcryptjs"));
const dayjs_1 = __importDefault(require("dayjs"));
const DATA_DIR = path_1.default.resolve(__dirname, '..', 'data');
const UPLOAD_BASE = path_1.default.resolve(__dirname, '..', 'uploads');
if (!fs_1.default.existsSync(DATA_DIR))
    fs_1.default.mkdirSync(DATA_DIR, { recursive: true });
['banners', 'avatars', 'reports', 'general'].forEach(sub => {
    const p = path_1.default.join(UPLOAD_BASE, sub);
    if (!fs_1.default.existsSync(p))
        fs_1.default.mkdirSync(p, { recursive: true });
});
const MYSQL_HOST = config_1.default.mysql.host;
const MYSQL_PORT = config_1.default.mysql.port;
const MYSQL_USER = config_1.default.mysql.user;
const MYSQL_PASSWORD = config_1.default.mysql.password;
const MYSQL_DATABASE = config_1.default.mysql.database;
const MYSQL_CHARSET = config_1.default.mysql.charset;
const MYSQL_CONN_LIMIT = config_1.default.mysql.connectionLimit;
// 服务器本机部署强烈推荐走 UNIX socket（docker0 网桥 / iptables / 端口冲突都不会影响）
// CentOS/RHEL 常见 socket：/var/lib/mysql/mysql.sock；Debian：/run/mysqld/mysqld.sock；XAMPP：/tmp/mysql.sock
const MYSQL_SOCKET = config_1.default.mysql.socket;
// TCP 强制出站绑 lo（可选：填 '127.0.0.1' 即可避免 docker0 选路）
const MYSQL_LOCAL_ADDRESS = config_1.default.mysql.localAddress;
const MYSQL_USE_SSL = config_1.default.mysql.useSsl;
const REDIS_HOST = config_1.default.redis.host;
const REDIS_PORT = config_1.default.redis.port;
const REDIS_DB = config_1.default.redis.db;
const REDIS_PASSWORD = config_1.default.redis.password;
const REDIS_PREFIX = config_1.default.redis.prefix;
// Redis 也支持走 UNIX socket：/var/run/redis/redis-server.sock
const REDIS_SOCKET = config_1.default.redis.socket;
let pool = null;
let redis = null;
let schemaReady = false;
const JSON_COLUMNS = new Set([
    'tags', 'timeline', 'trace_grid', 'attachments', 'images', 'boundary', 'farm_land_ids', 'farm_land_data',
]);
const JSON_TABLE_COLS = {
    orders: new Set(['farm_land_ids', 'farm_land_data']),
    pilots: new Set(['tags']),
    quotes: new Set(['tags']),
    reports: new Set(['tags', 'timeline', 'trace_grid', 'attachments']),
    banners: new Set([]),
    acceptance_records: new Set(['images']),
    farm_lands: new Set(['boundary', 'images']),
};
function parseRowCols(table, row) {
    if (!row || typeof row !== 'object')
        return row;
    const cols = JSON_TABLE_COLS[table];
    const out = { ...row };
    for (const k of Object.keys(out)) {
        const v = out[k];
        if (typeof v === 'string' && (cols?.has(k) || JSON_COLUMNS.has(k))) {
            try {
                out[k] = JSON.parse(v);
            }
            catch { /* keep string */ }
        }
    }
    if (typeof out.created_at === 'bigint')
        out.created_at = Number(out.created_at);
    if (typeof out.updated_at === 'bigint')
        out.updated_at = Number(out.updated_at);
    return out;
}
function stringifyParams(sql, params) {
    return params.map((p, i) => {
        if (p === null || p === undefined)
            return null;
        if (typeof p === 'object' && !Buffer.isBuffer(p)) {
            if (/\b(tags|timeline|trace_grid|attachments|images|boundary|farm_land_ids|farm_land_data)\b/i.test(sql.split('?')[i] || '')) {
                return JSON.stringify(p);
            }
        }
        return p;
    });
}
async function connectPool() {
    if (pool)
        return pool;
    const buildBase = (dbName) => {
        const base = {
            user: MYSQL_USER,
            password: MYSQL_PASSWORD,
            database: dbName || undefined,
            connectionLimit: dbName ? MYSQL_CONN_LIMIT : 3,
            timezone: '+00:00',
            dateStrings: true,
            charset: MYSQL_CHARSET,
            connectTimeout: 6000,
            ssl: MYSQL_USE_SSL ? { rejectUnauthorized: false } : undefined,
        };
        if (MYSQL_SOCKET) {
            base.socketPath = MYSQL_SOCKET;
        }
        else {
            base.host = MYSQL_HOST;
            base.port = MYSQL_PORT;
            if (MYSQL_LOCAL_ADDRESS)
                base.localAddress = MYSQL_LOCAL_ADDRESS;
        }
        return base;
    };
    try {
        const direct = promise_1.default.createPool(buildBase(MYSQL_DATABASE));
        await direct.query('SELECT 1');
        pool = direct;
        return pool;
    }
    catch (firstErr) {
        // 1) 权限不够没 feishou 库 → 尝试空库 CREATE DATABASE；2) 层问题直接抛原始
        if (MYSQL_SOCKET)
            throw firstErr;
        try {
            const tmp = promise_1.default.createPool(buildBase(''));
            try {
                await tmp.query(`CREATE DATABASE IF NOT EXISTS \`${MYSQL_DATABASE}\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`);
            }
            catch (e) {
                console.warn('[warn] create db 失败（若权限不足请手动建库）：', e?.message || String(e));
            }
            await tmp.end();
        }
        catch (_tmpErr) {
            throw firstErr;
        }
        pool = promise_1.default.createPool(buildBase(MYSQL_DATABASE));
        return pool;
    }
}
function connectRedis() {
    if (redis)
        return redis;
    const baseOpts = {
        db: REDIS_DB,
        password: REDIS_PASSWORD || undefined,
        keyPrefix: REDIS_PREFIX,
        enableReadyCheck: false,
        maxRetriesPerRequest: 1,
        lazyConnect: true,
        autoResubscribe: false,
        autoResendUnfulfilledCommands: false,
        connectTimeout: 5000,
        retryStrategy: (times) => {
            if (times > 6)
                return null;
            return Math.min(200 * Math.pow(2, times), 3000);
        },
    };
    const finalOpts = { ...baseOpts };
    if (REDIS_SOCKET) {
        finalOpts.path = REDIS_SOCKET;
    }
    else {
        finalOpts.host = REDIS_HOST;
        finalOpts.port = REDIS_PORT;
    }
    const client = new ioredis_1.default(finalOpts);
    client.on('error', (e) => {
        if (String(e?.code || '').includes('ECONNREFUSED'))
            return;
        console.warn('[redis warn]', e?.message || String(e));
    });
    client.connect().catch(() => { });
    redis = client;
    return client;
}
const SCHEMA_SQLS = [
    `CREATE TABLE IF NOT EXISTS admins (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    username VARCHAR(64) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    nickname VARCHAR(64) DEFAULT '超级管理员',
    avatar VARCHAR(512) DEFAULT NULL,
    role VARCHAR(32) DEFAULT 'super',
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS pilots (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    external_id VARCHAR(64) UNIQUE,
    type VARCHAR(32) NOT NULL DEFAULT 'platformPilot',
    name VARCHAR(64) NOT NULL,
    organization VARCHAR(128),
    pilot_organization_id BIGINT UNSIGNED,
    phone VARCHAR(32),
    certified TINYINT NOT NULL DEFAULT 0,
    certificates TEXT,
    age INT,
    experience_years INT,
    rating VARCHAR(16) DEFAULT '4.8',
    latitude DOUBLE,
    longitude DOUBLE,
    subtitle VARCHAR(255),
    tags JSON,
    avatar VARCHAR(512),
    status TINYINT NOT NULL DEFAULT 1,
    is_vip TINYINT NOT NULL DEFAULT 0,
    gender TINYINT NOT NULL DEFAULT 0,
    certification_apply_mode VARCHAR(16) DEFAULT 'none',
    certification_status VARCHAR(32) DEFAULT 'none',
    certification_note VARCHAR(255),
    certification_submitted_at BIGINT UNSIGNED,
    certification_reviewed_at BIGINT UNSIGNED,
    certification_region VARCHAR(128),
    certification_intro TEXT,
    id_card_front VARCHAR(512),
    id_card_back VARCHAR(512),
    wechat_openid VARCHAR(128),
    wechat_unionid VARCHAR(128),
    first_login_at BIGINT UNSIGNED,
    last_login_at BIGINT UNSIGNED,
    login_count INT NOT NULL DEFAULT 0,
    has_seen_guide TINYINT NOT NULL DEFAULT 0,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL DEFAULT 0,
    KEY idx_pilots_status (status),
    KEY idx_pilots_org (pilot_organization_id),
    KEY idx_pilots_wechat (wechat_openid)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS pilot_organizations (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    org_code VARCHAR(64) UNIQUE,
    name VARCHAR(128) NOT NULL,
    intro TEXT,
    avatar VARCHAR(512),
    photos TEXT,
    address VARCHAR(255),
    business_license VARCHAR(512),
    contact_name VARCHAR(64),
    contact_phone VARCHAR(32),
    pilot_count INT NOT NULL DEFAULT 0,
    sort INT NOT NULL DEFAULT 0,
    status TINYINT NOT NULL DEFAULT 1,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL DEFAULT 0,
    KEY idx_org_status (status)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS customers (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    external_id VARCHAR(64) UNIQUE,
    nickname VARCHAR(64) NOT NULL,
    phone VARCHAR(32),
    avatar VARCHAR(512),
    location VARCHAR(255),
    certified TINYINT NOT NULL DEFAULT 0,
    status TINYINT NOT NULL DEFAULT 1,
    gender TINYINT NOT NULL DEFAULT 0,
    wechat_openid VARCHAR(128),
    wechat_unionid VARCHAR(128),
    first_login_at BIGINT UNSIGNED,
    last_login_at BIGINT UNSIGNED,
    login_count INT NOT NULL DEFAULT 0,
    has_seen_guide TINYINT NOT NULL DEFAULT 0,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL DEFAULT 0,
    KEY idx_customers_status (status),
    KEY idx_customers_wechat (wechat_openid)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS orders (
    id VARCHAR(64) PRIMARY KEY,
    customer_id BIGINT UNSIGNED,
    location_id VARCHAR(64),
    location_name VARCHAR(255) NOT NULL,
    crop VARCHAR(64) NOT NULL,
    acreage DOUBLE NOT NULL DEFAULT 0,
    service_type VARCHAR(32) NOT NULL,
    price DOUBLE,
    note TEXT,
    status VARCHAR(32) NOT NULL DEFAULT 'pending_quote',
    pilot_name VARCHAR(64),
    pilot_id BIGINT UNSIGNED,
    selected_quote_price DOUBLE,
    quotes_count INT NOT NULL DEFAULT 0,
    can_edit TINYINT NOT NULL DEFAULT 1,
    featured TINYINT NOT NULL DEFAULT 0,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    location_markers TEXT,
    location_polygons TEXT,
    customer_requirement TEXT,
    location_latitude DOUBLE,
    location_longitude DOUBLE,
    farm_land_ids JSON,
    farm_land_data JSON,
    voice_url VARCHAR(512),
    order_type VARCHAR(16) NOT NULL DEFAULT 'rush',
    expected_work_date VARCHAR(10),
    creator_type VARCHAR(16) NOT NULL DEFAULT 'admin',
    creator_name VARCHAR(64),
    KEY idx_orders_status (status),
    KEY idx_orders_customer (customer_id),
    KEY idx_orders_pilot (pilot_id),
    KEY idx_orders_featured (featured)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS quotes (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    order_id VARCHAR(64) NOT NULL,
    pilot_id BIGINT UNSIGNED,
    pilot_name VARCHAR(64) NOT NULL,
    type_label VARCHAR(64),
    distance VARCHAR(16),
    score VARCHAR(16),
    price DOUBLE NOT NULL,
    arrival_hint VARCHAR(255),
    tags JSON,
    is_won TINYINT NOT NULL DEFAULT 0,
    created_at BIGINT UNSIGNED NOT NULL,
    KEY idx_quotes_order (order_id),
    KEY idx_quotes_pilot (pilot_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS reports (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    order_id VARCHAR(64) NOT NULL UNIQUE,
    pilot_id BIGINT UNSIGNED,
    report_no VARCHAR(64) UNIQUE,
    location VARCHAR(255) NOT NULL,
    acreage DOUBLE NOT NULL DEFAULT 0,
    weather VARCHAR(64),
    rating VARCHAR(16) DEFAULT '5.0',
    tags JSON,
    timeline JSON,
    trace_grid JSON,
    attachments JSON,
    conclusion TEXT,
    customer_sig_url VARCHAR(512),
    pilot_sig_url VARCHAR(512),
    created_at BIGINT UNSIGNED NOT NULL,
    KEY idx_reports_order (order_id),
    KEY idx_reports_pilot (pilot_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS banners (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(128) NOT NULL,
    subtitle VARCHAR(255),
    image_url VARCHAR(512) NOT NULL,
    tone VARCHAR(16) DEFAULT 'dark',
    target_type VARCHAR(32) DEFAULT 'demand',
    target_id VARCHAR(64),
    sort INT NOT NULL DEFAULT 0,
    status TINYINT NOT NULL DEFAULT 1,
    created_at BIGINT UNSIGNED NOT NULL
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS service_categories (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(64) NOT NULL,
    code VARCHAR(64) NOT NULL UNIQUE,
    category VARCHAR(64),
    icon VARCHAR(32),
    unit VARCHAR(16) DEFAULT '亩',
    description TEXT,
    sort INT NOT NULL DEFAULT 0,
    status TINYINT NOT NULL DEFAULT 1,
    created_at BIGINT UNSIGNED NOT NULL
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS crop_categories (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(64) NOT NULL UNIQUE,
    code VARCHAR(64) UNIQUE,
    icon VARCHAR(32),
    season VARCHAR(64),
    region VARCHAR(128),
    reference_price DOUBLE DEFAULT 0,
    description TEXT,
    sort INT NOT NULL DEFAULT 0,
    status TINYINT NOT NULL DEFAULT 1,
    created_at BIGINT UNSIGNED NOT NULL
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4`,
    `CREATE TABLE IF NOT EXISTS acceptance_records (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    order_id VARCHAR(64) NOT NULL,
    result VARCHAR(16) NOT NULL,
    comment TEXT,
    images JSON,
    created_at BIGINT UNSIGNED NOT NULL,
    KEY idx_acc_order (order_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4`,
    `CREATE TABLE IF NOT EXISTS farms (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    customer_id BIGINT UNSIGNED NOT NULL COMMENT '所属农户ID',
    name VARCHAR(128) NOT NULL COMMENT '农场名称',
    acreage DOUBLE NOT NULL DEFAULT 0 COMMENT '农场面积(亩)',
    province VARCHAR(64) COMMENT '省',
    city VARCHAR(64) COMMENT '市',
    district VARCHAR(64) COMMENT '区/县',
    town VARCHAR(64) COMMENT '镇/乡',
    village VARCHAR(64) COMMENT '村',
    address VARCHAR(255) COMMENT '详细地址',
    location_name VARCHAR(255) COMMENT '位置名称',
    latitude DOUBLE COMMENT '农场中心纬度',
    longitude DOUBLE COMMENT '农场中心经度',
    contact_name VARCHAR(64) COMMENT '农场联系人',
    contact_phone VARCHAR(32) COMMENT '联系电话',
    remark TEXT COMMENT '农场备注',
    status TINYINT NOT NULL DEFAULT 1 COMMENT '1正常 0停用',
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    deleted_at BIGINT UNSIGNED,
    KEY idx_farms_customer (customer_id),
    KEY idx_farms_location (latitude, longitude),
    KEY idx_farms_created (created_at)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS farm_lands (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    farm_id BIGINT UNSIGNED NOT NULL COMMENT '所属农场ID',
    customer_id BIGINT UNSIGNED NOT NULL COMMENT '所属农户ID',
    name VARCHAR(128) NOT NULL COMMENT '地块名称',
    crop VARCHAR(64) COMMENT '种植作物',
    crop_id BIGINT UNSIGNED COMMENT '作物字典ID',
    acreage DOUBLE NOT NULL DEFAULT 0 COMMENT '面积(亩)',
    province VARCHAR(64) COMMENT '省',
    city VARCHAR(64) COMMENT '市',
    district VARCHAR(64) COMMENT '区/县',
    town VARCHAR(64) COMMENT '镇/乡',
    village VARCHAR(64) COMMENT '村',
    address VARCHAR(255) COMMENT '详细地址',
    location_name VARCHAR(255) COMMENT '位置描述',
    latitude DOUBLE COMMENT '纬度',
    longitude DOUBLE COMMENT '经度',
    boundary JSON COMMENT '地块边界坐标点数组',
    area_calc DOUBLE COMMENT '边界计算面积(亩)',
    soil_type VARCHAR(64) COMMENT '土壤类型',
    irrigation VARCHAR(64) COMMENT '灌溉条件',
    terrain VARCHAR(64) COMMENT '地形',
    obstacles TEXT COMMENT '障碍物描述',
    images JSON COMMENT '地块照片',
    remark TEXT COMMENT '备注',
    last_order_id VARCHAR(64) COMMENT '最近作业订单号',
    last_service_type VARCHAR(64) COMMENT '最近作业类型',
    last_work_at BIGINT UNSIGNED COMMENT '最近作业时间',
    status TINYINT NOT NULL DEFAULT 1 COMMENT '1正常 0停用',
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    deleted_at BIGINT UNSIGNED,
    KEY idx_fl_farm (farm_id),
    KEY idx_fl_customer (customer_id),
    KEY idx_fl_crop (crop),
    KEY idx_fl_lat_lng (latitude, longitude),
    KEY idx_fl_created (created_at)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS wx_accounts (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    app_id VARCHAR(64) NOT NULL,
    openid VARCHAR(128) NOT NULL,
    unionid VARCHAR(128),
    session_key VARCHAR(255),
    role VARCHAR(16) NOT NULL,
    user_type VARCHAR(16) NOT NULL,
    user_id BIGINT UNSIGNED,
    nick_name VARCHAR(128),
    avatar_url VARCHAR(512),
    login_count INT NOT NULL DEFAULT 0,
    last_login_at BIGINT UNSIGNED,
    last_login_ip VARCHAR(64),
    first_login_at BIGINT UNSIGNED,
    created_at BIGINT UNSIGNED NOT NULL,
    UNIQUE KEY uniq_wx (app_id, openid),
    KEY idx_wx_user (user_type, user_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS wx_login_logs (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    wx_account_id BIGINT UNSIGNED,
    app_id VARCHAR(64) NOT NULL,
    openid VARCHAR(128) NOT NULL,
    role VARCHAR(16) NOT NULL,
    login_ip VARCHAR(64),
    login_ua VARCHAR(255),
    login_result VARCHAR(32) NOT NULL,
    fail_reason VARCHAR(255),
    created_at BIGINT UNSIGNED NOT NULL,
    KEY idx_login_created (created_at),
    KEY idx_login_openid (openid)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS wx_phone_binds (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    wx_account_id BIGINT UNSIGNED,
    app_id VARCHAR(64) NOT NULL,
    openid VARCHAR(128) NOT NULL,
    user_type VARCHAR(16) NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    pure_phone VARCHAR(32) NOT NULL DEFAULT '',
    phone_number VARCHAR(32) NOT NULL DEFAULT '',
    country_code VARCHAR(16) NOT NULL DEFAULT '',
    watermark_appid VARCHAR(64) NOT NULL DEFAULT '',
    success TINYINT NOT NULL DEFAULT 0,
    fail_reason VARCHAR(255),
    created_at BIGINT UNSIGNED NOT NULL
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS prep_templates (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(128) NOT NULL,
    description TEXT,
    check_types JSON,
    sort INT NOT NULL DEFAULT 0,
    status TINYINT NOT NULL DEFAULT 1,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS order_preparations (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    order_id VARCHAR(64) NOT NULL,
    title VARCHAR(128) NOT NULL,
    check_types JSON,
    sort INT NOT NULL DEFAULT 0,
    status TINYINT NOT NULL DEFAULT 0,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    KEY idx_op_order (order_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS prep_check_records (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    order_preparation_id BIGINT UNSIGNED NOT NULL,
    order_id VARCHAR(64) NOT NULL,
    pilot_id BIGINT UNSIGNED,
    check_type VARCHAR(32) NOT NULL,
    result JSON,
    status TINYINT NOT NULL DEFAULT 0,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    KEY idx_pcr_op (order_preparation_id),
    KEY idx_pcr_order (order_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS order_work_data (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    order_id VARCHAR(64) NOT NULL,
    title VARCHAR(128) NOT NULL,
    data_type VARCHAR(16) NOT NULL DEFAULT 'image',
    value TEXT,
    sort INT NOT NULL DEFAULT 0,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    KEY idx_owd_order (order_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS order_flight_tracks (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    order_id VARCHAR(64) NOT NULL,
    flight_time VARCHAR(64) DEFAULT NULL,
    work_location VARCHAR(256) DEFAULT NULL,
    drone_name VARCHAR(128) DEFAULT NULL,
    work_method VARCHAR(32) DEFAULT NULL,
    acreage DECIMAL(12,4) DEFAULT NULL,
    total_amount DECIMAL(12,4) DEFAULT NULL,
    dosage_per_mu DECIMAL(12,4) DEFAULT NULL,
    flight_duration VARCHAR(32) DEFAULT NULL,
    work_target VARCHAR(64) DEFAULT NULL,
    pilot_name VARCHAR(64) DEFAULT NULL,
    team_name VARCHAR(128) DEFAULT NULL,
    field_name VARCHAR(128) DEFAULT NULL,
    record_no VARCHAR(64) DEFAULT NULL,
    start_battery INT DEFAULT NULL,
    end_battery INT DEFAULT NULL,
    battery_sn VARCHAR(64) DEFAULT NULL,
    speed VARCHAR(32) DEFAULT NULL,
    altitude VARCHAR(32) DEFAULT NULL,
    row_spacing DECIMAL(12,4) DEFAULT NULL,
    body_code VARCHAR(64) DEFAULT NULL,
    field_id VARCHAR(64) DEFAULT NULL,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    KEY idx_oft_order (order_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS wx_subscribe_grants (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    app_id VARCHAR(64) NOT NULL,
    openid VARCHAR(128) NOT NULL,
    user_type VARCHAR(16) NOT NULL DEFAULT 'pilot',
    user_id BIGINT UNSIGNED,
    template_id VARCHAR(128) NOT NULL,
    remain_count INT NOT NULL DEFAULT 0,
    accepted_count INT NOT NULL DEFAULT 0,
    last_accepted_at BIGINT UNSIGNED,
    updated_at BIGINT UNSIGNED NOT NULL,
    UNIQUE KEY uniq_sub (app_id, openid, template_id),
    KEY idx_sub_user (user_type, user_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS platform_operations (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    pilot_settled_count INT NOT NULL DEFAULT 22,
    operation_manager_openids TEXT,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS pilot_coordinates (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    pilot_id BIGINT UNSIGNED NOT NULL,
    type VARCHAR(16) NOT NULL DEFAULT 'daily',
    latitude DOUBLE NOT NULL,
    longitude DOUBLE NOT NULL,
    province VARCHAR(64) DEFAULT NULL,
    city VARCHAR(64) DEFAULT NULL,
    district VARCHAR(64) DEFAULT NULL,
    town VARCHAR(64) DEFAULT NULL,
    village VARCHAR(64) DEFAULT NULL,
    address VARCHAR(255) DEFAULT NULL,
    accuracy DOUBLE DEFAULT NULL,
    altitude DOUBLE DEFAULT NULL,
    speed DOUBLE DEFAULT NULL,
    heading DOUBLE DEFAULT NULL,
    order_id VARCHAR(64) DEFAULT NULL,
    source VARCHAR(32) NOT NULL DEFAULT 'gps',
    remark VARCHAR(255) DEFAULT NULL,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    KEY idx_pc_pilot_type (pilot_id, type),
    KEY idx_pc_pilot_created (pilot_id, created_at),
    KEY idx_pc_lat_lng (latitude, longitude)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
    `CREATE TABLE IF NOT EXISTS invoices (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    user_type VARCHAR(16) NOT NULL DEFAULT 'customer',
    user_id BIGINT UNSIGNED NOT NULL,
    type VARCHAR(16) NOT NULL DEFAULT 'personal',
    title VARCHAR(255) NOT NULL,
    tax_no VARCHAR(64) DEFAULT NULL,
    email VARCHAR(128) DEFAULT NULL,
    phone VARCHAR(32) DEFAULT NULL,
    address VARCHAR(255) DEFAULT NULL,
    bank VARCHAR(128) DEFAULT NULL,
    bank_account VARCHAR(64) DEFAULT NULL,
    remark VARCHAR(255) DEFAULT NULL,
    status TINYINT NOT NULL DEFAULT 1,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    KEY idx_inv_user (user_type, user_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`,
];
const COLUMN_COMMENTS = {
    admins: {
        id: '管理员主键ID',
        username: '管理员登录账号',
        password_hash: '管理员密码哈希',
        nickname: '管理员昵称',
        avatar: '管理员头像地址',
        role: '管理员角色标识',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    pilots: {
        id: '飞手主键ID',
        external_id: '外部业务编码',
        type: '飞手类型',
        name: '飞手姓名',
        organization: '组织备注或组织名称',
        pilot_organization_id: '关联飞手组织ID',
        phone: '联系电话',
        certified: '是否已认证',
        certificates: '证书图片及类型JSON',
        age: '年龄',
        experience_years: '从业经验年数',
        rating: '飞手评分',
        latitude: '常驻纬度',
        longitude: '常驻经度',
        subtitle: '飞手简介副标题',
        tags: '飞手标签JSON',
        avatar: '飞手头像地址',
        status: '账号状态 1启用0停用',
        is_vip: '是否VIP飞手',
        gender: '性别 0未知1男2女',
        certification_apply_mode: '认证申请方式',
        certification_status: '认证审核状态',
        certification_note: '认证备注或审核说明',
        certification_submitted_at: '认证提交时间戳',
        certification_reviewed_at: '认证审核时间戳',
        certification_region: '常驻地区文本',
        certification_intro: '认证资料中的个人简介',
        id_card_front: '身份证正面图片',
        id_card_back: '身份证反面图片',
        wechat_openid: '微信OpenID',
        wechat_unionid: '微信UnionID',
        first_login_at: '首次登录时间戳',
        last_login_at: '最近登录时间戳',
        login_count: '累计登录次数',
        has_seen_guide: '是否已看过引导页',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    pilot_organizations: {
        id: '飞手组织主键ID',
        org_code: '组织业务编码',
        name: '组织名称',
        intro: '组织简介',
        avatar: '组织头像或封面',
        photos: '组织图片JSON或文本',
        address: '组织地址',
        business_license: '营业执照图片',
        contact_name: '联系人姓名',
        contact_phone: '联系人电话',
        pilot_count: '关联飞手数量',
        sort: '排序值',
        status: '组织状态 1启用0停用',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    customers: {
        id: '需求方主键ID',
        external_id: '外部业务编码',
        nickname: '需求方昵称',
        phone: '联系电话',
        avatar: '头像地址',
        location: '常驻地区文本',
        certified: '是否认证',
        status: '账号状态 1启用0停用',
        gender: '性别 0未知1男2女',
        wechat_openid: '微信OpenID',
        wechat_unionid: '微信UnionID',
        first_login_at: '首次登录时间戳',
        last_login_at: '最近登录时间戳',
        login_count: '累计登录次数',
        has_seen_guide: '是否已看过引导页',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    orders: {
        id: '订单ID',
        customer_id: '需求方ID',
        location_id: '位置或地块ID',
        location_name: '作业地点名称',
        crop: '作物名称',
        acreage: '作业面积',
        service_type: '服务类型',
        price: '订单价格或单价',
        note: '订单备注',
        status: '订单状态',
        pilot_name: '飞手姓名',
        pilot_id: '飞手ID',
        selected_quote_price: '中标报价金额',
        quotes_count: '报价人数',
        can_edit: '是否允许需求方编辑',
        featured: '是否平台推荐',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
        location_markers: '地图标记点JSON',
        location_polygons: '地图区域JSON',
        customer_requirement: '客户补充要求',
        location_latitude: '作业位置纬度',
        location_longitude: '作业位置经度',
        farm_land_ids: '关联农场地块ID数组',
        farm_land_data: '作业位置及地块信息快照JSON',
        voice_url: '作业要求录音文件地址',
        order_type: '订单类型 dispatch=定向派单 rush=一口价 quote=竞价',
        expected_work_date: '期望作业日期',
        creator_type: '发布来源(admin=平台官方发布 customer=需求方小程序发布)',
        creator_name: '发布方名称',
    },
    quotes: {
        id: '报价主键ID',
        order_id: '关联订单ID',
        pilot_id: '飞手ID',
        pilot_name: '飞手姓名',
        type_label: '报价类型说明',
        distance: '距离提示',
        score: '飞手评分快照',
        price: '报价金额',
        arrival_hint: '到场说明',
        tags: '报价标签JSON',
        is_won: '是否中标',
        created_at: '创建时间戳',
    },
    reports: {
        id: '报告主键ID',
        order_id: '关联订单ID',
        pilot_id: '飞手ID',
        report_no: '报告编号',
        location: '作业地点',
        acreage: '作业面积',
        weather: '天气情况',
        rating: '作业评分',
        tags: '报告标签JSON',
        timeline: '时间线JSON',
        trace_grid: '轨迹网格JSON',
        attachments: '附件JSON',
        conclusion: '结论说明',
        customer_sig_url: '客户签名图片',
        pilot_sig_url: '飞手签名图片',
        created_at: '创建时间戳',
    },
    banners: {
        id: '轮播图主键ID',
        title: '轮播标题',
        subtitle: '轮播副标题',
        image_url: '轮播图片地址',
        tone: '视觉色调',
        target_type: '跳转目标类型',
        target_id: '跳转目标ID',
        sort: '排序值',
        status: '状态 1启用0停用',
        created_at: '创建时间戳',
    },
    service_categories: {
        id: '服务类型主键ID',
        name: '服务名称',
        code: '服务编码',
        category: '服务分类',
        icon: '图标标识',
        unit: '计价单位',
        description: '服务说明',
        sort: '排序值',
        status: '状态 1启用0停用',
        created_at: '创建时间戳',
    },
    crop_categories: {
        id: '作物主键ID',
        name: '作物名称',
        code: '作物编码',
        icon: '图标标识',
        season: '适用季节',
        region: '适用区域',
        reference_price: '参考价格',
        description: '作物说明',
        sort: '排序值',
        status: '状态 1启用0停用',
        created_at: '创建时间戳',
    },
    acceptance_records: {
        id: '验收记录主键ID',
        order_id: '关联订单ID',
        result: '验收结果',
        comment: '验收说明',
        images: '验收图片JSON',
        created_at: '创建时间戳',
    },
    farms: {
        id: '农场主键ID',
        customer_id: '所属农户ID',
        name: '农场名称',
        acreage: '农场面积(亩)',
        province: '省',
        city: '市',
        district: '区/县',
        town: '镇/乡',
        village: '村',
        address: '详细地址',
        location_name: '位置名称',
        latitude: '农场中心纬度',
        longitude: '农场中心经度',
        contact_name: '农场联系人',
        contact_phone: '联系电话',
        remark: '农场备注',
        status: '状态 1正常0停用',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
        deleted_at: '软删除时间',
    },
    farm_lands: {
        farm_id: '所属农场ID',
        customer_id: '所属农户ID',
        name: '地块名称',
        crop: '种植作物',
        crop_id: '作物字典ID',
        acreage: '地块面积(亩)',
        province: '省',
        city: '市',
        district: '区/县',
        town: '镇/乡',
        village: '村',
        address: '详细地址',
        location_name: '位置名称',
        latitude: '地块中心纬度',
        longitude: '地块中心经度',
        boundary: '地块边界坐标JSON',
        area_calc: '边界计算面积(亩)',
        soil_type: '土壤类型',
        irrigation: '灌溉条件',
        terrain: '地形',
        obstacles: '障碍物描述',
        images: '地块照片JSON',
        remark: '地块备注',
        last_order_id: '最近作业订单号',
        last_service_type: '最近作业类型',
        last_work_at: '最近作业时间',
        status: '状态 1正常0停用',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
        deleted_at: '软删除时间',
    },
    wx_accounts: {
        id: '微信账号主键ID',
        app_id: '微信应用AppID',
        openid: '微信OpenID',
        unionid: '微信UnionID',
        session_key: '微信会话密钥',
        role: '小程序端角色',
        user_type: '关联业务用户类型',
        user_id: '关联业务用户ID',
        nick_name: '微信昵称',
        avatar_url: '微信头像地址',
        login_count: '累计登录次数',
        last_login_at: '最近登录时间戳',
        last_login_ip: '最近登录IP',
        first_login_at: '首次登录时间戳',
        created_at: '创建时间戳',
    },
    wx_login_logs: {
        id: '微信登录日志主键ID',
        wx_account_id: '微信账号ID',
        app_id: '微信应用AppID',
        openid: '微信OpenID',
        role: '登录角色',
        login_ip: '登录IP',
        login_ua: '登录UA',
        login_result: '登录结果',
        fail_reason: '失败原因',
        created_at: '创建时间戳',
    },
    wx_phone_binds: {
        id: '微信手机号绑定主键ID',
        wx_account_id: '微信账号ID',
        app_id: '微信应用AppID',
        openid: '微信OpenID',
        user_type: '业务用户类型',
        user_id: '业务用户ID',
        pure_phone: '纯手机号',
        phone_number: '完整手机号',
        country_code: '国家区号',
        watermark_appid: '水印AppID',
        success: '是否成功',
        fail_reason: '失败原因',
        created_at: '创建时间戳',
    },
    prep_templates: {
        id: '准备模板主键ID',
        title: '准备项标题',
        description: '准备项说明',
        check_types: '检查类型JSON',
        sort: '排序值',
        status: '状态 1启用0停用',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    order_preparations: {
        id: '订单准备项主键ID',
        order_id: '关联订单ID',
        title: '准备项标题',
        check_types: '检查类型JSON',
        sort: '排序值',
        status: '完成状态 0未完成1已完成',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    prep_check_records: {
        id: '准备检查记录主键ID',
        order_preparation_id: '订单准备项ID',
        order_id: '订单ID',
        pilot_id: '飞手ID',
        check_type: '检查类型',
        result: '检查结果JSON',
        status: '记录状态',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    order_work_data: {
        id: '作业数据主键ID',
        order_id: '关联订单ID',
        title: '数据标题',
        data_type: '数据类型',
        value: '数据值',
        sort: '排序值',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    order_flight_tracks: {
        id: '飞行轨迹主键ID',
        order_id: '关联订单ID',
        flight_time: '飞行时间',
        work_location: '作业地点',
        drone_name: '无人机名称',
        work_method: '作业方式',
        acreage: '作业面积',
        total_amount: '总药量或总量',
        dosage_per_mu: '亩均用量',
        flight_duration: '飞行时长',
        work_target: '作业对象',
        pilot_name: '飞手姓名',
        team_name: '团队名称',
        field_name: '地块名称',
        record_no: '飞行记录编号',
        start_battery: '起始电量',
        end_battery: '结束电量',
        battery_sn: '电池序列号',
        speed: '飞行速度',
        altitude: '飞行高度',
        row_spacing: '行距',
        body_code: '机身码',
        field_id: '地块ID',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    wx_subscribe_grants: {
        id: '订阅授权记录主键ID',
        app_id: '微信应用AppID',
        openid: '微信OpenID',
        user_type: '业务用户类型',
        user_id: '业务用户ID',
        template_id: '订阅消息模板ID',
        remain_count: '剩余可推送条数',
        accepted_count: '累计授权次数',
        last_accepted_at: '最近授权时间戳',
        updated_at: '更新时间戳',
    },
    platform_operations: {
        id: '平台运营主键ID',
        pilot_settled_count: '平台展示的飞手入驻数量',
        operation_manager_openids: '运营管理人员微信openid列表(JSON数组字符串)',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    pilot_coordinates: {
        id: '坐标记录主键ID',
        pilot_id: '飞手ID',
        type: '坐标类型 daily=日常坐标 working=作业坐标',
        latitude: '纬度',
        longitude: '经度',
        province: '省',
        city: '市',
        district: '县/区',
        town: '镇/街道',
        village: '村/社区',
        address: '完整地址',
        accuracy: '定位精度(米)',
        altitude: '海拔(米)',
        speed: '移动速度(m/s)',
        heading: '朝向(度)',
        order_id: '关联作业订单ID(作业坐标时填写)',
        source: '定位来源 gps/wifi/network',
        remark: '备注',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
    invoices: {
        id: '发票抬头主键ID',
        user_type: '用户类型 customer=农户 pilot=飞手',
        user_id: '用户ID',
        type: '抬头类型 personal=个人 company=企业',
        title: '发票抬头',
        tax_no: '纳税人识别号',
        email: '接收发票邮箱',
        phone: '联系电话',
        address: '企业地址',
        bank: '开户银行',
        bank_account: '银行账号',
        remark: '备注',
        status: '状态 1=启用 0=停用',
        created_at: '创建时间戳',
        updated_at: '更新时间戳',
    },
};
async function ensureSchema() {
    if (schemaReady)
        return;
    const p = await connectPool();
    for (const sql of SCHEMA_SQLS)
        await p.query(sql);
    await ensureFarmManagementSchema(p);
    await ensurePilotCertificationInPilots(p);
    await ensureGuideSeenColumn(p);
    await ensureOrderCreatorColumns(p);
    await ensureOrderPublishColumns(p);
    await ensureServiceOrganizationSchema(p);
    await ensurePlatformOperationsSchema(p);
    await ensureColumnComments(p);
    await seedIfEmpty();
    schemaReady = true;
}
function escapeSqlString(v) {
    return v.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
}
function formatDefaultValue(v) {
    if (v === null || v === undefined)
        return '';
    const raw = String(v);
    if (/^(current_timestamp(?:\(\))?)$/i.test(raw))
        return ` DEFAULT ${raw}`;
    if (/^(NULL)$/i.test(raw))
        return ' DEFAULT NULL';
    if (/^-?\d+(\.\d+)?$/.test(raw))
        return ` DEFAULT ${raw}`;
    return ` DEFAULT '${escapeSqlString(raw)}'`;
}
async function ensureColumnComments(p) {
    for (const [tableName, comments] of Object.entries(COLUMN_COMMENTS)) {
        const [rows] = await p.query(`SELECT COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE, COLUMN_DEFAULT, EXTRA, COLUMN_COMMENT
       FROM information_schema.COLUMNS
       WHERE TABLE_SCHEMA = ? AND TABLE_NAME = ?`, [MYSQL_DATABASE, tableName]);
        for (const row of Array.isArray(rows) ? rows : []) {
            const comment = comments[row.COLUMN_NAME];
            if (!comment || String(row.COLUMN_COMMENT || '') === comment)
                continue;
            const nullable = row.IS_NULLABLE === 'YES' ? ' NULL' : ' NOT NULL';
            const extra = row.EXTRA ? ` ${String(row.EXTRA).toUpperCase()}` : '';
            const defaultSql = row.COLUMN_DEFAULT === null ? '' : formatDefaultValue(row.COLUMN_DEFAULT);
            const sql = `ALTER TABLE \`${tableName}\` MODIFY COLUMN \`${row.COLUMN_NAME}\` ${row.COLUMN_TYPE}${nullable}${defaultSql}${extra} COMMENT '${escapeSqlString(comment)}'`;
            await p.query(sql);
        }
    }
}
async function tableExists(p, table) {
    const [rows] = await p.query('SHOW TABLES LIKE ?', [table]);
    return Array.isArray(rows) && rows.length > 0;
}
async function columnExists(p, table, column) {
    const [rows] = await p.query(`SHOW COLUMNS FROM \`${table}\` LIKE ?`, [column]);
    return Array.isArray(rows) && rows.length > 0;
}
async function ensureFarmManagementSchema(p) {
    if (!(await columnExists(p, 'farm_lands', 'farm_id'))) {
        await p.query('ALTER TABLE `farm_lands` ADD COLUMN `farm_id` BIGINT UNSIGNED NULL AFTER `id`');
    }
    const parcelColumns = [
        { name: 'boundary', definition: 'ADD COLUMN `boundary` JSON NULL COMMENT \'地块边界坐标点数组\'' },
        { name: 'area_calc', definition: 'ADD COLUMN `area_calc` DOUBLE NULL COMMENT \'边界计算面积(亩)\'' },
        { name: 'soil_type', definition: 'ADD COLUMN `soil_type` VARCHAR(64) NULL COMMENT \'土壤类型\'' },
        { name: 'irrigation', definition: 'ADD COLUMN `irrigation` VARCHAR(64) NULL COMMENT \'灌溉条件\'' },
        { name: 'terrain', definition: 'ADD COLUMN `terrain` VARCHAR(64) NULL COMMENT \'地形\'' },
        { name: 'obstacles', definition: 'ADD COLUMN `obstacles` TEXT NULL COMMENT \'障碍物描述\'' },
    ];
    for (const column of parcelColumns) {
        if (!(await columnExists(p, 'farm_lands', column.name))) {
            await p.query(`ALTER TABLE \`farm_lands\` ${column.definition}`);
        }
    }
    const [legacyRows] = await p.query(`SELECT customer_id, SUM(acreage) AS acreage, MIN(latitude) AS latitude, MIN(longitude) AS longitude,
            MAX(province) AS province, MAX(city) AS city, MAX(district) AS district,
            MAX(town) AS town, MAX(village) AS village
     FROM farm_lands
     WHERE farm_id IS NULL
     GROUP BY customer_id`);
    for (const row of Array.isArray(legacyRows) ? legacyRows : []) {
        const [existingRows] = await p.query('SELECT id FROM farms WHERE customer_id = ? AND deleted_at IS NULL ORDER BY id ASC LIMIT 1', [row.customer_id]);
        let farmId = Array.isArray(existingRows) ? existingRows[0]?.id : null;
        if (!farmId) {
            const [created] = await p.query(`INSERT INTO farms (customer_id, name, acreage, province, city, district, town, village, latitude, longitude, status, created_at, updated_at)
         VALUES (?, '默认农场', ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)`, [
                row.customer_id, Number(row.acreage || 0), row.province, row.city, row.district,
                row.town, row.village, row.latitude, row.longitude, Date.now(), Date.now(),
            ]);
            farmId = created.insertId;
        }
        await p.query('UPDATE farm_lands SET farm_id = ? WHERE customer_id = ? AND farm_id IS NULL', [farmId, row.customer_id]);
    }
    const [unlinkedRows] = await p.query('SELECT COUNT(*) AS total FROM farm_lands WHERE farm_id IS NULL');
    if (Number(unlinkedRows?.[0]?.total || 0) > 0)
        return;
    const [indexes] = await p.query('SHOW INDEX FROM `farm_lands` WHERE Key_name = ?', ['idx_fl_farm']);
    if (!Array.isArray(indexes) || indexes.length === 0) {
        await p.query('ALTER TABLE `farm_lands` ADD INDEX `idx_fl_farm` (`farm_id`)');
    }
    const [columns] = await p.query('SHOW COLUMNS FROM `farm_lands` LIKE ?', ['farm_id']);
    if (Array.isArray(columns) && columns[0]?.Null === 'YES') {
        await p.query('ALTER TABLE `farm_lands` MODIFY COLUMN `farm_id` BIGINT UNSIGNED NOT NULL COMMENT \'所属农场ID\'');
    }
}
async function ensurePilotCertificationInPilots(p) {
    const columns = [
        { name: 'certification_apply_mode', def: "ADD COLUMN certification_apply_mode VARCHAR(16) DEFAULT 'none' AFTER gender" },
        { name: 'certification_status', def: "ADD COLUMN certification_status VARCHAR(32) DEFAULT 'none' AFTER certification_apply_mode" },
        { name: 'certification_note', def: 'ADD COLUMN certification_note VARCHAR(255) AFTER certification_status' },
        { name: 'certification_submitted_at', def: 'ADD COLUMN certification_submitted_at BIGINT UNSIGNED AFTER certification_note' },
        { name: 'certification_reviewed_at', def: 'ADD COLUMN certification_reviewed_at BIGINT UNSIGNED AFTER certification_submitted_at' },
        { name: 'certification_region', def: 'ADD COLUMN certification_region VARCHAR(128) AFTER certification_reviewed_at' },
        { name: 'certification_intro', def: 'ADD COLUMN certification_intro TEXT AFTER certification_region' },
        { name: 'id_card_front', def: 'ADD COLUMN id_card_front VARCHAR(512) AFTER certification_intro' },
        { name: 'id_card_back', def: 'ADD COLUMN id_card_back VARCHAR(512) AFTER id_card_front' },
    ];
    for (const item of columns) {
        if (!(await columnExists(p, 'pilots', item.name))) {
            await p.query(`ALTER TABLE \`pilots\` ${item.def}`);
        }
    }
    if (!(await tableExists(p, 'pilot_certification_requests')))
        return;
    const [rows] = await p.query(`SELECT r.* FROM pilot_certification_requests r
     INNER JOIN (
       SELECT pilot_id, MAX(id) AS max_id
       FROM pilot_certification_requests
       GROUP BY pilot_id
     ) m ON r.id = m.max_id`);
    for (const row of Array.isArray(rows) ? rows : []) {
        const certificates = typeof row.certificates === 'string' ? row.certificates : JSON.stringify(row.certificates || []);
        const approved = ['approved', 'passed', 'certified'].includes(String(row.status || '').toLowerCase());
        await p.query(`UPDATE pilots SET
         type = COALESCE(NULLIF(?, ''), type),
         name = COALESCE(NULLIF(?, ''), name),
         organization = COALESCE(NULLIF(?, ''), organization),
         pilot_organization_id = COALESCE(?, pilot_organization_id),
         phone = COALESCE(NULLIF(?, ''), phone),
         certificates = COALESCE(NULLIF(?, ''), certificates),
         age = COALESCE(?, age),
         experience_years = COALESCE(?, experience_years),
         avatar = COALESCE(NULLIF(?, ''), avatar),
         gender = COALESCE(?, gender),
         certification_apply_mode = COALESCE(NULLIF(?, ''), certification_apply_mode),
         certification_status = COALESCE(NULLIF(?, ''), certification_status),
         certification_note = COALESCE(NULLIF(?, ''), certification_note),
         certification_submitted_at = COALESCE(?, certification_submitted_at),
         certification_reviewed_at = COALESCE(?, certification_reviewed_at),
         certification_region = COALESCE(NULLIF(?, ''), certification_region),
         certification_intro = COALESCE(NULLIF(?, ''), certification_intro),
         id_card_front = COALESCE(NULLIF(?, ''), id_card_front),
         id_card_back = COALESCE(NULLIF(?, ''), id_card_back),
         certified = ?,
         updated_at = ?
       WHERE id = ?`, [
            row.pilot_type || null,
            row.nickname || null,
            row.pilot_organization_name || null,
            row.pilot_organization_id || null,
            row.phone || null,
            certificates || null,
            row.age || null,
            row.experience_years || null,
            row.avatar || null,
            row.gender || null,
            row.apply_mode || null,
            row.status || null,
            row.note || null,
            row.submitted_at || null,
            row.reviewed_at || null,
            row.region || null,
            row.intro || null,
            row.id_card_front || null,
            row.id_card_back || null,
            approved ? 1 : 0,
            Date.now(),
            row.pilot_id,
        ]);
    }
    try {
        await p.query('DROP TABLE IF EXISTS pilot_certification_requests');
    }
    catch { }
}
async function ensureGuideSeenColumn(p) {
    for (const table of ['customers', 'pilots']) {
        if (!(await columnExists(p, table, 'has_seen_guide'))) {
            await p.query(`ALTER TABLE \`${table}\` ADD COLUMN has_seen_guide TINYINT NOT NULL DEFAULT 0 COMMENT '是否已看过引导页' AFTER login_count`);
        }
    }
}
async function ensureServiceOrganizationSchema(p) {
    await p.query(`CREATE TABLE IF NOT EXISTS organization_captains (
    pilot_id BIGINT UNSIGNED PRIMARY KEY,
    organization_id BIGINT UNSIGNED NOT NULL,
    can_manage_members TINYINT NOT NULL DEFAULT 1,
    can_dispatch TINYINT NOT NULL DEFAULT 1,
    created_at BIGINT UNSIGNED NOT NULL,
    updated_at BIGINT UNSIGNED NOT NULL,
    KEY idx_captain_org (organization_id),
    FOREIGN KEY (pilot_id) REFERENCES pilots(id) ON DELETE CASCADE,
    FOREIGN KEY (organization_id) REFERENCES pilot_organizations(id) ON DELETE CASCADE
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`);
    await p.query(`CREATE TABLE IF NOT EXISTS organization_dispatches (
    id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
    order_id VARCHAR(64) NOT NULL,
    organization_id BIGINT UNSIGNED NOT NULL,
    captain_id BIGINT UNSIGNED NOT NULL,
    pilot_id BIGINT UNSIGNED NOT NULL,
    captain_name VARCHAR(128) NOT NULL,
    pilot_name VARCHAR(128) NOT NULL,
    created_at BIGINT UNSIGNED NOT NULL,
    UNIQUE KEY idx_dispatch_order (order_id),
    KEY idx_dispatch_org (organization_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci`);
    for (const name of ['service_organization_id', 'contracting_pilot_id']) {
        if (!(await columnExists(p, 'orders', name))) {
            await p.query(`ALTER TABLE orders ADD COLUMN \`${name}\` BIGINT UNSIGNED NULL, ADD INDEX \`idx_${name}\` (\`${name}\`)`);
        }
    }
    await p.query('ALTER TABLE orders CONVERT TO CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci');
}
async function ensureOrderCreatorColumns(p) {
    const columns = [
        { name: 'creator_type', def: "ADD COLUMN creator_type VARCHAR(16) NOT NULL DEFAULT 'admin' AFTER customer_requirement" },
        { name: 'creator_name', def: 'ADD COLUMN creator_name VARCHAR(64) AFTER creator_type' },
    ];
    for (const item of columns) {
        if (!(await columnExists(p, 'orders', item.name))) {
            await p.query(`ALTER TABLE \`orders\` ${item.def}`);
        }
    }
    // 历史订单均由后台发布，补齐发布方名称
    await p.query("UPDATE orders SET creator_name = '官方发布' WHERE (creator_name IS NULL OR creator_name = '') AND creator_type = 'admin'");
}
async function ensureOrderPublishColumns(p) {
    const columns = [
        { name: 'location_latitude', definition: 'ADD COLUMN `location_latitude` DOUBLE NULL COMMENT \'作业位置纬度\'' },
        { name: 'location_longitude', definition: 'ADD COLUMN `location_longitude` DOUBLE NULL COMMENT \'作业位置经度\'' },
        { name: 'farm_land_ids', definition: 'ADD COLUMN `farm_land_ids` JSON NULL COMMENT \'关联农场地块ID数组\'' },
        { name: 'farm_land_data', definition: 'ADD COLUMN `farm_land_data` JSON NULL COMMENT \'作业位置及地块信息快照JSON\'' },
        { name: 'voice_url', definition: 'ADD COLUMN `voice_url` VARCHAR(512) NULL COMMENT \'作业要求录音文件地址\'' },
        { name: 'order_type', definition: 'ADD COLUMN `order_type` VARCHAR(16) NOT NULL DEFAULT \'rush\' COMMENT \'订单类型 dispatch=定向派单 rush=一口价 quote=竞价\'' },
        { name: 'expected_work_date', definition: 'ADD COLUMN `expected_work_date` VARCHAR(10) NULL COMMENT \'期望作业日期\'' },
    ];
    for (const column of columns) {
        if (!(await columnExists(p, 'orders', column.name))) {
            await p.query(`ALTER TABLE \`orders\` ${column.definition}`);
        }
    }
}
async function ensurePlatformOperationsSchema(p) {
    if (!(await tableExists(p, 'platform_operations')))
        return;
    if (!(await columnExists(p, 'platform_operations', 'id'))) {
        await p.query('ALTER TABLE `platform_operations` ADD COLUMN `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY FIRST');
    }
    if (!(await columnExists(p, 'platform_operations', 'pilot_settled_count'))) {
        await p.query('ALTER TABLE `platform_operations` ADD COLUMN `pilot_settled_count` INT NOT NULL DEFAULT 22 AFTER `id`');
    }
    if (!(await columnExists(p, 'platform_operations', 'created_at'))) {
        await p.query('ALTER TABLE `platform_operations` ADD COLUMN `created_at` BIGINT UNSIGNED NOT NULL DEFAULT 0 AFTER `pilot_settled_count`');
    }
    if (!(await columnExists(p, 'platform_operations', 'updated_at'))) {
        await p.query('ALTER TABLE `platform_operations` ADD COLUMN `updated_at` BIGINT UNSIGNED NOT NULL DEFAULT 0 AFTER `created_at`');
    }
    if (!(await columnExists(p, 'platform_operations', 'operation_manager_openids'))) {
        await p.query('ALTER TABLE `platform_operations` ADD COLUMN `operation_manager_openids` TEXT AFTER `pilot_settled_count`');
    }
    const now = Date.now();
    await p.query('UPDATE `platform_operations` SET `created_at` = IFNULL(NULLIF(`created_at`, 0), ?), `updated_at` = IFNULL(NULLIF(`updated_at`, 0), ?)', [now, now]);
}
async function seedIfEmpty() {
    const p = await connectPool();
    const now = () => Date.now();
    const reportNo = () => `NF-REP-${(0, dayjs_1.default)().format('YYYYMMDD')}-${Math.floor(100 + Math.random() * 900)}`;
    const one = async (sql, params = []) => (await p.query(sql, params));
    const count = async (sql, params = []) => {
        const [rows] = await p.query(sql, params);
        return Number(rows[0]?.n || 0);
    };
    if ((await count('SELECT COUNT(1) as n FROM admins')) === 0) {
        const hash = bcryptjs_1.default.hashSync('admin123', 10);
        await one('INSERT INTO admins (username, password_hash, nickname, avatar, role, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)', ['admin', hash, '超级管理员', '', 'super', now(), now()]);
        console.log('[seed] 插入管理员 admin / admin123');
    }
    if ((await count('SELECT COUNT(1) as n FROM pilots')) === 0) {
        const pilots = [
            { external_id: 'r1', type: 'platformPilot', name: '平台飞手·王师傅', organization: '叫个飞手 · 三亚直营队', phone: '13800000001', certified: 1, age: 36, experience_years: 8, rating: '4.9', latitude: 18.31842, longitude: 109.6088, subtitle: '距您3.2km，可飞防/播撒，30分钟内可到场', tags: ['平台保障', '认证飞手'], avatar: '/assets/map/avatar-platform.png', is_vip: 1 },
            { external_id: 'r2', type: 'socialPilot', name: '社会飞手·李师傅', organization: '海棠区合作飞防队', phone: '13800000002', certified: 0, age: 41, experience_years: 6, rating: '4.8', latitude: 18.30995, longitude: 109.62241, subtitle: '距您5.1km，擅长丘陵地块飞防', tags: ['个人飞手', '有保险'], avatar: '/assets/map/avatar-social.png', is_vip: 0 },
            { external_id: 'r3', type: 'platformPilot', name: '平台飞手·陈队长', organization: '叫个飞手 · 海棠保障站', phone: '13800000003', certified: 1, age: 33, experience_years: 9, rating: '4.9', latitude: 18.32531, longitude: 109.63254, subtitle: '距您6.4km，可测绘/巡检，团队作业', tags: ['平台保障', '测绘经验'], avatar: '/assets/map/avatar-platform.png', is_vip: 0 },
            { external_id: 'r4', type: 'socialPilot', name: '社会飞手·周师傅', organization: '藤桥镇个体飞手', phone: '13800000004', certified: 0, age: 29, experience_years: 4, rating: '4.7', latitude: 18.30036, longitude: 109.59944, subtitle: '距您4.4km，今日空档可接播撒', tags: ['个人飞手', '播撒经验'], avatar: '/assets/map/avatar-social.png', is_vip: 0 },
            { external_id: 'r5', type: 'platformPilot', name: '平台飞手·黄师傅', organization: '叫个飞手 · 应急调度组', phone: '13800000005', certified: 1, age: 38, experience_years: 11, rating: '5.0', latitude: 18.31412, longitude: 109.64187, subtitle: '距您7.2km，可吊运/植保，支持夜间响应', tags: ['平台保障', '夜间值守'], avatar: '/assets/map/avatar-platform.png', is_vip: 1 },
        ];
        for (const r of pilots) {
            await one(`INSERT INTO pilots (external_id, type, name, organization, phone, certified, age, experience_years, rating, latitude, longitude, subtitle, tags, avatar, status, is_vip, created_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)`, [r.external_id, r.type, r.name, r.organization, r.phone, r.certified, r.age, r.experience_years, r.rating, r.latitude, r.longitude, r.subtitle, JSON.stringify(r.tags), r.avatar, r.is_vip, now()]);
        }
        console.log('[seed] 插入 5 个飞手');
    }
    if ((await count('SELECT COUNT(1) as n FROM customers')) === 0) {
        const rows = [
            { external_id: 'c-1', nickname: '海棠区种粮大户·陈先生', phone: '13900000001', avatar: '', location: '三亚市海棠区藤桥镇', certified: 1 },
            { external_id: 'c-2', nickname: '南田农场·黄总', phone: '13900000002', avatar: '', location: '三亚市海棠区南田农场', certified: 0 },
        ];
        for (const x of rows) {
            await one('INSERT INTO customers (external_id, nickname, phone, avatar, location, certified, status, created_at) VALUES (?, ?, ?, ?, ?, ?, 1, ?)', [x.external_id, x.nickname, x.phone, x.avatar, x.location, x.certified, now()]);
        }
        console.log('[seed] 插入 2 个需求方用户');
    }
    if ((await count('SELECT COUNT(1) as n FROM orders')) === 0) {
        const rows = [
            { id: 'order-1', customer_id: 1, location_id: 'loc-1', location_name: '三亚市海棠区藤桥东侧地块', crop: '水稻', acreage: 26, service_type: '飞防', price: null, note: '病虫害防治，地块平整', status: 'pending_quote', pilot_name: '', pilot_id: null, quotes_count: 2, can_edit: 1, featured: 0 },
            { id: 'order-2', customer_id: 2, location_id: 'loc-2', location_name: '海棠区南田农场东侧地块', crop: '芒果', acreage: 18, service_type: '巡检', price: null, note: '需要先巡检后决定是否飞防', status: 'pending_quote', pilot_name: '', pilot_id: null, quotes_count: 1, can_edit: 1, featured: 0 },
            { id: 'order-3', customer_id: 1, location_id: 'loc-3', location_name: '藤桥镇北侧坡地果园', crop: '香蕉', acreage: 42, service_type: '播撒', price: 1280, note: '今天下午前到场', status: 'pending_pickup', pilot_name: '', pilot_id: null, quotes_count: 0, can_edit: 1, featured: 1 },
            { id: 'order-4', customer_id: 1, location_id: 'loc-4', location_name: '海棠区藤海社区试验田', crop: '玉米', acreage: 30, service_type: '飞防', price: null, note: '平台已安排飞手电话确认', status: 'pending_supplement', pilot_name: '平台飞手·王师傅', pilot_id: 1, selected_quote_price: 1120, quotes_count: 3, can_edit: 1, featured: 1 },
            { id: 'task-1', customer_id: 1, location_id: 'loc-5', location_name: '海棠湾芒果种植示范基地', crop: '芒果', acreage: 35, service_type: '飞防', price: 1450, note: '待接单示例任务', status: 'pending_quote', pilot_name: '', pilot_id: null, quotes_count: 0, can_edit: 1, featured: 1 },
        ];
        for (const x of rows) {
            await one(`INSERT INTO orders (id, customer_id, location_id, location_name, crop, acreage, service_type, price, note, status, pilot_name, pilot_id, selected_quote_price, quotes_count, can_edit, featured, created_at, updated_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [x.id, x.customer_id, x.location_id, x.location_name, x.crop, x.acreage, x.service_type, x.price, x.note, x.status, x.pilot_name, x.pilot_id, x.selected_quote_price, x.quotes_count, x.can_edit, x.featured, now(), now()]);
        }
        console.log('[seed] 插入 5 条任务');
    }
    if ((await count('SELECT COUNT(1) as n FROM quotes')) === 0) {
        const rows = [
            { order_id: 'order-1', pilot_id: 1, pilot_name: '平台保障飞手·王师傅', type_label: '优先保障', distance: '3.2km', score: '4.9', price: 980, arrival_hint: '预计1小时内电话确认', tags: ['已认证', '平台保障', '2架无人机'] },
            { order_id: 'order-1', pilot_id: 2, pilot_name: '社会飞手·李师傅', type_label: '综合性价比', distance: '5.1km', score: '4.8', price: 920, arrival_hint: '预计2小时内电话确认', tags: ['有保险', '丘陵经验'] },
            { order_id: 'order-2', pilot_id: 4, pilot_name: '社会飞手·周师傅', type_label: '最快响应', distance: '4.4km', score: '4.7', price: 560, arrival_hint: '预计30分钟内电话确认', tags: ['个人飞手', '巡检经验'] },
            { order_id: 'order-4', pilot_id: 5, pilot_name: '平台飞手·黄师傅', type_label: '平台优先', distance: '7.2km', score: '5.0', price: 1180, arrival_hint: '平台已完成电话确认', tags: ['平台保障', '直营队'] },
            { order_id: 'order-4', pilot_id: 1, pilot_name: '平台飞手·王师傅', type_label: '已回访', distance: '3.2km', score: '4.9', price: 1120, arrival_hint: '已等待你确认作业信息', tags: ['已认证', '当天可开工'], is_won: 1 },
            { order_id: 'order-4', pilot_id: 2, pilot_name: '社会飞手·李师傅', type_label: '备选报价', distance: '5.1km', score: '4.8', price: 1060, arrival_hint: '1小时内可到场', tags: ['个人飞手', '丘陵经验'] },
        ];
        for (const x of rows) {
            await one(`INSERT INTO quotes (order_id, pilot_id, pilot_name, type_label, distance, score, price, arrival_hint, tags, is_won, created_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [x.order_id, x.pilot_id, x.pilot_name, x.type_label, x.distance, x.score, x.price, x.arrival_hint, JSON.stringify(x.tags || []), x.is_won || 0, now()]);
        }
        console.log('[seed] 插入 6 条报价');
    }
    if ((await count('SELECT COUNT(1) as n FROM reports')) === 0) {
        const baseTimeline = [
            { title: '电话回访确认', time: '09:10', desc: '联系业主陈先生，确认35亩芒果病虫害作业需求' },
            { title: '到场签到', time: '10:02', desc: '抵达三亚海棠区示范基地，GPS 定位成功，完成现场签到' },
            { title: '作业准备', time: '10:15', desc: '配药 60L · 电池 2 组 · 航线规划完成 · 风力 2 级符合作业条件' },
            { title: '飞行作业', time: '10:32 ~ 11:48', desc: '飞行时长 76 分钟 · 4 架次 · 平均高度 2.2m · 覆盖率 98.6%' },
            { title: '作业留痕与验收', time: '12:02', desc: '现场拍摄作业前后对比照片 12 张，业主确认签字通过' },
        ];
        const traceGrid = { flightDuration: '76 分钟', distance: '12.8 km', sorties: '4 架次', altitude: '平均 2.2 m', dosagePerMu: '1.8 L/亩', coverage: '98.6%' };
        const attachments = [
            { title: '作业前全景', url: '/assets/banners/banner-3.jpg', type: 'before' },
            { title: '作业后对比', url: '/assets/banners/banner-4.jpg', type: 'after' },
            { title: '飞行航迹视频', url: '', type: 'video' },
            { title: '航迹热力图', url: '/assets/banners/banner-2.jpg', type: 'map' },
        ];
        const rows = [
            { order_id: 'task-1', pilot_id: 1, location: '海棠湾芒果种植示范基地', acreage: 35, weather: '晴 28℃ 风力2级', rating: '4.9', tags: ['平台保障', '病害防治', '满意结单'], conclusion: '本次飞防作业飞行 4 架次 76 分钟，覆盖 35 亩芒果示范基地，雾化喷洒覆盖率 98.6%，作业区域无遗漏。现场业主验收确认，平台认定本次作业质量合格。' },
            { order_id: 'task-3', pilot_id: 5, location: '南田农场光伏巡检任务', acreage: 22, weather: '多云 26℃', rating: '4.8', tags: ['巡检', '合格'], conclusion: '光伏板区巡检完成，未发现异常板件。' },
            { order_id: 'h-1', pilot_id: 1, location: '历史单·藤桥镇水稻飞防', acreage: 66, weather: '晴', rating: '5.0', tags: ['历史完成单'], conclusion: '66 亩水稻飞防作业一次完成，无漏喷。' },
            { order_id: 'h-2', pilot_id: 2, location: '历史单·海棠区槟榔植保', acreage: 18, weather: '多云', rating: '4.9', tags: ['历史完成单'], conclusion: '槟榔园 18 亩植保作业，业主评价满意。' },
            { order_id: 'h-3', pilot_id: 4, location: '历史单·藤海社区播撒', acreage: 40, weather: '晴', rating: '4.8', tags: ['历史完成单'], conclusion: '40 亩水稻种子播撒均匀。' },
        ];
        for (const x of rows) {
            await one(`INSERT INTO reports (order_id, pilot_id, report_no, location, acreage, weather, rating, tags, timeline, trace_grid, attachments, conclusion, created_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [x.order_id, x.pilot_id, reportNo(), x.location, x.acreage, x.weather, x.rating, JSON.stringify(x.tags), JSON.stringify(baseTimeline), JSON.stringify(traceGrid), JSON.stringify(attachments), x.conclusion, now()]);
        }
        console.log('[seed] 插入 5 份作业报告');
    }
    if ((await count('SELECT COUNT(1) as n FROM banners')) === 0) {
        const rows = [
            { title: '无人机作业，一键撮合', subtitle: '飞防、巡检、播撒、高空作业，快速匹配专业飞手', image_url: '/assets/banners/banner-1.jpg', tone: 'dark', target_type: 'demand', target_id: 'task-1', sort: 40 },
            { title: '发一单，飞手来接单', subtitle: '发布作业需求，附近专业飞手快速响应', image_url: '/assets/banners/banner-2.jpg', tone: 'dark', target_type: 'demand', target_id: 'order-4', sort: 30 },
            { title: '植保作业小贴士', subtitle: '作业前确认面积、作物和天气，效率更高', image_url: '/assets/banners/banner-3.jpg', tone: 'light', target_type: 'demand', target_id: 'order-3', sort: 20 },
            { title: '农田飞防，快速找飞手', subtitle: '面积、作物、作业时间，简单发布即可匹配', image_url: '/assets/banners/banner-4.jpg', tone: 'light', target_type: 'demand', target_id: 'task-1', sort: 10 },
        ];
        for (const x of rows) {
            await one(`INSERT INTO banners (title, subtitle, image_url, tone, target_type, target_id, sort, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)`, [x.title, x.subtitle, x.image_url, x.tone, x.target_type, x.target_id, x.sort, now()]);
        }
        console.log('[seed] 插入 4 条轮播');
    }
    if ((await count('SELECT COUNT(1) as n FROM service_categories')) === 0) {
        const rows = [
            { name: '农业飞防', code: 'SV001', category: '植保作业', icon: '🚁', unit: '亩', description: '无人机喷洒农药防治病虫害' },
            { name: '植保巡检', code: 'SV002', category: '巡检服务', icon: '🔍', unit: '次', description: '无人机巡查作物生长状况' },
            { name: '播撒作业', code: 'SV003', category: '播种施肥', icon: '🌱', unit: '亩', description: '无人机播撒种子或肥料' },
            { name: '农业吊运', code: 'SV004', category: '运输服务', icon: '⚖️', unit: '次', description: '无人机吊运农资物资' },
            { name: '测绘服务', code: 'SV005', category: '测绘服务', icon: '🗺️', unit: '亩', description: '无人机航拍测绘' },
            { name: '综合植保', code: 'SV006', category: '植保作业', icon: '🛡️', unit: '亩', description: '综合病虫害防治服务' },
        ];
        for (const x of rows) {
            await one(`INSERT INTO service_categories (name, code, category, icon, unit, description, sort, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)`, [x.name, x.code, x.category, x.icon, x.unit, x.description, rows.indexOf(x) * 10 + 10, now()]);
        }
        console.log('[seed] 插入 6 种服务类型');
    }
    if ((await count('SELECT COUNT(1) as n FROM crop_categories')) === 0) {
        const rows = [
            { name: '水稻', code: 'CRP001', icon: '🌾', season: '夏秋季', region: '南方稻区', description: '水稻飞防作业' },
            { name: '芒果', code: 'CRP002', icon: '🥭', season: '全年', region: '海南、广西', description: '芒果病虫害防治' },
            { name: '玉米', code: 'CRP003', icon: '🌽', season: '夏秋季', region: '东北、华北', description: '玉米飞防作业' },
            { name: '槟榔', code: 'CRP004', icon: '🌴', season: '全年', region: '海南', description: '槟榔病虫害防治' },
            { name: '香蕉', code: 'CRP005', icon: '🍌', season: '全年', region: '海南、广东', description: '香蕉飞防作业' },
            { name: '蔬菜大棚', code: 'CRP006', icon: '🥬', season: '全年', region: '全国', description: '设施蔬菜植保' },
        ];
        for (const x of rows) {
            await one('INSERT INTO crop_categories (name, code, icon, season, region, description, sort, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)', [x.name, x.code, x.icon, x.season, x.region, x.description, rows.indexOf(x) * 10 + 10, now()]);
        }
        console.log('[seed] 插入 6 种作物');
    }
    if ((await count('SELECT COUNT(1) as n FROM platform_operations')) === 0) {
        await one('INSERT INTO platform_operations (pilot_settled_count, created_at, updated_at) VALUES (?, ?, ?)', [22, now(), now()]);
        console.log('[seed] 插入平台运营配置');
    }
}
async function query(sql, params = [], tableHint = '') {
    await ensureSchema();
    const p = await connectPool();
    const [rows] = await p.query(sql, stringifyParams(sql, params));
    const arr = Array.isArray(rows) ? rows : [];
    return arr.map((r) => parseRowCols(tableHint, r));
}
async function queryOne(sql, params = [], tableHint = '') {
    const rows = await query(sql, params, tableHint);
    return rows[0] ?? null;
}
async function exec(sql, params = []) {
    await ensureSchema();
    const p = await connectPool();
    const [result] = (await p.execute(sql, stringifyParams(sql, params)));
    return {
        affectedRows: Number(result?.affectedRows || 0),
        insertId: result?.insertId ?? 0,
        changedRows: Number(result?.changedRows || 0),
        info: String(result?.info || ''),
    };
}
async function tx(fn) {
    await ensureSchema();
    const p = await connectPool();
    const conn = await p.getConnection();
    try {
        await conn.beginTransaction();
        const out = await fn(conn);
        await conn.commit();
        return out;
    }
    catch (e) {
        try {
            await conn.rollback();
        }
        catch { }
        throw e;
    }
    finally {
        conn.release();
    }
}
async function qConn(conn, sql, params = [], tableHint = '') {
    const [rows] = await conn.query(sql, stringifyParams(sql, params));
    return (Array.isArray(rows) ? rows : []).map(r => parseRowCols(tableHint, r));
}
async function eConn(conn, sql, params = []) {
    const [result] = (await conn.query(sql, stringifyParams(sql, params)));
    return {
        affectedRows: Number(result?.affectedRows || 0),
        insertId: result?.insertId ?? 0,
        changedRows: Number(result?.changedRows || 0),
    };
}
function connWrap(conn) {
    return {
        query: (sql, params = [], tableHint = '') => qConn(conn, sql, params, tableHint),
        queryOne: async (sql, params = [], tableHint = '') => (await qConn(conn, sql, params, tableHint))[0] ?? null,
        exec: (sql, params = []) => eConn(conn, sql, params),
    };
}
// -------- Redis helpers --------
let redisFallback = new Map();
let redisFallbackTtl = new Map();
setInterval(() => {
    const now = Date.now();
    for (const [k, t] of Array.from(redisFallbackTtl.entries())) {
        if (t && now > t) {
            redisFallbackTtl.delete(k);
            redisFallback.delete(k);
        }
    }
}, 5000).unref();
function rReady() {
    const r = connectRedis();
    return r.status === 'ready' || r.status === 'connect';
}
const Cache = {
    async get(key) {
        if (rReady()) {
            try {
                const v = await redis.get(key);
                if (v === null || v === undefined)
                    return undefined;
                try {
                    return JSON.parse(v);
                }
                catch {
                    return v;
                }
            }
            catch { /* fall to memory */ }
        }
        return redisFallback.has(key) ? redisFallback.get(key) : undefined;
    },
    async set(key, value, ttlSec = 0) {
        const payload = typeof value === 'string' ? value : JSON.stringify(value);
        if (rReady()) {
            try {
                if (ttlSec > 0)
                    await redis.setex(key, ttlSec, payload);
                else
                    await redis.set(key, payload);
                return;
            }
            catch { /* fall */ }
        }
        redisFallback.set(key, typeof value === 'string' ? (() => { try {
            return JSON.parse(value);
        }
        catch {
            return value;
        } })() : value);
        if (ttlSec > 0)
            redisFallbackTtl.set(key, Date.now() + ttlSec * 1000);
    },
    async del(key) {
        if (rReady()) {
            try {
                await redis.del(key);
            }
            catch { }
        }
        redisFallback.delete(key);
        redisFallbackTtl.delete(key);
    },
    async delPattern(pattern) {
        if (rReady()) {
            try {
                const keys = await redis.keys(pattern);
                if (keys.length)
                    await redis.del(...keys);
            }
            catch { }
        }
        const pre = pattern.replace(/\*$/, '');
        for (const k of Array.from(redisFallback.keys()))
            if (k.startsWith(pre)) {
                redisFallback.delete(k);
                redisFallbackTtl.delete(k);
            }
    },
    async getOrSet(key, fetcher, ttlSec = 60) {
        const c = await Cache.get(key);
        if (c !== undefined)
            return c;
        const v = await fetcher();
        await Cache.set(key, v, ttlSec);
        return v;
    },
    client: connectRedis,
    ping: async () => { if (rReady()) {
        try {
            return await redis.ping() === 'PONG';
        }
        catch {
            return false;
        }
    } return false; },
};
exports.Cache = Cache;
const Ready = ensureSchema();
const db = {
    ensureReady: () => Ready,
    pool: connectPool,
    redis: connectRedis,
    Cache,
    query,
    queryOne,
    exec,
    tx,
    connWrap,
    parseRowCols,
};
exports.db = db;
exports.default = db;
