import config from './config';
// 生产环境启动（node dist/index.js / systemd / docker entrypoint）时，注入 _moduleAliases
// 这样就不需要 tsc-alias 严格替换 dist 里的 @/（双保险：tsc-alias 跑一次 + module-alias 兜底）
try {
  // eslint-disable-next-line @typescript-eslint/no-var-requires
  require('module-alias/register');
} catch {
  /* ignore when module-alias is missing */
}
import path from 'path';
import fs from 'fs';
import express, { Request, Response } from 'express';
import cors from 'cors';
import db from '@/db';
import auth from '@/routes/auth';
import miniAuthRouter from '@/routes/mini-auth';
import subscribe from '@/routes/subscribe';
import pilots from '@/routes/pilots';
import pilotOrganizations from '@/routes/pilot-organizations';
import customers from '@/routes/customers';
import orders from '@/routes/orders';
import preparations from '@/routes/preparations';
import quotes from '@/routes/quotes';
import reports from '@/routes/reports';
import banners from '@/routes/banners';
import dicts from '@/routes/dicts';
import upload from '@/routes/upload';
import speech from '@/routes/speech';
import stats from '@/routes/stats';
import home from '@/routes/home';
import platformOperations from '@/routes/platform-operations';
import serviceOrganizations from '@/routes/service-organizations';
import pilotCoordinates from '@/routes/pilot-coordinates';
import farms from '@/routes/farms';
import farmLands from '@/routes/farm-fields';
import invoices from '@/routes/invoices';
import { fail, ok } from '@/utils/response';

const PORT = config.server.port;
const HOST: string = config.server.host;
const app = express();

app.set('trust proxy', true);
app.use(cors());
app.use(express.json({ limit: '10mb' }));
app.use(express.urlencoded({ extended: true }));

const DATA_DIR = path.resolve(__dirname, '..', 'data');
const UPLOAD_DIR = path.resolve(__dirname, '..', 'uploads');
if (!fs.existsSync(UPLOAD_DIR)) fs.mkdirSync(UPLOAD_DIR, { recursive: true });
app.use('/uploads', express.static(UPLOAD_DIR));

(async () => { try { await db.ensureReady(); } catch (e: any) { console.warn('[db init warn]', e?.message || String(e)); } })();

const ASSETS_SRC_DIR = path.resolve(__dirname, '..', '..', 'customer-mini', 'src', 'assets');
const ASSETS_DIST_DIR = path.resolve(__dirname, '..', '..', 'customer-mini', 'dist', 'assets');
app.use(
  '/assets',
  express.static(fs.existsSync(ASSETS_DIST_DIR) ? ASSETS_DIST_DIR : ASSETS_SRC_DIR),
);

app.get('/api/healthz', async (req: Request, res: Response) => {
  const dbOk = await (async () => { try { await db.query('SELECT 1 as n'); return true; } catch { return false; } })();
  const redisPong = await db.Cache.ping();
  res.json(ok({
    ts: Date.now(),
    env: process.env.NODE_ENV || 'development',
    storage: 'mysql+redis',
    mysql: dbOk ? 'ok' : 'fail',
    redis: redisPong ? 'ok' : 'offline',
    db: config.mysql.database,
  }));
});

app.use('/api/auth', auth);
app.use('/api/mini/auth', miniAuthRouter);
app.use('/api/subscribe', subscribe);
app.use('/api/pilots', pilots);
app.use('/api/pilot-organizations', pilotOrganizations);
app.use('/api/customers', customers);
app.use('/api/orders', orders);
app.use('/api/preparations', preparations);
app.use('/api/quotes', quotes);
app.use('/api/reports', reports);
app.use('/api/banners', banners);
app.use('/api/dicts', dicts);
app.use('/api/upload', upload);
app.use('/api/speech', speech);
app.use('/api/stats', stats);
app.use('/api/home', home);
app.use('/api/platform-operations', platformOperations);
app.use('/api/service-organizations', serviceOrganizations);
app.use('/api/mini/pilots/coordinates', pilotCoordinates);
app.use('/api/farms', farms);
app.use('/api/farm-lands', farmLands);
app.use('/api/invoices', invoices);

// Global error handler
app.use((err: any, req: Request, res: Response, next: express.NextFunction) => {
  console.error('[server error]', err);
  res.status(500).json(fail(500, err?.message || 'internal server error'));
});

// Health check
app.get('/healthz', (_req: Request, res: Response) => { res.json(ok({ status: 'ok', time: Date.now(), env: process.env.NODE_ENV || 'development' })); });
app.get('/api/healthz', (_req: Request, res: Response) => { res.json(ok({ status: 'ok', time: Date.now(), env: process.env.NODE_ENV || 'development' })); });

const os = require('os');
function findLanIps(): string[] {
  try {
    const out: string[] = [];
    const BLACKLIST_IFACES = /^(docker0|veth|br-|virbr|vmnet|vboxnet|lxc|vnet|tun|tap|cni|flannel|cni0|kube-|vpn|wg)/i;
    const BLACKLIST_NETS = [
      (s: string) => /^172\.(1[6-9]|2[0-9]|3[0-1])\./.test(s), // Docker 默认 172.16.0.0/12 段
      (s: string) => s.startsWith('10.244.') || s.startsWith('10.96.'), // k8s 默认段
      (s: string) => s.startsWith('192.168.122.') || s.startsWith('192.168.106.'), // 虚拟化
      (s: string) => s.startsWith('100.64.'), // CGNAT 非真手机局域网
    ];
    const ifaces = os.networkInterfaces();
    for (const k of Object.keys(ifaces || {})) {
      if (BLACKLIST_IFACES.test(k)) continue;
      for (const f of (ifaces as any)[k] || []) {
        if (f.family !== 'IPv4' || f.internal) continue;
        const hit = BLACKLIST_NETS.some(fn => fn(f.address));
        if (hit) continue;
        out.push(f.address);
      }
    }
    return out.sort((a, b) => (a.startsWith('192.168.') ? -1 : b.startsWith('192.168.') ? 1 : a.startsWith('10.') ? -1 : b.startsWith('10.') ? 1 : 0));
  } catch { return []; }
}
const LAN_IPS = findLanIps();

app.listen(PORT, HOST, () => {
  // 连接层 debug：打印 MySQL/Redis 的实际连接方式（socket vs TCP + 端口），一眼判断是否走了 docker
  const connDebug = (() => {
    const mysqlWay = config.mysql.socket
      ? `socket=${config.mysql.socket}`
      : `tcp=${config.mysql.host}:${config.mysql.port}${config.mysql.localAddress ? '@src=' + config.mysql.localAddress : ''}`;
    const redisWay = config.redis.socket
      ? `socket=${config.redis.socket}`
      : `tcp=${config.redis.host}:${config.redis.port}`;
    return `   🛢️  MySQL way:  ${mysqlWay}\n   🗄️   Redis way:  ${redisWay}`;
  })();
  const lines = [
    `🚀 叫个飞手 API 服务已启动（HOST=${HOST}）`,
    connDebug,
    `   本机健康:   GET  http://localhost:${PORT}/healthz`,
    `   代理健康:   GET  http://localhost:${PORT}/api/healthz`,
    `   后台登录:   POST http://localhost:${PORT}/api/auth/login   admin / admin123`,
    `   小程序登录: POST http://localhost:${PORT}/api/mini/auth/wechat`,
  ];
  if (LAN_IPS.length) {
    lines.push('');
    lines.push('🛰️  真机(手机同WiFi)请使用下面的局域网地址 (不要用 localhost)：');
    for (const ip of LAN_IPS) {
      lines.push(`   http://${ip}:${PORT}/api/mini/auth/wechat`);
    }
    lines.push('   ✅ 提示：若真机打不开，请关闭 macOS 「系统设置 → 网络 → 防火墙」');
  }
  lines.push('');
  console.log('\n' + lines.join('\n') + '\n');
});
