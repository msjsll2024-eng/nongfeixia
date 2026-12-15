import React, { useMemo } from 'react';
import { Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import styles from './index.module.scss';

const pilotTasks = [
  {
    id: 'task-1',
    orderCode: 'NFX20260716001',
    serviceType: '飞防',
    locationName: '三亚市海棠区藤桥东侧地块',
    acreage: '26',
    crop: '水稻',
    status: 'pending_prepare',
    price: '980',
    customer: '李建军',
    phone: '138****8821',
    updatedAt: '3分钟前',
    tags: ['平台保障', '已回访确认'],
  },
  {
    id: 'task-2',
    orderCode: 'NFX20260716002',
    serviceType: '巡检',
    locationName: '海棠区南田农场东侧地块',
    acreage: '18',
    crop: '芒果',
    status: 'pending_survey',
    price: '560',
    customer: '张大哥',
    phone: '139****1120',
    updatedAt: '20分钟前',
    tags: ['待回访确认', '个人订单'],
  },
  {
    id: 'task-3',
    orderCode: 'NFX20260715014',
    serviceType: '播撒',
    locationName: '藤桥镇北侧坡地果园',
    acreage: '42',
    crop: '香蕉',
    status: 'working',
    price: '1280',
    customer: '陈老板',
    phone: '137****6601',
    updatedAt: '作业中',
    tags: ['当前作业', '平台调度'],
  },
];

const statusMap: Record<string, { label: string; tone: string }> = {
  pending_survey: { label: '待回访确认', tone: 'warning' },
  pending_prepare: { label: '待上门开工', tone: 'info' },
  working: { label: '作业中', tone: 'success' },
  completed: { label: '已完成', tone: 'default' },
};

const PilotIndex: React.FC = () => {
  const tasks = useMemo(() => pilotTasks, []);
  const pendingCount = tasks.filter(t => ['pending_survey', 'pending_prepare'].includes(t.status)).length;
  const workingCount = tasks.filter(t => t.status === 'working').length;

  const handleTaskClick = (task: typeof tasks[number]) => {
    if (task.status === 'working') {
      Taro.switchTab({ url: '/pages/work/index' });
      return;
    }
    if (task.status === 'pending_survey') {
      Taro.navigateTo({ url: `/pages/survey/index?id=${task.id}` });
      return;
    }
    Taro.navigateTo({ url: `/pages/prepare/index?id=${task.id}` });
  };

  return (
    <View className={styles.page}>
      <View className={styles.hero}>
        <View className={styles.heroTop}>
          <View className={styles.avatarWrap}>
            <View className={styles.avatar}>
              <Text className={styles.avatarText}>飞</Text>
            </View>
            <View className={styles.certifiedDot} />
          </View>
          <View className={styles.heroInfo}>
            <View className={styles.nameRow}>
              <Text className={styles.name}>王师傅</Text>
              <View className={styles.badge}>
                <Text className={styles.badgeText}>平台认证</Text>
              </View>
            </View>
            <Text className={styles.sub}>平台直营队 · 海棠保障站 · 8年经验</Text>
          </View>
        </View>

        <View className={styles.statsRow}>
          <View className={styles.statItem}>
            <Text className={styles.statNumber}>{pendingCount}</Text>
            <Text className={styles.statLabel}>待接单任务</Text>
          </View>
          <View className={styles.statItem}>
            <Text className={styles.statNumber}>{workingCount}</Text>
            <Text className={styles.statLabel}>作业中</Text>
          </View>
          <View className={styles.statItem}>
            <Text className={styles.statNumber}>4.9</Text>
            <Text className={styles.statLabel}>服务评分</Text>
          </View>
        </View>
      </View>

      <View className={styles.sectionHead}>
        <Text className={styles.sectionTitle}>今日任务</Text>
        <Text className={styles.sectionDesc}>按状态推进，整卡进入下一步流程</Text>
      </View>

      <View className={styles.list}>
        {tasks.map(task => {
          const status = statusMap[task.status] || statusMap.pending_prepare;
          return (
            <View key={task.id} className={styles.card} onClick={() => handleTaskClick(task)}>
              <View className={styles.cardHead}>
                <View className={styles.headLeft}>
                  <Text className={styles.title}>
                    {task.serviceType} · {task.locationName}
                  </Text>
                </View>
                <Text className={[styles.statusTag, styles[`statusTag${status.tone}`]].join(' ')}>
                  {status.label}
                </Text>
              </View>

              <View className={styles.metaGrid}>
                <View className={styles.metaCell}>
                  <Text className={styles.metaLabel}>面积</Text>
                  <Text className={styles.metaValue}>{task.acreage}亩</Text>
                </View>
                <View className={styles.metaCell}>
                  <Text className={styles.metaLabel}>作物</Text>
                  <Text className={styles.metaValue}>{task.crop}</Text>
                </View>
                <View className={styles.metaCell}>
                  <Text className={styles.metaLabel}>订单号</Text>
                  <Text className={styles.metaValue}>{task.orderCode}</Text>
                </View>
                <View className={styles.metaCell}>
                  <Text className={styles.metaLabel}>更新</Text>
                  <Text className={styles.metaValue}>{task.updatedAt}</Text>
                </View>
              </View>

              <View className={styles.tagsRow}>
                {task.tags.map(tag => (
                  <Text key={tag} className={styles.tagPill}>{tag}</Text>
                ))}
              </View>

              <View className={styles.cardFoot}>
                <View className={styles.footLeft}>
                  <Text className={styles.customerText}>需求方：{task.customer} · {task.phone}</Text>
                </View>
                <Text className={styles.priceText}>¥{task.price}</Text>
              </View>
            </View>
          );
        })}
      </View>
    </View>
  );
};

export default PilotIndex;
