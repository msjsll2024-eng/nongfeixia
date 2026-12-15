import 'dotenv/config';
import db from '@/db';
import dayjs from 'dayjs';
const now = () => new Date().toISOString().slice(11,23);
(async () => {
  // 直接 connectPool，不做 create db + ensureSchema（因为表已经建了，且是 5.7）
  console.log(`[${now()}] MySQL5.7: ${process.env.MYSQL_HOST}:${process.env.MYSQL_PORT} user=${process.env.MYSQL_USER} db=${process.env.MYSQL_DATABASE}`);
  console.log(`[${now()}] Redis:     ${process.env.REDIS_HOST}:${process.env.REDIS_PORT} db=${process.env.REDIS_DB}`);
  try {
    const ver: any = await db.queryOne("SHOW VARIABLES LIKE 'version'");
    console.log(`[${now()}] ✅ MySQL OK：version=${ver?.Value || '?'}`);
    const tables = (await db.query(`SHOW FULL TABLES WHERE Table_type='BASE TABLE'`) as any[]).map(r => Object.values(r)[0]).sort();
    console.log(`[${now()}] 表数量=${tables.length}，表：${tables.join(', ')}`);
    // 演示数据行数
    const [a,p,c,o,q,r,b,sc,cc,ar,wa,wl,wp] = await Promise.all([
      db.queryOne('SELECT COUNT(1) n FROM admins'),
      db.queryOne('SELECT COUNT(1) n FROM pilots'),
      db.queryOne('SELECT COUNT(1) n FROM customers'),
      db.queryOne('SELECT COUNT(1) n FROM orders'),
      db.queryOne('SELECT COUNT(1) n FROM quotes'),
      db.queryOne('SELECT COUNT(1) n FROM reports'),
      db.queryOne('SELECT COUNT(1) n FROM banners'),
      db.queryOne('SELECT COUNT(1) n FROM service_categories'),
      db.queryOne('SELECT COUNT(1) n FROM crop_categories'),
      db.queryOne('SELECT COUNT(1) n FROM acceptance_records'),
      db.queryOne('SELECT COUNT(1) n FROM wx_accounts'),
      db.queryOne('SELECT COUNT(1) n FROM wx_login_logs'),
      db.queryOne('SELECT COUNT(1) n FROM wx_phone_binds'),
    ]);
    console.log(`[${now()}] 行数：admins=${a?.n} pilots=${p?.n} customers=${c?.n} orders=${o?.n} quotes=${q?.n} reports=${r?.n} banners=${b?.n} services=${sc?.n} crops=${cc?.n} acc_records=${ar?.n} wx_accounts=${wa?.n} wx_login_logs=${wl?.n} phone_binds=${wp?.n}`);
  } catch (e: any) {
    console.error(`[${now()}] ❌ MySQL FAIL：${e.code || ''} ${e.message}`);
    process.exitCode = 1;
  }
  try {
    const pong = await db.Cache.ping();
    console.log(`[${now()}] ✅ Redis：PING=${pong ? 'PONG' : 'offline'}`);
    const k = '__nfx_conn_ok__';
    await db.Cache.set(k, String(dayjs().valueOf()), 10);
    const v = await db.Cache.get<string>(k);
    console.log(`[${now()}] Redis SET/GET OK：key=${k} value=${v}`);
  } catch (e: any) {
    console.error(`[${now()}] ❌ Redis FAIL：${e.message}`);
    process.exitCode = 1;
  }
  process.exit(0);
})();
