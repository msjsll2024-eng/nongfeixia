import { createPinia } from 'pinia';
import { createPersistedState } from 'pinia-plugin-persistedstate';

const pinia = createPinia();
const safeStorage = {
  getItem(key: string): string | null {
    try {
      const v = uni.getStorageSync(key);
      return (v === '' || v === undefined || v === null) ? null : String(v);
    } catch { return null; }
  },
  setItem(key: string, value: string) {
    try { uni.setStorageSync(key, value); } catch {}
  },
  removeItem(key: string) {
    try { uni.removeStorageSync(key); } catch {}
  },
};
pinia.use(createPersistedState({
  storage: safeStorage,
  auto: false,
}));
export default pinia;
