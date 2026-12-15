import { defineStore } from 'pinia';
import { login as apiLogin, changePassword as apiChangePassword } from '@/api/auth';

interface AuthState {
  token: string;
  admin: any;
}

export const useAuthStore = defineStore('auth', {
  state: (): AuthState => ({
    token: '',
    admin: null as any,
  }),
  getters: {
    isLoggedIn: (s) => !!s.token,
    nickname: (s) => s.admin?.nickname || s.admin?.username || '管理员',
    avatar: (s) => s.admin?.avatar || '',
  },
  actions: {
    async login(username: string, password: string) {
      const r = await apiLogin(username, password);
      this.token = r.token;
      this.admin = r.admin;
      return r;
    },
    setAdmin(admin: any) { this.admin = admin; },
    async changePassword(oldPwd: string, newPwd: string) {
      return apiChangePassword(oldPwd, newPwd);
    },
    logout() {
      this.token = '';
      this.admin = null;
    },
  },
  persist: {
    key: 'admin_auth_v1',
    paths: ['token', 'admin'],
  },
});
