import React, { useEffect, useMemo, useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import PilotTabBar from '@/components/PilotTabBar';
import { setUserRole } from '@/utils/role';
import { useCustomerStore } from '@/store/useCustomerStore';
import styles from './profile.module.scss';

type TabKey = 'profile' | 'fields' | 'orders' | 'coupon';
type OrderFilterKey = 'all' | 'working' | 'done' | 'cancel';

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
  ['所属组织', '叫个飞手 · 三亚直营队'],
];

const menuRows = [
  { label: '设备管理', status: '2架无人机' },
  { label: '资质与保险', status: '齐全' },
  { label: '通知设置', status: '已开启' },
  { label: '账号安全', status: '' },
  { label: '联系平台运营', status: '' },
];

const historyRecords = [
  {
    id: 'h-1',
    serviceType: '飞防',
    locationName: '三亚市天涯区槟榔村西地块',
    acreage: '30',
    crop: '水稻',
    price: '960',
    status: 'completed',
    finishedAt: '2026-07-14',
    rating: '5.0',
    tags: ['已结算', '好评'],
  },
  {
    id: 'h-2',
    serviceType: '播撒',
    locationName: '海棠区林旺中巷稻田',
    acreage: '16',
    crop: '水稻',
    price: '480',
    status: 'completed',
    finishedAt: '2026-07-12',
    rating: '4.8',
    tags: ['已结算'],
  },
  {
    id: 'h-3',
    serviceType: '飞防',
    locationName: '育才生态区明善村北',
    acreage: '52',
    crop: '芒果',
    price: '2340',
    status: 'completed',
    finishedAt: '2026-07-08',
    rating: '4.9',
    tags: ['连续合作', '已结算'],
  },
];

const PilotProfile: React.FC = () => {
  const [tab, setTab] = useState<TabKey>('profile');
  const [orderFilter, setOrderFilter] = useState<OrderFilterKey>('all');
  const { orders, quotesByOrderId } = useCustomerStore();

  useEffect(() => {
    setUserRole('pilot');
  }, []);

  const stats = useMemo(() => {
    const currentPilotQuotes = Object.values(quotesByOrderId).flat().filter(q => q.pilotName.includes('王师傅'));
    const allAccepted = [
      ...currentPilotQuotes,
      ...historyRecords.map(h => ({ id: h.id, price: h.price })),
    ];
    const totalOrders = allAccepted.length + 125;
    const monthIncome = '¥3.68';
    const rating = '4.9';
    return { total: totalOrders, rating, income: monthIncome, monthCount: currentPilotQuotes.length + 4 };
  }, [quotesByOrderId]);

  const inProgressRecords = useMemo(() => {
    const mine: Array<{
      id: string;
      serviceType: string;
      locationName: string;
      acreage: string;
      crop: string;
      price: string;
      status: 'working' | 'prepare' | 'pending_check';
      finishedAt: string;
      rating: string;
      tags: string[];
    }> = [];
    orders.forEach(o => {
      const myQuotes = (quotesByOrderId[o.id] || []).filter(q => q.pilotName.includes('王师傅'));
      myQuotes.forEach(q => {
        const isSelected =
          (o.status === 'pending_supplement' || o.status === 'working' || o.status === 'accepted' || o.status === 'completed')
          && (o.pilotName === q.pilotName || !o.pilotName);
        if (o.status === 'working' || isSelected) {
          mine.push({
            id: o.id,
            serviceType: o.serviceType,
            locationName: o.locationName,
            acreage: String(o.acreage),
            crop: o.crop,
            price: String(o.selectedQuotePrice || q.price),
            status: o.status === 'working' ? 'working' : o.status === 'completed' ? 'pending_check' : 'prepare',
            finishedAt: o.updatedAt,
            rating: '-',
            tags: isSelected ? ['需求方已选'] : ['已报价/已接单'],
          });
        }
      });
    });
    mine.push(
      {
        id: 'task-1',
        serviceType: '飞防',
        locationName: '三亚市海棠区藤桥东侧地块',
        acreage: '26',
        crop: '水稻',
        price: '980',
        status: 'prepare',
        finishedAt: '3分钟前',
        rating: '-',
        tags: ['待上门开工'],
      },
      {
        id: 'task-3',
        serviceType: '播撒',
        locationName: '藤桥镇北侧坡地果园',
        acreage: '42',
        crop: '香蕉',
        price: '1280',
        status: 'working',
        finishedAt: '作业中',
        rating: '-',
        tags: ['当前作业'],
      },
    );
    return mine;
  }, [orders, quotesByOrderId]);

  const historyRecordsWithQuotes = useMemo(() => {
    const extra = Object.entries(quotesByOrderId).flatMap(([orderId, qs]) =>
      qs
        .filter(q => q.pilotName.includes('王师傅'))
        .map(q => {
          const o = orders.find(x => x.id === orderId);
          return {
            id: `${orderId}-${q.id}`,
            serviceType: o?.serviceType || '飞防',
            locationName: o?.locationName || '三亚任务',
            acreage: String(o?.acreage || '20'),
            crop: o?.crop || '水稻',
            price: q.price,
            status: 'completed' as const,
            finishedAt: o?.updatedAt || '2026-07',
            rating: '-',
            tags: ['已报价待确认'],
          };
        }),
    );
    return [...historyRecords, ...extra];
  }, [orders, quotesByOrderId]);

  const displayRecords = useMemo(() => {
    const all = [...inProgressRecords, ...historyRecordsWithQuotes];
    if (orderFilter === 'all') return all;
    if (orderFilter === 'working') return inProgressRecords;
    if (orderFilter === 'done') return historyRecordsWithQuotes;
    return all.filter(r => r.status === 'cancel');
  }, [inProgressRecords, historyRecordsWithQuotes, orderFilter]);

  const statusLabelMap: Record<string, { label: string; tone: string }> = {
    working: { label: '作业中', tone: 'success' },
    prepare: { label: '待开工', tone: 'info' },
    pending_check: { label: '待验收', tone: 'warning' },
    completed: { label: '已完成', tone: 'default' },
    cancel: { label: '已取消', tone: 'default' },
  };

  const handleJump = (record: typeof inProgressRecords[number] | typeof historyRecordsWithQuotes[number]) => {
    if (record.status === 'working') {
      Taro.redirectTo({ url: `/pages/pilot/work?id=${record.id}` });
      return;
    }
    if (record.status === 'prepare') {
      Taro.navigateTo({ url: `/pages/pilot/prepare?id=${record.id}` });
      return;
    }
    if (record.status === 'completed' || record.status === 'pending_check') {
      Taro.redirectTo({ url: `/pages/pilot/report?id=${record.id}` });
      return;
    }
    Taro.redirectTo({ url: `/pages/pilot/report?id=${record.id}` });
  };

  const handleSwitchToCustomer = () => {
    setUserRole('customer');
    Taro.reLaunch({ url: '/pages/index/index' });
  };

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
          <Text
            className={styles.switchBtn}
            onClick={handleSwitchToCustomer}
          >
            切回需求方
          </Text>
        </View>

        <View className={styles.statsCard}>
          <View className={styles.statItem}>
            <Text className={styles.statValue}>{stats.total}</Text>
            <Text className={styles.statLabel}>累计任务</Text>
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
        ) : tab === 'orders' ? (
          <View className={styles.ordersWrap}>
            <View className={styles.orderFilters}>
              {([
                { key: 'all', label: '全部', count: inProgressRecords.length + historyRecordsWithQuotes.length },
                { key: 'working', label: '进行中', count: inProgressRecords.length },
                { key: 'done', label: '已完成', count: historyRecordsWithQuotes.length },
                { key: 'cancel', label: '已取消', count: 0 },
              ] as Array<{ key: OrderFilterKey; label: string; count: number }>).map(item => {
                const isActive = orderFilter === item.key;
                return (
                  <View
                    key={item.key}
                    className={[styles.orderFilter, isActive ? styles.orderFilterActive : ''].join(' ')}
                    onClick={() => setOrderFilter(item.key)}
                  >
                    <Text className={[styles.orderFilterText, isActive ? styles.orderFilterTextActive : ''].join(' ')}>
                      {item.label}
                    </Text>
                    <Text className={[styles.orderFilterCount, isActive ? styles.orderFilterCountActive : ''].join(' ')}>
                      {item.count}
                    </Text>
                  </View>
                );
              })}
            </View>

            <View className={styles.ordersList}>
              {displayRecords.length === 0 ? (
                <View className={styles.emptyCard}>
                  <Text className={styles.emptyTitle}>暂无记录</Text>
                  <Text className={styles.emptyDesc}>去接单大厅接新单吧。</Text>
                </View>
              ) : (
                displayRecords.map(record => {
                  const tone = statusLabelMap[record.status] || statusLabelMap.completed;
                  return (
                    <View
                      key={record.id}
                      className={styles.orderCard}
                      onClick={() => handleJump(record)}
                    >
                      <View className={styles.orderHead}>
                        <View className={styles.orderServiceTag}>{record.serviceType}</View>
                        <Text className={[styles.orderStatus, styles[`orderStatus${tone.tone}`]].join(' ')}>
                          {tone.label}
                        </Text>
                      </View>
                      <Text className={styles.orderLocation}>{record.locationName}</Text>
                      <View className={styles.orderMetaRow}>
                        <Text className={styles.orderMetaCell}>
                          面积 <Text style={{ color: '#111827', fontWeight: 700 }}>{record.acreage}亩</Text>
                        </Text>
                        <Text className={styles.orderMetaCell}>
                          作物 <Text style={{ color: '#111827', fontWeight: 700 }}>{record.crop}</Text>
                        </Text>
                        <Text className={styles.orderMetaCell}>
                          完成 <Text style={{ color: '#111827', fontWeight: 700 }}>{record.finishedAt}</Text>
                        </Text>
                      </View>
                      <View className={styles.orderTags}>
                        {record.tags.map(t => (
                          <Text key={t} className={styles.orderTag}>{t}</Text>
                        ))}
                        {record.rating && record.rating !== '-' ? (
                          <Text className={styles.orderRating}>⭐ {record.rating}</Text>
                        ) : null}
                      </View>
                      <View className={styles.orderFoot}>
                        <Text className={styles.orderCust}>
                          {record.price.includes('¥') ? '' : ''} 共 {record.acreage}亩
                        </Text>
                        <Text className={styles.orderPrice}>¥{record.price}</Text>
                      </View>
                    </View>
                  );
                })
              )}
            </View>
          </View>
        ) : (
          <View className={styles.card}>
            <View className={styles.placeholder}>
              <Text className={styles.placeholderTitle}>
                {tab === 'fields' ? '服务区域' : '卡券收益'}
              </Text>
              <Text className={styles.placeholderDesc}>
                {tab === 'fields'
                  ? '后续会在这里展示服务镇街、覆盖半径和优先调度范围。'
                  : '后续会在这里展示平台补贴、冲单奖励和结算记录。'}
              </Text>
            </View>
          </View>
        )}
      </View>

      <View className={styles.safeBottom} />
      <PilotTabBar active="profile" />
    </View>
  );
};

export default PilotProfile;
