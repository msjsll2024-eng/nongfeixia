import React, { useEffect, useMemo, useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import PilotTabBar from '@/components/PilotTabBar';
import { setUserRole } from '@/utils/role';
import styles from './hall.module.scss';

type FilterKey = 'all' | '飞防' | '播撒' | '巡检' | '测绘';
type HallTab = 'rush' | 'dispatch' | 'quote';

type HallOrder = {
  id: string;
  category: HallTab;
  serviceType: string;
  locationName: string;
  acreage: string;
  crop: string;
  distance: string;
  priceMode: '定价' | '报价';
  refPrice: string;
  quoteCount: number;
  urgency: string;
  note: string;
  tags: string[];
  updatedAt: string;
  customerName: string;
  dispatchFrom?: string;
};

const hallOrders: HallOrder[] = [
  {
    id: 'order-3',
    category: 'rush',
    serviceType: '播撒',
    locationName: '崖州区拱北村北侧农田',
    acreage: '42',
    crop: '玉米',
    distance: '5.8km',
    priceMode: '定价',
    refPrice: '1280',
    quoteCount: 0,
    urgency: '今天下午前到场',
    note: '玉米种子播撒，要求均匀，风力低于3级作业',
    tags: ['一口价', '平台派单优先'],
    updatedAt: '15分钟前',
    customerName: '陈老板',
  },
  {
    id: 'hall-4',
    category: 'rush',
    serviceType: '飞防',
    locationName: '天涯区台楼村橡胶园',
    acreage: '65',
    crop: '橡胶',
    distance: '12km',
    priceMode: '定价',
    refPrice: '2580',
    quoteCount: 0,
    urgency: '明后两天均可',
    note: '大额任务，地形复杂，建议双机协同作业',
    tags: ['大额任务', '地形复杂'],
    updatedAt: '1小时前',
    customerName: '海南橡胶分公司',
  },
  {
    id: 'hall-5',
    category: 'rush',
    serviceType: '巡检',
    locationName: '三亚市育才生态区那受村',
    acreage: '12',
    crop: '芒果',
    distance: '18km',
    priceMode: '定价',
    refPrice: '380',
    quoteCount: 0,
    urgency: '今天傍晚前完成',
    note: '果园巡检，重点排查叶片病虫害情况',
    tags: ['一口价', '丘陵地形'],
    updatedAt: '2小时前',
    customerName: '育才生态合作社',
  },
  {
    id: 'dispatch-1',
    category: 'dispatch',
    serviceType: '飞防',
    locationName: '三亚市海棠区林旺北路',
    acreage: '36',
    crop: '水稻',
    distance: '4.6km',
    priceMode: '定价',
    refPrice: '1800',
    quoteCount: 0,
    urgency: '明天上午 08:00 到场',
    note: '老客户指定你做，价格已谈好，按约定时间到场即可',
    tags: ['定向派单', '老客户指定'],
    updatedAt: '10分钟前',
    customerName: '王总（南繁基地）',
    dispatchFrom: '海棠区林旺保障站',
  },
  {
    id: 'dispatch-2',
    category: 'dispatch',
    serviceType: '测绘',
    locationName: '海棠湾镇洪李村农田片区',
    acreage: '120',
    crop: '混合片区',
    distance: '7.2km',
    priceMode: '定价',
    refPrice: '3600',
    quoteCount: 0,
    urgency: '本周内完成测绘即可',
    note: '测绘建模需求，数据精度要求2cm，优先老飞手派单',
    tags: ['定向派单', '平台直营调度'],
    updatedAt: '30分钟前',
    customerName: '叫个飞手 · 测绘部',
    dispatchFrom: '平台调度中心',
  },
  {
    id: 'order-1',
    category: 'quote',
    serviceType: '飞防',
    locationName: '三亚市海棠区藤桥东侧地块',
    acreage: '26',
    crop: '水稻',
    distance: '3.2km',
    priceMode: '报价',
    refPrice: '80-110',
    quoteCount: 2,
    urgency: '今天17:00前到场',
    note: '病虫害防治，地块平整，便于无人机起降',
    tags: ['平台兜底', '病虫害防治'],
    updatedAt: '3分钟前',
    customerName: '李建军',
  },
  {
    id: 'order-2',
    category: 'quote',
    serviceType: '巡检',
    locationName: '海棠区南田农场东侧地块',
    acreage: '18',
    crop: '芒果',
    distance: '4.4km',
    priceMode: '报价',
    refPrice: '30-50',
    quoteCount: 1,
    urgency: '明天上午完成巡检',
    note: '需要先巡检后决定是否飞防，重点看挂果情况',
    tags: ['丘陵果园', '巡检经验优先'],
    updatedAt: '22分钟前',
    customerName: '张大哥',
  },
  {
    id: 'quote-3',
    category: 'quote',
    serviceType: '飞防',
    locationName: '三亚市吉阳区六盘村',
    acreage: '22',
    crop: '豆角',
    distance: '8.8km',
    priceMode: '报价',
    refPrice: '90-120',
    quoteCount: 0,
    urgency: '后天上午前出报价',
    note: '豆角种植大户，连续多批次作业，报价合适可长期合作',
    tags: ['连续作业', '长期合作'],
    updatedAt: '40分钟前',
    customerName: '六盘村专业合作社',
  },
];

const filters: Array<{ key: FilterKey; label: string }> = [
  { key: 'all', label: '全部' },
  { key: '飞防', label: '飞防' },
  { key: '播撒', label: '播撒' },
  { key: '巡检', label: '巡检' },
  { key: '测绘', label: '测绘' },
];

const hallTabs: Array<{ key: HallTab; label: string; hint: string }> = [
  { key: 'rush', label: '抢单', hint: '一口价，手快得' },
  { key: 'dispatch', label: '派单', hint: '定向分配给你' },
  { key: 'quote', label: '磋商单', hint: '报价等客户选' },
];

const PilotHall: React.FC = () => {
  const [tab, setTab] = useState<HallTab>('rush');
  const [filter, setFilter] = useState<FilterKey>('all');

  const list = useMemo(() => {
    const byTab = hallOrders.filter(o => o.category === tab);
    return filter === 'all' ? byTab : byTab.filter(item => item.serviceType === filter);
  }, [tab, filter]);

  const counts = useMemo(() => ({
    rush: hallOrders.filter(o => o.category === 'rush').length,
    dispatch: hallOrders.filter(o => o.category === 'dispatch').length,
    quote: hallOrders.filter(o => o.category === 'quote').length,
  }), []);

  useEffect(() => {
    setUserRole('pilot');
  }, []);

  const openDetail = (order: HallOrder) => {
    Taro.navigateTo({ url: `/pages/pilot/task-detail?id=${order.id}` });
  };

  const handleTake = (order: HallOrder) => {
    openDetail(order);
  };

  const acceptDispatch = (order: HallOrder) => {
    Taro.showModal({
      title: '确认接受派单',
      content: `定向派单来自「${order.dispatchFrom || '平台'}」，接单后将直接进入待准备状态，是否确认？`,
      confirmText: '确认接单',
      confirmColor: '#19b56b',
      success: r => {
        if (!r.confirm) return;
        Taro.showToast({ title: '已接派单', icon: 'success' });
        setTimeout(() => Taro.redirectTo({ url: `/pages/pilot/prepare?id=${order.id}` }), 600);
      },
    });
  };

  return (
    <View className={styles.page}>
      <View className={styles.header}>
        <View className={styles.headTop}>
          <View className={styles.headInfo}>
            <Text className={styles.headTitle}>接单大厅</Text>
            <Text className={styles.headDesc}>共 {hallOrders.length} 条待接 · 按类型与距离排序</Text>
          </View>
        </View>

        <View className={styles.hallTabs}>
          {hallTabs.map(item => {
            const isActive = tab === item.key;
            const count = counts[item.key];
            return (
              <View
                key={item.key}
                className={[styles.hallTabItem, isActive ? styles.hallTabActive : ''].join(' ')}
                onClick={() => setTab(item.key)}
              >
                <View className={styles.hallTabTop}>
                  <Text className={[styles.hallTabLabel, isActive ? styles.hallTabLabelActive : ''].join(' ')}>
                    {item.label}
                  </Text>
                  <View className={[styles.hallTabBadge, isActive ? styles.hallTabBadgeActive : ''].join(' ')}>
                    <Text className={styles.hallTabBadgeText}>{count}</Text>
                  </View>
                </View>
                <Text className={[styles.hallTabHint, isActive ? styles.hallTabHintActive : ''].join(' ')}>
                  {item.hint}
                </Text>
              </View>
            );
          })}
        </View>

        <View className={styles.filtersRow}>
          {filters.map(item => {
            const isActive = item.key === filter;
            return (
              <View
                key={item.key}
                className={[styles.filterChip, isActive ? styles.filterChipActive : ''].join(' ')}
                onClick={() => setFilter(item.key)}
              >
                <Text className={[styles.filterText, isActive ? styles.filterTextActive : ''].join(' ')}>
                  {item.label}
                </Text>
              </View>
            );
          })}
        </View>
      </View>

      <View className={styles.summaryBar}>
        <Text className={styles.summaryText}>
          {tab === 'rush'
            ? '抢单：一口价无需报价，先到先得'
            : tab === 'dispatch'
            ? '派单：客户/平台定向分配给你的单子，优先接'
            : '磋商单：报价后进入客户备选池等待选中'}
          {' · '}共 {list.length} 条
        </Text>
      </View>

      <View className={styles.list}>
        {list.length === 0 ? (
          <View className={styles.emptyCard}>
            <Text className={styles.emptyTitle}>
              {tab === 'rush' ? '当前暂无一口价抢单' : tab === 'dispatch' ? '当前没有定向派单' : '暂无需要报价的磋商单'}
            </Text>
            <Text className={styles.emptyDesc}>切换其他 tab 看看更多可接任务吧。</Text>
          </View>
        ) : (
          list.map(order => (
            <View key={order.id} className={styles.card} onClick={() => openDetail(order)}>
              <View className={styles.cardHead}>
                <View className={styles.serviceTag}>
                  {order.serviceType}
                  {order.category === 'dispatch' ? <Text className={styles.serviceTagSuffix}>·派单</Text> : null}
                </View>
                <Text className={styles.distanceTag}>{order.distance} · {order.updatedAt}</Text>
              </View>

              <Text className={styles.title}>{order.locationName}</Text>

              {order.category === 'dispatch' ? (
                <View className={styles.dispatchRow}>
                  <View className={styles.dispatchIcon}>📌</View>
                  <View className={styles.dispatchTexts}>
                    <Text className={styles.dispatchMain}>
                      定向派单：{order.dispatchFrom || '平台调度'}
                    </Text>
                    <Text className={styles.dispatchSub}>专属指派给你，建议优先确认接单</Text>
                  </View>
                </View>
              ) : null}

              <View className={styles.metaRow}>
                <View className={styles.metaCell}>
                  <Text className={styles.metaLabel}>面积</Text>
                  <Text className={styles.metaValue}>{order.acreage}亩</Text>
                </View>
                <View className={styles.metaCell}>
                  <Text className={styles.metaLabel}>作物</Text>
                  <Text className={styles.metaValue}>{order.crop}</Text>
                </View>
                <View className={styles.metaCell}>
                  <Text className={styles.metaLabel}>价格模式</Text>
                  <Text
                    className={[
                      styles.metaValue,
                      order.priceMode === '定价' ? styles.priceBold : '',
                    ].join(' ')}
                  >
                    {order.priceMode === '定价' ? `一口价 ¥${order.refPrice}` : `${order.refPrice}元/亩 参考`}
                  </Text>
                </View>
              </View>

              <View className={styles.tagsRow}>
                {order.tags.map(tag => (
                  <Text key={tag} className={styles.tagPill}>{tag}</Text>
                ))}
                {order.quoteCount > 0 ? (
                  <Text className={styles.quoteCountRed}>已有 {order.quoteCount} 份报价</Text>
                ) : null}
              </View>

              <View className={styles.cardFoot}>
                <Text className={styles.urgencyText}>要求：{order.urgency}</Text>
                {order.category === 'dispatch' ? (
                  <Text
                    className={[styles.actionBtn, styles.actionBtnPrimary].join(' ')}
                    onClick={(e: any) => {
                      if (e && typeof e.stopPropagation === 'function') e.stopPropagation();
                      acceptDispatch(order);
                    }}
                  >
                    确认接派单
                  </Text>
                ) : (
                  <Text
                    className={[
                      styles.actionBtn,
                      order.priceMode === '定价' ? styles.actionBtnPrimary : styles.actionBtnGhost,
                    ].join(' ')}
                    onClick={() => handleTake(order)}
                  >
                    {order.priceMode === '定价' ? '立即抢单' : '去报价'}
                  </Text>
                )}
              </View>
            </View>
          ))
        )}
      </View>

      <View className={styles.safeBottom} />
      <PilotTabBar active="hall" />
    </View>
  );
};

export default PilotHall;
