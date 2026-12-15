import React, { useEffect, useMemo, useState } from 'react';
import { Button, Input, Text, View } from '@tarojs/components';
import Taro, { useDidShow } from '@tarojs/taro';
import { useCustomerStore } from '@/store/useCustomerStore';
import { ORDER_FILTER_STORAGE_KEY } from '@/utils/order';
import styles from './index.module.scss';

type ProfileTabKey = 'profile' | 'fields' | 'orders' | 'coupon';

const profileTabs: Array<{ key: ProfileTabKey; label: string }> = [
  { key: 'profile', label: '个人信息' },
  { key: 'fields', label: '我的地块' },
  { key: 'orders', label: '我的任务' },
  { key: 'coupon', label: '卡券' },
];

let profileLastEnsure = 0;
const PROFILE_ENSURE_INTERVAL = 8 * 60 * 1000;

const ProfilePage: React.FC = () => {
  const [currentTab, setCurrentTab] = useState<ProfileTabKey>('profile');
  const [nickname, setNickname] = useState('');
  const [phone, setPhone] = useState('');
  const [region, setRegion] = useState('');
  const [gender, setGender] = useState<0 | 1 | 2>(0);
  const [saving, setSaving] = useState(false);
  const [bindingPhone, setBindingPhone] = useState(false);
  const [logging, setLogging] = useState(false);
  const { orders, me, updateProfile, bindPhone } = useCustomerStore();

  const isAuthed = Boolean(me && (typeof me.id === 'number' ? me.id > 0 : Boolean(me.id)) && me.openid);

  const doLogin = async (opts?: { force?: boolean }) => {
    if (logging) return;
    setLogging(true);
    try {
      const now = Date.now();
      const force = opts?.force || !isAuthed || !profileLastEnsure || (now - profileLastEnsure) > PROFILE_ENSURE_INTERVAL;
      profileLastEnsure = now;
      await useCustomerStore.getState().ensureMe('customer', force);
    } finally {
      setLogging(false);
    }
    const m = useCustomerStore.getState().me || {};
    setNickname(String(m.nickname || m.nick_name || m.name || ''));
    setPhone(String(m.phone || m.mobile || ''));
    setRegion(String(m.region || m.location || ''));
    setGender(typeof m.gender === 'number' ? (m.gender as 0 | 1 | 2) : 0);
  };

  useEffect(() => {
    const m = useCustomerStore.getState().me || {};
    setNickname(String(m.nickname || m.nick_name || m.name || ''));
    setPhone(String(m.phone || m.mobile || ''));
    setRegion(String(m.region || m.location || ''));
    setGender(typeof m.gender === 'number' ? (m.gender as 0 | 1 | 2) : 0);
    doLogin({ force: !isAuthed }).catch(() => {});
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useDidShow(() => {
    if (!isAuthed) return doLogin({ force: true }).catch(() => {});
  });

  const userInfo = useMemo(() => {
    const displayName = (nickname || me?.nickname || me?.nick_name || me?.name || (isAuthed ? '未设置昵称' : '请先登录')).trim();
    const openid = me?.openid || me?.wechat_openid || '';
    const regionVal = (region || me?.region || me?.location || (isAuthed ? '未设置地区' : '—')).trim();
    const phoneVal = (phone || me?.phone || me?.mobile || (isAuthed ? '未绑定手机' : '—')).trim();
    const initial = displayName.charAt(0) || (isAuthed ? '农' : '登');
    return {
      nickname: displayName,
      openid: openid || '',
      region: regionVal,
      phone: phoneVal,
      initial,
      maskedOpenid: openid ? openid.slice(0, 8) + '...' : (isAuthed ? '—' : '未登录'),
      hasPhone: Boolean((phone || me?.phone || me?.mobile) && (phone || me?.phone || me?.mobile) !== '未绑定手机' && (phone || me?.phone || me?.mobile) !== '—'),
    };
  }, [me, nickname, phone, region, isAuthed]);

  const stats = useMemo(
    () => ({
      total: orders.length,
      fields: 3,
      coupons: 4,
    }),
    [orders],
  );

  const openOrdersPage = () => {
    Taro.setStorageSync(ORDER_FILTER_STORAGE_KEY, 'all');
    Taro.switchTab({ url: '/pages/orders/index' });
  };

  const handleTabClick = (tabKey: ProfileTabKey) => {
    if (tabKey === 'orders') {
      openOrdersPage();
      return;
    }
    setCurrentTab(tabKey);
  };

  const handleSave = async () => {
    if (saving) return;
    setSaving(true);
    try {
      await updateProfile({
        nickname: nickname.trim(),
        phone: phone.trim(),
        region: region.trim(),
        gender,
      });
    } catch (e: any) {
      Taro.showToast({ title: e?.message || '保存失败', icon: 'none' });
    } finally {
      setSaving(false);
    }
  };

  const onGetPhone = async (e: any) => {
    if (bindingPhone) return;
    const detail = e?.detail || {};
    const errMsg = String(detail.errMsg || '');
    if (errMsg && !errMsg.includes('ok')) {
      if (errMsg.includes('deny') || errMsg.includes('cancel')) {
        Taro.showToast({ title: '已取消授权', icon: 'none' });
      } else {
        Taro.showToast({ title: '授权失败', icon: 'none' });
      }
      return;
    }
    const code = String(detail.code || detail.phoneCode || '');
    if (!code) {
      Taro.showToast({ title: '授权失败，请重试', icon: 'none' });
      return;
    }
    setBindingPhone(true);
    try {
      const newPhone = await bindPhone(code);
      if (newPhone) setPhone(newPhone);
    } finally {
      setBindingPhone(false);
    }
  };

  return (
    <View className={styles.page}>
      <View className={styles.topSection}>
        <View className={styles.heroCard}>
          <View className={styles.heroTop}>
            <View className={styles.avatar}>
              <Text className={styles.avatarText}>{userInfo.initial}</Text>
            </View>
            <View className={styles.heroInfo}>
              <View className={styles.nameRow}>
                <Text className={styles.name}>{userInfo.nickname}</Text>
                {isAuthed ? (
                  <View className={styles.bindBadge}>
                    <Text className={styles.bindBadgeText}>微信绑定</Text>
                  </View>
                ) : null}
              </View>
              <Text className={styles.desc}>
                {isAuthed ? `微信ID: ${userInfo.maskedOpenid} · ${userInfo.region}` : '还未登录，请先微信登录授权'}
              </Text>
              <Text className={styles.desc}>
                {isAuthed ? `手机: ${userInfo.phone}` : (logging ? '登录授权中…' : '点击右侧按钮登录')}
              </Text>
            </View>
          </View>
          {isAuthed ? (
            <Text className={styles.heroArrow}>›</Text>
          ) : (
            <View
              className={styles.loginBtnSmall}
              onClick={() => doLogin()}
            >
              <Text className={styles.loginBtnSmallText}>
                {logging ? '登录中' : '立即登录'}
              </Text>
            </View>
          )}
        </View>

        <View className={styles.statsCard}>
          <View className={styles.statItem} onClick={openOrdersPage}>
            <Text className={styles.statValue}>{stats.total}</Text>
            <Text className={styles.statLabel}>累计任务</Text>
          </View>
          <View className={styles.statItem}>
            <Text className={styles.statValue}>{stats.fields}</Text>
            <Text className={styles.statLabel}>我的地块</Text>
          </View>
          <View className={styles.statItem}>
            <Text className={styles.statValue}>{stats.coupons}</Text>
            <Text className={styles.statLabel}>可用卡券</Text>
          </View>
        </View>
      </View>

      <View className={styles.contentSection}>
        <View className={styles.tabBar}>
          {profileTabs.map(item => {
            const isActive = item.key === currentTab;
            return (
              <View
                key={item.key}
                className={[styles.tabItem, isActive ? styles.tabItemActive : ''].join(' ')}
                onClick={() => handleTabClick(item.key)}
              >
                <Text className={[styles.tabText, isActive ? styles.tabTextActive : ''].join(' ')}>
                  {item.label}
                </Text>
              </View>
            );
          })}
        </View>

        <View className={styles.card}>
          {currentTab === 'profile' ? (
            isAuthed ? (
              <>
                {!userInfo.hasPhone ? (
                  <View className={styles.phoneTipBox}>
                    <View className={styles.phoneTipLeft}>
                      <View className={styles.phoneIcon} />
                      <View style={{ marginLeft: '16rpx' }}>
                        <Text className={styles.phoneTipTitle}>未绑定微信手机号</Text>
                        <Text className={styles.phoneTipDesc}>登录后绑定，飞手可直接联系</Text>
                      </View>
                    </View>
                    <Button
                      openType='getPhoneNumber'
                      onGetPhoneNumber={onGetPhone}
                      className={[styles.phoneBtn, bindingPhone ? styles.phoneBtnDisabled : ''].join(' ')}
                      loading={bindingPhone}
                      disabled={bindingPhone}
                    >
                      <Text className={styles.phoneBtnText}>一键获取</Text>
                    </Button>
                  </View>
                ) : null}
                <View className={styles.infoRow}>
                  <Text className={styles.infoLabel}>昵称</Text>
                  <Input
                    className={styles.infoInput}
                    value={nickname}
                    placeholder='请输入昵称'
                    maxlength={32}
                    onInput={e => setNickname(String(e.detail.value || ''))}
                  />
                </View>
                <View className={styles.infoRow}>
                  <Text className={styles.infoLabel}>手机号</Text>
                  <Input
                    className={styles.infoInput}
                    type='number'
                    value={phone}
                    placeholder='请输入手机号'
                    maxlength={11}
                    onInput={e => setPhone(String(e.detail.value || ''))}
                  />
                </View>
                <View className={styles.infoRow}>
                  <Text className={styles.infoLabel}>所在地区</Text>
                  <Input
                    className={styles.infoInput}
                    value={region}
                    placeholder='如：海南·三亚海棠区'
                    maxlength={64}
                    onInput={e => setRegion(String(e.detail.value || ''))}
                  />
                </View>
                <View className={styles.infoRow}>
                  <Text className={styles.infoLabel}>性别</Text>
                  <View className={styles.genderBox}>
                    {[{ k: 0, label: '未设置' }, { k: 1, label: '男' }, { k: 2, label: '女' }].map(it => (
                      <View
                        key={it.k}
                        className={[styles.genderChip, gender === it.k ? styles.genderChipActive : ''].join(' ')}
                        onClick={() => setGender(it.k as 0 | 1 | 2)}
                      >
                        <Text className={[styles.genderText, gender === it.k ? styles.genderTextActive : ''].join(' ')}>{it.label}</Text>
                      </View>
                    ))}
                  </View>
                </View>
                <View className={styles.saveBox}>
                  <View
                    className={[styles.saveBtn, saving ? styles.saveBtnDisabled : ''].join(' ')}
                    onClick={handleSave}
                  >
                    <Text className={styles.saveText}>{saving ? '保存中…' : '保存信息'}</Text>
                  </View>
                </View>
              </>
            ) : (
              <View className={styles.notLoginBox}>
                <View className={styles.notLoginIcon} />
                <Text className={styles.notLoginTitle}>还未微信登录授权</Text>
                <Text className={styles.notLoginDesc}>
                  先完成微信登录授权，才能看到个人信息、保存手机号及发布任务
                </Text>
                <View
                  className={[styles.bigLoginBtn, logging ? styles.bigLoginBtnDisabled : ''].join(' ')}
                  onClick={() => doLogin()}
                >
                  <Text className={styles.bigLoginBtnText}>
                    {logging ? '微信登录授权中…' : '立即使用微信登录'}
                  </Text>
                </View>
              </View>
            )
          ) : (
            <View className={styles.placeholderBlock}>
              <Text className={styles.placeholderTitle}>
                {currentTab === 'fields' ? '我的地块' : '卡券'}
              </Text>
              <Text className={styles.placeholderDesc}>
                {currentTab === 'fields'
                  ? '后续会在这里展示地块位置、面积和作物信息。'
                  : '后续会在这里展示优惠券、平台卡券和使用记录。'}
              </Text>
            </View>
          )}
        </View>

        <View className={styles.card}>
          <View className={styles.menuRow}>
            <Text className={styles.menuLabel}>通知设置</Text>
            <View className={styles.menuRight}>
              <Text className={styles.menuStatus}>已开启</Text>
              <Text className={styles.menuArrow}>›</Text>
            </View>
          </View>
          <View className={styles.menuRow}>
            <Text className={styles.menuLabel}>隐私设置</Text>
            <View className={styles.menuRight}>
              <Text className={styles.menuArrow}>›</Text>
            </View>
          </View>
          <View className={styles.menuRow}>
            <Text className={styles.menuLabel}>账号安全</Text>
            <View className={styles.menuRight}>
              <Text className={styles.menuArrow}>›</Text>
            </View>
          </View>
          <View className={styles.menuRow}>
            <Text className={styles.menuLabel}>联系客服</Text>
            <View className={styles.menuRight}>
              <Text className={styles.menuArrow}>›</Text>
            </View>
          </View>
        </View>
      </View>
    </View>
  );
};

export default ProfilePage;
