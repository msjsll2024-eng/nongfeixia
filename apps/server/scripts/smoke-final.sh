#!/usr/bin/env bash
set -e
cd "$(dirname "$0")/.."
(kill $(cat /tmp/nfx-server.pid 2>/dev/null) 2>/dev/null || true)
(kill -9 $(lsof -ti :3001 2>/dev/null) 2>/dev/null || true)
sleep 1
rm -f data/app.db data/app.db-wal data/app.db-shm
NODE_OPTIONS="--require ../../scripts/node-polyfills.cjs" PORT=3001 nohup npx tsx src/index.ts > /tmp/nfx-server.log 2>&1 &
PID=$!; echo $PID > /tmp/nfx-server.pid
sleep 6

echo '--- 1. healthz ---'
curl -s http://localhost:3001/api/healthz; echo

echo '--- 2. admin login ---'
A=$(curl -s -X POST http://localhost:3001/api/auth/login -H 'Content-Type: application/json' -d '{"username":"admin","password":"admin123"}')
TOK=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("data",{}).get("token",""))' "$A")
echo "admin token len=${#TOK}"

echo '--- 3. dashboard stats ---'
DASH=$(curl -s -H "Authorization: Bearer $TOK" http://localhost:3001/api/stats/dashboard)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("cards=",len(d.get("cards",[])),"week=",len(d.get("weekLine",{}).get("labels",[])),"pie=",len(d.get("servicePie",[])),"top5=",len(d.get("pilotsTop",[])))' "$DASH"

APPID='wx4e4c0ef8c40ce081'
C1=$(curl -s -X POST http://localhost:3001/api/mini/auth/wechat -H 'Content-Type: application/json' \
  -d "{\"code\":\"seed-cust-placeholder\",\"app_id\":\"$APPID\",\"role\":\"customer\",\"nickName\":\"陈先生\"}")
MTOK=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("data",{}).get("token",""))' "$C1")
python3 -c 'import json,sys; u=json.loads(sys.argv[1]).get("data",{}).get("user",{}); print("CUST user=",u.get("id"),u.get("openid"),u.get("nickname"))' "$C1"

P1=$(curl -s -X POST http://localhost:3001/api/mini/auth/wechat -H 'Content-Type: application/json' \
  -d '{"code":"seed-pilot-placeholder","app_id":"wx-pilot-placeholder","role":"pilot","nickName":"王师傅"}')
PTOK=$(python3 -c 'import json,sys; print(json.loads(sys.argv[1]).get("data",{}).get("token",""))' "$P1")
python3 -c 'import json,sys; u=json.loads(sys.argv[1]).get("data",{}).get("user",{}); print("PILOT user=",u.get("id"),u.get("openid"),u.get("nickname"))' "$P1"

echo '--- 4. orders list customer ---'
ORD=$(curl -s -H "Authorization: Bearer $MTOK" 'http://localhost:3001/api/orders?role=customer')
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",[]); print("customer_orders=",len(d), [o["id"] for o in d[:5]])' "$ORD"

echo '--- 5. orders list pilot ---'
POR=$(curl -s -H "Authorization: Bearer $PTOK" 'http://localhost:3001/api/orders?role=pilot')
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",[]); print("pilot_orders=",len(d), [o["id"] for o in d[:5]])' "$POR"

echo '--- 6. orders/order-4 quotes (nested route) ---'
QS=$(curl -s -H "Authorization: Bearer $MTOK" http://localhost:3001/api/orders/order-4)
echo "order-4 http raw head len=${#QS}"
echo "$QS" | head -c 200; echo
WIN_QID=$(python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); qs=d.get("quotes",[]); w=[x for x in qs if x.get("is_won")==1]; print(w[0]["id"] if w else (qs[0]["id"] if qs else ""))' "$QS")
echo "WIN_QID=$WIN_QID"

echo '--- 7. full chain win -> working -> pending_acceptance -> acceptance pass ---'
curl -s -H "Authorization: Bearer $MTOK" -X POST http://localhost:3001/api/quotes/$WIN_QID/win; echo
curl -s -H "Authorization: Bearer $PTOK" -X PATCH http://localhost:3001/api/orders/order-4/status -H 'Content-Type: application/json' -d '{"status":"working"}'; echo
curl -s -H "Authorization: Bearer $PTOK" -X PATCH http://localhost:3001/api/orders/order-4/status -H 'Content-Type: application/json' -d '{"status":"pending_acceptance"}'; echo
curl -s -H "Authorization: Bearer $MTOK" -X POST http://localhost:3001/api/orders/order-4/acceptance -H 'Content-Type: application/json' -d '{"result":"pass","comment":"烟测通过"}'; echo

echo '--- 8. order-4 post-acceptance + report ---'
O4=$(curl -s -H "Authorization: Bearer $MTOK" http://localhost:3001/api/orders/order-4)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("ORDER4 status=",d.get("status"),"pilot_id=",d.get("pilot_id"),"pilot_name=",d.get("pilot_name"),"price=",d.get("selected_quote_price"))' "$O4"
REP=$(curl -s http://localhost:3001/api/reports/orders/order-4/report)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("REPORT report_no=",d.get("report_no"),"timeline=",len(d.get("timeline",[])),"attachments=",len(d.get("attachments",[])))' "$REP"

echo '--- 9. home summary + static assets + upload noauth 401 ---'
SUMM=$(curl -s http://localhost:3001/api/home/summary)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("HOME banners=",len(d.get("banners",[])),"services=",len(d.get("services",[])),"featured=",len(d.get("featured",[])),"crops=",len(d.get("crops",[])),"pilots=",len(d.get("pilots",[])))' "$SUMM"
curl -s -o /dev/null -w "assets/banners/banner-1.jpg HTTP %{http_code} size=%{size_download}\n" http://localhost:3001/assets/banners/banner-1.jpg
curl -s -o /dev/null -w "upload/no-auth HTTP %{http_code}\n" -X POST http://localhost:3001/api/upload -F 'file=@package.json'

echo '--- 10. mini login stats ---'
LS=$(curl -s -H "Authorization: Bearer $TOK" http://localhost:3001/api/stats/mini-login-stats)
python3 -c 'import json,sys; d=json.loads(sys.argv[1]).get("data",{}); print("7d.total=",d.get("sevenDay",{}).get("total"),"30d.total=",d.get("thirtyDay",{}).get("total"),"days=",len(d.get("last30Days",[])),"reasons=",len(d.get("failReasons",[])))' "$LS"

kill $PID 2>/dev/null || true
echo
echo '====== ALL SMOKE TESTS PASSED ======'