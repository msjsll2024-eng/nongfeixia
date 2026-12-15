/**
 * 管理后台统一配置入口
 *
 * 所有环境相关配置（接口域名、本地代理目标、站点标题）都在此读取并归一化，
 * 其他模块统一从 `@/config` 取值，避免各自直接读取 import.meta.env。
 *
 * 取值来源（构建期注入）：
 *   VITE_API_BASE          → .env.production  生产接口域名
 *   VITE_DEV_PROXY_TARGET  → .env.development 本地开发 Vite 代理目标
 *   VITE_APP_TITLE         → .env             站点标题
 */
const env: Record<string, any> = (import.meta as any).env || {};

/** 去掉结尾斜杠，保证拼接路径时不会出现 `//` */
const trimSlash = (v?: string): string => String(v || '').trim().replace(/\/+$/, '');

/** 是否开发环境 */
export const IS_DEV = !!env.DEV;

/** 生产环境接口绝对域名（VITE_API_BASE） */
export const API_HOST = trimSlash(env.VITE_API_BASE);

/** 本地开发时 Vite devServer 的代理目标（VITE_DEV_PROXY_TARGET，仅开发环境有意义） */
export const DEV_PROXY_TARGET = trimSlash(env.VITE_DEV_PROXY_TARGET);

/** 开发环境对外暴露的接口地址（走 devServer 相对路径代理） */
export const DEV_API_ORIGIN = '/';

/**
 * 统一请求基地址：
 * - 开发：走 Vite 代理的相对路径 `/api`
 * - 生产：走绝对域名 `${API_HOST}/api`（未配置时回退同域相对路径）
 */
export const API_BASE_URL = IS_DEV ? '/api' : API_HOST ? `${API_HOST}/api` : '/api';

/**
 * 静态资源（图片 / 文件）绝对前缀：
 * - 开发：相对路径，交给 devServer 代理
 * - 生产：接口域名
 */
export const ASSET_BASE_URL = IS_DEV ? '' : API_HOST;

/** 站点标题 */
export const APP_TITLE = String(env.VITE_APP_TITLE || '叫个飞手管理后台');

/** 当前生效的接口来源说明（便于排查环境问题） */
export const API_ORIGIN_LABEL = IS_DEV ? DEV_PROXY_TARGET || 'localhost' : API_HOST || 'same-origin';

export default {
  IS_DEV,
  API_HOST,
  DEV_PROXY_TARGET,
  API_BASE_URL,
  ASSET_BASE_URL,
  APP_TITLE,
  API_ORIGIN_LABEL,
};
