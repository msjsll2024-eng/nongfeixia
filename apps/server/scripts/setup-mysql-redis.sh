#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="/tmp/nfx-mysql-redis"
MYSQL_VER="8.0.40"
REDIS_VER="7.4.1"
MYSQL_TAR="mysql-${MYSQL_VER}-macos15-x86_64.tar.gz"
MYSQL_DIR="mysql-${MYSQL_VER}-macos15-x86_64"
REDIS_TAR="redis-${REDIS_VER}.tar.gz"
REDIS_DIR="redis-${REDIS_VER}"
MYSQL_DATA="${ROOT}/data/mysql"
MYSQL_PORT=3306
REDIS_PORT=6379
ROOT_PASS='root123'
DB_NAME='feishou'
MYSQLD_LOG="${ROOT}/data/mysqld.log"
REDIS_LOG="${ROOT}/data/redis.log"
MYSQL_PID="${ROOT}/data/mysqld.pid"
REDIS_PID="${ROOT}/data/redis.pid"
MYSQL_BASE="${ROOT}/.runtime/${MYSQL_DIR}"
REDIS_BASE="${ROOT}/.runtime/${REDIS_DIR}"
mkdir -p "$TMP" "${ROOT}/data" "${ROOT}/.runtime" "${ROOT}/uploads/banners" "${ROOT}/uploads/avatars" "${ROOT}/uploads/reports" "${ROOT}/uploads/general"

log()  { echo "[mysql-redis-setup] $*"; }
die()  { echo "ERROR: $*" >&2; exit 1; }

stop() {
  if [ -f "$MYSQL_PID" ] && kill -0 "$(cat "$MYSQL_PID")" 2>/dev/null; then
    log "停止 mysqld PID=$(cat "$MYSQL_PID")"
    kill "$(cat "$MYSQL_PID")" 2>/dev/null || true; sleep 2
  fi
  if [ -f "$REDIS_PID" ] && kill -0 "$(cat "$REDIS_PID")" 2>/dev/null; then
    log "停止 redis-server PID=$(cat "$REDIS_PID")"
    kill "$(cat "$REDIS_PID")" 2>/dev/null || true; sleep 1
  fi
  rm -f "$MYSQL_PID" "$REDIS_PID"
}
trap stop EXIT

download() {
  local url="$1" file="$2"
  if [ ! -f "$file" ]; then
    log "下载 $url"
    curl -L --fail -o "$file" "$url" || die "下载失败：$url"
  fi
}

# ============ MySQL ============
if [ ! -d "$MYSQL_BASE" ]; then
  download \
    "https://cdn.mysql.com/Downloads/MySQL-8.0/${MYSQL_TAR}" \
    "${TMP}/${MYSQL_TAR}"
  log "解压 MySQL 到 ${ROOT}/.runtime"
  tar -C "${ROOT}/.runtime" -xzf "${TMP}/${MYSQL_TAR}"
  [ -d "$MYSQL_BASE" ] || die "解压目录不存在 $MYSQL_BASE"
  log "初始化 MySQL 数据目录 $MYSQL_DATA"
  mkdir -p "$MYSQL_DATA"
  "$MYSQL_BASE/bin/mysqld" \
    --initialize-insecure \
    --basedir="$MYSQL_BASE" \
    --datadir="$MYSQL_DATA" \
    --default-authentication-plugin=caching_sha2_password \
    --lc-messages-dir="$MYSQL_BASE/share" \
    2>&1 | tee -a "$MYSQLD_LOG" || true
fi

# 检查端口
if ! lsof -ti:$MYSQL_PORT >/dev/null 2>&1; then
  log "启动 mysqld 端口 $MYSQL_PORT"
  nohup "$MYSQL_BASE/bin/mysqld" \
    --basedir="$MYSQL_BASE" \
    --datadir="$MYSQL_DATA" \
    --lc-messages-dir="$MYSQL_BASE/share" \
    --port=$MYSQL_PORT \
    --bind-address=127.0.0.1 \
    --mysqlx=OFF \
    --socket="${ROOT}/data/mysql.sock" \
    --default-authentication-plugin=caching_sha2_password \
    --pid-file="$MYSQL_PID" \
    > "$MYSQLD_LOG" 2>&1 &
  sleep 5
fi

MYSQL="$MYSQL_BASE/bin/mysql"
for i in 1 2 3 4 5 6; do
  if lsof -ti:$MYSQL_PORT >/dev/null 2>&1 && "$MYSQL" --protocol=TCP --host=127.0.0.1 --port=$MYSQL_PORT -uroot -e 'SELECT 1' >/dev/null 2>&1; then break; fi
  log "等 mysqld 就绪 ($i/6)..."
  sleep 2
done
if ! "$MYSQL" --protocol=TCP --host=127.0.0.1 --port=$MYSQL_PORT -uroot -e 'SELECT 1' >/dev/null 2>&1; then
  echo "---- mysqld 日志 ----"; cat "$MYSQLD_LOG" || true
  die "mysqld 无法连接"
fi

log "修改 root 密码为 $ROOT_PASS 并创建/重建数据库 $DB_NAME"
"$MYSQL" --protocol=TCP --host=127.0.0.1 --port=$MYSQL_PORT -uroot <<SQL
  ALTER USER 'root'@'localhost' IDENTIFIED WITH caching_sha2_password BY '${ROOT_PASS}';
  CREATE USER IF NOT EXISTS 'root'@'127.0.0.1' IDENTIFIED WITH caching_sha2_password BY '${ROOT_PASS}';
  GRANT ALL PRIVILEGES ON *.* TO 'root'@'localhost' WITH GRANT OPTION;
  GRANT ALL PRIVILEGES ON *.* TO 'root'@'127.0.0.1' WITH GRANT OPTION;
  CREATE DATABASE IF NOT EXISTS \`${DB_NAME}\` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4;
  FLUSH PRIVILEGES;
  SELECT 'root 密码已设置, DB ${DB_NAME} OK' AS status;
SQL

# ============ Redis ============
if [ ! -d "$REDIS_BASE/src" ]; then
  download \
    "https://download.redis.io/releases/${REDIS_TAR}" \
    "${TMP}/${REDIS_TAR}"
  log "解压 Redis"
  tar -C "${ROOT}/.runtime" -xzf "${TMP}/${REDIS_TAR}"
  log "编译 Redis（macOS 一般一次通过）"
  (cd "$REDIS_BASE" && make -j "$(sysctl -n hw.ncpu 2>/dev/null || echo 4)" MALLOC=libc 2>&1 | tail -15) || die "Redis 编译失败"
fi

if ! lsof -ti:$REDIS_PORT >/dev/null 2>&1; then
  log "启动 redis-server 端口 $REDIS_PORT"
  nohup "$REDIS_BASE/src/redis-server" \
    --bind 127.0.0.1 \
    --port $REDIS_PORT \
    --daemonize no \
    --save 900 1 --save 300 10 --save 60 10000 \
    --appendonly no \
    --pidfile "$REDIS_PID" \
    > "$REDIS_LOG" 2>&1 &
  sleep 2
fi
for i in 1 2 3 4 5; do
  if "$REDIS_BASE/src/redis-cli" -h 127.0.0.1 -p $REDIS_PORT ping | grep -q PONG; then break; fi
  log "等 redis 就绪 ($i/5)..."
  sleep 1
done
"$REDIS_BASE/src/redis-cli" -h 127.0.0.1 -p $REDIS_PORT ping || die "redis PING 失败"

trap - EXIT
echo ""
echo "✅ MySQL + Redis 已启动"
echo "   MySQL: 127.0.0.1:$MYSQL_PORT  user=root  pass=$ROOT_PASS  db=$DB_NAME  sock=${ROOT}/data/mysql.sock"
echo "   Redis: 127.0.0.1:$REDIS_PORT"
echo "   二进制路径:"
echo "     mysql: $MYSQL"
echo "     redis-cli: $REDIS_BASE/src/redis-cli"
echo "   日志:"
echo "     $MYSQLD_LOG"
echo "     $REDIS_LOG"
echo "   常用命令:"
echo "     $MYSQL --protocol=TCP -h127.0.0.1 -P$MYSQL_PORT -uroot -p${ROOT_PASS} $DB_NAME"
echo "     $REDIS_BASE/src/redis-cli -h127.0.0.1 -p$REDIS_PORT"
# 导出给调用者用
: > "${ROOT}/data/mysql-redis.env"
{
  echo "MYSQL_HOME=$MYSQL_BASE"
  echo "MYSQL_BIN=$MYSQL"
  echo "REDIS_HOME=$REDIS_BASE"
  echo "REDIS_CLI=$REDIS_BASE/src/redis-cli"
  echo "MYSQL_ROOT_PASSWORD=$ROOT_PASS"
  echo "MYSQL_DATABASE=$DB_NAME"
} >> "${ROOT}/data/mysql-redis.env"
