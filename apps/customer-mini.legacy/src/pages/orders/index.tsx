import React, { useMemo, useState } from 'react';
import { ScrollView, Text, View } from '@tarojs/components';
import Taro, { useDidShow } from '@tarojs/taro';
import { DemandOrder } from '@/types';
import { useCustomerStore } from '@/store/useCustomerStore';
import {
  matchOrderFilter,
  ORDER_FILTER_STORAGE_KEY,
  OrderFilterKey,
  orderFilterTabs,
  orderStatusHintMap,
  orderStatusLabelMap,
} from '@/utils/order';
import styles from './index.module.scss';

const getCardStatusMeta = (order: DemandOrder) => {
  if (order.status === 'pending_quote' && order.quotesCount > 0) {
    return { label: '有报价', tone: 'danger' };
  }

  if (order.status === 'platform_guarantee') {
    return { label: orderStatusLabelMap[order.status], tone: 'success' };
  }

  if (['pending_supplement', 'pending_confirm'].includes(order.status) && order.pilotName) {
    return { label: '已选飞手', tone: 'brand' };
  }

  if (order.status === 'pending_start') {
    return { label: orderStatusLabelMap[order.status], tone: 'brand' };
  }

  if (['working', 'pending_acceptance'].includes(order.status)) {
    return { label: orderStatusLabelMap[order.status], tone: 'success' };
  }

  if (order.status === 'completed') {
    return { label: orderStatusLabelMap[order.status], tone: 'neutral' };
  }

  if (order.status === 'pending_pickup') {
    return { label: orderStatusLabelMap[order.status], tone: 'warning' };
  }

  return { label: orderStatusLabelMap[order.status], tone: 'default' };
};

const OrdersPage: React.FC = () => {
  const [currentTab, setCurrentTab] = useState<OrderFilterKey>('all');
  const { orders, setActiveOrder, quotesByOrderId } = useCustomerStore();

  const getAmountMeta = (order: DemandOrder) => {
    if (order.selectedQuotePrice) {
      return {
        label: '已确认价格',
        value: `¥${order.selectedQuotePrice}`,
        accent: true,
      };
    }

    if (order.price) {
      return {
        label: '发布价格',
        value: `¥${order.price}`,
        accent: true,
      };
    }

    const minQuotePrice = quotesByOrderId[order.id]
      ?.map(item => Number(item.price))
      .filter(price => !Number.isNaN(price))
      .sort((prev, next) => prev - next)?.[0];

    if (minQuotePrice) {
      return {
        label: '当前最低报价',
        value: `¥${minQuotePrice}`,
        accent: true,
      };
    }

    return {
      label: '报价方式',
      value: '等待飞手报价',
      accent: false,
    };
  };

  React.useEffect(() => {
    const storedTab = Taro.getStorageSync(ORDER_FILTER_STORAGE_KEY) as OrderFilterKey | '';
    if (storedTab) {
      setCurrentTab(storedTab);
      try { Taro.removeStorageSync(ORDER_FILTER_STORAGE_KEY); } catch {}
    }
    const s = useCustomerStore.getState();
    if (!s.orders.length) {
      s.init().catch(() => {});
    }
  }, []);

  useDidShow(() => {
    const storedTab = Taro.getStorageSync(ORDER_FILTER_STORAGE_KEY) as OrderFilterKey | '';
    if (storedTab) {
      setCurrentTab(storedTab);
      try { Taro.removeStorageSync(ORDER_FILTER_STORAGE_KEY); } catch {}
      useCustomerStore.getState().refreshOrders().catch(() => {});
    }
  });

  const filteredOrders = useMemo(
    () => orders.filter(order => matchOrderFilter(order, currentTab)),
    [currentTab, orders],
  );

  const stats = useMemo(
    () => ({
      total: orders.length,
      processing: orders.filter(order => order.status !== 'completed').length,
      quoteReady: orders.filter(order => order.status === 'pending_quote' && order.quotesCount > 0).length,
    }),
    [orders],
  );

  const tabCountMap = useMemo(
    () =>
      orderFilterTabs.reduce<Record<OrderFilterKey, number>>(
        (result, tab) => ({
          ...result,
          [tab.key]: orders.filter(order => matchOrderFilter(order, tab.key)).length,
        }),
        {
          all: 0,
          quote: 0,
          confirm: 0,
          start: 0,
          working: 0,
          completed: 0,
        },
      ),
    [orders],
  );

  const openOrderDetail = async (orderId: string) => {
    setActiveOrder(orderId);
    try {
      const s = useCustomerStore.getState();
      if (!s.quotesByOrderId[orderId] || !s.quotesByOrderId[orderId].length) {
        await s.refreshQuotes(orderId);
      }
    } catch {}
    Taro.navigateTo({ url: `/pages/order-detail/index?id=${orderId}` });
  };

  return (
    <View className={styles.page}>
      <View className={styles.header}>
        <Text className={styles.title}>我的任务</Text>
        <Text className={styles.subtitle}>报价、选飞手、开工和验收状态统一查看</Text>
      </View>

      <View className={styles.summaryCard}>
        <View className={styles.summaryItem}>
          <Text className={styles.summaryValue}>{stats.total}</Text>
          <Text className={styles.summaryLabel}>全部任务</Text>
        </View>
        <View className={styles.summaryDivider} />
        <View className={styles.summaryItem}>
          <Text className={styles.summaryValue}>{stats.processing}</Text>
          <Text className={styles.summaryLabel}>进行中</Text>
        </View>
        <View className={styles.summaryDivider} />
        <View className={styles.summaryItem}>
          <Text className={[styles.summaryValue, styles.summaryValueDanger].join(' ')}>{stats.quoteReady}</Text>
          <Text className={styles.summaryLabel}>有报价</Text>
        </View>
      </View>

      <ScrollView className={styles.tabsWrap} scrollX showScrollbar={false}>
        <View className={styles.tabsInner}>
          {orderFilterTabs.map(tab => {
            const isActive = currentTab === tab.key;

            return (
              <View
                key={tab.key}
                className={[styles.tabItem, isActive ? styles.tabItemActive : ''].join(' ')}
                onClick={() => setCurrentTab(tab.key)}
              >
                <Text className={[styles.tabText, isActive ? styles.tabTextActive : ''].join(' ')}>
                  {tab.label}
                </Text>
                {tabCountMap[tab.key] > 0 ? (
                  <Text className={[styles.tabCount, isActive ? styles.tabCountActive : ''].join(' ')}>
                    {tabCountMap[tab.key]}
                  </Text>
                ) : null}
              </View>
            );
          })}
        </View>
      </ScrollView>

      <View className={styles.list}>
        {filteredOrders.length ? (
          filteredOrders.map(order => {
            const statusMeta = getCardStatusMeta(order);
            const amountMeta = getAmountMeta(order);

            return (
              <View key={order.id} className={styles.card} onClick={() => openOrderDetail(order.id)}>
                <View className={styles.cardTop}>
                  <View
                    className={[
                      styles.statusBadge,
                      styles[`statusBadge${statusMeta.tone.charAt(0).toUpperCase()}${statusMeta.tone.slice(1)}`],
                    ].join(' ')}
                  >
                    <Text
                      className={[
                        styles.statusText,
                        styles[`statusText${statusMeta.tone.charAt(0).toUpperCase()}${statusMeta.tone.slice(1)}`],
                      ].join(' ')}
                    >
                      {statusMeta.label}
                    </Text>
                  </View>
                  <Text className={styles.updatedAt}>{order.updatedAt}</Text>
                </View>

                <Text className={styles.cardTitle}>
                  {order.serviceType} · {order.locationName}
                </Text>

                <View className={styles.metaRow}>
                  <Text className={styles.metaTag}>{order.acreage}亩</Text>
                  <Text className={styles.metaTag}>{order.crop}</Text>
                  {order.pilotName ? <Text className={styles.metaTag}>飞手 {order.pilotName}</Text> : null}
                </View>

                <View className={styles.amountRow}>
                  <View>
                    <Text className={styles.amountLabel}>{amountMeta.label}</Text>
                    <Text className={[styles.amountValue, amountMeta.accent ? styles.amountValueAccent : ''].join(' ')}>
                      {amountMeta.value}
                    </Text>
                  </View>
                  {order.quotesCount > 0 && !order.selectedQuotePrice ? (
                    <View className={styles.quotePill}>
                      <Text className={styles.quotePillText}>{order.quotesCount}份报价</Text>
                    </View>
                  ) : null}
                </View>

                <View className={styles.cardBottom}>
                  <Text className={styles.hint}>{orderStatusHintMap[order.status]}</Text>
                  <Text className={styles.arrow}>查看详情</Text>
                </View>
              </View>
            );
          })
        ) : (
          <View className={styles.emptyCard}>
            <Text className={styles.emptyTitle}>当前状态下暂无任务</Text>
            <Text className={styles.emptyDesc}>返回首页发布需求后，这里会按状态自动归类展示。</Text>
          </View>
        )}
      </View>
    </View>
  );
};

export default OrdersPage;
