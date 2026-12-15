import React from 'react';
import { Button, Text, View } from '@tarojs/components';
import Taro, { useRouter, useDidShow } from '@tarojs/taro';
import { useCustomerStore } from '@/store/useCustomerStore';
import styles from './index.module.scss';

const QuotesPage: React.FC = () => {
  const router = useRouter();
  const orderId = router.params.id || 'order-1';
  const { setActiveOrder, quotesByOrderId, winQuote } = useCustomerStore();
  const quotes = quotesByOrderId[orderId] || [];

  useDidShow(async () => {
    try {
      const s = useCustomerStore.getState();
      await s.init();
      await s.refreshQuotes(orderId).catch(() => {});
      if (!s.orders.length) await s.refreshOrders();
    } catch {}
  });

  const handleSelectPilot = async (quoteId: string) => {
    setActiveOrder(orderId);
    try {
      await winQuote(orderId, quoteId);
      Taro.showToast({ title: '已选中该飞手', icon: 'success' });
      setTimeout(() => Taro.navigateBack(), 500);
    } catch (e: any) {
      Taro.showToast({ title: (e && e.message) || '选择失败，请重试', icon: 'none' });
    }
  };

  return (
    <View className={styles.page}>
      <Text className={styles.title}>查看报价</Text>
      <Text className={styles.desc}>优先展示平台保障飞手，也可按价格和到场时间自主选择。</Text>

      {quotes.map(quote => (
        <View key={quote.id} className={styles.card}>
          <View className={styles.row}>
            <Text className={styles.name}>{quote.pilotName}</Text>
            <Text className={styles.tag}>{quote.typeLabel}</Text>
          </View>
          <Text className={styles.price}>报价：{quote.price}元</Text>
          <Text className={styles.meta}>
            {quote.distance} · 评分 {quote.score} · {quote.arrivalHint}
          </Text>
          <View className={styles.tags}>
            {quote.tags.map(item => (
              <Text key={item} className={styles.subTag}>
                {item}
              </Text>
            ))}
          </View>
          {quote.isWon ? (
            <View className={[styles.button, styles.buttonDisabled].join(' ')}>
              <Text className={styles.buttonTextDisabled}>已中标</Text>
            </View>
          ) : (
            <Button
              className={styles.button}
              onClick={() => handleSelectPilot(String(quote.id))}
            >
              确认选择
            </Button>
          )}
        </View>
      ))}

      {quotes.length === 0 ? (
        <View className={styles.emptyCard}>
          <Text className={styles.emptyTitle}>暂无报价</Text>
          <Text className={styles.emptyDesc}>附近飞手正在陆续报价中，请稍后刷新或返回任务列表等待平台推送。</Text>
        </View>
      ) : null}
    </View>
  );
};

export default QuotesPage;
