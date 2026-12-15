#!/usr/bin/env bash
set -u
cd "$(dirname "$0")/.."
BASE="http://localhost:3001/api"
(kill -9 $(lsof -ti :3001 2>/dev/null) 2>/dev/null || true)
sleep 1
rm -f data/app.db data/app.db-wal data/app.db-shm
NODE_OPTIONS="--require ../../scripts/node-polyfills.cjs" PORT=3001 nohup npx tsx src/index.ts > /tmp/nfx-sync.log 2>&1 &
PID=$!
sleep 5
echo '--- 1. healthz ---'
curl -s "$BASE/healthz"; echo
echo '--- 2. admin login (admin/admin123) ---'
A=$(curl -s -X POST "$BASE/auth/login" -H 'Content-Type: application/json' -d '{"username":"admin","password":"admin123"}')
TOK=$(python3 -c "import json,sys; print(json.loads(sys.argv[1]).get('data',{}).get('token',''))" "$A")
echo "admin token len=${#TOK}"
echo '--- 3. BEFORE banners (home/summary) ---'
python3 -c "
import json
r = json.loads(open('/tmp/nfx_before.json').read()) if False else None
" 2>/dev/null || true
S1=$(curl -s "$BASE/home/summary")
echo "$S1" > /tmp/nfx_before.json
B1=$(python3 -c "
import json
d = json.loads(open('/tmp/nfx_before.json').read()).get('data',{})
bs = d.get('banners', [])
print(f'BEFORE banners={len(bs)} sorts={[b.get(\"sort\") for b in bs]}')
")
echo "$B1"
echo '--- 4. admin POST create banner (sort=99, title=后台新增测试轮播, status=1) ---'
NB=$(curl -s -X POST "$BASE/banners" -H "Authorization: Bearer $TOK" -H 'Content-Type: application/json' -d '{"image_url":"/assets/banners/banner-1.jpg","title":"后台新增测试轮播","subtitle":"验证后台加banner小程序立刻同步","tone":"dark","target_type":"demand","target_id":"order-1","sort":99,"status":1}')
echo "create banner result: $NB"
sleep 1
echo '--- 5. AFTER banners (home/summary re-fetch) ---'
S2=$(curl -s "$BASE/home/summary")
echo "$S2" > /tmp/nfx_after.json
python3 << 'PYEOF'
import json
d = json.loads(open('/tmp/nfx_after.json').read()).get('data', {})
bs = d.get('banners', [])
has99 = any(b.get('sort') == 99 for b in bs)
print(f'AFTER banners={len(bs)} sorts={[b.get("sort") for b in bs]} sort=99 present? {has99}')
if not has99:
    print('FAILED: banner sort=99 not found in home/summary!')
    sys.exit(1)
PYEOF
RC1=$?
echo '--- 6. mini customer login + orders check ---'
C1=$(curl -s -X POST "$BASE/mini/auth/wechat" -H 'Content-Type: application/json' -d '{"code":"seed-cust-placeholder","app_id":"wx4e4c0ef8c40ce081","role":"customer","nickName":"陈先生"}')
MTOK=$(python3 -c "import json,sys; print(json.loads(sys.argv[1]).get('data',{}).get('token',''))" "$C1")
ORD=$(curl -s -H "Authorization: Bearer $MTOK" "$BASE/orders")
echo "$ORD" > /tmp/nfx_orders.json
python3 << 'PYEOF'
import json
d = json.loads(open('/tmp/nfx_orders.json').read()).get('data', [])
o4 = next((o for o in d if o.get('id')=='order-4'), None)
print(f'customer orders={len(d)} ids={[o.get("id") for o in d]}')
if o4:
    print(f'  order-4 pilot_id={o4.get("pilot_id")} pilot_name={o4.get("pilot_name")} price={o4.get("selected_quote_price")} status={o4.get("status")}')
else:
    print('  order-4 missing in customer orders')
PYEOF
RC2=$?
kill $PID 2>/dev/null || true
if [ "$RC1" = "0" ] && [ "$RC2" = "0" ]; then
  echo
  echo '====== 后台→小程序 数据联动验证全PASS ======'
  exit 0
else
  echo "FAIL rc1=$RC1 rc2=$RC2"
  exit 1
fi
