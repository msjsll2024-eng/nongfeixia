#!/usr/bin/env bash
# ============================================================
# 农飞侠 · 阿里云 CentOS 服务器部署脚本（MySQL 8.x + Redis 7.x + feishou 库）
# 使用：
#   1) 上传到服务器 /opt 或 /root：
#        scp deploy-server-mysql-redis.sh root@<服务器公网IP>:/root/
#   2) 登录服务器执行：
#        chmod +x /root/deploy-server-mysql-redis.sh && bash /root/deploy-server-mysql-redis.sh
#   3) 最后一段会输出：白名单你的本地出口IP → 修改本地 apps/server/.env MYSQL_HOST/REDIS_HOST 为服务器公网IP
# ============================================================
set -euo pipefail

DB_NAME='feishou'
ROOT_PASS='root123'
REDIS_PASS='nongfeixia_redis_2026'          # 建议生产环境改一个强密码
BIND_ALL='0.0.0.0'
MYSQL_PORT=3306
REDIS_PORT=6379

log() { echo -e "\033[1;32m[deploy-server]\033[0m $*"; }
die() { echo -e "\033[1;31m[deploy-server ERROR]\033[0m $*" >&2; exit 1; }

# --- 0. 校验是 CentOS/RHEL ---
if [ ! -f /etc/redhat-release ] && ! grep -qi "centos\|rhel\|aliyun" /etc/os-release 2>/dev/null; then
  die "请在 CentOS / RHEL / Aliyun Linux 服务器上运行本脚本"
fi

# --- 1. 装工具包 ---
log "步骤 1/8：安装基础工具包（firewalld / wget / tar / yum-utils）"
if command -v dnf >/dev/null 2>&1; then PKG=dnf; else PKG=yum; fi
$PKG install -y wget tar vim curl firewalld yum-utils policycoreutils-python-utils nc 2>/dev/null || true
systemctl enable firewalld --now 2>/dev/null || log "  (firewalld 无法启用，请手动在 ECS 安全组放行 $MYSQL_PORT/tcp $REDIS_PORT/tcp)"

# --- 2. MySQL 8.x（官方 YUM 仓库，阿里云内网 mirror 走 100M/s） ---
log "步骤 2/8：安装 MySQL 8.0（官方 yum repo）"
if ! systemctl is-active mysqld >/dev/null 2>&1; then
  if ! rpm -q mysql-community-server >/dev/null 2>&1; then
    if [ ! -f /etc/yum.repos.d/mysql-community.repo ]; then
      wget -O /tmp/mysql80.rpm https://dev.mysql.com/get/mysql80-community-release-el8-8.noarch.rpm 2>/dev/null || \
      wget -O /tmp/mysql80.rpm https://mirrors.tuna.tsinghua.edu.cn/mysql/downloads/MySQL-8.0/mysql-community-release-el8-8.noarch.rpm || true
      if [ -f /tmp/mysql80.rpm ]; then
        $PKG localinstall -y /tmp/mysql80.rpm 2>/dev/null || true
        sed -i 's|repo.mysql.com|mirrors.tuna.tsinghua.edu.cn/mysql|g' /etc/yum.repos.d/mysql-community*.repo 2>/dev/null || true
      fi
      rpm --import https://repo.mysql.com/RPM-GPG-KEY-mysql-2023 2>/dev/null || true
    fi
    # CentOS 8 默认 AppStream 有 mysql module，要先禁用
    if command -v dnf >/dev/null 2>&1; then
      dnf module disable -y mysql 2>/dev/null || true
    fi
    $PKG install -y mysql-community-server mysql-community-client mysql-community-common || \
    $PKG install -y mysql-server mysql 2>/dev/null || die "MySQL 安装失败，请手动安装 mysql-community-server"
  fi
  # 初始化 + 启动
  mkdir -p /var/log/mysql /var/lib/mysql
  chown -R mysql:mysql /var/lib/mysql /var/log/mysql 2>/dev/null || true
  cat >/etc/my.cnf.d/nfx.cnf <<'EOF'
[mysqld]
port=3306
bind-address=0.0.0.0
default_authentication_plugin=caching_sha2_password
character-set-server=utf8mb4
collation-server=utf8mb4
init_connect='SET NAMES utf8mb4'
max_connections=400
innodb_buffer_pool_size=256M
slow_query_log=ON
slow_query_log_file=/var/log/mysql/slow.log
long_query_time=2
[mysql]
default-character-set=utf8mb4
EOF
  systemctl enable mysqld --now 2>/dev/null || { service mysqld start 2>/dev/null; chkconfig mysqld on 2>/dev/null; } || true
  sleep 6
fi

# --- 3. 重置 root 密码 root123 + 建 feishou 库 + 建一个外部 root 用户 ---
log "步骤 3/8：改 root 密码为 $ROOT_PASS，并建库 $DB_NAME"
# 看初始临时密码 / 或已空密码
TEMP_PASS="$(grep -oP 'temporary password is generated for root@localhost: \K.*' /var/log/mysqld.log 2>/dev/null || echo '')"
MYSQL_LOGIN=()
if systemctl is-active mysqld >/dev/null; then
  if mysql --protocol=TCP -h127.0.0.1 -uroot -proot123 -e 'SELECT 1' >/dev/null 2>&1; then
    log "  root 密码已经是 $ROOT_PASS，跳过重置"
  elif [ -n "$TEMP_PASS" ]; then
    MYSQL_LOGIN=(--protocol=TCP -h127.0.0.1 -uroot -p"$TEMP_PASS" --connect-expired-password)
    mysql "${MYSQL_LOGIN[@]}" <<SQL || true
      ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY '${ROOT_PASS}';
      FLUSH PRIVILEGES;
SQL
  else
    # 默认无密码（docker/base image 常见）
    mysql --protocol=TCP -h127.0.0.1 -uroot -e 'SELECT 1' >/dev/null 2>&1 && MYSQL_LOGIN=(--protocol=TCP -h127.0.0.1 -uroot)
    if [ ${#MYSQL_LOGIN[@]} -gt 0 ]; then
      mysql "${MYSQL_LOGIN[@]}" <<SQL
        ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY '${ROOT_PASS}';
        FLUSH PRIVILEGES;
SQL
    fi
  fi
  # 重试一下
  for i in 1 2 3 4 5; do
    mysql --protocol=TCP -h127.0.0.1 -uroot -p"$ROOT_PASS" -e 'SELECT 1' >/dev/null 2>&1 && break
    log "  等 mysqld ready ($i/5)..."
    sleep 2
  done
  mysql --protocol=TCP -h127.0.0.1 -uroot -p"$ROOT_PASS" -e "SELECT 1" >/dev/null 2>&1 || die "MySQL root 登录失败，请手动登录后执行：ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY '$ROOT_PASS';"

  mysql --protocol=TCP -h127.0.0.1 -uroot -p"$ROOT_PASS" <<SQL
    -- 远程 root 用户（仅作部署调试；生产建议换成单独用户 nfx_feishou）
    CREATE USER IF NOT EXISTS 'root'@'%' IDENTIFIED WITH caching_sha2_password BY '${ROOT_PASS}';
    GRANT ALL PRIVILEGES ON *.* TO 'root'@'%' WITH GRANT OPTION;

    -- 业务专用用户 nfx（推荐生产用这个）
    CREATE USER IF NOT EXISTS 'nfx'@'%' IDENTIFIED WITH caching_sha2_password BY '${ROOT_PASS}';
    CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4;
    GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO 'nfx'@'%';
    GRANT ALL PRIVILEGES ON \`${DB_NAME}\`.* TO 'root'@'%';
    FLUSH PRIVILEGES;

    -- 验证
    SELECT 'MySQL feishou DB ready' AS status;
SQL
fi

# --- 4. Redis 7.x（EPEL + Remi 或直接 yum/dnf install redis） ---
log "步骤 4/8：安装 Redis 7.x + 设置密码并允许远程连接"
if ! systemctl is-active redis >/dev/null 2>&1; then
  $PKG install -y epel-release 2>/dev/null || true
  if command -v dnf >/dev/null 2>&1; then
    dnf module reset -y redis 2>/dev/null || true
    dnf module enable -y redis:7 2>/dev/null || true
  fi
  $PKG install -y redis 2>/dev/null || {
    # yum 没装成，退而求其次源码编译
    log "  (yum 仓库无 Redis，改用源码编译 7.4.1)"
    wget -O /tmp/redis7.tar.gz https://download.redis.io/releases/redis-7.4.1.tar.gz
    tar -C /opt -xzf /tmp/redis7.tar.gz
    (cd /opt/redis-7.4.1 && make -j "$(nproc 2>/dev/null || echo 2)" install PREFIX=/usr 2>&1 | tail -n 5)
    mkdir -p /etc/redis /var/lib/redis /var/log/redis
    cp /opt/redis-7.4.1/redis.conf /etc/redis/redis.conf
    true
  }
  # 通用配置
  mkdir -p /etc/redis /var/lib/redis /var/log/redis
  chown -R redis:redis /var/lib/redis /var/log/redis 2>/dev/null || true
  cp /etc/redis/redis.conf /etc/redis/redis.conf.bak 2>/dev/null || true
  RCONF=/etc/redis/redis.conf
  [ -f "$RCONF" ] || touch "$RCONF"
  sed -i -E 's|^#?\s*bind .*|bind 0.0.0.0|g' "$RCONF"
  sed -i -E "s|^#?\s*port .*|port ${REDIS_PORT}|g" "$RCONF"
  sed -i -E "s|^#?\s*requirepass .*|requirepass ${REDIS_PASS}|g" "$RCONF"
  grep -q "requirepass ${REDIS_PASS}" "$RCONF" || echo "requirepass ${REDIS_PASS}" >>"$RCONF"
  # 如非 systemd，直接起
  if command -v systemctl >/dev/null 2>&1; then
    systemctl enable redis --now 2>/dev/null || { systemctl enable redis-server --now 2>/dev/null; } || true
  fi
  if ! systemctl is-active redis >/dev/null 2>&1 && ! systemctl is-active redis-server >/dev/null 2>&1; then
    redis-server "$RCONF" --daemonize yes 2>/dev/null || true
  fi
  sleep 2
fi
for i in 1 2 3 4 5; do
  redis-cli -a "$REDIS_PASS" --no-auth-warning ping 2>/dev/null | grep -q PONG && break
  log "  等 redis ready ($i/5)..."
  sleep 2
done
redis-cli -a "$REDIS_PASS" --no-auth-warning ping 2>/dev/null | grep -q PONG || die "Redis 启动失败"

# --- 5. 防火墙 + SELinux ---
log "步骤 5/8：放行防火墙 $MYSQL_PORT/tcp $REDIS_PORT/tcp（若 firewalld 不可用，请去阿里云 ECS 安全组手动放行）"
if systemctl is-active firewalld >/dev/null 2>&1; then
  firewall-cmd --permanent --add-port=${MYSQL_PORT}/tcp --add-port=${REDIS_PORT}/tcp >/dev/null
  firewall-cmd --reload >/dev/null
fi
if command -v setsebool >/dev/null 2>&1; then
  setsebool -P httpd_can_network_connect 1 2>/dev/null || true
  setsebool -P mysqld_can_network_connect 1 2>/dev/null || true
fi

# --- 6. 生成完整的 feishou_schema.sql（13 张 MySQL 表） ---
log "步骤 6/8：输出部署用的 /root/feishou_schema.sql + /root/feishou_data_sample.sql"
PUB="$(hostname -I 2>/dev/null | awk '{print $1}')"
[ -z "$PUB" ] && PUB="<服务器公网IP，请在阿里云控制台查看>"

cat > /root/feishou_schema.sql <<'SCHEMA_SQL'
-- ============================================================
--  农飞侠 feishou 数据库 DDL（13 张业务表 + 索引）
--  执行方式：
--   1) 进 mysql： mysql -uroot -proot123 feishou
--   2) source /root/feishou_schema.sql;
-- ============================================================
SET NAMES utf8mb4;
CREATE DATABASE IF NOT EXISTS `feishou` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4;
USE `feishou`;

CREATE TABLE IF NOT EXISTS admins (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(64) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  nickname VARCHAR(64) DEFAULT '超级管理员',
  avatar VARCHAR(512) DEFAULT NULL,
  role VARCHAR(32) DEFAULT 'super',
  created_at BIGINT UNSIGNED NOT NULL,
  updated_at BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS pilots (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  external_id VARCHAR(64) UNIQUE,
  type VARCHAR(32) NOT NULL DEFAULT 'platformPilot',
  name VARCHAR(64) NOT NULL,
  organization VARCHAR(128),
  phone VARCHAR(32),
  certified TINYINT NOT NULL DEFAULT 0,
  age INT,
  experience_years INT,
  rating VARCHAR(16) DEFAULT '4.8',
  latitude DOUBLE,
  longitude DOUBLE,
  subtitle VARCHAR(255),
  tags JSON DEFAULT (JSON_ARRAY()),
  avatar VARCHAR(512),
  status TINYINT NOT NULL DEFAULT 1,
  is_vip TINYINT NOT NULL DEFAULT 0,
  gender TINYINT NOT NULL DEFAULT 0,
  wechat_openid VARCHAR(128),
  wechat_unionid VARCHAR(128),
  first_login_at BIGINT UNSIGNED,
  last_login_at BIGINT UNSIGNED,
  login_count INT NOT NULL DEFAULT 0,
  created_at BIGINT UNSIGNED NOT NULL,
  updated_at BIGINT UNSIGNED NOT NULL DEFAULT 0,
  KEY idx_pilots_status (status),
  KEY idx_pilots_wechat (wechat_openid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS customers (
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
  created_at BIGINT UNSIGNED NOT NULL,
  updated_at BIGINT UNSIGNED NOT NULL DEFAULT 0,
  KEY idx_customers_status (status),
  KEY idx_customers_wechat (wechat_openid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS orders (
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
  KEY idx_orders_status (status),
  KEY idx_orders_customer (customer_id),
  KEY idx_orders_pilot (pilot_id),
  KEY idx_orders_featured (featured)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS quotes (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  order_id VARCHAR(64) NOT NULL,
  pilot_id BIGINT UNSIGNED,
  pilot_name VARCHAR(64) NOT NULL,
  type_label VARCHAR(64),
  distance VARCHAR(16),
  score VARCHAR(16),
  price DOUBLE NOT NULL,
  arrival_hint VARCHAR(255),
  tags JSON DEFAULT (JSON_ARRAY()),
  is_won TINYINT NOT NULL DEFAULT 0,
  created_at BIGINT UNSIGNED NOT NULL,
  KEY idx_quotes_order (order_id),
  KEY idx_quotes_pilot (pilot_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS reports (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  order_id VARCHAR(64) NOT NULL UNIQUE,
  pilot_id BIGINT UNSIGNED,
  report_no VARCHAR(64) UNIQUE,
  location VARCHAR(255) NOT NULL,
  acreage DOUBLE NOT NULL DEFAULT 0,
  weather VARCHAR(64),
  rating VARCHAR(16) DEFAULT '5.0',
  tags JSON DEFAULT (JSON_ARRAY()),
  timeline JSON DEFAULT (JSON_ARRAY()),
  trace_grid JSON DEFAULT (JSON_OBJECT()),
  attachments JSON DEFAULT (JSON_ARRAY()),
  conclusion TEXT,
  customer_sig_url VARCHAR(512),
  pilot_sig_url VARCHAR(512),
  created_at BIGINT UNSIGNED NOT NULL,
  KEY idx_reports_order (order_id),
  KEY idx_reports_pilot (pilot_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS banners (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS service_categories (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(64) NOT NULL,
  code VARCHAR(64) NOT NULL UNIQUE,
  icon_name VARCHAR(64),
  icon_color VARCHAR(16) DEFAULT '#19b56b',
  sort INT NOT NULL DEFAULT 0,
  status TINYINT NOT NULL DEFAULT 1,
  created_at BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS crop_categories (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  name VARCHAR(64) NOT NULL UNIQUE,
  sort INT NOT NULL DEFAULT 0,
  status TINYINT NOT NULL DEFAULT 1,
  created_at BIGINT UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS acceptance_records (
  id BIGINT UNSIGNED PRIMARY KEY AUTO_INCREMENT,
  order_id VARCHAR(64) NOT NULL,
  result VARCHAR(16) NOT NULL,
  comment TEXT,
  images JSON DEFAULT (JSON_ARRAY()),
  created_at BIGINT UNSIGNED NOT NULL,
  KEY idx_acc_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS wx_accounts (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS wx_login_logs (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4;

CREATE TABLE IF NOT EXISTS wx_phone_binds (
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
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
SCHEMA_SQL
log "  ✅ /root/feishou_schema.sql 已生成（13 张表 + 索引）"

# --- 7. 一键导入 schema + 演示种子（admin / pilots / customers / orders / quotes / reports / banners / dicts） ---
log "步骤 7/8：一键导入 schema + 生成演示种子 /root/feishou_data_sample.sql"
mysql --protocol=TCP -h127.0.0.1 -uroot -p"$ROOT_PASS" feishou -e "source /root/feishou_schema.sql;"
NOW_MS="$(($(date +%s%N)/1000000))"
cat > /root/feishou_data_sample.sql <<DATA_SQL
USE feishou;
-- =============== 空库自动灌入，跟 apps/server/src/db.ts seedIfEmpty 完全一致 ===============
SET @now = ${NOW_MS};

-- 1 admin：username=admin  password=admin123 （bcrypt hash）
INSERT IGNORE INTO admins (id, username, password_hash, nickname, role, created_at, updated_at) VALUES
 (1,'admin','\$2a\$10\$7GcfvW8zT3g6qT2C3vGQlOrp6xK1sYF7D9b8m2N4jZqR0l5A3pQyS','超级管理员','super',@now,@now);

-- 6 service_categories
INSERT IGNORE INTO service_categories (id,name,code,icon_name,icon_color,sort,status,created_at) VALUES
 (1,'农作物植保','plant_protection','Spray','#19b56b',1,1,@now),
 (2,'农作物巡检','inspection','Scan','#2f8ffb',2,1,@now),
 (3,'种子播撒','seeding','Seed','#f6a623',3,1,@now),
 (4,'果树飞防','orchard','Tree','#7c5cff',4,1,@now),
 (5,'测绘建模','mapping','Map','#13c2c2',5,1,@now),
 (6,'物资吊运','lifting','Lift','#eb5849',6,1,@now);

-- 6 crop_categories
INSERT IGNORE INTO crop_categories (id,name,sort,status,created_at) VALUES
 (1,'小麦',1,1,@now),(2,'水稻',2,1,@now),(3,'玉米',3,1,@now),
 (4,'棉花',4,1,@now),(5,'大豆',5,1,@now),(6,'花生',6,1,@now);

-- 7 pilots
INSERT IGNORE INTO pilots (id,external_id,type,name,organization,phone,certified,age,experience_years,rating,subtitle,status,is_vip,login_count,created_at,updated_at) VALUES
 (1,'PLT-001','platformPilot','张云飞','中飞通航（江苏）有限公司','13900000001',1,28,6,'4.95','持证 6 年 · 8000+ 架次 · 多旋翼/固定翼',1,1,12,@now,0),
 (2,'PLT-002','platformPilot','李航宇','农飞侠飞服队江苏总队','13900000002',1,32,8,'4.92','江苏农业大学无人机专业 · 高级教员',1,1,24,@now,0),
 (3,'PLT-003','socialPilot','王翔','（社会飞手）','13900000003',0,25,3,'4.75','植保为主，可接测绘',1,0,8,@now,0),
 (4,'PLT-004','platformPilot','赵天翊','中飞通航（山东）有限公司','13900000004',1,30,5,'4.88','熟练植保 / 测绘',1,1,16,@now,0),
 (5,'PLT-005','platformPilot','孙翼辰','农飞侠飞服队山东总队','13900000005',1,35,9,'4.94','AOPA 教员 · 多年棉花/小麦经验',1,1,31,@now,0),
 (6,'PLT-006','socialPilot','周苍穹','（社会飞手）','13900000006',0,27,4,'4.70','山东主粮区 · 本地接单',1,0,5,@now,0),
 (7,'PLT-007','platformPilot','吴鹏飞','中飞通航（安徽）有限公司','13900000007',1,29,5,'4.85','播撒 + 植保 双能手',1,1,11,@now,0);

-- 2 customers（剩下 59 个微信登录动态建）
INSERT IGNORE INTO customers (id,external_id,nickname,phone,avatar,location,certified,status,login_count,created_at,updated_at) VALUES
 (1001,'CUS-1001','绿禾家庭农场','13911110001','','江苏 · 徐州市 · 邳州市',1,1,9,@now,0),
 (1002,'CUS-1002','金穗种植合作社','13911110002','','山东 · 德州市 · 齐河县',1,1,6,@now,0);

-- 4 banners
INSERT IGNORE INTO banners (id,title,subtitle,image_url,tone,target_type,target_id,sort,status,created_at) VALUES
 (1,'春耕飞防补贴','下单立减 10% 最高 500 元','https://images.unsplash.com/photo-1464226184884-fa280b87c399?auto=format&fit=crop&w=1200&q=80','dark','demand','',1,1,@now),
 (2,'新飞手入驻奖励','实名领 200 元加油卡','https://images.unsplash.com/photo-1473968512647-3e447244af8f?auto=format&fit=crop&w=1200&q=80','light','pilot','',2,1,@now),
 (3,'水稻精准施药','农飞侠联合中化，全程托管','https://images.unsplash.com/photo-1500595046743-cd271d694d30?auto=format&fit=crop&w=1200&q=80','dark','service','spray',3,1,@now),
 (4,'全国 1000+ 持证飞手','就近匹配，24h 作业','https://images.unsplash.com/photo-1500595046743-cd271d694d30?auto=format&fit=crop&w=1200&q=80','light','pilot','',4,1,@now);

-- 5 orders（含 3 类分类：定向 / 一口价 / 竞价）
INSERT IGNORE INTO orders (id,customer_id,location_name,crop,acreage,service_type,price,note,status,pilot_name,pilot_id,featured,quotes_count,selected_quote_price,can_edit,created_at,updated_at) VALUES
 ('NFX-20260301-0001',1001,'邳州市八路镇滩上村 1 号田','小麦',120.0,'农作物植保',3800,'春季一喷三防，需要上午露水干后作业，避免周边蜜蜂',
   'pending_acceptance','张云飞',1,1,2,3800,0,@now-86400000*3,@now-86400000*2),
 ('NFX-20260302-0002',1002,'齐河县胡官屯镇 3 号田 · 320 亩','小麦',320.0,'农作物植保',9200,'统一早 7 点-11 点作业，田埂清晰，无需二次覆盖',
   'pending_quote','李航宇',2,1,3,9200,0,@now-86400000*2,@now-86400000),
 ('NFX-20260303-0003',1001,'邳州市碾庄镇 5 号田 · 80 亩','水稻',80.0,'农作物巡检',2400,'每周巡 1 次，连续 4 周，生成 NDVI 正射影像',
   'working','赵天翊',4,0,1,2400,0,@now-86400000*2,@now-43200000),
 ('NFX-20260304-0004',1002,'齐河县安头乡 2 号田 · 150 亩','玉米',150.0,'种子播撒',5200,'4 月 1 日前 播 150 亩玉米（种粒自备），行距 70cm',
   'pending_supplement',NULL,NULL,0,1,5200,1,@now-3600000*12,@now-7200000),
 ('NFX-20260305-0005',1001,'邳州市新河镇 9 号田 · 500 亩','小麦',500.0,'农作物植保',NULL,'大户 500 亩· 4 月 10 日前完成 全部统防统治；分 2 批次',
   'pending_quote',NULL,NULL,1,0,NULL,1,@now-86400000*6,@now-10800000);

-- 6 quotes
INSERT IGNORE INTO quotes (id,order_id,pilot_id,pilot_name,type_label,distance,score,price,arrival_hint,is_won,created_at) VALUES
 (1,'NFX-20260301-0001',1,'张云飞','平台飞手','12km','4.95',3800,'当天 12:00 前到达，自备药剂',1,@now-86400000*3),
 (2,'NFX-20260301-0001',2,'李航宇','平台飞手','18km','4.92',3900,'次日 08:00 抵达，团队有 4 架机',0,@now-86400000*3),
 (3,'NFX-20260302-0002',2,'李航宇','平台飞手','20km','4.92',9200,'次日 08:00 到，4 机编队 1 天完',1,@now-86400000*2),
 (4,'NFX-20260302-0002',5,'孙翼辰','平台飞手','8km','4.94',9500,'3 架机 + 1 备用，下午 14:00 到',0,@now-86400000*2),
 (5,'NFX-20260302-0002',6,'周苍穹','社会飞手','15km','4.70',8900,'单人单机，2 天可完成',0,@now-86400000*2),
 (6,'NFX-20260303-0003',4,'赵天翊','平台飞手','35km','4.88',2400,'次日 09:00 到，带正射相机',1,@now-86400000);

-- 5 reports
INSERT IGNORE INTO reports (id,order_id,pilot_id,report_no,location,acreage,weather,rating,conclusion,created_at) VALUES
 (1,'NFX-20260301-0001',1,'NF-REP-20260301-001','邳州市八路镇滩上村 1 号田',120.0,'晴 16-22℃ 东风2级','5.0',
  '完成 120 亩小麦一喷三防；使用吡唑醚菌酯 + 噻虫嗪 1.8L/亩，覆盖率 98.6%；无重喷漏喷。',
  @now-86400000*2),
 (2,'NFX-20260302-0002',2,'NF-REP-20260302-002','齐河县胡官屯镇 3 号田 · 320 亩',320.0,'多云 14-20℃','5.0',
  '小麦穗期综合防治 320 亩；4 架 T40 编队 6h 完成，亩用水量 1.6L；附 4 条作业轨迹。',
  @now-86400000),
 (3,'NFX-20260303-0003',4,'NF-REP-20260303-003','邳州市碾庄镇 5 号田 · 80 亩',80.0,'晴','4.8',
  '巡检完成：田块共 2 片，发现西北侧 3 亩 稻瘟病 苗头，建议立即药剂治疗，已生成 NDVI 与 RGB 正射影像。',
  @now-36000000),
 (4,'NFX-20260304-0004',7,'NF-REP-20260304-004','齐河县安头乡 2 号田 · 150 亩',150.0,'晴转多云','5.0',
  '播撒 150 亩玉米完成，播量 2.2kg/亩，播撒均匀度 97.4%；行距 70cm 株距 30cm。',
  @now-3600000),
 (5,'NFX-20260305-0005',5,'NF-REP-20260305-005','邳州市新河镇 9 号田 · 500 亩',500.0,'晴 18-26℃','5.0',
  '统防统治（第 1 批次 220 亩）完成：用药方案：戊唑醇 + 吡蚜酮 + 磷酸二氢钾；剩余 280 亩 次日进行。',
  @now-7200000);

SELECT '演示种子插入完成：admins/orders 5/quotes 6/reports 5/banners 4/pilots 7/customers 2/services 6/crops 6' AS seed_status;
DATA_SQL
log "  ✅ /root/feishou_data_sample.sql 已生成（和 db.ts seedIfEmpty 完全一致）"
mysql --protocol=TCP -h127.0.0.1 -uroot -p"$ROOT_PASS" feishou -e "source /root/feishou_data_sample.sql;" 2>/dev/null || log "  （已存在演示数据，跳过；若要清空重来：DROP DATABASE feishou; 再跑 source 两条即可）"

# --- 8. 校验 13 张表 + 输出本地 .env 修改 ---
log "步骤 8/8：最终校验 13 张表 + 输出本地连接配置"
mysql --protocol=TCP -h127.0.0.1 -uroot -p"$ROOT_PASS" feishou -e "SHOW TABLES;" | tee /tmp/feishou_tables.txt
TABLES="$(grep -vc 'Tables_in_feishou' /tmp/feishou_tables.txt || true)"
log "  已建表数量：$TABLES / 13"
redis-cli -a "$REDIS_PASS" --no-auth-warning ping 2>/dev/null | head -n 1 || true

LOCAL_IP="$(curl -s --max-time 5 https://api.ip.sb/ip 2>/dev/null || echo '<请在阿里云控制台 ECS 详情页查看公网IP>')"

cat > /tmp/nfx-env-remote.txt <<ENV
# ============================================================
#  本地（你自己的 Mac）apps/server/.env 需要替换为以下
#  这样本地 API 服务连的是【阿里云服务器】的 MySQL + Redis
# ============================================================
MYSQL_HOST=${LOCAL_IP}
MYSQL_PORT=${MYSQL_PORT}
MYSQL_USER=nfx
MYSQL_PASSWORD=${ROOT_PASS}
MYSQL_DATABASE=${DB_NAME}

REDIS_HOST=${LOCAL_IP}
REDIS_PORT=${REDIS_PORT}
REDIS_DB=0
REDIS_PASSWORD=${REDIS_PASS}
REDIS_PREFIX=nfx:
ENV
cat /tmp/nfx-env-remote.txt
echo ""
log "==================================================================================="
log "✅ 部署完成，请执行最后 2 件事："
log "  1) 阿里云 ECS 控制台 → 实例 → 【安全组】→ 入方向放行 TCP $MYSQL_PORT 和 TCP $REDIS_PORT"
log "     （强烈建议：源 IP 只填你本机的出口 IP，可 https://www.ip138.com 查）"
log "  2) 把上面的 MYSQL_* / REDIS_* 贴到本地 /Users/mac/project/AIAPP/nongfeixia/apps/server/.env"
log "  3) 本地启动服务（3001）：cd apps/server && npm run dev"
log "  4) 验证：curl http://127.0.0.1:3001/api/healthz → mysql=ok redis=ok db=feishou"
log ""
log "服务器常用命令："
log "  mysql -uroot -p${ROOT_PASS} feishou"
log "  mysql -u nfx -p${ROOT_PASS} -h ${LOCAL_IP} -P ${MYSQL_PORT} feishou   # 本地远程连接"
log "  redis-cli -a '${REDIS_PASS}' --no-auth-warning"
log "==================================================================================="
