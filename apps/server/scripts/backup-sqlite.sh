#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
DATA_DIR="$ROOT_DIR/data"
DB_PATH="$DATA_DIR/app.db"
SQLITE_BIN="${SQLITE_BIN:-sqlite3}"

echo "[backup-sqlite] DB: $DB_PATH"
mkdir -p "$DATA_DIR"

if ! command -v "$SQLITE_BIN" >/dev/null 2>&1; then
  echo "[backup-sqlite][error] 未找到 $SQLITE_BIN，请安装 sqlite3 或设置 SQLITE_BIN=/path/to/sqlite3" >&2
  exit 1
fi

if [ ! -f "$DB_PATH" ]; then
  echo "[backup-sqlite][error] DB 文件不存在：$DB_PATH（先启动 server 生成数据库后再备份）" >&2
  exit 2
fi

VER="${DB_VERSION:-1.0.0}"
GEN_AT="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

HEAD="-- 叫个飞手 数据库初始化脚本 (SQLite 3.x，可迁移至 MySQL/Postgres)
-- 版本: $VER
-- 生成时间: $GEN_AT
-- 部署到云服务器步骤：
--   1) sqlite3 data/app.db < data/schema.sql  （建表）
--   2) sqlite3 data/app.db < data/data.sql    （灌种子或业务数据）
--   3) 迁移 MySQL：将 schema.sql 中 SQLite 语法替换：
--        INTEGER PRIMARY KEY AUTOINCREMENT  →  BIGINT PRIMARY KEY AUTO_INCREMENT
--        TEXT  →  VARCHAR(255) / LONGTEXT（按字段长度选）
--        REAL  →  DECIMAL(10,2) 或 DOUBLE
--        JSON TEXT 字段保持 TEXT，MySQL 用 JSON 类型替换
PRAGMA journal_mode = WAL;
PRAGMA foreign_keys = ON;
BEGIN TRANSACTION;
"
FOOTER="
COMMIT;
-- EOF
"

SCHEMA_PATH="$DATA_DIR/schema.sql"
DATA_PATH="$DATA_DIR/data.sql"
INIT_PATH="$DATA_DIR/init.sql"

SCHEMA_BODY="$("$SQLITE_BIN" "$DB_PATH" ".schema")"
DUMP_BODY="$("$SQLITE_BIN" "$DB_PATH" ".dump")"

DATA_ONLY="$(printf '%s' "$DUMP_BODY" | awk '
  BEGIN{inT=0}
  /^--/{next}
  /^PRAGMA/{next}
  /^BEGIN[[:space:]]+/ { inT=1; next }
  /^COMMIT/ { inT=0; next }
  /^(CREATE|ALTER)[[:space:]]+/ { next }
  { print }
')"

{ printf '%s' "$HEAD"; printf '%s\n' "$SCHEMA_BODY"; printf '%s' "$FOOTER"; } > "$SCHEMA_PATH"
{ printf '%s' "$HEAD"; printf '%s\n' "$DATA_ONLY";  printf '%s' "$FOOTER"; } > "$DATA_PATH"
{ printf '%s' "$HEAD"; printf '%s\n' "$SCHEMA_BODY"; printf '\n-- === 种子数据（可替换为你自己的 INSERT）===\n' ; printf '%s\n' "$DATA_ONLY"; printf '%s' "$FOOTER"; } > "$INIT_PATH"

echo "[backup-sqlite] ✅ 导出成功：
  schema.sql → $SCHEMA_PATH  ($(wc -c < "$SCHEMA_PATH" | tr -d ' ') bytes, 12 表 DDL)
  data.sql   → $DATA_PATH    ($(wc -c < "$DATA_PATH"   | tr -d ' ') bytes, INSERT 种子/业务数据)
  init.sql   → $INIT_PATH    ($(wc -c < "$INIT_PATH"   | tr -d ' ') bytes, DDL + 数据一体化)
"
echo "[backup-sqlite] MySQL 迁移提示：用 sed 或脚本将 schema.sql 中 \"INTEGER PRIMARY KEY AUTOINCREMENT\" 改为 \"BIGINT PRIMARY KEY AUTO_INCREMENT\"；将长 TEXT 字段按业务长度改为 VARCHAR/LONGTEXT；PRAGMA 开头的 2 行删除即可。"
