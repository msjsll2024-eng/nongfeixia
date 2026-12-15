import Taro from '@tarojs/taro';
import { request, setToken, setLocalUser, clearToken, clearLocalUser, getToken } from './request';
import { TARO_APP_APPID, TARO_APP_PILOT_APPID, NODE_ENV } from '@/utils/env';

export const APPID = TARO_APP_APPID || 'wx735e9a0ee1368fa0';
export const PILOT_APPID = TARO_APP_PILOT_APPID || 'wx-pilot-placeholder';

export type MiniRole = 'customer' | 'pilot';

export interface WechatUser {
  id: number;
  userType: MiniRole;
  role: MiniRole;
  openid: string;
  unionid?: string;
  nickname: string;
  avatar: string;
  phone?: string;
  region?: string;
  gender?: number;
}

const SELECTED_ROLE_KEY = 'ngfx_mini_selected_role';

export function getSelectedRole(): MiniRole {
  try {
    const v = Taro.getStorageSync(SELECTED_ROLE_KEY);
    return v === 'pilot' || v === 'customer' ? v : '' as any;
  } catch {
    return '' as any;
  }
}

export function saveSelectedRole(role: MiniRole) {
  try { Taro.setStorageSync(SELECTED_ROLE_KEY, role); } catch {}
}

function getPersistedRole(): MiniRole {
  try {
    const v = getSelectedRole();
    return v === 'pilot' || v === 'customer' ? v : 'customer';
  } catch {
    return 'customer';
  }
}

export function clearStorageLogin() {
  try { clearToken(); } catch {}
  try { clearLocalUser(); } catch {}
  try { clearMeta(); } catch {}
}

const DEV_MODE = NODE_ENV !== 'production';
const TOKEN_EXPIRES_KEY = 'ngfx_mini_token_expires_at';
const TOKEN_ISSUED_KEY = 'ngfx_mini_token_issued_at';
const SEVEN_DAYS_MS = 7 * 24 * 60 * 60 * 1000 - 5 * 60 * 1000;
const LOGIN_MIN_INTERVAL_MS = 60 * 1000;

let __inflight: Promise<WechatUser> | null = null;
let __lastLoginAt = 0;
let __lastRoleKey = '';
let __lastReturnedUser: WechatUser | null = null;

function localExpired(): boolean {
  try {
    const issued = Number(Taro.getStorageSync(TOKEN_ISSUED_KEY) || 0);
    if (!issued) return true;
    const explicitExp = Number(Taro.getStorageSync(TOKEN_EXPIRES_KEY) || 0);
    const now = Date.now();
    if (explicitExp && now >= explicitExp) return true;
    if (now - issued >= SEVEN_DAYS_MS) return true;
    return false;
  } catch {
    return true;
  }
}

function writeTokenMeta(expiresInSeconds?: number) {
  try {
    const now = Date.now();
    Taro.setStorageSync(TOKEN_ISSUED_KEY, now);
    if (Number(expiresInSeconds) > 0) {
      Taro.setStorageSync(TOKEN_EXPIRES_KEY, now + Number(expiresInSeconds) * 1000);
    } else {
      Taro.setStorageSync(TOKEN_EXPIRES_KEY, now + 7 * 24 * 60 * 60 * 1000);
    }
  } catch {}
}

function clearMeta() {
  try {
    Taro.removeStorageSync(TOKEN_ISSUED_KEY);
    Taro.removeStorageSync(TOKEN_EXPIRES_KEY);
  } catch {}
}

export async function ensureLogin(role?: MiniRole | undefined, opts: { force?: boolean; bindUserId?: number | string } = {}): Promise<WechatUser> {
  const effectiveRole: MiniRole = (role === 'pilot' || role === 'customer') ? role : getPersistedRole();
  const roleKey = effectiveRole + (opts.bindUserId ? ':' + String(opts.bindUserId) : '');
  const getLocalUser = () => {
    try { return (Taro.getStorageSync('ngfx_mini_user') || null) as WechatUser | null; } catch { return null; }
  };
  const localUser = getLocalUser();
  const hasToken = Boolean(getToken());
  const expired = localExpired();
  const now = Date.now();
  const withinMinInterval = __lastRoleKey === roleKey && __lastReturnedUser && __lastLoginAt > 0 && (now - __lastLoginAt) < LOGIN_MIN_INTERVAL_MS;

  if (!opts.force && localUser && hasToken && !expired && localUser.userType === effectiveRole) {
    __lastRoleKey = roleKey; __lastReturnedUser = localUser;
    return localUser;
  }
  if (withinMinInterval && !expired && hasToken && __lastReturnedUser && __lastReturnedUser.userType === effectiveRole) {
    return __lastReturnedUser;
  }
  if (__inflight) return __inflight;

  __inflight = (async () => {
    try {
      const appId = effectiveRole === 'customer' ? APPID : PILOT_APPID;
      if (expired || opts.force) {
        clearToken();
        clearLocalUser();
        clearMeta();
      }
      let code = '';
      try {
        const login = await Taro.login();
        code = login.code || '';
      } catch (loginErr: any) {
        const msg = (loginErr && (loginErr.errMsg || loginErr.message)) || '微信登录失败';
        throw new Error(msg.includes(':') ? msg : '微信授权失败');
      }
      if (!code) {
        throw new Error('请先完成微信授权');
      }
      const body: any = { app_id: appId, code, role: effectiveRole };
      if (opts.bindUserId) {
        body.bind_user_id = Number(opts.bindUserId);
      }

      const r = await request<any>({
        url: '/mini/auth/wechat',
        method: 'POST',
        data: body,
        auth: false,
      });
      const token: string = r.data?.token || '';
      const expiresIn = Number(r.data?.expires_in) || 7 * 24 * 3600;
      const user: WechatUser = {
        id: r.data?.user?.id,
        userType: r.data?.user?.userType || effectiveRole,
        role: r.data?.user?.role || effectiveRole,
        openid: r.data?.user?.openid,
        unionid: r.data?.user?.unionid,
        nickname: r.data?.user?.nickname || '微信用户',
        avatar: r.data?.user?.avatar || '',
        phone: r.data?.user?.phone,
        region: r.data?.user?.region,
        gender: Number(r.data?.user?.gender) || 0,
      };
      if (!token || !user?.openid) {
        throw new Error('登录失败，请重试');
      }
      setToken(token);
      setLocalUser(user);
      writeTokenMeta(expiresIn);
      __lastLoginAt = Date.now();
      __lastRoleKey = roleKey;
      __lastReturnedUser = user;
      return user;
    } finally {
      __inflight = null;
    }
  })();
  return __inflight;
}

export async function logout() {
  try {
    await request({ url: '/mini/auth/logout', method: 'POST', auth: true, silent: true });
  } catch {}
  clearToken();
  clearLocalUser();
  clearMeta();
}

export function isLoggedIn(role: MiniRole = 'customer'): boolean {
  try {
    const u = Taro.getStorageSync('ngfx_mini_user') as WechatUser | undefined | null;
    return Boolean(u && getToken() && !localExpired() && u.userType === role);
  } catch {
    return false;
  }
}
