import mysql from 'mysql2/promise';
const cfgBase = {
  host: '121.41.15.234', port: 3307,
  user: 'feishou', password: 'GPCdST34APadBFYE',
  database: 'feishou', charset: 'utf8mb4',
  connectTimeout: 10000, connectionLimit: 1, dateStrings: true,
};
const now = () => new Date().toISOString().slice(11,23);
const tests = [
  ['A) 默认', {}],
  ['B) insecureAuth=true + defaultAuth=mysql_native_password', { insecureAuth: true, defaultAuth: 'mysql_native_password' }],
  ['C) enableKeepAlive', { enableKeepAlive: true, keepAliveInitialDelay: 5000 }],
];
for (const [name, patch] of tests) {
  console.log(`[${now()}] 方案 ${name}`);
  const conf = { ...cfgBase, ...patch };
  let pool;
  try {
    pool = mysql.createPool(conf);
    const t0 = Date.now();
    const [r] = await pool.query('SELECT VERSION() as v, USER() as u, DATABASE() as db');
    console.log(`[${now()}]   ✅ 成功（${Date.now()-t0}ms）:`, r[0]);
    const [tables] = await pool.query(`SHOW FULL TABLES WHERE Table_type='BASE TABLE'`);
    console.log(`[${now()}]   表数量=${tables.length}`);
    const [counts] = await pool.query(`
      SELECT 'admins' t,COUNT(1) n FROM admins UNION SELECT 'pilots',COUNT(1) FROM pilots UNION
      SELECT 'customers',COUNT(1) FROM customers UNION SELECT 'orders',COUNT(1) FROM orders UNION
      SELECT 'quotes',COUNT(1) FROM quotes UNION SELECT 'reports',COUNT(1) FROM reports UNION
      SELECT 'banners',COUNT(1) FROM banners UNION SELECT 'service_categories',COUNT(1) FROM service_categories UNION
      SELECT 'crop_categories',COUNT(1) FROM crop_categories UNION SELECT 'wx_accounts',COUNT(1) FROM wx_accounts
    `);
    console.log(`[${now()}]   表行数：`, counts);
    await pool.end();
    process.exit(0);
  } catch (e) {
    const msg = (e.message||'').split('\n')[0].slice(0, 260);
    console.log(`[${now()}]   ❌ code=${e.code || ''}  msg=${msg}`);
    try { if (pool) pool.end().catch(()=>{}); } catch {}
  }
}
