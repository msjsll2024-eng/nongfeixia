import React from 'react';
import { View, Text } from '@tarojs/components';
import { DemandOrder } from '@/types';
import { orderStatusLabelMap } from '@/utils/order';
import styles from './index.module.scss';

interface Props {
  order?: DemandOrder;
  onDetail?: () => void;
  onCancel?: () => void;
}

const OngoingOrderCard: React.FC<Props> = ({ order, onDetail, onCancel }) => {
  if (!order) {
    return (
      <View className={styles.emptyCard}>
        <Text className={styles.emptyTitle}>您还没有进行中的需求</Text>
        <Text className={styles.emptyDesc}>输入作业需求后，平台会持续为您匹配附近飞手。</Text>
      </View>
    );
  }

  const hasQuote = order.status === 'pending_quote' && order.quotesCount > 0;
  const statusLabel = hasQuote ? '有报价' : orderStatusLabelMap[order.status];

  return (
    <View className={styles.card} onClick={onDetail}>
      <View className={styles.row}>
        <Text className={styles.title}>
          {order.serviceType} · {order.locationName}
        </Text>
        <View className={hasQuote ? styles.statusHot : styles.status}>
          {hasQuote ? <Text className={styles.statusIcon}>!</Text> : null}
          <Text>{statusLabel}</Text>
        </View>
      </View>
      <Text className={styles.meta}>
        {order.acreage}亩 · {order.crop} · {order.updatedAt}
      </Text>
      <View className={styles.metaRow}>
        <View className={styles.metaTags}>
          {order.price ? <Text className={styles.priceTag}>一口价 ¥{order.price}</Text> : null}
          {order.quotesCount > 0 ? <Text className={styles.quoteCount}>{order.quotesCount} 份报价</Text> : null}
        </View>
        <Text
          className={styles.cancelBtn}
          onClick={event => {
            event.stopPropagation();
            onCancel?.();
          }}
        >
          取消需求
        </Text>
      </View>
    </View>
  );
};

export default OngoingOrderCard;
