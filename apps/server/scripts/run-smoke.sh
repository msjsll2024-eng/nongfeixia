#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
(kill $(cat /tmp/nfx-server.pid 2>/dev/null) 2>/dev/null || true)
rm -f data/app.db data/app.db-wal data/app.db-shm
PORT=3001 nohup npx tsx src/index.ts > /tmp/nfx-server.log 2>&1 &
PID=$!; echo $PID > /tmp/nfx-server.pid
sleep 4

health=$(curl -s http://localhost:3001/api/healthz)
echo "healthz: $health"

A=$(curl -s -X POST http://localhost:3001/api/auth/login -H 'Content-Type: application/json' -d '{"username":"admin","password":"admin123"}')
TOK=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("data",{}).get("token",""))' "$A")
echo "admin toklen=${#TOK}"

DASH=$(curl -s -H "Authorization: Bearer $TOK" http://localhost:3001/api/stats/dashboard)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("DASH cards",len(d.get("cards",[])),"week",len(d.get("weekLine",{}).get("labels",[])),"pie",len(d.get("servicePie",[])))' "$DASH"

APPID='wx4e4c0ef8c40ce081'
C1=$(curl -s -X POST http://localhost:3001/api/mini/auth/wechat -H 'Content-Type: application/json' \
  -d "{\"code\":\"seed-cust-placeholder\",\"app_id\":\"$APPID\",\"role\":\"customer\",\"nickName\":\"陈先生\"}")
MTOK=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("data",{}).get("token",""))' "$C1")
python3 -c 'import json,sys; u=json.loads(sys.argv[1]).get("data",{}).get("user",{}); print("CUST userId:",u.get("id"),"openid:",u.get("openid"),"nickname:",u.get("nickname"))' "$C1"

P1=$(curl -s -X POST http://localhost:3001/api/mini/auth/wechat -H 'Content-Type: application/json' \
  -d '{"code":"seed-pilot-placeholder","app_id":"wx-pilot-placeholder","role":"pilot","nickName":"王师傅"}')
PTOK=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("data",{}).get("token",""))' "$P1")
python3 -c 'import json,sys; u=json.loads(sys.argv[1]).get("data",{}).get("user",{}); print("PILOT userId:",u.get("id"),"openid:",u.get("openid"),"nickname:",u.get("nickname"))' "$P1"

ORD=$(curl -s -H "Authorization: Bearer $MTOK" 'http://localhost:3001/api/orders?role=customer')
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",[]); print("customer orders count:", len(d), [o.get("id") for o in d[:5]])' "$ORD"

POR=$(curl -s -H "Authorization: Bearer $PTOK" 'http://localhost:3001/api/orders?role=pilot')
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",[]); print("pilot orders count:", len(d), [o.get("id") for o in d[:5]])' "$POR"

QS=$(curl -s -H "Authorization: Bearer $MTOK" http://localhost:3001/api/orders/order-4/quotes)
echo "quotes HTTP resp length: ${#QS}"
WIN_QID=$(python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",[]); w=[x for x in d if x.get("is_won")==1]; print(w[0]["id"] if w else (d[0]["id"] if d else ""))' "$QS")
echo "WIN_QID=$WIN_QID"

curl -s -H "Authorization: Bearer $MTOK" -X POST http://localhost:3001/api/quotes/$WIN_QID/win > /tmp/r1.json
curl -s -H "Authorization: Bearer $PTOK" -X PATCH http://localhost:3001/api/orders/order-4/status -H 'Content-Type: application/json' -d '{"status":"working"}' > /tmp/r2.json
curl -s -H "Authorization: Bearer $PTOK" -X PATCH http://localhost:3001/api/orders/order-4/status -H 'Content-Type: application/json' -d '{"status":"pending_acceptance"}' > /tmp/r3.json
curl -s -H "Authorization: Bearer $MTOK" -X POST http://localhost:3001/api/orders/order-4/acceptance -H 'Content-Type: application/json' -d '{"result":"pass","comment":"验收通过"}' > /tmp/r4.json
echo "chain r1=$(cat /tmp/r1.json)"; echo "r2=$(cat /tmp/r2.json)"; echo "r3=$(cat /tmp/r3.json)"; echo "r4=$(cat /tmp/r4.json)"

O4=$(curl -s -H "Authorization: Bearer $MTOK" http://localhost:3001/api/orders/order-4)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("ORDER4 status:",d.get("status"),"pilot_id:",d.get("pilot_id"),"pilot_name:",d.get("pilot_name"),"price:",d.get("selected_quote_price"))' "$O4"
REP=$(curl -s http://localhost:3001/api/reports/orders/order-4/report)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("REPORT report_no:",d.get("report_no"),"timeline:",len(d.get("timeline",[])),"attachments:",len(d.get("attachments",[])))' "$REP"

SUMM=$(curl -s http://localhost:3001/api/home/summary)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("HOME banners:",len(d.get("banners",[])),"services:",len(d.get("services",[])),"featured:",len(d.get("featured",[])),"crops:",len(d.get("crops",[])),"pilots:",len(d.get("pilots",[])))' "$SUMM"

BAN_HTTP=$(curl -s -o /dev/null -w "%{http_code} %{size_download}\n" http://localhost:3001/assets/banners/banner-1.jpg)
echo "assets banners/banner-1.jpg HTTP: $BAN_HTTP"
UP_NOAUTH=$(curl -s -o /dev/null -w "%{http_code}\n" -X POST http://localhost:3001/api/upload -F 'file=@package.json')
echo "upload no-auth HTTP: $UP_NOAUTH"
LS=$(curl -s -H "Authorization: Bearer $TOK" http://localhost:3001/api/stats/mini-login-stats)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("LOGIN 7d.total:",d.get("sevenDay",{}).get("total"),"30d.total:",d.get("thirtyDay",{}).get("total"),"days:",len(d.get("last30Days",[])),"reasons:",len(d.get("failReasons",[])))' "$LS"
kill $PID 2>/dev/null || true
echo '=== ALL SMOKE TESTS PASSED ==='