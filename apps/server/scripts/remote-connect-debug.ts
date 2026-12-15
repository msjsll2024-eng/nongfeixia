import 'dotenv/config';
import mysql from 'mysql2/promise';
import Redis from 'ioredis';
const now = () => new Date().toISOString().slice(11,23);
(async () => {
  // 先直连 db=feishou，不要建库
  const cfg = {
    host: process.env.MYSQL_HOST!,
    port: Number(process.env.MYSQL_PORT!),
    user: process.env.MYSQL_USER!,
    password: process.env.MYSQL_PASSWORD!,
    database: process.env.MYSQL_DATABASE!,
    connectionLimit: 2,
    charset: 'utf8mb4',
    connectTimeout: 8000,
    rowsAsArray: false,
  };
  console.log(`[${now()}] 直连 MySQL db=${cfg.database} ...`);
  try {
    const pool = mysql.createPool(cfg);
    const [rows] = await pool.query('SELECT 1 + 1 AS sum_now');
    console.log(`[${now()}] ✅ 连接OK，SELECT 1+1=`, rows);
    const [tables] = await pool.query(`SHOW FULL TABLES WHERE Table_type='BASE TABLE'`) as any;
    console.log(`[${now()}] feishou 已建表：${tables.length} 张：`);
    tables.forEach((t: any, i: number) => console.log(`   ${String(i+1).padStart(2,' ')})`, Object.values(t)[0]));
    await pool.end();
  } catch (e: any) {
    console.error(`[${now()}] ❌ MySQL 失败：err=${e.code || ''} msg=${e.message}`);
    process.exitCode = 1;
  }
  console.log(`[${now()}] 连接 Redis ...`);
  try {
    const r = new Redis({
      host: process.env.REDIS_HOST!,
      port: Number(process.env.REDIS_PORT!),
      db: Number(process.env.REDIS_DB || 0),
      password: process.env.REDIS_PASSWORD || undefined,
      keyPrefix: process.env.REDIS_PREFIX || 'nfx:',
      connectTimeout: 6000,
      lazyConnect: false,
      maxRetriesPerRequest: 1,
      retryStrategy: () => null,
    });
    const pong = await r.ping();
    console.log(`[${now()}] ✅ Redis PING=${pong}`);
    await r.set('__nfx_ping__', String(Date.now()), 'EX', 10);
    const v = await r.get('__nfx_ping__');
    console.log(`[${now()}] ✅ Redis SET/GET OK，ts=${v}`);
    await r.quit();
  } catch (e: any) {
    console.error(`[${now()}] ❌ Redis FAIL：${e.message}`);
    process.exitCode = 1;
  }
})();
