import React, { useEffect, useRef } from 'react';
import Taro, { useDidShow, useDidHide } from '@tarojs/taro';
import { useCustomerStore } from '@/store/useCustomerStore';
import { getSelectedRole } from '@/utils/wechat-auth';
import './app.scss';

let booted = false;
let lastEnsureAt = 0;
const FORCE_REFRESH_MS = 15 * 60 * 1000;

function safeGetCurrentPage(): string {
  try {
    if (typeof Taro !== 'object' || !Taro) return '';
    if (typeof Taro.getCurrentPages !== 'function') return '';
    const pages = Taro.getCurrentPages?.() || [];
    const last = (pages as any[])[(pages as any[]).length - 1];
    return ((last as any)?.route || '').replace(/^\//, '');
  } catch {
    return '';
  }
}

function App(props: any) {
  const init = useCustomerStore(s => s.init);
  const me = useCustomerStore(s => s.me);
  const rateLimitRef = useRef<{ lastInitAt: number; lastReLaunchAt: number }>({ lastInitAt: 0, lastReLaunchAt: 0 });

  const goSelectRoleIfNeeded = React.useCallback(() => {
    const now = Date.now();
    if (now - (rateLimitRef.current.lastReLaunchAt || 0) < 1500) return;
    const role = getSelectedRole();
    const current = safeGetCurrentPage();
    const mismatchRole = !role || (!!me && !!me.userType && me.userType !== role);
    if (mismatchRole) {
      if (current !== 'pages/select-role/index') {
        try {
          rateLimitRef.current.lastReLaunchAt = now;
          Taro.reLaunch({ url: '/pages/select-role/index' });
        } catch {}
      }
      return true;
    }
    if (current === 'pages/select-role/index') return true;
    return false;
  }, [me]);

  useEffect(() => {
    booted = true;
    try {
      if (goSelectRoleIfNeeded()) return;
      const now = Date.now();
      if (now - (rateLimitRef.current.lastInitAt || 0) < 1200) return;
      rateLimitRef.current.lastInitAt = now;
      init({ force: true }).catch(() => {});
    } catch {}
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useDidShow(() => {
    try {
      if (goSelectRoleIfNeeded()) return;
      const now = Date.now();
      if (now - (rateLimitRef.current.lastInitAt || 0) < 1200) return;
      const needsForce = !lastEnsureAt || (now - lastEnsureAt) > FORCE_REFRESH_MS;
      lastEnsureAt = now;
      rateLimitRef.current.lastInitAt = now;
      init({ force: needsForce }).catch(() => {});
    } catch {}
  });

  useDidHide(() => {});

  try {
    return props?.children ?? null;
  } catch {
    return null;
  }
}

export default App;
