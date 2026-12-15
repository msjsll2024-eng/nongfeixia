import Taro from '@tarojs/taro';
import { TARO_APP_API_BASE, TARO_APP_LAN_IP } from '@/utils/env';

const FALLBACK_LAN: string = (typeof TARO_APP_LAN_IP === 'string' && TARO_APP_LAN_IP && !TARO_APP_LAN_IP.startsWith('__')) ? TARO_APP_LAN_IP : '';
const FALLBACK_BASE: string = (typeof TARO_APP_API_BASE === 'string' && TARO_APP_API_BASE && !TARO_APP_API_BASE.startsWith('__'))
  ? TARO_APP_API_BASE
  : (FALLBACK_LAN ? `http://${FALLBACK_LAN}:3001` : 'http://localhost:3001');
const API_BASE: string = FALLBACK_BASE;

const TOKEN_KEY = 'ngfx_mini_token';
const USER_KEY = 'ngfx_mini_user';

export const API_BASE_URL = API_BASE;

export const getToken = (): string => {
  try { return Taro.getStorageSync(TOKEN_KEY) || ''; } catch { return ''; }
};
export const setToken = (t: string) => { try { Taro.setStorageSync(TOKEN_KEY, t); } catch {} };
export const clearToken = () => { try { Taro.removeStorageSync(TOKEN_KEY); } catch {} };
export const getLocalUser = (): any => { try { return Taro.getStorageSync(USER_KEY) || null; } catch { return null; } };
export const setLocalUser = (u: any) => { try { Taro.setStorageSync(USER_KEY, u); } catch {} };
export const clearLocalUser = () => { try { Taro.removeStorageSync(USER_KEY); } catch {} };

export interface ApiResult<T = any> {
  code: number;
  msg: string;
  data: T;
}

const maskCode = (c: any) => {
  if (!c || typeof c !== 'string' || c.length < 10) return c;
  return c.slice(0, 4) + '***' + c.slice(-4);
};

export async function request<T = any>(options: {
  url: string;
  method?: 'GET' | 'POST' | 'PUT' | 'DELETE' | 'PATCH';
  data?: any;
  header?: Record<string, string>;
  auth?: boolean;
  silent?: boolean;
}): Promise<ApiResult<T>> {
  const { url, method = 'GET', data, header = {}, auth = true, silent = false } = options;
  const realHeader: Record<string, string> = { 'Content-Type': 'application/json', ...(header || {}) };
  if (auth) {
    const t = getToken();
    if (t) realHeader.Authorization = `Bearer ${t}`;
  }
  const isAbsolute = typeof url === 'string' && (url.indexOf('http://') === 0 || url.indexOf('https://') === 0);
  const finalUrl: string = isAbsolute ? url : `${API_BASE}/api${url}`;
  if (!silent) {
    try {
      console.info('[REQ]', {
        method,
        url: finalUrl,
        body: data && typeof data === 'object' ? { ...data, code: maskCode((data as any).code || (data as any).Code) } : data,
      });
    } catch {}
  }
  try {
    const res = await Taro.request<any>({
      url: finalUrl,
      method,
      data,
      header: realHeader,
      timeout: 20000,
    });
    const body: ApiResult<T> = ((res && res.data) || { code: -1, msg: '无响应', data: null as any }) as ApiResult<T>;
    if (!silent) {
      try {
        console.info('[RES]', {
          url: finalUrl,
          code: body.code,
          msg: body.msg || '',
          hasData: body.data !== undefined && body.data !== null,
        });
      } catch {}
    }
    if (body.code === 0 || (typeof body.code === 'number' && body.code > 0 && body.code < 300)) return body;
    if (body.code === 40101 || body.code === 401) {
      clearToken();
      clearLocalUser();
      if (!silent) {
        try { Taro.showToast({ title: '请先登录', icon: 'none' }); } catch {}
      }
      return Promise.reject(body);
    }
    if (!silent) {
      try { Taro.showToast({ title: (body.msg || '请求失败').slice(0, 22), icon: 'none' }); } catch {}
    }
    return Promise.reject(body);
  } catch (e: any) {
    const rawMsg = typeof e === 'object' && e ? (e.errMsg as string | undefined) || (e.message as string | undefined) || String(e) : String(e || '');
    const errMsg = rawMsg || '网络异常';
    if (!silent) {
      try {
        console.info('[ERR]', { url: finalUrl, method, err: errMsg });
      } catch {}
    }
    if (!silent) {
      let tip: string = errMsg || '网络异常';
      const urlHit = typeof finalUrl === 'string' && (finalUrl.indexOf('127.0.0.1') >= 0 || finalUrl.indexOf('localhost') >= 0);
      if (urlHit) {
        tip = FALLBACK_LAN
          ? `真机预览无法访问 localhost，请手机与电脑同WiFi，并把 API_BASE 设为 http://${FALLBACK_LAN}:3001`
          : '真机预览无法访问 localhost，请设置电脑局域网 IP 到 TARO_APP_API_BASE 后重新编译';
      } else if (typeof errMsg === 'string' && (errMsg.indexOf('fail u') >= 0 || errMsg.indexOf('url not in domain list') >= 0)) {
        tip = '小程序请求域名受限：请勾选 不校验合法域名/TLS 或把 API 域名加到微信公众平台 request 合法域名';
      }
      if (tip.length > 48) tip = tip.slice(0, 46) + '…';
      try { Taro.showToast({ title: tip, icon: 'none', duration: 3000 }); } catch {}
    }
    return Promise.reject(e);
  }
}
