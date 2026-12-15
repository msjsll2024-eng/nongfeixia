import { defineConfig, loadEnv } from 'vite';
import uni from '@dcloudio/vite-plugin-uni';
import replace from '@rollup/plugin-replace';

export default defineConfig(({ mode }) => {
  // 按环境加载 .env / .env.development / .env.production（不再写死任何域名/AppID）
  const env = loadEnv(mode, process.cwd(), '');
  const IS_PROD_BUILD = mode === 'production';
  const pick = (...keys: string[]): string =>
    keys.map((k) => env[k]).find((v) => v && String(v).trim()) || '';

  const ENV_API_BASE = pick('VITE_API_BASE', 'TARO_APP_API_BASE');
  // 生产包必须显式配置线上 HTTPS 域名，否则直接构建失败，避免误把本地地址打进线上包
  if (IS_PROD_BUILD && !/^https:\/\//.test(ENV_API_BASE)) {
    throw new Error(
      '[nfx-mini] 生产构建缺少合法接口域名：请在 .env.production 配置 VITE_API_BASE=https://<域名>',
    );
  }
  const FINAL_API_BASE = ENV_API_BASE || 'http://127.0.0.1:3001';

  const LAN_IP = pick('VITE_LAN_IP', 'TARO_APP_LAN_IP') || '127.0.0.1';
  const FINAL_APPID = pick('VITE_APPID', 'TARO_APP_APPID');
  const FINAL_PILOT_APPID = pick('VITE_PILOT_APPID', 'TARO_APP_PILOT_APPID') || FINAL_APPID;
  const FINAL_NODE_ENV = mode;

  return {
    plugins: [
      replace({
        preventAssignment: true,
        values: {
          '__VITE_API_BASE__': JSON.stringify(FINAL_API_BASE).replace(/^"|"$/g, ''),
          '__VITE_LAN_IP__': JSON.stringify(LAN_IP).replace(/^"|"$/g, ''),
          '__VITE_APPID__': JSON.stringify(FINAL_APPID).replace(/^"|"$/g, ''),
          '__VITE_PILOT_APPID__': JSON.stringify(FINAL_PILOT_APPID).replace(/^"|"$/g, ''),
          '__VITE_NODE_ENV__': JSON.stringify(FINAL_NODE_ENV).replace(/^"|"$/g, ''),
        },
      }),
      uni(),
    ],
    resolve: {
      alias: {
        '@': '/src',
      },
    },
    define: {
      __APP_INFO__: JSON.stringify({
        name: '叫个飞手',
        version: '1.0.0',
        buildAt: Date.now(),
        lanIp: LAN_IP,
        apiBase: FINAL_API_BASE,
        appid: FINAL_APPID,
      }),
    },
    server: {
      port: 5174,
      host: true,
    },
  };
});
