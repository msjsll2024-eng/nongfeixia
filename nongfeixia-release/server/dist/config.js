"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.config = void 0;
/**
 * 统一配置中心（后端唯一的配置读取入口）
 *
 * 所有环境相关配置（服务端口、MySQL、Redis、JWT、微信小程序）均从这里读取，
 * 代码中不再写死任何生产环境的地址/账号/密码。
 *
 * 加载顺序（后者覆盖前者，按 NODE_ENV 自动切换）：
 *   .env  →  .env.local  →  .env.<NODE_ENV>  →  .env.<NODE_ENV>.local
 *
 * 例：NODE_ENV=production 时最终生效的是 .env + .env.production
 */
const fs_1 = __importDefault(require("fs"));
const path_1 = __importDefault(require("path"));
const dotenv_1 = __importDefault(require("dotenv"));
const NODE_ENV = (process.env.NODE_ENV || 'development').trim();
const IS_PROD = NODE_ENV === 'production';
// dist/config.js → apps/server；tsx src/config.ts → apps/server，两者都指向工程根目录
const ENV_DIR = path_1.default.resolve(__dirname, '..');
const ENV_FILES = ['.env', '.env.local', `.env.${NODE_ENV}`, `.env.${NODE_ENV}.local`];
const LOADED_ENV_FILES = [];
for (const file of ENV_FILES) {
    const filePath = path_1.default.join(ENV_DIR, file);
    if (fs_1.default.existsSync(filePath)) {
        dotenv_1.default.config({ path: filePath, override: true });
        LOADED_ENV_FILES.push(file);
    }
}
const str = (v, def = '') => (v ?? def).trim();
const num = (v, def) => {
    const n = Number(v);
    return Number.isFinite(n) ? n : def;
};
const opt = (v) => {
    const s = (v ?? '').trim();
    return s || undefined;
};
exports.config = {
    env: NODE_ENV,
    isProduction: IS_PROD,
    loadedEnvFiles: LOADED_ENV_FILES,
    server: {
        port: num(process.env.PORT, 3001),
        host: str(process.env.HOST, IS_PROD ? '127.0.0.1' : '0.0.0.0'),
    },
    mysql: {
        host: str(process.env.MYSQL_HOST, '127.0.0.1'),
        port: num(process.env.MYSQL_PORT, 3306),
        user: str(process.env.MYSQL_USER, 'root'),
        password: str(process.env.MYSQL_PASSWORD),
        database: str(process.env.MYSQL_DATABASE, 'feishou'),
        // 驱动层字符集固定 utf8mb4（项目硬约束），其余连接信息全部走 .env
        charset: 'utf8mb4',
        socket: opt(process.env.MYSQL_SOCKET),
        localAddress: opt(process.env.MYSQL_LOCAL_ADDRESS),
        connectionLimit: num(process.env.MYSQL_CONN_LIMIT, 20),
        useSsl: str(process.env.MYSQL_USE_SSL) === '1',
    },
    redis: {
        host: str(process.env.REDIS_HOST, '127.0.0.1'),
        port: num(process.env.REDIS_PORT, 6379),
        db: num(process.env.REDIS_DB, 0),
        password: str(process.env.REDIS_PASSWORD),
        prefix: str(process.env.REDIS_PREFIX, 'nfx:'),
        socket: opt(process.env.REDIS_SOCKET),
    },
    jwt: {
        adminSecret: str(process.env.JWT_ADMIN_SECRET, IS_PROD ? '' : 'dev_admin_secret_change_me'),
        miniSecret: str(process.env.JWT_MINI_SECRET, IS_PROD ? '' : 'dev_mini_secret_change_me'),
        adminExpiresIn: str(process.env.JWT_ADMIN_EXPIRES_IN, '7d'),
        miniExpiresIn: str(process.env.JWT_MINI_EXPIRES_IN, '7d'),
    },
    wechat: {
        customerAppId: str(process.env.WECHAT_CUSTOMER_APPID),
        customerAppSecret: str(process.env.WECHAT_CUSTOMER_APPSECRET),
        pilotAppId: str(process.env.WECHAT_PILOT_APPID),
        pilotAppSecret: str(process.env.WECHAT_PILOT_APPSECRET),
        subscribeOrderTemplate: str(process.env.WECHAT_SUBSCRIBE_ORDER_TEMPLATE, 'zMGDM4XiC2f7097J0IDlm104N-f1KqIESwbna7CQic8'),
        miniprogramState: str(process.env.WECHAT_MINIPROGRAM_STATE, 'formal'),
    },
    map: {
        tencentKey: str(process.env.TENCENT_MAP_KEY),
    },
    speech: {
        tencentSecretId: str(process.env.TENCENTCLOUD_SECRET_ID),
        tencentSecretKey: str(process.env.TENCENTCLOUD_SECRET_KEY),
        engineType: str(process.env.TENCENT_ASR_ENGINE, '16k_zh'),
    },
};
/** 生产环境下必须显式配置的敏感项（缺失则拒绝启动，避免静默使用错误的默认值） */
function assertProductionConfig() {
    if (!IS_PROD)
        return;
    const missing = [];
    if (!exports.config.jwt.adminSecret)
        missing.push('JWT_ADMIN_SECRET');
    if (!exports.config.jwt.miniSecret)
        missing.push('JWT_MINI_SECRET');
    if (!exports.config.mysql.password)
        missing.push('MYSQL_PASSWORD');
    if (missing.length) {
        throw new Error(`[config] 生产环境缺少必填配置：${missing.join(', ')}；` +
            `请在 apps/server/.env.production（服务器为 /srv/nongfeixia/server/.env.production）中配置后重启服务`);
    }
}
assertProductionConfig();
console.log(`[config] NODE_ENV=${NODE_ENV} 已加载配置：${LOADED_ENV_FILES.join(', ') || '(无)'}`);
exports.default = exports.config;
