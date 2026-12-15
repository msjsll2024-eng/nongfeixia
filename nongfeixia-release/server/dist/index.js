"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const config_1 = __importDefault(require("./config.js"));
// 生产环境启动（node dist/index.js / systemd / docker entrypoint）时，注入 _moduleAliases
// 这样就不需要 tsc-alias 严格替换 dist 里的 @/（双保险：tsc-alias 跑一次 + module-alias 兜底）
try {
    // eslint-disable-next-line @typescript-eslint/no-var-requires
    require('module-alias/register');
}
catch {
    /* ignore when module-alias is missing */
}
const path_1 = __importDefault(require("path"));
const fs_1 = __importDefault(require("fs"));
const express_1 = __importDefault(require("express"));
const cors_1 = __importDefault(require("cors"));
const db_1 = __importDefault(require("./db.js"));
const auth_1 = __importDefault(require("./routes/auth.js"));
const mini_auth_1 = __importDefault(require("./routes/mini-auth.js"));
const subscribe_1 = __importDefault(require("./routes/subscribe.js"));
const pilots_1 = __importDefault(require("./routes/pilots.js"));
const pilot_organizations_1 = __importDefault(require("./routes/pilot-organizations.js"));
const customers_1 = __importDefault(require("./routes/customers.js"));
const orders_1 = __importDefault(require("./routes/orders.js"));
const preparations_1 = __importDefault(require("./routes/preparations.js"));
const quotes_1 = __importDefault(require("./routes/quotes.js"));
const reports_1 = __importDefault(require("./routes/reports.js"));
const banners_1 = __importDefault(require("./routes/banners.js"));
const dicts_1 = __importDefault(require("./routes/dicts.js"));
const upload_1 = __importDefault(require("./routes/upload.js"));
const speech_1 = __importDefault(require("./routes/speech.js"));
const stats_1 = __importDefault(require("./routes/stats.js"));
const home_1 = __importDefault(require("./routes/home.js"));
const platform_operations_1 = __importDefault(require("./routes/platform-operations.js"));
const service_organizations_1 = __importDefault(require("./routes/service-organizations.js"));
const pilot_coordinates_1 = __importDefault(require("./routes/pilot-coordinates.js"));
const farms_1 = __importDefault(require("./routes/farms.js"));
const farm_fields_1 = __importDefault(require("./routes/farm-fields.js"));
const invoices_1 = __importDefault(require("./routes/invoices.js"));
const response_1 = require("./utils/response.js");
const PORT = config_1.default.server.port;
const HOST = config_1.default.server.host;
const app = (0, express_1.default)();
app.set('trust proxy', true);
app.use((0, cors_1.default)());
app.use(express_1.default.json({ limit: '10mb' }));
app.use(express_1.default.urlencoded({ extended: true }));
const DATA_DIR = path_1.default.resolve(__dirname, '..', 'data');
const UPLOAD_DIR = path_1.default.resolve(__dirname, '..', 'uploads');
if (!fs_1.default.existsSync(UPLOAD_DIR))
    fs_1.default.mkdirSync(UPLOAD_DIR, { recursive: true });
app.use('/uploads', express_1.default.static(UPLOAD_DIR));
(async () => { try {
    await db_1.default.ensureReady();
}
catch (e) {
    console.warn('[db init warn]', e?.message || String(e));
} })();
const ASSETS_SRC_DIR = path_1.default.resolve(__dirname, '..', '..', 'customer-mini', 'src', 'assets');
const ASSETS_DIST_DIR = path_1.default.resolve(__dirname, '..', '..', 'customer-mini', 'dist', 'assets');
app.use('/assets', express_1.default.static(fs_1.default.existsSync(ASSETS_DIST_DIR) ? ASSETS_DIST_DIR : ASSETS_SRC_DIR));
app.get('/api/healthz', async (req, res) => {
    const dbOk = await (async () => { try {
        await db_1.default.query('SELECT 1 as n');
        return true;
    }
    catch {
        return false;
    } })();
    const redisPong = await db_1.default.Cache.ping();
    res.json((0, response_1.ok)({
        ts: Date.now(),
        env: process.env.NODE_ENV || 'development',
        storage: 'mysql+redis',
        mysql: dbOk ? 'ok' : 'fail',
        redis: redisPong ? 'ok' : 'offline',
        db: config_1.default.mysql.database,
    }));
});
app.use('/api/auth', auth_1.default);
app.use('/api/mini/auth', mini_auth_1.default);
app.use('/api/subscribe', subscribe_1.default);
app.use('/api/pilots', pilots_1.default);
app.use('/api/pilot-organizations', pilot_organizations_1.default);
app.use('/api/customers', customers_1.default);
app.use('/api/orders', orders_1.default);
app.use('/api/preparations', preparations_1.default);
app.use('/api/quotes', quotes_1.default);
app.use('/api/reports', reports_1.default);
app.use('/api/banners', banners_1.default);
app.use('/api/dicts', dicts_1.default);
app.use('/api/upload', upload_1.default);
app.use('/api/speech', speech_1.default);
app.use('/api/stats', stats_1.default);
app.use('/api/home', home_1.default);
app.use('/api/platform-operations', platform_operations_1.default);
app.use('/api/service-organizations', service_organizations_1.default);
app.use('/api/mini/pilots/coordinates', pilot_coordinates_1.default);
app.use('/api/farms', farms_1.default);
app.use('/api/farm-lands', farm_fields_1.default);
app.use('/api/invoices', invoices_1.default);
// Global error handler
app.use((err, req, res, next) => {
    console.error('[server error]', err);
    res.status(500).json((0, response_1.fail)(500, err?.message || 'internal server error'));
});
// Health check
app.get('/healthz', (_req, res) => { res.json((0, response_1.ok)({ status: 'ok', time: Date.now(), env: process.env.NODE_ENV || 'development' })); });
app.get('/api/healthz', (_req, res) => { res.json((0, response_1.ok)({ status: 'ok', time: Date.now(), env: process.env.NODE_ENV || 'development' })); });
const os = require('os');
function findLanIps() {
    try {
        const out = [];
        const BLACKLIST_IFACES = /^(docker0|veth|br-|virbr|vmnet|vboxnet|lxc|vnet|tun|tap|cni|flannel|cni0|kube-|vpn|wg)/i;
        const BLACKLIST_NETS = [
            (s) => /^172\.(1[6-9]|2[0-9]|3[0-1])\./.test(s), // Docker 默认 172.16.0.0/12 段
            (s) => s.startsWith('10.244.') || s.startsWith('10.96.'), // k8s 默认段
            (s) => s.startsWith('192.168.122.') || s.startsWith('192.168.106.'), // 虚拟化
            (s) => s.startsWith('100.64.'), // CGNAT 非真手机局域网
        ];
        const ifaces = os.networkInterfaces();
        for (const k of Object.keys(ifaces || {})) {
            if (BLACKLIST_IFACES.test(k))
                continue;
            for (const f of ifaces[k] || []) {
                if (f.family !== 'IPv4' || f.internal)
                    continue;
                const hit = BLACKLIST_NETS.some(fn => fn(f.address));
                if (hit)
                    continue;
                out.push(f.address);
            }
        }
        return out.sort((a, b) => (a.startsWith('192.168.') ? -1 : b.startsWith('192.168.') ? 1 : a.startsWith('10.') ? -1 : b.startsWith('10.') ? 1 : 0));
    }
    catch {
        return [];
    }
}
const LAN_IPS = findLanIps();
app.listen(PORT, HOST, () => {
    // 连接层 debug：打印 MySQL/Redis 的实际连接方式（socket vs TCP + 端口），一眼判断是否走了 docker
    const connDebug = (() => {
        const mysqlWay = config_1.default.mysql.socket
            ? `socket=${config_1.default.mysql.socket}`
            : `tcp=${config_1.default.mysql.host}:${config_1.default.mysql.port}${config_1.default.mysql.localAddress ? '@src=' + config_1.default.mysql.localAddress : ''}`;
        const redisWay = config_1.default.redis.socket
            ? `socket=${config_1.default.redis.socket}`
            : `tcp=${config_1.default.redis.host}:${config_1.default.redis.port}`;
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
