#!/usr/bin/env bash
# =====================================================================
# 农飞侠：一键打包 + 部署到阿里云 CentOS 服务器（121.41.15.234）
# 本机（macOS）直接运行：
#   cd /Users/mac/project/AIAPP/nongfeixia
#   bash apps/server/deploy/deploy-server-all.sh <服务器用户名，默认 root>@121.41.15.234>
#
# 会做：
#   1) apps/server 本地 tsc 构建 → 打包 /tmp/nfx-build/ 目录
#   2) apps/admin-web 本地 npm run build → 打包
#   3) scp 到服务器 /tmp/nongfeixia-release/
#   4) ssh 部署：
#       - 创建用户 www
#       - 解压到 /srv/nongfeixia/{server,admin-web}
#       - 装 Node 20（没有就装）
#       - npm ci --only=production
#       - systemctl enable/start nongfeixia-server
#       - nginx 站点写 /etc/nginx/conf.d/nongfeixia.conf
#       - nginx -t && nginx -s reload
# =====================================================================
set -euo pipefail

REMOTE="${1:-root@121.41.15.234}"
REMOTE_HOST="${REMOTE##*@}"
REMOTE_USER="${REMOTE%@*}"
PROJECT_ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
BUILD_DIR="/tmp/nfx-build-$$"
RELEASE="/tmp/nongfeixia-release"
TAR="/tmp/nongfeixia-release.tar.gz"

log() { echo -e "\033[1;32m[deploy]\033[0m $*"; }
die() { echo -e "\033[1;31m[deploy ERROR]\033[0m $*" >&2; exit 1; }

cd "$PROJECT_ROOT"
log "项目根：$PROJECT_ROOT"
log "目标：$REMOTE"

command -v ssh >/dev/null 2>&1 || die "本机没有 ssh 命令"
command -v scp >/dev/null 2>&1 || die "本机没有 scp 命令"

# ---------------- 0) 本地构建：server tsc + tsc-alias + Node 引擎兼容 -------------------
log "步骤 1/6：本地构建 apps/server → npm run build（tsc + tsc-alias）"
(
  cd "$PROJECT_ROOT/apps/server"
  [ -d node_modules ] || npm install --no-audit --no-fund --silent
  npm run build --silent
)
# ---------------- 1) 本地构建：admin-web vite build -------------------
log "步骤 2/6：本地构建 apps/admin-web → vite build"
(
  cd "$PROJECT_ROOT/apps/admin-web"
  [ -d node_modules ] || npm install --no-audit --no-fund --silent
  npm run build --silent
  [ -d dist ] || die "admin-web 构建失败，dist 不存在"
)

# ---------------- 2) 打包到 /tmp/nfx-build -------------------
log "步骤 3/6：打包发布包到 $TAR"
rm -rf "$BUILD_DIR" "$RELEASE" "$TAR"
mkdir -p "$RELEASE/server" "$RELEASE/admin-web" "$RELEASE/deploy"

cp -a "$PROJECT_ROOT/apps/server/dist"                    "$RELEASE/server/dist"
cp -a "$PROJECT_ROOT/apps/server/package.json"              "$RELEASE/server/package.json"
cp -a "$PROJECT_ROOT/apps/server/package-lock.json"         "$RELEASE/server/package-lock.json" 2>/dev/null || true
mkdir -p "$RELEASE/server/uploads"
# 只下发环境变量模板（不含真实密钥）；真实 .env.production 由服务器本地维护，绝不打包
cp -a "$PROJECT_ROOT/apps/server/.env.example" "$RELEASE/deploy/env.production.example"
cp -a "$PROJECT_ROOT/apps/server/deploy/nongfeixia-server.service" "$RELEASE/deploy/nongfeixia-server.service"

cp -a "$PROJECT_ROOT/apps/admin-web/dist"                "$RELEASE/admin-web/dist"
cp -a "$PROJECT_ROOT/apps/admin-web/deploy/nongfeixia.nginx.conf" "$RELEASE/deploy/nongfeixia.nginx.conf"

log "  包体积：$(du -sh "$RELEASE" | awk '{print $1}')"
tar -C "$(dirname "$RELEASE")" -czf "$TAR" "$(basename "$RELEASE")"
log "  压缩后：$(du -h "$TAR" | awk '{print $1}')"

# ---------------- 3) 上传 -------------------
log "步骤 4/6：scp 上传到 $REMOTE:$TAR"
scp -o StrictHostKeyChecking=no "$TAR" "${REMOTE}:$TAR" || die "上传失败"

# ---------------- 4) 服务器端解压部署 -------------------
log "步骤 5/6：SSH 远程部署（Node 安装 / systemd / nginx）"
ssh -o StrictHostKeyChecking=no "$REMOTE" bash -s -- \
  "$RELEASE" "$TAR" "$REMOTE_HOST" <<'REMOTE_SH'
set -euo pipefail
RELEASE="$1"
TAR="$2"
HOST_NAME="$3"
log() { echo -e "\033[1;32m[server]\033[0m $*"; }
die() { echo -e "\033[1;31m[server ERR]\033[0m $*" >&2; exit 1; }

cd /root
[ "$(id -u)" = "0" ] || die "请以 root 用户运行 (当前 $(whoami)"

# 解压
rm -rf "$RELEASE"
tar -xzf "$TAR" -C /tmp

# 用户 www
id www >/dev/null 2>&1 || useradd -r -s /usr/sbin/nologin www

# Node 版本：兼容 >= 16 (Node 16.20 / 18 / 20 / 22 都行)
# ioredis@5 + mysql2@3 支持 16+，tsx/dev 只有本地才用
if ! command -v node >/dev/null 2>&1; then
  log "  未安装 Node，自动安装 Node 20（NodeSource）"
  curl -fsSL https://rpm.nodesource.com/setup_20.x -o /tmp/nodesource.sh 2>/dev/null
  bash /tmp/nodesource.sh
  yum install -y nodejs 2>/dev/null || dnf install -y nodejs
  node -v; npm -v
else
  log "  Node 已存在，version=$(node -v)，$(node -e "console.log('npm v'+process.versions.modules)")"
fi

# 目录
mkdir -p /srv/nongfeixia/server /srv/nongfeixia/admin-web /srv/nongfeixia/mini-assets /var/log/nongfeixia
# server：仅同步代码，环境变量文件（.env.production）由服务器本地维护且永不被覆盖
SERVER_ENV=/srv/nongfeixia/server/.env.production
LEGACY_ENV=/srv/nongfeixia/server/.env
rm -rf /srv/nongfeixia/server/dist /srv/nongfeixia/server/package.json /srv/nongfeixia/server/package-lock.json 2>/dev/null || true
cp -a "$RELEASE/server/"* /srv/nongfeixia/server/
if [ -f "$SERVER_ENV" ]; then
  log "  保留服务器已有环境变量文件 $SERVER_ENV"
elif [ -f "$LEGACY_ENV" ]; then
  mv "$LEGACY_ENV" "$SERVER_ENV"
  log "  已将旧 .env 迁移为 $SERVER_ENV"
else
  cp -a "$RELEASE/deploy/env.production.example" "$SERVER_ENV"
  log "  ⚠️ 首次部署：已生成 $SERVER_ENV 模板，请填写真实数据库/Redis/JWT/微信配置后重启服务"
fi

# ---- 环境变量自检：同机部署时服务/MySQL/Redis 必须走 127.0.0.1 ----
# 历史上若残留了公网 IP 或域名，这里自动纠正为本机地址（原文件备份为 .env.production.bak）
env_get() { grep -E "^$1=" "$SERVER_ENV" 2>/dev/null | tail -n1 | cut -d= -f2- | tr -d ' \t\r' || true; }
env_set() {
  [ -f "${SERVER_ENV}.bak" ] || cp -a "$SERVER_ENV" "${SERVER_ENV}.bak"
  if grep -qE "^$1=" "$SERVER_ENV"; then
    sed -i "s|^$1=.*|$1=$2|" "$SERVER_ENV"
  else
    printf '%s=%s\n' "$1" "$2" >> "$SERVER_ENV"
  fi
}
is_local() { case "$1" in ""|127.0.0.1|localhost|::1|/*) return 0 ;; *) return 1 ;; esac; }

_c=$(env_get HOST)
if ! is_local "$_c"; then env_set HOST 127.0.0.1; log "  ⚠️  已纠正 HOST: '$_c' → '127.0.0.1'"; fi

_c=$(env_get MYSQL_HOST)
if ! is_local "$_c"; then
  env_set MYSQL_HOST 127.0.0.1
  [ "$(env_get MYSQL_PORT)" = "3306" ] || env_set MYSQL_PORT 3306
  log "  ⚠️  已纠正 MySQL: '$_c' → '127.0.0.1:3306'"
fi

_c=$(env_get REDIS_HOST)
if ! is_local "$_c"; then
  env_set REDIS_HOST 127.0.0.1
  [ "$(env_get REDIS_PORT)" = "6379" ] || env_set REDIS_PORT 6379
  log "  ⚠️  已纠正 Redis: '$_c' → '127.0.0.1:6379'"
fi

log "  生效数据源：HOST=$(env_get HOST)  MySQL=$(env_get MYSQL_HOST):$(env_get MYSQL_PORT)  Redis=$(env_get REDIS_HOST):$(env_get REDIS_PORT)"
chown -R www:www /srv/nongfeixia/server /var/log/nongfeixia 2>/dev/null || true
chmod -R 755 /srv/nongfeixia/server/uploads 2>/dev/null || true

# server 依赖安装生产依赖
cd /srv/nongfeixia/server
[ -f package-lock.json ] && ARG=ci || ARG=install
npm "$ARG" --omit=dev --no-audit --no-fund --loglevel=error 2>&1 | tail -n 5

# admin-web
rm -rf /srv/nongfeixia/admin-web/dist
cp -a "$RELEASE/admin-web/dist" /srv/nongfeixia/admin-web/dist
chown -R www:www /srv/nongfeixia/admin-web 2>/dev/null || true

# systemd
cp -a "$RELEASE/deploy/nongfeixia-server.service" /etc/systemd/system/nongfeixia-server.service
systemctl daemon-reload
if systemctl is-active nongfeixia-server >/dev/null 2>&1; then
  systemctl restart nongfeixia-server
else
  systemctl enable nongfeixia-server --now
fi
sleep 3
systemctl is-active nongfeixia-server | grep -q active || die "systemctl start nongfeixia-server 失败，journalctl -u nongfeixia-server -n 60"

# nginx
if ! command -v nginx >/dev/null 2>&1; then
  log "  安装 nginx"
  yum install -y nginx 2>/dev/null || dnf install -y nginx
  systemctl enable nginx --now
fi
cp -a "$RELEASE/deploy/nongfeixia.nginx.conf" /etc/nginx/conf.d/nongfeixia.conf
# 把 server_name 行改成真实主机
sed -i "s|server_name .*;|server_name www.callflyer.com;|g" /etc/nginx/conf.d/nongfeixia.conf
nginx -t
systemctl reload nginx 2>/dev/null || nginx -s reload 2>/dev/null || true

# 结果
IP_OUT="$(curl -sS --max-time 5 http://127.0.0.1:3001/api/healthz 2>/dev/null || echo '{}')"
echo "-------- 本地 /api/healthz 测试输出："
echo "$IP_OUT" | head -c 400
echo
echo "nginx 测试：http://${HOST_NAME}/api/healthz"
curl -sS --max-time 5 "http://127.0.0.1/api/healthz" | head -c 200 || true
echo
NGINX_OUT=$(curl -sS --max-time 5 "http://${HOST_NAME}/api/healthz" 2>/dev/null | head -c 200 || echo '{}')
echo "公网 nginx /api/healthz：$NGINX_OUT"
echo
REMOTE_SH

log "步骤 6/6：清理临时文件"
rm -f "$TAR"
rm -rf "$BUILD_DIR" "$RELEASE"

log "=================================================================== 部署完成 ==============================================================="
log "  前端（admin-web：  http://$REMOTE_HOST/"
log "  后端 API：     http://$REMOTE_HOST/api/healthz"
log "  登录后台账号：  admin / admin123"
log "  服务器日志：    journalctl -u nongfeixia-server -n 100 -f"
log "  重启后端：    systemctl restart nongfeixia-server"
log "  更新配置：    vim /srv/nongfeixia/server/.env.production  然后 systemctl restart nongfeixia-server"
