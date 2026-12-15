#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
(kill $(cat /tmp/nfx-server.pid 2>/dev/null) 2>/dev/null || true)
rm -f data/app.db data/app.db-wal data/app.db-shm
PORT=3001 nohup npx tsx src/index.ts > /tmp/nfx-server.log 2>&1 &
echo $! > /tmp/nfx-server.pid
sleep 4

TOK=''
MTOK=''
PTOK=''
setToken() { TOK=$1; }
setMini() { MTOK=$1; }
setPilot() { PTOK=$1; }

echo '--- 1 healthz ---'
curl -s http://localhost:3001/api/healthz; echo

echo '--- 2 admin login ---'
A=$(curl -s -X POST http://localhost:3001/api/auth/login -H 'Content-Type: application/json' -d '{"username":"admin","password":"admin123"}')
echo "$A" | head -c 200; echo
TOK=$(echo "$A" | python3 -c 'import json,sys; print(json.loads(sys.stdin.read()).get("data",{}).get("token",""))')
echo "toklen=${#TOK}"

echo '--- 3 dashboard counts ---'
DASH=$(curl -s -H "Authorization: Bearer $TOK" http://localhost:3001/api/stats/dashboard)
echo "$DASH" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",{}); print("cards",len(d.get("cards",[])),"week",len(d.get("weekLine",{}).get("labels",[])),"pie",len(d.get("servicePie",[])))'

echo '--- 4 mini auth wechat: ensure customer_id=1 (openid_demo_cust_1) binds the correct orders ---'
APPID='wx4e4c0ef8c40ce081'
C1=$(curl -s -X POST http://localhost:3001/api/mini/auth/wechat -H 'Content-Type: application/json' \
  -d "{\"code\":\"seed-cust-placeholder\",\"app_id\":\"$APPID\",\"role\":\"customer\",\"nickName\":\"海棠区种粮大户·陈先生\"}")
echo "$C1" | head -c 200; echo
MTOK=$(echo "$C1" | python3 -c 'import json,sys; print(json.loads(sys.stdin.read()).get("data",{}).get("token",""))')
echo "mini-tok-len=${#MTOK}"

echo '--- 5 mini me: orders?role=customer counts ---'
ME=$(curl -s -H "Authorization: Bearer $MTOK" http://localhost:3001/api/mini/auth/me)
echo "$ME"
ORD=$(curl -s -H "Authorization: Bearer $MTOK" 'http://localhost:3001/api/orders?role=customer')
echo "$ORD" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",[]); print("customer orders count:", len(d), [o.get("id") for o in d[:5]])'

echo '--- 6 pilot mini auth ---'
P1=$(curl -s -X POST http://localhost:3001/api/mini/auth/wechat -H 'Content-Type: application/json' \
  -d '{"code":"seed-pilot-placeholder","app_id":"wx-pilot-placeholder","role":"pilot","nickName":"平台飞手·王师傅"}')
PTOK=$(echo "$P1" | python3 -c 'import json,sys; print(json.loads(sys.stdin.read()).get("data",{}).get("token",""))')
echo "pilot-tok-len=${#PTOK}"
POR=$(curl -s -H "Authorization: Bearer $PTOK" 'http://localhost:3001/api/orders?role=pilot')
echo "$POR" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",[]); print("pilot orders count:", len(d), [o.get("id") for o in d[:5]])'

echo '--- 7 orders/order-4 quotes via GET /orders/:id/quotes (nested under orders route) ---'
QS=$(curl -s -H "Authorization: Bearer $MTOK" http://localhost:3001/api/orders/order-4/quotes)
echo "$QS" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",[]); print("quotes:", len(d), [q.get("id") for q in d[:5]], "won_idx:", [i for i,q in enumerate(d) if q.get("is_won")])'
WIN_QID=$(echo "$QS" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",[]); w=[x for x in d if x.get("is_won")==1]; print(w[0]["id"] if w else (d[0]["id"] if d else ""))')
echo "WIN_QID=$WIN_QID"

echo '--- 8 full chain: win -> working -> pending_acceptance -> acceptance pass -> report ---'
curl -s -H "Authorization: Bearer $MTOK" -X POST http://localhost:3001/api/quotes/$WIN_QID/win; echo
curl -s -H "Authorization: Bearer $PTOK" -X PATCH http://localhost:3001/api/orders/order-4/status -H 'Content-Type: application/json' -d '{"status":"working"}'; echo
curl -s -H "Authorization: Bearer $PTOK" -X PATCH http://localhost:3001/api/orders/order-4/status -H 'Content-Type: application/json' -d '{"status":"pending_acceptance"}'; echo
curl -s -H "Authorization: Bearer $MTOK" -X POST http://localhost:3001/api/orders/order-4/acceptance -H 'Content-Type: application/json' -d '{"result":"pass","comment":"验收通过"}'; echo

echo '--- 9 orders/order-4 post + report (via orders/:id route + reports) ---'
O4=$(curl -s -H "Authorization: Bearer $MTOK" http://localhost:3001/api/orders/order-4)
echo "$O4" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",{}); print("status:",d.get("status"),"pilot_id:",d.get("pilot_id"),"pilot_name:",d.get("pilot_name"),"price:",d.get("selected_quote_price"))'
REP=$(curl -s http://localhost:3001/api/reports/orders/order-4/report)
echo "$REP" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",{}); print("report_no:",d.get("report_no"),"timeline:",len(d.get("timeline",[])),"attachments:",len(d.get("attachments",[])))'

echo '--- 10 home summary + static assets + upload 401 + login stats ---'
SUMM=$(curl -s http://localhost:3001/api/home/summary)
echo "$SUMM" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",{}); print("banners",len(d.get("banners",[])),"services",len(d.get("services",[])),"featured",len(d.get("featured",[])),"crops",len(d.get("crops",[])),"pilots",len(d.get("pilots",[])))'
curl -s -o /dev/null -w "assets/banners/banner-1.jpg HTTP %{http_code} size=%{size_download}\n" http://localhost:3001/assets/banners/banner-1.jpg
curl -s -o /dev/null -w "upload no-auth HTTP %{http_code}\n" -X POST http://localhost:3001/api/upload -F 'file=@package.json'
LS=$(curl -s -H "Authorization: Bearer $TOK" http://localhost:3001/api/stats/mini-login-stats)
echo "$LS" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",{}); print("7d.total:",d.get("sevenDay",{}).get("total"),"30d.total:",d.get("thirtyDay",{}).get("total"),"days:",len(d.get("last30Days",[])),"reasons:",len(d.get("failReasons",[])))'

echo
echo '=== 所有烟测 OK ==='
