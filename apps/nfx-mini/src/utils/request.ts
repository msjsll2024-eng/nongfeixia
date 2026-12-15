import { VITE_API_BASE } from './env';
import { showLoading, hideLoading } from './loading';

const PLACEHOLDER_PREFIX = '__VITE_';
const DEFAULT_LOCAL_BASE = 'http://127.0.0.1:3001';
const FALLBACK_BASE = (VITE_API_BASE && !VITE_API_BASE.startsWith(PLACEHOLDER_PREFIX))
  ? VITE_API_BASE
  : DEFAULT_LOCAL_BASE;

const PLATFORM = 'unknown';

const RESOLVED_BASE = (/^https?:\/\//.test(FALLBACK_BASE) ? FALLBACK_BASE : DEFAULT_LOCAL_BASE).replace(/\/$/, '');

const CANDIDATE_BASES: string[] = [RESOLVED_BASE].filter(Boolean);

const API_BASE = CANDIDATE_BASES[0];

export function fullUrl(url: string): string {
  if (!url) return '';
  if (/^https?:\/\//.test(url)) return url;
  if (url.startsWith('//')) return `https:${url}`;
  const base = API_BASE.replace(/\/$/, '');
  const path = url.startsWith('/') ? url : `/${url}`;
  return base + path;
}

export { PLATFORM, API_BASE, CANDIDATE_BASES };

export interface ApiResult<T> {
  code: number;
  msg: string;
  data: T;
}

const TOKEN_KEY = 'nfx_mini_token';

export const getToken = (): string => {
  try {
    const v = uni.getStorageSync(TOKEN_KEY);
    return typeof v === 'string' ? v : '';
  } catch {
    return '';
  }
};

export const setToken = (t: string) => {
  try { uni.setStorageSync(TOKEN_KEY, t || ''); } catch {}
};

export const clearToken = () => {
  try { uni.removeStorageSync(TOKEN_KEY); } catch {}
};

let lastInitAt = 0;
export function goSelectRole(force = false) {
  const now = Date.now();
  if (!force && now - lastInitAt < 1500) return;
  lastInitAt = now;
  try {
    setTimeout(() => {
      uni.reLaunch({ url: '/pages/select-role/index', fail: () => { uni.redirectTo({ url: '/pages/select-role/index', fail: () => {} }); } });
    }, 350);
  } catch {}
}

export interface RequestOptions {
  url: string;
  method?: 'GET' | 'POST' | 'PUT' | 'DELETE' | 'PATCH';
  data?: any;
  auth?: boolean;
  timeout?: number;
  header?: Record<string, string>;
  silent?: boolean;
  loading?: boolean;
}

export function request<T = any>(opt: RequestOptions): Promise<ApiResult<T>> {
  return new Promise((resolve) => {
    const useLoading = opt.loading !== false && !opt.silent;
    if (useLoading) showLoading();
    const token = getToken();
    const auth = opt.auth !== false;
    const header: Record<string, string> = {
      'Content-Type': 'application/json',
      ...(opt.header || {}),
    };
    if (auth && token) {
      header['Authorization'] = `Bearer ${token}`;
    }
    const method = (opt.method || 'GET').toUpperCase() as any;
    let path = opt.url || '';
    if (!/^https?:\/\//.test(path)) {
      if (!path.startsWith('/api/') && !path.startsWith('api/')) {
        path = (path.startsWith('/') ? '' : '/') + path;
        path = '/api' + path;
      }
      if (!path.startsWith('/')) path = '/' + path;
    }

    const tryRequest = (baseIdx: number) => {
      const base = CANDIDATE_BASES[baseIdx] || CANDIDATE_BASES[0];
      const url = /^https?:\/\//.test(path) ? path : base.replace(/\/$/, '') + path;
      uni.request({
        url,
        method,
        data: opt.data,
        header,
        timeout: opt.timeout || 12000,
        success: (res) => {
          if (useLoading) hideLoading();
          const code = res.statusCode;
          const body: any = res.data || {};
          if (code === 401) {
            clearToken();
            if (!opt.silent) goSelectRole();
            return resolve({ code: 401, msg: body?.msg || '未登录或登录已过期', data: null as any });
          }
          if (code >= 200 && code < 300) {
            if (body && typeof body === 'object' && typeof body.code === 'number') {
              if (body.code === 0) return resolve(body as ApiResult<T>);
              if (!opt.silent) uni.showToast({ title: body.msg || '请求失败', icon: 'none' });
              return resolve(body as ApiResult<T>);
            }
            return resolve({ code: 0, msg: 'success', data: body as T });
          }
          const msg = (body && (body.msg || body.message)) ? String(body.msg || body.message) : `HTTP ${code}`;
          if (!opt.silent) uni.showToast({ title: msg.slice(0, 24), icon: 'none' });
          return resolve({ code: code || 50001, msg, data: null as any });
        },
        fail: (e: any) => {
          // 还有候选地址 → 自动切换重试（不关闭 loading）
          if (baseIdx + 1 < CANDIDATE_BASES.length) {
            tryRequest(baseIdx + 1);
            return;
          }
          if (useLoading) hideLoading();
          // 全部失败 → 报错
          const raw = (e && (e.errMsg || e.message)) ? String(e.errMsg || e.message) : '网络错误';
          const targetHost = API_BASE.replace(/^https?:\/\//, '').replace(/\/.*$/, '');
          const title = `服务器连接失败，请检查 ${targetHost}`;
          if (!opt.silent) uni.showToast({ title: title.slice(0, 40), icon: 'none' });
          resolve({ code: 50000, msg: raw, data: null as any });
        },
      });
    };

    tryRequest(0);
  });
}
