import { defineStore } from 'pinia';
import { clearToken, getToken, request, setToken, goSelectRole } from '@/utils/request';
import { showLoading, hideLoading } from '@/utils/loading';
import { VITE_APPID } from '@/utils/env';

export type UserRole = 'customer' | 'pilot' | 'manager' | 'organization';

export interface MiniUser {
  id: number;
  userType: UserRole;
  role: UserRole;
  openid: string;
  appId: string;
  nickname: string;
  avatar: string;
  phone: string;
  region: string;
  gender: number;
  certified?: number;
  hasSeenGuide?: number;
  loginCount?: number;
  firstLoginAt?: number;
  lastLoginAt?: number;
}

export interface LoginOut {
  token: string;
  expires_in: number;
  user: MiniUser;
}

let ensurePromise: Promise<MiniUser | null> | null = null;
let ensureAt = 0;
const CACHE_MS = 60 * 1000;

export const useAuthStore = defineStore('nfx-auth', {
  state: () => ({
    token: '' as string,
    me: null as MiniUser | null,
    role: '' as '' | UserRole,
    booted: false,
    isManager: false,
    isCaptain: false,
    organization: null as { id: number; name: string } | null,
    switching: false,
    _lastRoleSwitchAt: 0,
  }),
  getters: {
    isLoggedIn: (s) => !!s.token && !!s.me,
    isCustomer: (s) => s.role === 'customer',
    isPilot: (s) => s.role === 'pilot' || s.role === 'organization',
    isManagerRole: (s) => s.role === 'manager',
    isOrganizationRole: (s) => s.role === 'organization',
  },
  actions: {
    restoreFromStorage() {
      if (this.booted) return;
      try {
        const t = getToken();
        const meStr = uni.getStorageSync('nfx_me');
        const role = uni.getStorageSync('nfx_role');
        this.token = t || '';
        this.me = meStr ? (JSON.parse(meStr) as MiniUser) : null;
        this.role = (role as UserRole) || (this.me?.role as UserRole) || '';
      } catch {}
      this.booted = true;
    },
    saveMe(me: MiniUser | null) {
      this.me = me;
      try {
        if (me) uni.setStorageSync('nfx_me', JSON.stringify(me));
        else uni.removeStorageSync('nfx_me');
      } catch {}
    },
    saveRole(role: UserRole) {
      this.role = role;
      try { uni.setStorageSync('nfx_role', role); } catch {}
    },
    async loginByRole(role: UserRole, opts?: { silent?: boolean; force?: boolean }): Promise<MiniUser | null> {
      const now = Date.now();
      if (!opts?.force && now - this._lastRoleSwitchAt < 1200) return null;
      this._lastRoleSwitchAt = now;

      // 调 wx.login 拿 code（不需要 getUserProfile，微信登录本身无需弹窗授权）
      let code = '';
      try {
        const r: any = await uni.login({ provider: 'weixin' });
        code = (r && (r.code || (r as any).result?.code)) || '';
      } catch (e: any) {
        if (!opts?.silent) uni.showToast({ title: '微信登录失败: ' + ((e as any)?.errMsg || ''), icon: 'none' });
        return null;
      }
      if (!code) {
        if (!opts?.silent) uni.showToast({ title: '微信授权失败，请重试', icon: 'none' });
        return null;
      }
      const app_id = VITE_APPID && !VITE_APPID.startsWith('__VITE_') ? VITE_APPID : 'wx735e9a0ee1368fa0';
      const res = await request<LoginOut>({
        url: '/mini/auth/wechat',
        method: 'POST',
        auth: false,
        data: {
          code,
          role: role === 'organization' || role === 'manager' ? 'pilot' : role,
          app_id,
        },
        silent: opts?.silent,
      });
      if (res.code !== 0 || !res.data) return null;
      setToken(res.data.token || '');
      this.token = res.data.token || '';
      this.saveMe(res.data.user || null);
      this.saveRole((res.data.user?.role as UserRole) || role);
      return res.data.user || null;
    },
    async fetchMe(force = false): Promise<MiniUser | null> {
      if (!this.token) return null;
      const res = await request<MiniUser>({ url: '/mini/auth/me', method: 'GET', auth: true, silent: true, loading: false });
      if (res.code !== 0) {
        if (force) { clearToken(); this.token = ''; this.saveMe(null); }
        return null;
      }
      this.saveMe(res.data || null);
      return res.data || null;
    },
    async ensureLogin(force = false): Promise<MiniUser | null> {
      const now = Date.now();
      if (!force && ensurePromise && now - ensureAt < CACHE_MS) return ensurePromise;
      const exec = async () => {
        this.restoreFromStorage();
        if (this.me && !force) return this.me;
        if (!this.role) return null;
        return this.loginByRole(this.role, { silent: true }).then((u) => u || this.me);
      };
      ensureAt = now;
      ensurePromise = exec();
      ensurePromise.catch(() => { ensurePromise = null; ensureAt = 0; });
      return ensurePromise;
    },
    /** 新用户默认以农户身份进入：未登录/未选择身份时静默登录农户端，可直接发单 */
    async ensureCustomer(): Promise<boolean> {
      this.restoreFromStorage();
      if (this.isLoggedIn) return this.isCustomer;
      const user = await this.loginByRole('customer', { silent: true, force: true });
      return !!user;
    },
    async bindPhone(code: string): Promise<string | null> {
      const res = await request<{ phone: string; phoneNumber: string; countryCode: string; user: MiniUser }>({
        url: '/mini/auth/phone', method: 'POST', auth: true, data: { code },
      });
      if (res.code === 0 && res.data?.phone) {
        this.saveMe(res.data.user || null);
        return res.data.phone;
      }
      return null;
    },
    async updateProfile(patch: Partial<MiniUser>): Promise<boolean> {
      const res = await request<MiniUser>({ url: '/mini/auth/profile', method: 'PUT', auth: true, data: patch });
      if (res.code === 0) {
        const merged = { ...(this.me || {} as MiniUser), ...(res.data || patch) } as MiniUser;
        this.saveMe(merged);
        return true;
      }
      return false;
    },
    // 标记已看完引导页
    async markGuideSeen(): Promise<boolean> {
      if (!this.token) return false;
      const res = await request<{ hasSeenGuide: number }>({
        url: '/mini/auth/guide/seen', method: 'POST', auth: true, silent: true, loading: false,
      });
      if (res.code === 0 && this.me) {
        this.saveMe({ ...this.me, hasSeenGuide: 1 });
        return true;
      }
      return false;
    },
    async checkManager(): Promise<boolean> {
      if (!this.token) { this.isManager = false; return false; }
      const res = await request<{ is_manager: boolean }>({
        url: '/platform-operations/mini/check', method: 'GET', auth: true, silent: true, loading: false,
      });
      this.isManager = res.code === 0 && !!res.data?.is_manager;
      return this.isManager;
    },
    async checkCaptain(): Promise<boolean> {
      if (!this.token) { this.isCaptain = false; this.organization = null; return false; }
      const res = await request<{ is_captain: boolean; organization: { id: number; name: string } | null }>({
        url: '/service-organizations/check', auth: true, silent: true, loading: false,
      });
      this.isCaptain = res.code === 0 && !!res.data?.is_captain;
      this.organization = this.isCaptain ? res.data.organization : null;
      return this.isCaptain;
    },
    async enterOrganization() {
      if (!this.token || this.me?.userType !== 'pilot') {
        const user = await this.loginByRole('pilot');
        if (!user) return;
      }
      if (!await this.checkCaptain()) {
        uni.showToast({ title: '暂无服务组织队长权限', icon: 'none' });
        return;
      }
      this.saveRole('organization');
      uni.reLaunch({ url: '/pages/organization/index' });
    },
    enterManager() {
      this.saveRole('manager');
      try {
        uni.setStorageSync('nfx_role', 'manager');
      } catch {}
      uni.reLaunch({ url: '/pages/admin/index', fail: () => { uni.redirectTo({ url: '/pages/admin/index' }); } });
    },
    /** 直接切换身份：静默登录目标角色后进入对应工作台，不再跳转角色选择页 */
    async switchRole(next: UserRole): Promise<boolean> {
      if (this.switching) return false;
      this.switching = true;
      showLoading('切换中…');
      try {
        const loginRole: UserRole = next === 'manager' || next === 'organization' ? 'pilot' : next;
        const user = await this.loginByRole(loginRole, { silent: true, force: true });
        if (!user) {
          uni.showToast({ title: '切换失败，请检查网络后重试', icon: 'none' });
          return false;
        }

        if (next === 'manager') {
          if (!await this.checkManager()) {
            uni.showToast({ title: '当前账号没有管理员权限', icon: 'none' });
            return false;
          }
          this.enterManager();
          return true;
        }
        if (next === 'organization' && !await this.checkCaptain()) {
          uni.showToast({ title: '当前账号没有服务组织队长权限', icon: 'none' });
          return false;
        }

        this.isManager = false;
        if (next !== 'organization') this.isCaptain = false;
        ensurePromise = null;
        ensureAt = 0;
        this.saveRole(next);
        this.reLaunchHome(next);
        return true;
      } finally {
        this.switching = false;
        hideLoading();
      }
    },
    reLaunchHome(role: UserRole) {
      const url = role === 'manager'
        ? '/pages/admin/index'
        : role === 'organization'
          ? '/pages/organization/index'
          : role === 'pilot'
            ? '/pages/pilot/hall/index'
            : '/pages/farm/home/index';
      uni.reLaunch({ url, fail: () => { uni.redirectTo({ url, fail: () => {} }); } });
    },
    logout() {
      try {
        clearToken();
        uni.removeStorageSync('nfx_me');
        uni.removeStorageSync('nfx_role');
      } catch {}
      this.token = '';
      this.me = null;
      this.role = '';
      this.isCaptain = false;
      this.organization = null;
      this.isManager = false;
      ensurePromise = null;
      ensureAt = 0;
      goSelectRole(true);
    },
  },
});
