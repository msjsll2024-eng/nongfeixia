#!/usr/bin/env bash
# 在你服务器上跑，定位 socket/端口，帮你正确写 MYSQL_SOCKET / MYSQL_PORT / REDIS_SOCKET
set +e
echo "======= 1) 网卡信息（确认 docker0 是否在）======="
ip -4 -br a 2>/dev/null || ifconfig -a 2>/dev/null | grep -E '^\w|inet '
echo
echo "======= 2) MySQL / MariaDB socket 扫描 ======="
for f in /var/lib/mysql/mysql.sock /tmp/mysql.sock /var/run/mysqld/mysqld.sock /run/mysqld/mysqld.sock /var/mysql/mysql.sock /var/run/mysql/mysql.sock; do
  [ -e "$f" ] && [ -S "$f" ] && echo "✅ socket found: $f  (属主: $(stat -c %U:%G $f 2>/dev/null))"
done
ss -xlp 2>/dev/null | grep -iE 'mysql|mariadb|mysqld' | head -n 5
echo
echo "======= 3) MySQL / MariaDB TCP 端口（哪个是真的本地服务，不是 docker）======="
for p in 3306 3307 3308 3309 3310; do
  line="$(ss -tnlp 2>/dev/null | grep -E "LISTEN.*:${p}\b|LISTEN.*:${p} " | head -n 1)"
  [ -n "$line" ] && echo "✅ TCP :$p  LISTEN: $line"
done
for p in 3306 3307; do
  tmp=$(mysql -uroot -h127.0.0.1 -P$p -e 'SELECT @@hostname, @@port, version();' 2>&1 | head -n 2)
  [ -n "$tmp" ] && echo "👉   :$p  => $tmp"
done
echo
echo "======= 4) Redis socket + 端口扫描 ======="
for f in /var/run/redis/redis-server.sock /tmp/redis.sock /run/redis/redis.sock /var/run/redis.sock /var/lib/redis/redis.sock; do
  [ -e "$f" ] && [ -S "$f" ] && echo "✅ redis socket: $f"
done
ss -xlp 2>/dev/null | grep -i redis | head -n 5
ss -tnlp 2>/dev/null | grep :6379 | head -n 3
echo
echo "======= 5) netstat / ss 看连接路由（看 MySQL 源地址真的是 docker 吗）======="
ss -tpn 2>/dev/null | head -n 1
ss -tpn 2>/dev/null | grep -E ':(3306|3307|6379)\b' | head -n 10
echo
echo "======= 推荐写入 /srv/nongfeixia/server/.env（填上方 2/3/4 的正确值即可）======="
cat <<EOF
MYSQL_SOCKET=/var/lib/mysql/mysql.sock   # 有就用这个，100% 不被 docker 抢
# MYSQL_HOST=127.0.0.1                    # socket 存在时忽略
# MYSQL_PORT=3307                         # 没 socket 就填真实的本地服务端口（不是 docker 的 3306）
# MYSQL_LOCAL_ADDRESS=127.0.0.1           # TCP 兜底：强制出站走 lo
MYSQL_USER=feishou
MYSQL_PASSWORD=GPCdST34APadBFYE
MYSQL_DATABASE=feishou

# REDIS_SOCKET=/var/run/redis/redis-server.sock
REDIS_HOST=127.0.0.1
REDIS_PORT=6379
REDIS_PASSWORD=nongfeixia_redis_2026
REDIS_DB=0
REDIS_PREFIX=nfx:
EOF
