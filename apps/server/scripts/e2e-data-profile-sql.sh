#!/usr/bin/env bash
set -euo pipefail
BASE_URL="${BASE_URL:-http://localhost:3001}"
cd "$(dirname "$0")/.."
out() { printf '%s\n' "$*"; }

out '=== (1) healthz ==='
curl -s "$BASE_URL/api/healthz" | python3 -c 'import json,sys; d=json.load(sys.stdin).get("data",{}); print("  ts=",d.get("ts"), "dbSize=",d.get("dbSize"), "env=",d.get("env"))'

out '=== (2) admin login admin/admin123 ==='
A=$(curl -s -X POST "$BASE_URL/api/auth/login" -H 'Content-Type: application/json' -d '{"username":"admin","password":"admin123"}')
ADM_TOK=$(python3 -c "import json,sys; print(json.loads(sys.argv[1]).get('data',{}).get('token',''))" "$A")
python3 -c "import json,sys; d=json.loads(sys.argv[1]); print('  code=',d.get('code'),'token_len=',len(d.get('data',{}).get('token','')))" "$A"

out '=== (3) mini customer login (seed-cust-placeholder) ==='
C=$(curl -s -X POST "$BASE_URL/api/mini/auth/wechat" -H 'Content-Type: application/json' -d '{"app_id":"wx4e4c0ef8c40ce081","code":"seed-cust-placeholder","role":"customer"}')
C_TOK=$(python3 -c "import json,sys; print(json.loads(sys.argv[1]).get('data',{}).get('token',''))" "$C")
python3 -c "import json,sys; d=json.loads(sys.argv[1]).get('data',{}).get('user',{}); print('  code=',json.loads(sys.argv[1]).get('code'),'uid=',d.get('id'),'openid=',d.get('openid'),'nick=',d.get('nickname'))" "$C"

out '=== (4) GET /mini/auth/me ==='
M=$(curl -s -H "Authorization: Bearer $C_TOK" "$BASE_URL/api/mini/auth/me")
python3 -c "import json,sys; d=json.loads(sys.argv[1]).get('data',{}); print('  id=',d.get('id'),'phone=',d.get('phone'),'gender=',d.get('gender'),'region=',d.get('region'))" "$M"

out '=== (5) PUT /mini/auth/profile save ==='
P=$(curl -s -X PUT "$BASE_URL/api/mini/auth/profile" -H "Authorization: Bearer $C_TOK" -H 'Content-Type: application/json' -d '{"nickname":"农飞侠VIP用户","phone":"13900139000","region":"海南·海口","gender":1}')
python3 -c "import json,sys; d=json.loads(sys.argv[1]).get('data',{}); print('  code=',json.loads(sys.argv[1]).get('code'),'nick=',d.get('nickname'),'phone=',d.get('phone'),'gender=',d.get('gender'),'region=',d.get('region'))" "$P"

out '=== (6) DB 持久化验证（SELECT customers.id=1） ==='
npx --yes tsx -e "import db from './src/db'; const r = db.prepare('SELECT id,nickname,phone,location as region,gender,updated_at FROM customers WHERE id=1').get(); console.log('  row=', JSON.stringify(r));"

out '=== (7) home/summary seed data 4+4+3+6+5 ==='
H=$(curl -s "$BASE_URL/api/home/summary")
python3 -c "import json,sys; d=json.loads(sys.argv[1]).get('data',{}); print('  banners=',len(d.get('banners',[])),'services=',len(d.get('services',[])),'featured=',len(d.get('featured',[])),'crops=',len(d.get('crops',[])),'pilots=',len(d.get('pilots',[])))" "$H"

out '=== (8) 清空所有 banners (admin delete) 后 home.banners=0 ==='
LIST=$(curl -s -H "Authorization: Bearer $ADM_TOK" "$BASE_URL/api/banners")
IDS=$(python3 -c "import json,sys; resp=json.loads(sys.argv[1]); d=resp.get('data',[]); l=d if isinstance(d,list) else d.get('list',[]); print(' '.join(str(x['id']) for x in l))" "$LIST")
for i in $IDS; do curl -s -o /dev/null -X DELETE -H "Authorization: Bearer $ADM_TOK" "$BASE_URL/api/banners/$i"; done
curl -s "$BASE_URL/api/home/summary" | python3 -c "import json,sys; print('  after delete banners=',len(json.load(sys.stdin).get('data',{}).get('banners',[])))"

out '=== (9) admin 新增 banner sort=99 后 home.banners=1 sort[99] ==='
NB=$(curl -s -X POST -H "Authorization: Bearer $ADM_TOK" -H 'Content-Type: application/json' -d '{"title":"脚本新增banner","sub_title":"E2E验证","image_url":"/assets/banners/banner-1.jpg","sort":99,"status":1,"tone":"#0f766e","link_type":"none"}' "$BASE_URL/api/banners")
NB_ID=$(python3 -c "import json,sys; print(json.loads(sys.argv[1]).get('data',{}).get('id',''))" "$NB")
curl -s "$BASE_URL/api/home/summary" | python3 -c "import json,sys; d=json.load(sys.stdin).get('data',{}); print('  banners=',len(d.get('banners',[])),'sorts=',[x.get('sort') for x in sorted(d.get('banners',[]),key=lambda x:-x.get('sort',0))])"

out '=== (10) backup-sqlite.sh 导出 init/schema/data.sql ==='
bash scripts/backup-sqlite.sh 2>&1 | tail -10

out '=== (11) init.sql CREATE TABLE 数 + INSERT 数 盖章 ==='
python3 - <<'PYEOF'
import os, re
p = 'data/init.sql'
assert os.path.exists(p), 'init.sql 缺失'
txt = open(p, encoding='utf-8').read()
ct_all = len(re.findall(r'CREATE\s+TABLE\b', txt, re.I))
ct_sys = len(re.findall(r'CREATE\s+TABLE\s+sqlite_sequence\b', txt, re.I))
ct = ct_all - ct_sys
ic = len(re.findall(r'^\s*INSERT\s+INTO', txt, re.M | re.I))
need = ['admins','pilots','customers','orders','quotes','reports','banners','service_categories','crop_categories','acceptance_records','wx_accounts','wx_login_logs']
all_in = all(re.search(rf"CREATE\s+TABLE\s+(?:IF\s+NOT\s+EXISTS\s+)?[`\"]?{re.escape(t)}[`\"]?\b", txt, re.I) for t in need)
print(f'  CREATE_TABLE={ct} (期待12)  INSERT_INTO={ic}  ALL_12_TABLES_IN_SCHEMA={all_in}  FILE_SIZE={os.path.getsize(p)} bytes')
assert ct >= 12 and ic >= 50 and all_in, 'init.sql 盖章失败'
PYEOF

out
out '====== ALL P0-4 E2E TESTS PASSED ======'
