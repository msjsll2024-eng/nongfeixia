import 'dotenv/config';
import db from '@/db';
const now = () => new Date().toISOString().slice(11,23);
(async () => {
  console.log(`[${now()}] MySQL: ${process.env.MYSQL_HOST}:${process.env.MYSQL_PORT} user=${process.env.MYSQL_USER} db=${process.env.MYSQL_DATABASE}`);
  console.log(`[${now()}] Redis: ${process.env.REDIS_HOST}:${process.env.REDIS_PORT} db=${process.env.REDIS_DB}`);
  try {
    await db.ensureReady();
    const tables = (await db.query(`SHOW TABLES`) as any[]).map((r: any) => Object.values(r)[0]).sort();
    console.log(`[${now()}] ✅ MySQL OK：${tables.length} 张表 = ${tables.join(', ')}`);
  } catch (e: any) {
    console.error(`[${now()}] ❌ MySQL FAIL：${e.message}`);
    process.exitCode = 1;
  }
  try {
    const pong = await db.Cache.ping();
    console.log(`[${now()}] ✅ Redis：PING=${pong ? 'PONG' : 'offline'}`);
  } catch (e: any) {
    console.error(`[${now()}] ❌ Redis FAIL：${e.message}`);
    process.exitCode = 1;
  }
  process.exit(0);
})();
