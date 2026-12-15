import React, { useMemo, useState } from 'react';
import { Input, Text, View } from '@tarojs/components';
import Taro, { useRouter } from '@tarojs/taro';
import { useCustomerStore } from '@/store/useCustomerStore';
import { QuoteItem } from '@/types';
import styles from './task-detail.module.scss';

const hallOrderMap: Record<string, {
  id: string;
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
}> = {
  'order-1': {
    id: 'order-1', serviceType: '飞防', locationName: '三亚市海棠区藤桥东侧地块', acreage: '26',
    crop: '水稻', distance: '3.2km', priceMode: '报价', refPrice: '80-110', quoteCount: 2,
    urgency: '今天17:00前到场', note: '病虫害防治，地块平整，便于无人机起降',
    tags: ['平台兜底', '病虫害防治'], updatedAt: '3分钟前', customerName: '李建军',
  },
  'order-2': {
    id: 'order-2', serviceType: '巡检', locationName: '海棠区南田农场东侧地块', acreage: '18',
    crop: '芒果', distance: '4.4km', priceMode: '报价', refPrice: '30-50', quoteCount: 1,
    urgency: '明天上午完成巡检', note: '需要先巡检后决定是否飞防，重点看挂果情况',
    tags: ['丘陵果园', '巡检经验优先'], updatedAt: '22分钟前', customerName: '张大哥',
  },
  'order-3': {
    id: 'order-3', serviceType: '播撒', locationName: '崖州区拱北村北侧农田', acreage: '42',
    crop: '玉米', distance: '5.8km', priceMode: '定价', refPrice: '1280', quoteCount: 0,
    urgency: '今天下午前到场', note: '玉米种子播撒，要求均匀，风力低于3级作业',
    tags: ['一口价', '平台派单优先'], updatedAt: '15分钟前', customerName: '陈老板',
  },
  'hall-4': {
    id: 'hall-4', serviceType: '飞防', locationName: '天涯区台楼村橡胶园', acreage: '65',
    crop: '橡胶', distance: '12km', priceMode: '定价', refPrice: '2580', quoteCount: 0,
    urgency: '明后两天均可', note: '大额任务，地形复杂，建议双机协同作业',
    tags: ['大额任务', '地形复杂'], updatedAt: '1小时前', customerName: '海南橡胶分公司',
  },
};

const TaskDetailPage: React.FC = () => {
  const router = useRouter();
  const id = router.params.id || 'order-1';
  const { orders, quotesByOrderId, addQuote } = useCustomerStore();
  const task = useMemo(() => hallOrderMap[id] || Object.values(hallOrderMap)[0], [id]);
  const linkedOrder = useMemo(() => orders.find(o => o.id === id), [orders, id]);
  const existingQuotes = quotesByOrderId[id] || [];
  const [priceText, setPriceText] = useState('');

  const infoRows: Array<[string, string]> = [
    ['作业类型', task.serviceType],
    ['地块位置', task.locationName],
    ['作业面积', `${task.acreage}亩`],
    ['作物类型', task.crop],
    ['距离我', task.distance],
    ['发布时间', task.updatedAt],
    ['需求方', task.customerName],
  ];

  const handleBack = () => {
    Taro.navigateBack({ delta: 1, fail: () => Taro.redirectTo({ url: '/pages/pilot/hall' }) });
  };

  const handleSubmit = () => {
    const isDirect = task.priceMode === '定价';
    const acreage = Number(task.acreage) || 1;
    if (!isDirect) {
      const rawPrice = priceText.trim();
      if (!rawPrice) {
        Taro.showToast({ title: '请输入单价', icon: 'none' });
        return;
      }
      const pricePerMu = Number(rawPrice);
      if (Number.isNaN(pricePerMu) || pricePerMu <= 0) {
        Taro.showToast({ title: '单价不合法', icon: 'none' });
        return;
      }
      const total = Math.round(pricePerMu * acreage);
      Taro.showModal({
        title: '确认提交报价',
        content: `单价 ¥${pricePerMu.toFixed(1)}/亩 × ${acreage}亩 = 总价 ¥${total}，提交后需求方将在报价列表中看到你，等待对方选择确认。`,
        confirmText: '确认提交',
        confirmColor: '#19b56b',
        success: res => {
          if (!res.confirm) return;
          const quote: QuoteItem = {
            id: `pquote-${Date.now()}`,
            pilotName: '平台飞手·王师傅',
            typeLabel: `${pricePerMu.toFixed(1)}元/亩`,
            distance: task.distance,
            score: '4.9',
            price: String(total),
            arrivalHint: '预计30分钟内与您确认',
            tags: ['已认证', '平台保障'],
          };
          addQuote(task.id, quote, 'quote');
          Taro.showToast({ title: '报价已提交，等待选择', icon: 'success' });
          setTimeout(() => Taro.redirectTo({ url: '/pages/pilot/index' }), 600);
        },
      });
      return;
    }

    const priceNum = Number(task.refPrice);
    const quote: QuoteItem = {
      id: `pquote-${Date.now()}`,
      pilotName: '平台飞手·王师傅',
      typeLabel: '一口价抢单',
      distance: task.distance,
      score: '4.9',
      price: String(priceNum),
      arrivalHint: '已确认接单，立即开始电话回访',
      tags: ['平台直营', '2架无人机'],
    };
    Taro.showModal({
      title: '确认抢单',
      content: `一口价 ¥${task.refPrice}（${(priceNum / acreage).toFixed(1)}元/亩），确认后需求方将看到你已选中，并进入待确认作业信息流程。`,
      confirmText: '确认抢单',
      confirmColor: '#19b56b',
      success: res => {
        if (!res.confirm) return;
        addQuote(task.id, quote, 'direct');
        Taro.showToast({ title: '已进入待确认', icon: 'success' });
        setTimeout(() => Taro.redirectTo({ url: '/pages/pilot/index' }), 600);
      },
    });
  };

  return (
    <View className={styles.page}>
      <View className={styles.header}>
        <View className={styles.headTop}>
          <Text className={styles.backBtn} onClick={handleBack}>‹ 返回</Text>
          <Text className={styles.headTitle}>需求详情</Text>
          <View style={{ width: 100 }} />
        </View>

        <View className={styles.headCard}>
          <View className={styles.headRow}>
            <View className={styles.serviceChip}>{task.serviceType}</View>
            <Text className={styles.headDistance}>{task.distance} · {task.updatedAt}</Text>
          </View>
          <Text className={styles.headLocation}>{task.locationName}</Text>
          <View className={styles.headMetaRow}>
            <View className={styles.headMetaCell}>
              <Text className={styles.headMetaLabel}>面积</Text>
              <Text className={styles.headMetaValue}>{task.acreage}亩</Text>
            </View>
            <View className={styles.headMetaCell}>
              <Text className={styles.headMetaLabel}>作物</Text>
              <Text className={styles.headMetaValue}>{task.crop}</Text>
            </View>
            <View className={styles.headMetaCell}>
              <Text className={styles.headMetaLabel}>模式</Text>
              <Text
                className={[
                  styles.headMetaValue,
                  task.priceMode === '定价' ? styles.priceBold : '',
                ].join(' ')}
              >
                {task.priceMode === '定价' ? `一口价¥${task.refPrice}` : `报价(${task.refPrice}元/亩)`}
              </Text>
            </View>
          </View>
          {existingQuotes.length > 0 || linkedOrder?.quotesCount ? (
            <View className={styles.quoteHintRed}>已有 {Math.max(existingQuotes.length, linkedOrder?.quotesCount || 0)} 份报价</View>
          ) : null}
        </View>
      </View>

      <View className={styles.body}>
        <View className={styles.card}>
          <View className={styles.cardTitleRow}>
            <Text className={styles.cardTitle}>基础信息</Text>
            <Text className={styles.cardSub}>任务编号 NF-{task.id.padStart(8, '0').slice(-8)}</Text>
          </View>
          {infoRows.map(([k, v]) => (
            <View key={k} className={styles.row}>
              <Text className={styles.rowLabel}>{k}</Text>
              <Text className={styles.rowValue}>{v}</Text>
            </View>
          ))}
        </View>

        <View className={styles.card}>
          <View className={styles.cardTitleRow}>
            <Text className={styles.cardTitle}>需求说明与要求</Text>
          </View>
          <View className={styles.requireBlock}>
            <Text className={styles.requireLabel}>时间要求</Text>
            <Text className={styles.requireValue}>{task.urgency}</Text>
          </View>
          <View className={styles.requireBlock}>
            <Text className={styles.requireLabel}>补充说明</Text>
            <Text className={styles.requireValue}>{task.note}</Text>
          </View>
          <View className={styles.tagsRow}>
            {task.tags.map(tag => (
              <Text key={tag} className={styles.tagPill}>{tag}</Text>
            ))}
          </View>
        </View>

        <View className={styles.card}>
          <View className={styles.cardTitleRow}>
            <Text className={styles.cardTitle}>平台说明</Text>
          </View>
          <Text className={styles.platformText}>
            1. 下单前请先确认地块实际面积与通行条件，如有出入请及时在回访中告知需求方。{'\n'}
            2. 报价/抢单后平台会以短信+电话通知双方，保持电话畅通优先调度。{'\n'}
            3. 作业结束上传留痕后，进入待验收阶段，需求方24小时内确认。
          </Text>
        </View>
      </View>

      <View className={styles.bottomBar}>
        {task.priceMode === '定价' ? (
          <View className={styles.quoteBlock}>
            <View>
              <Text className={styles.bottomLabel}>一口价（含税含药）</Text>
              <Text className={styles.priceBig}>¥{task.refPrice}</Text>
            </View>
            <View className={styles.primaryBtn} onClick={handleSubmit}>
              <Text className={styles.primaryBtnText}>立即抢单</Text>
            </View>
          </View>
        ) : (
          <View className={styles.quoteBlock}>
            <View className={styles.quoteBlockCol}>
              <Text className={styles.bottomLabel}>
                我要报价 · 参考 {task.refPrice} 元/亩 · {task.acreage}亩
              </Text>
              <View className={styles.quoteInputRow}>
                <View className={styles.quoteInputWrap}>
                  <Text className={styles.quoteUnit}>¥</Text>
                  <Input
                    className={styles.quoteInput}
                    type="digit"
                    placeholder="请输入单价（元/亩）"
                    value={priceText}
                    onInput={e => setPriceText(e.detail.value)}
                  />
                  <Text className={styles.quoteUnit2}>/亩</Text>
                </View>
                {priceText ? (
                  <Text className={styles.perMuHint}>
                    合计 ¥ {Math.round((Number(priceText) || 0) * (Number(task.acreage) || 1))}
                  </Text>
                ) : null}
              </View>
            </View>
            <View className={styles.primaryBtn} onClick={handleSubmit}>
              <Text className={styles.primaryBtnText}>提交报价</Text>
            </View>
          </View>
        )}
      </View>
    </View>
  );
};

export default TaskDetailPage;
