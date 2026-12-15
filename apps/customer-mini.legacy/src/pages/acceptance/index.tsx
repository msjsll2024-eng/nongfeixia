import React, { useMemo, useState } from 'react';
import { Radio, RadioGroup, Text, Textarea, View } from '@tarojs/components';
import Taro, { useRouter, useDidShow } from '@tarojs/taro';
import { useCustomerStore } from '@/store/useCustomerStore';
import styles from './index.module.scss';

const AcceptancePage: React.FC = () => {
  const router = useRouter();
  const orderId = router.params.id || '';
  const { orders, acceptOrder } = useCustomerStore();
  const [result, setResult] = useState('pass');
  const [reason, setReason] = useState('');

  useDidShow(async () => {
    try {
      const s = useCustomerStore.getState();
      await s.init();
      if (!s.orders.length) await s.refreshOrders();
    } catch {}
  });

  const currentOrder = useMemo(
    () => orders.find(item => item.id === orderId) || orders[0],
    [orders, orderId],
  );

  const handleConfirm = () => {
    if (!currentOrder) return;
    const pass = result === 'pass';
    if (pass) {
      Taro.showModal({
        title: '确认验收通过',
        content: '确认后任务将标记为已完成，同时飞手端的待验收状态会自动归档到接单记录-已完成，并生成作业报告，是否继续？',
        confirmText: '确认完成',
        confirmColor: '#19b56b',
        success: async r => {
          if (!r.confirm) return;
          try {
            await acceptOrder(currentOrder.id, true, reason || '');
            Taro.showToast({ title: '验收完成', icon: 'success' });
            setTimeout(() => Taro.navigateBack({ fail: () => Taro.switchTab({ url: '/pages/orders/index' }) }), 700);
          } catch (e: any) {
            Taro.showToast({ title: (e && e.message) || '提交失败，请重试', icon: 'none' });
          }
        },
      });
    } else {
      Taro.showModal({
        title: '确认验收不通过',
        content: reason?.trim() || '您未填写不通过原因，不通过后作业状态会回退到飞手端重新处理，是否继续？',
        confirmColor: '#ef4444',
        confirmText: '提交不通过',
        success: async r => {
          if (!r.confirm) return;
          try {
            await acceptOrder(currentOrder.id, false, reason || '');
            Taro.showToast({ title: '已通知飞手处理', icon: 'none' });
            setTimeout(() => Taro.navigateBack({ fail: () => Taro.switchTab({ url: '/pages/orders/index' }) }), 600);
          } catch (e: any) {
            Taro.showToast({ title: (e && e.message) || '提交失败，请重试', icon: 'none' });
          }
        },
      });
    }
  };

  return (
    <View className={styles.page}>
      <Text className={styles.title}>确认验收</Text>
      <Text className={styles.desc}>
        {currentOrder
          ? `${currentOrder.serviceType} · ${currentOrder.locationName} · ${currentOrder.acreage}亩${currentOrder.crop}`
          : '请根据留痕材料和现场情况确认本次作业结果。'}
      </Text>

      <View className={styles.card}>
        <Text className={styles.cardTitle}>验收材料</Text>
        <Text className={styles.line}>飞手已上传作业前后照片、轨迹和现场视频摘要。</Text>
        {currentOrder?.selectedQuotePrice ? (
          <Text className={styles.line}>已确认金额：¥{currentOrder.selectedQuotePrice}（飞手：{currentOrder.pilotName || '平台派单'}）</Text>
        ) : null}
      </View>

      <View className={styles.card}>
        <Text className={styles.cardTitle}>验收结果</Text>
        <RadioGroup onChange={event => setResult(event.detail.value)}>
          <View className={styles.option}>
            <Radio value='pass' checked={result === 'pass'} color='#19B56B' />
            <Text>验收通过</Text>
          </View>
          <View className={styles.option}>
            <Radio value='reject' checked={result === 'reject'} color='#19B56B' />
            <Text>验收不通过</Text>
          </View>
        </RadioGroup>
        <Textarea
          className={styles.textarea}
          value={reason}
          placeholder='如有问题，请描述面积不符、效果存疑或其他情况'
          onInput={event => setReason(event.detail.value)}
        />
      </View>

      <View className={styles.button} onClick={handleConfirm}>
        <Text className={styles.buttonText}>确认验收</Text>
      </View>
    </View>
  );
};

export default AcceptancePage;

