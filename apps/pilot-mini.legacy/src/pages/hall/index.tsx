import React, { useMemo, useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import styles from './index.module.scss';

type FilterKey = 'all' | '飞防' | '播撒' | '巡检' | '测绘';

const hallOrders = [
  {
    id: 'hall-1',
    serviceType: '飞防',
    locationName: '三亚市海棠区藤桥东侧地块',
    acreage: '26',
    crop: '水稻',
    distance: '3.2km',
    priceMode: '报价',
    refPrice: '80-110',
    quoteCount: 2,
    urgency: '今天17:00前到场',
    tags: ['平台兜底', '病虫害防治'],
    updatedAt: '3分钟前',
  },
  {
    id: 'hall-2',
    serviceType: '播撒',
    locationName: '崖州区拱北村北侧农田',
    acreage: '42',
    crop: '玉米',
    distance: '5.8km',
    priceMode: '定价',
    refPrice: '1280',
    quoteCount: 0,
    urgency: '今天下午前到场',
    tags: ['一口价', '平台派单优先'],
    updatedAt: '15分钟前',
  },
  {
    id: 'hall-3',
    serviceType: '巡检',
    locationName: '海棠区南田农场东侧地块',
    acreage: '18',
    crop: '芒果',
    distance: '4.4km',
    priceMode: '报价',
    refPrice: '30-50',
    quoteCount: 1,
    urgency: '明天上午完成巡检',
    tags: ['丘陵果园', '巡检经验优先'],
    updatedAt: '22分钟前',
  },
  {
    id: 'hall-4',
    serviceType: '飞防',
    locationName: '天涯区台楼村橡胶园',
    acreage: '65',
    crop: '橡胶',
    distance: '12km',
    priceMode: '定价',
    refPrice: '2580',
    quoteCount: 0,
    urgency: '明后两天均可',
    tags: ['大额订单', '地形复杂'],
    updatedAt: '1小时前',
  },
];

const filters: Array<{ key: FilterKey; label: string }> = [
  { key: 'all', label: '全部' },
  { key: '飞防', label: '飞防' },
  { key: '播撒', label: '播撒' },
  { key: '巡检', label: '巡检' },
  { key: '测绘', label: '测绘' },
];

const HallPage: React.FC = () => {
  const [filter, setFilter] = useState<FilterKey>('all');
  const list = useMemo(() => {
    if (filter === 'all') return hallOrders;
    return hallOrders.filter(item => item.serviceType === filter);
  }, [filter]);

  const handleTake = (order: typeof hallOrders[number]) => {
    Taro.showModal({
      title: order.priceMode === '定价' ? '立即抢单' : '提交报价',
      content:
        order.priceMode === '定价'
          ? `一口价 ¥${order.refPrice}，确认抢单后将直接进入待确认作业信息流程。`
          : `进入${order.serviceType}报价页，参考价 ${order.refPrice}元/亩，是否继续？`,
      confirmColor: '#19b56b',
      confirmText: order.priceMode === '定价' ? '确认抢单' : '去报价',
      success: result => {
        if (result.confirm) {
          Taro.showToast({ title: '已进入待确认', icon: 'success' });
          setTimeout(() => Taro.switchTab({ url: '/pages/index/index' }), 500);
        }
      },
    });
  };

  return (
    <View className={styles.page}>
      <View className={styles.header}>
        <View className={styles.headTop}>
          <View className={styles.headInfo}>
            <Text className={styles.headTitle}>接单大厅</Text>
            <Text className={styles.headDesc}>按距离、服务类型、价格模式智能排序</Text>
          </View>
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
        <Text className={styles.summaryText}>共 {list.length} 条可接订单 · 优先推荐距离近、平台保障单</Text>
      </View>

      <View className={styles.list}>
        {list.map(order => (
          <View key={order.id} className={styles.card}>
            <View className={styles.cardHead}>
              <View className={styles.serviceTag}>{order.serviceType}</View>
              <Text className={styles.distanceTag}>{order.distance} · {order.updatedAt}</Text>
            </View>
            <Text className={styles.title}>{order.locationName}</Text>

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
              <Text
                className={[
                  styles.actionBtn,
                  order.priceMode === '定价' ? styles.actionBtnPrimary : styles.actionBtnGhost,
                ].join(' ')}
                onClick={() => handleTake(order)}
              >
                {order.priceMode === '定价' ? '立即抢单' : '去报价'}
              </Text>
            </View>
          </View>
        ))}
      </View>
    </View>
  );
};

export default HallPage;
