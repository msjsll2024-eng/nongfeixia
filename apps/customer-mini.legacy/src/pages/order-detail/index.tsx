import React, { useEffect, useMemo, useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro, { useRouter, useDidShow } from '@tarojs/taro';
import { useCustomerStore } from '@/store/useCustomerStore';
import { orderStatusHintMap, orderStatusLabelMap } from '@/utils/order';
import styles from './index.module.scss';

const progressSteps = ['已发布', '待报价', '已选飞手', '作业中', '验收'];

const getStepIndex = (status: string) => {
  if (['pending_quote', 'pending_pickup', 'platform_guarantee'].includes(status)) {
    return 2;
  }
  if (['pending_supplement', 'pending_confirm'].includes(status)) {
    return 3;
  }
  if (['pending_start', 'working'].includes(status)) {
    return 4;
  }
  if (['pending_acceptance', 'completed'].includes(status)) {
    return 5;
  }
  return 1;
};

const buildOrderCode = (orderId: string) => {
  const digits = orderId.replace(/\D/g, '').slice(-8) || '0001';
  return `NF-${digits.padStart(8, '0')}`;
};

const getStatusHeadline = (status: string, quotesCount: number) => {
  if (status === 'pending_quote' && quotesCount > 0) {
    return '等待选择飞手中';
  }
  if (['working', 'platform_guarantee', 'completed'].includes(status)) {
    return orderStatusLabelMap[status as keyof typeof orderStatusLabelMap];
  }
  return `${orderStatusLabelMap[status as keyof typeof orderStatusLabelMap]}中`;
};

const OrderDetailPage: React.FC = () => {
  const router = useRouter();
  const { orders, setActiveOrder, cancelOrder } = useCustomerStore();
  const orderId = router.params.id || '';

  useDidShow(async () => {
    try {
      const s = useCustomerStore.getState();
      await s.init();
      if (!s.orders.length) await s.refreshOrders();
      if (orderId && (!s.quotesByOrderId[orderId] || !s.quotesByOrderId[orderId].length)) {
        await s.refreshQuotes(orderId).catch(() => {});
      }
    } catch {}
  });

  const currentOrder = useMemo(
    () => orders.find(item => item.id === orderId) || orders[0],
    [orders, orderId],
  );

  if (!currentOrder) {
    return <View className={styles.page}>暂无需求数据</View>;
  }

  const navigate = (url: string) => {
    setActiveOrder(currentOrder.id);
    Taro.navigateTo({ url });
  };

  const currentStep = getStepIndex(currentOrder.status);
  const hasSelectedQuote = Boolean(currentOrder.pilotName && currentOrder.selectedQuotePrice);
  const baseInfoRows = [
    ['作业类型', currentOrder.serviceType],
    ['地块位置', currentOrder.locationName],
    ['作业面积', `${currentOrder.acreage}亩`],
    ['作物类型', currentOrder.crop],
    ...(currentOrder.pilotName ? [['已选飞手', currentOrder.pilotName]] : []),
    ...(currentOrder.selectedQuotePrice ? [['已确认价格', `¥${currentOrder.selectedQuotePrice}`]] : []),
    ['发布时间', currentOrder.createdAt],
    ['需求编号', buildOrderCode(currentOrder.id)],
  ];

  const handleCancel = () => {
    Taro.showModal({
      title: '确认取消需求',
      content: '取消后将停止当前撮合和平台推送，是否继续？',
      confirmColor: '#ef4444',
      success: result => {
        if (result.confirm) {
          cancelOrder(currentOrder.id);
          Taro.showToast({ title: '需求已取消', icon: 'success' });
          Taro.switchTab({ url: '/pages/index/index' });
        }
      },
    });
  };

  return (
    <View className={styles.page}>
      <View className={styles.statusCard}>
        <Text className={styles.statusTitle}>{getStatusHeadline(currentOrder.status, currentOrder.quotesCount)}</Text>
        <View className={styles.progressRow}>
          {progressSteps.map((item, index) => {
            const stepNumber = index + 1;
            const isDone = stepNumber < currentStep || currentOrder.status === 'completed';
            const isCurrent = stepNumber === currentStep && currentOrder.status !== 'completed';

            return (
              <React.Fragment key={item}>
                <View className={styles.progressItem}>
                  <View
                    className={[
                      styles.progressCircle,
                      isDone ? styles.progressCircleDone : '',
                      isCurrent ? styles.progressCircleCurrent : '',
                    ].join(' ')}
                  >
                    <Text className={styles.progressCircleText}>{isDone ? '✓' : stepNumber}</Text>
                  </View>
                  <Text
                    className={[
                      styles.progressLabel,
                      isDone || isCurrent ? styles.progressLabelActive : '',
                    ].join(' ')}
                  >
                    {item}
                  </Text>
                </View>
                {index < progressSteps.length - 1 ? (
                  <View
                    className={[
                      styles.progressLine,
                      stepNumber < currentStep || currentOrder.status === 'completed'
                        ? styles.progressLineActive
                        : '',
                    ].join(' ')}
                  />
                ) : null}
              </React.Fragment>
            );
          })}
        </View>
      </View>

      <View className={styles.card}>
        <Text className={styles.cardTitle}>基础信息</Text>
        {baseInfoRows.map(([label, value]) => (
          <View key={label} className={styles.infoRow}>
            <Text className={styles.infoLabel}>{label}</Text>
            <Text className={styles.infoValue}>{value}</Text>
          </View>
        ))}
      </View>

      <View className={styles.card}>
        <View className={styles.noticeBar} />
        <View className={styles.noticeContent}>
          <Text className={styles.cardTitle}>平台处理说明</Text>
          <Text className={styles.noticeText}>
            {currentOrder.pilotName
              ? `您已选择 ${currentOrder.pilotName}，平台将继续同步电话确认、到场和开工进度。`
              : currentOrder.quotesCount > 0
              ? `当前已有 ${currentOrder.quotesCount} 位飞手完成报价，平台持续同步附近认证飞手响应情况，请尽快查看并选择。`
              : '需求已受理，平台正在向附近飞手推送。飞手将尽快完成报价，平台为您提供全程保障。'}
          </Text>
          <Text className={styles.noticeText}>{orderStatusHintMap[currentOrder.status]}</Text>
        </View>
      </View>

      <View className={styles.entryCard}>
        {hasSelectedQuote ? (
          <View className={styles.entryRow}>
            <Text className={styles.entryLabel}>已确认价格</Text>
            <View className={styles.entryRight}>
              <Text className={styles.entryPrice}>¥{currentOrder.selectedQuotePrice}</Text>
            </View>
          </View>
        ) : (
          <View className={styles.entryRow} onClick={() => navigate(`/pages/quotes/index?id=${currentOrder.id}`)}>
            <Text className={styles.entryLabel}>查看报价</Text>
            <View className={styles.entryRight}>
              {currentOrder.quotesCount > 0 ? (
                <Text className={styles.entryBadge}>{currentOrder.quotesCount}个报价</Text>
              ) : null}
              <Text className={styles.entryArrow}>›</Text>
            </View>
          </View>
        )}
        <View className={styles.entryRow} onClick={() => navigate(`/pages/monitor/index?id=${currentOrder.id}`)}>
          <Text className={styles.entryLabel}>查看实时监管</Text>
          <View className={styles.entryRight}>
            <Text className={styles.entryArrow}>›</Text>
          </View>
        </View>
        <View className={styles.entryRow} onClick={() => navigate(`/pages/acceptance/index?id=${currentOrder.id}`)}>
          <Text className={styles.entryLabel}>去验收</Text>
          <View className={styles.entryRight}>
            <Text className={styles.entryArrow}>›</Text>
          </View>
        </View>
      </View>

      <View className={styles.bottomBar}>
        <View className={[styles.bottomBtn, styles.bottomBtnDanger].join(' ')} onClick={handleCancel}>
          <Text className={[styles.bottomBtnText, styles.bottomBtnDangerText].join(' ')}>取消需求</Text>
        </View>
      </View>
    </View>
  );
};

export default OrderDetailPage;
