import Taro from '@tarojs/taro';

export type UserRole = 'customer' | 'pilot';

const ROLE_STORAGE_KEY = 'nongfeixia_user_role';

export const getUserRole = (): UserRole => {
  try {
    const stored = Taro.getStorageSync(ROLE_STORAGE_KEY);
    if (stored === 'pilot' || stored === 'customer') return stored;
  } catch (error) {
    // ignore
  }
  return 'customer';
};

export const setUserRole = (role: UserRole) => {
  try {
    Taro.setStorageSync(ROLE_STORAGE_KEY, role);
  } catch (error) {
    // ignore
  }
};
