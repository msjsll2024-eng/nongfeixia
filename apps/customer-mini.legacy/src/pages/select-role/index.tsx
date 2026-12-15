import React from 'react';
import { Button, Text, View } from '@tarojs/components';
import Taro, { useDidShow, useRouter } from '@tarojs/taro';
import styles from './index.module.scss';
import { ensureLogin, clearStorageLogin, saveSelectedRole, MiniRole } from '@/utils/wechat-auth';
import { useCustomerStore } from '@/store/useCustomerStore';

const SelectRole: React.FC = () => {
  const [loading, setLoading] = React.useState<'' | MiniRole>('');
  const router = useRouter();
  const setMe = useCustomerStore(s => s.setMe);
  const setReady = useCustomerStore(s => s.setReady);

  useDidShow(() => {
    try {
      if (typeof Taro === 'object' && Taro && typeof Taro.hideTabBar === 'function') {
        try {
          Taro.hideTabBar({ animation: false }).catch(() => {});
        } catch (_e1: any) {
          try {
            setTimeout(() => Taro.hideTabBar({ animation: false }).catch(() => {}), 180);
          } catch {}
        }
      }
    } catch {}
  });

  const handleSelect = async (role: MiniRole) => {
    if (loading) return;
    setLoading(role);
    try {
      saveSelectedRole(role);
      clearStorageLogin();
      const u = await ensureLogin(role, { force: true });
      try { setMe(u); } catch {}
      try { setReady(true); } catch {}
      const target = role === 'customer' ? '/pages/index/index' : '/pages/pilot/index';
      await new Promise<void>((resolve) => setTimeout(resolve, 260));
      const navErr: Array<(url: string) => Promise<any>> = [
        (url: string) => Taro.reLaunch({ url }),
      ];
      if (role === 'customer') nav.push((url) => Taro.switchTab({ url }));
      if (role === 'pilot') nav.push((url) => Taro.redirectTo({ url }));
      nav.push((url) => Taro.navigateTo({ url }));
      let succeeded = false;
      for (const fn of nav) {
        try {
          await fn(target);
          succeeded = true;
          break;
        } catch (_navErr: any) {
          const navMsg = String(_navErr?.errMsg || _navErr?.message || '');
          if (navMsg && !/fail u/.test(navMsg) && console.info) {
            console.info('[nav fallback skip]', navMsg.slice(0, 80));
          }
          continue;
        }
      }
      if (!succeeded) {
        try { Taro.showToast({ title: '页面跳转失败，请重试', icon: 'none', duration: 2000 }); } catch {}
      }
    } catch (e: any) {
      const loginMsg = String(e?.msg || e?.errMsg || e?.message || '登录失败，请重试');
      try { Taro.showToast({ title: loginMsg.slice(0, 14) || '登录失败', icon: 'none', duration: 2400 }); } catch {}
    } finally {
      setLoading('');
    }
  };

  return (
    <View className={styles.page}>
      <View className={styles.head}>
        <Text className={styles.title}>选择页面</Text>
        <Text className={styles.subtitle}>请选择你的身份进入平台</Text>
      </View>

      <View className={styles.body}>
        <View
          className={[styles.card, styles.cardPilot].join(' ')}
          onClick={() => handleSelect('pilot')}
        >
          <View className={styles.cardBgPilot} />
          <View className={styles.cardTop}>
            <View className={styles.droneIcon} />
          </View>
          <View className={styles.cardBtn}>
            <Text className={styles.cardBtnTitle}>我是飞手，我要招活干</Text>
            <Text className={styles.cardBtnSub}>接单 · 作业 · 结算</Text>
            {loading === 'pilot' ? <View className={styles.cardSpinner} /> : null}
          </View>
        </View>

        <View
          className={[styles.card, styles.cardCustomer].join(' ')}
          onClick={() => handleSelect('customer')}
        >
          <View className={styles.cardBgCustomer} />
          <View className={styles.cardTopRight}>
            <View className={styles.pinIcon} />
          </View>
          <View className={styles.terrace} />
          <View className={styles.cardBtn}>
            <Text className={styles.cardBtnTitle}>我是农场，我要找飞手</Text>
            <Text className={styles.cardBtnSub}>发布需求 · 快速匹配</Text>
            {loading === 'customer' ? <View className={styles.cardSpinner} /> : null}
          </View>
        </View>
      </View>

      <View className={styles.footer}>
        <View className={styles.logo} />
        <Text className={styles.brand}>叫个飞手</Text>
      </View>

      {loading ? (
        <View className={styles.loginMask}>
          <View className={styles.loginDialog}>
            <View className={styles.loginIcon} />
            <Text className={styles.loginTitle}>
              正在使用微信登录
            </Text>
            <Text className={styles.loginSub}>
              {loading === 'pilot' ? '以飞手身份进入平台…' : '以农场身份进入平台…'}
            </Text>
            <Text className={styles.loginTip}>
              微信登录授权中，请勿关闭
            </Text>
          </View>
        </View>
      ) : null}
    </View>
  );
};

export default SelectRole;
