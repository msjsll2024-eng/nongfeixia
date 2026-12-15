import React, { useMemo, useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import styles from './index.module.scss';

type TabKey = 'profile' | 'fields' | 'orders' | 'coupon';

const tabs: Array<{ key: TabKey; label: string }> = [
  { key: 'profile', label: '个人信息' },
  { key: 'fields', label: '服务区域' },
  { key: 'orders', label: '接单记录' },
  { key: 'coupon', label: '卡券收益' },
];

const infoRows: Array<[string, string]> = [
  ['真实姓名', '王建军'],
  ['手机号码', '138 **** 2299'],
  ['飞手编号', 'P-SY-2024-0812'],
  ['注册时间', '2024-09-01'],
  ['所在地区', '海南省·三亚市'],
  ['所属组织', '农飞侠三亚直营队'],
];

const menuRows = [
  { label: '设备管理', status: '2架无人机' },
  { label: '资质与保险', status: '齐全' },
  { label: '通知设置', status: '已开启' },
  { label: '账号安全', status: '' },
  { label: '联系平台运营', status: '' },
];

const ProfilePage: React.FC = () => {
  const [tab, setTab] = useState<TabKey>('profile');

  const stats = useMemo(
    () => ({
      total: 128,
      rating: 4.9,
      income: '¥3.68',
    }),
    [],
  );

  return (
    <View className={styles.page}>
      <View className={styles.hero}>
        <View className={styles.heroTop}>
          <View className={styles.avatar}>
            <Text className={styles.avatarText}>王</Text>
          </View>
          <View className={styles.heroInfo}>
            <View className={styles.nameRow}>
              <Text className={styles.name}>王建军</Text>
              <View className={styles.bindBadge}>
                <Text className={styles.bindBadgeText}>平台认证飞手</Text>
              </View>
            </View>
            <Text className={styles.subText}>
              飞手ID：feiji_wang · 海南三亚 · 8年飞防经验
            </Text>
          </View>
        </View>

        <View className={styles.statsCard}>
          <View className={styles.statItem}>
            <Text className={styles.statValue}>{stats.total}</Text>
            <Text className={styles.statLabel}>累计订单</Text>
          </View>
          <View className={styles.statDivider} />
          <View className={styles.statItem}>
            <Text className={styles.statValue}>{stats.rating}</Text>
            <Text className={styles.statLabel}>服务评分</Text>
          </View>
          <View className={styles.statDivider} />
          <View className={styles.statItem}>
            <Text className={styles.statValue}>{stats.income}</Text>
            <Text className={styles.statLabel}>本月收入（万）</Text>
          </View>
        </View>
      </View>

      <View className={styles.tabBar}>
        {tabs.map(item => {
          const isActive = tab === item.key;
          return (
            <View
              key={item.key}
              className={[styles.tabItem, isActive ? styles.tabItemActive : ''].join(' ')}
              onClick={() => setTab(item.key)}
            >
              <Text className={[styles.tabText, isActive ? styles.tabTextActive : ''].join(' ')}>
                {item.label}
              </Text>
            </View>
          );
        })}
      </View>

      <View className={styles.contentWrap}>
        {tab === 'profile' ? (
          <>
            <View className={styles.card}>
              {infoRows.map((row, idx) => (
                <View key={row[0]} className={[styles.row, idx ? styles.rowBorder : ''].join(' ')}>
                  <Text className={styles.rowLabel}>{row[0]}</Text>
                  <Text className={styles.rowValue}>{row[1]}</Text>
                </View>
              ))}
            </View>

            <View className={styles.card}>
              {menuRows.map((row, idx) => (
                <View
                  key={row.label}
                  className={[styles.row, idx ? styles.rowBorder : ''].join(' ')}
                  onClick={() =>
                    Taro.showToast({
                      title: `${row.label} 开发中`,
                      icon: 'none',
                    })
                  }
                >
                  <Text className={styles.rowLabelStrong}>{row.label}</Text>
                  <View className={styles.rowRight}>
                    {row.status ? <Text className={styles.rowStatus}>{row.status}</Text> : null}
                    <Text className={styles.rowArrow}>›</Text>
                  </View>
                </View>
              ))}
            </View>
          </>
        ) : (
          <View className={styles.card}>
            <View className={styles.placeholder}>
              <Text className={styles.placeholderTitle}>
                {tab === 'fields'
                  ? '服务区域'
                  : tab === 'orders'
                  ? '接单记录'
                  : '卡券收益'}
              </Text>
              <Text className={styles.placeholderDesc}>
                {tab === 'fields'
                  ? '后续会在这里展示服务镇街、覆盖半径和优先调度范围。'
                  : tab === 'orders'
                  ? '后续会在这里展示已接单、作业中、已完成的飞手历史订单。'
                  : '后续会在这里展示平台补贴、冲单奖励和结算记录。'}
              </Text>
            </View>
          </View>
        )}
      </View>
    </View>
  );
};

export default ProfilePage;
