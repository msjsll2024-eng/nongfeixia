-- 叫个飞手 数据库初始化脚本 (SQLite 3.x，可转换为 MySQL/Postgres)
-- 生成时间: 2026-10-10T06:10:15.380Z
-- 版本: 1.0.0
-- 说明: 此文件包含完整 12 表 DDL + 种子数据。部署到云服务器时先导入 schema.sql 再导入 data.sql。
PRAGMA journal_mode = WAL;
PRAGMA foreign_keys = ON;
BEGIN TRANSACTION;

CREATE TABLE admins (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  username TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  nickname TEXT DEFAULT '超级管理员',
  avatar TEXT,
  role TEXT DEFAULT 'super',
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
CREATE TABLE sqlite_sequence(name,seq);
CREATE TABLE pilots (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  external_id TEXT UNIQUE,
  type TEXT NOT NULL DEFAULT 'platformPilot',
  name TEXT NOT NULL,
  organization TEXT,
  phone TEXT,
  certified INTEGER NOT NULL DEFAULT 0,
  age INTEGER,
  experience_years INTEGER,
  rating TEXT DEFAULT '4.8',
  latitude REAL,
  longitude REAL,
  subtitle TEXT,
  tags TEXT DEFAULT '[]',
  avatar TEXT,
  status INTEGER NOT NULL DEFAULT 1,
  is_vip INTEGER NOT NULL DEFAULT 0,
  gender INTEGER NOT NULL DEFAULT 0,
  wechat_openid TEXT,
  wechat_unionid TEXT,
  first_login_at INTEGER,
  last_login_at INTEGER,
  login_count INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE customers (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  external_id TEXT UNIQUE,
  nickname TEXT NOT NULL,
  phone TEXT,
  avatar TEXT,
  location TEXT,
  certified INTEGER NOT NULL DEFAULT 0,
  status INTEGER NOT NULL DEFAULT 1,
  gender INTEGER NOT NULL DEFAULT 0,
  wechat_openid TEXT,
  wechat_unionid TEXT,
  first_login_at INTEGER,
  last_login_at INTEGER,
  login_count INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL DEFAULT 0
);
CREATE TABLE orders (
  id TEXT PRIMARY KEY,
  customer_id INTEGER,
  location_id TEXT,
  location_name TEXT NOT NULL,
  crop TEXT NOT NULL,
  acreage REAL NOT NULL DEFAULT 0,
  service_type TEXT NOT NULL,
  price REAL,
  note TEXT,
  status TEXT NOT NULL DEFAULT 'pending_quote',
  pilot_name TEXT,
  pilot_id INTEGER,
  selected_quote_price REAL,
  quotes_count INTEGER NOT NULL DEFAULT 0,
  can_edit INTEGER NOT NULL DEFAULT 1,
  featured INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
CREATE TABLE quotes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id TEXT NOT NULL,
  pilot_id INTEGER,
  pilot_name TEXT NOT NULL,
  type_label TEXT,
  distance TEXT,
  score TEXT,
  price REAL NOT NULL,
  arrival_hint TEXT,
  tags TEXT DEFAULT '[]',
  is_won INTEGER NOT NULL DEFAULT 0,
  created_at INTEGER NOT NULL
);
CREATE TABLE reports (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id TEXT UNIQUE NOT NULL,
  pilot_id INTEGER,
  report_no TEXT UNIQUE,
  location TEXT NOT NULL,
  acreage REAL NOT NULL DEFAULT 0,
  weather TEXT,
  rating TEXT DEFAULT '5.0',
  tags TEXT DEFAULT '[]',
  timeline TEXT DEFAULT '[]',
  trace_grid TEXT DEFAULT '{}',
  attachments TEXT DEFAULT '[]',
  conclusion TEXT,
  customer_sig_url TEXT,
  pilot_sig_url TEXT,
  created_at INTEGER NOT NULL
);
CREATE TABLE banners (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  subtitle TEXT,
  image_url TEXT NOT NULL,
  tone TEXT DEFAULT 'dark',
  target_type TEXT DEFAULT 'demand',
  target_id TEXT,
  sort INTEGER NOT NULL DEFAULT 0,
  status INTEGER NOT NULL DEFAULT 1,
  created_at INTEGER NOT NULL
);
CREATE TABLE service_categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL,
  code TEXT NOT NULL UNIQUE,
  icon_name TEXT,
  icon_color TEXT DEFAULT '#19b56b',
  sort INTEGER NOT NULL DEFAULT 0,
  status INTEGER NOT NULL DEFAULT 1,
  created_at INTEGER NOT NULL
);
CREATE TABLE crop_categories (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE,
  sort INTEGER NOT NULL DEFAULT 0,
  status INTEGER NOT NULL DEFAULT 1,
  created_at INTEGER NOT NULL
);
CREATE TABLE acceptance_records (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  order_id TEXT NOT NULL,
  result TEXT NOT NULL,
  comment TEXT,
  images TEXT DEFAULT '[]',
  created_at INTEGER NOT NULL
);
CREATE TABLE wx_accounts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  app_id TEXT NOT NULL,
  openid TEXT NOT NULL,
  unionid TEXT,
  session_key TEXT,
  role TEXT NOT NULL,
  user_type TEXT NOT NULL,
  user_id INTEGER,
  nick_name TEXT,
  avatar_url TEXT,
  login_count INTEGER NOT NULL DEFAULT 0,
  last_login_at INTEGER,
  last_login_ip TEXT,
  first_login_at INTEGER,
  created_at INTEGER NOT NULL,
  UNIQUE(app_id, openid)
);
CREATE TABLE wx_login_logs (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  wx_account_id INTEGER,
  app_id TEXT NOT NULL,
  openid TEXT NOT NULL,
  role TEXT NOT NULL,
  login_ip TEXT,
  login_ua TEXT,
  login_result TEXT NOT NULL,
  fail_reason TEXT,
  created_at INTEGER NOT NULL
);
CREATE TABLE wx_phone_binds (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            wx_account_id INTEGER DEFAULT NULL,
            app_id TEXT NOT NULL,
            openid TEXT NOT NULL,
            user_type TEXT NOT NULL,
            user_id INTEGER NOT NULL,
            pure_phone TEXT NOT NULL DEFAULT '',
            phone_number TEXT NOT NULL DEFAULT '',
            country_code TEXT NOT NULL DEFAULT '',
            watermark_appid TEXT NOT NULL DEFAULT '',
            success INTEGER NOT NULL DEFAULT 0,
            fail_reason TEXT DEFAULT NULL,
            created_at INTEGER NOT NULL
          );
COMMIT;
