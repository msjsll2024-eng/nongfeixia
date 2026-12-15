import React, { useEffect, useMemo, useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import PilotTabBar from '@/components/PilotTabBar';
import { getUserRole, setUserRole } from '@/utils/role';
import styles from './index.module.scss';

export type PilotTaskStatus =
  | 'pending_survey'
  | 'pending_quote'
  | 'pending_prepare'
  | 'working'
  | 'completed';

type PilotTask = {
  id: string;
  orderCode: string;
  serviceType: string;
  locationName: string;
  acreage: string;
  crop: string;
  status: PilotTaskStatus;
  price: string;
  customer: string;
  phone: string;
  updatedAt: string;
  tags: string[];
};

const pilotTasks: PilotTask[] = [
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
    tags: ['需求方已选', '已回访确认'],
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
    tags: ['平台待回访', '个人任务'],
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
  {
    id: 'task-4',
    orderCode: 'NFX20260716003',
    serviceType: '飞防',
    locationName: '三亚市天涯区槟榔村西地块',
    acreage: '30',
    crop: '水稻',
    status: 'pending_quote',
    price: '待客户选择',
    customer: '王大姐',
    phone: '152****3340',
    updatedAt: '1小时前',
    tags: ['已报价 960', '等待客户确认'],
  },
];

const statusMap: Record<PilotTaskStatus, { label: string; tone: string }> = {
  pending_survey: { label: '待平台回访', tone: 'warning' },
  pending_quote: { label: '待客户确认报价', tone: 'warning' },
  pending_prepare: { label: '待上门开工', tone: 'info' },
  working: { label: '作业中', tone: 'success' },
  completed: { label: '已完成', tone: 'default' },
};

type TabKey = 'accepted' | 'pending';

const PilotIndex: React.FC = () => {
  const [tab, setTab] = useState<TabKey>('accepted');

  useEffect(() => {
    if (getUserRole() !== 'pilot') {
      setUserRole('pilot');
    }
  }, []);

  const { acceptedTasks, pendingTasks, acceptedCount, pendingCount } = useMemo(() => {
    const accepted = pilotTasks.filter(
      t => t.status === 'working' || t.status === 'pending_prepare',
    );
    const pending = pilotTasks.filter(
      t => t.status === 'pending_quote' || t.status === 'pending_survey',
    );
    return {
      acceptedTasks: accepted,
      pendingTasks: pending,
      acceptedCount: accepted.length,
      pendingCount: pending.length,
    };
  }, []);

  const tasks = tab === 'accepted' ? acceptedTasks : pendingTasks;

  const handleTaskClick = (task: PilotTask) => {
    if (task.status === 'working') {
      Taro.redirectTo({ url: `/pages/pilot/work?id=${task.id}` });
      return;
    }
    if (task.status === 'pending_prepare') {
      Taro.navigateTo({ url: `/pages/pilot/prepare?id=${task.id}` });
      return;
    }
    if (task.status === 'pending_survey') {
      Taro.showToast({ title: '平台回访中，完成后可进入准备', icon: 'none' });
      return;
    }
    if (task.status === 'pending_quote') {
      Taro.showToast({ title: '等待需求方确认报价', icon: 'none' });
    }
  };

  return (
    <View className={styles.pageSimple}>
      <View className={styles.taskTabs}>
        <View
          className={[styles.taskTab, tab === 'accepted' ? styles.taskTabActive : ''].join(' ')}
          onClick={() => setTab('accepted')}
        >
          <Text className={[styles.taskTabText, tab === 'accepted' ? styles.taskTabTextActive : ''].join(' ')}>
            已接任务
          </Text>
          {acceptedCount > 0 ? (
            <View className={[styles.taskTabBadge, tab === 'accepted' ? styles.taskTabBadgeActive : ''].join(' ')}>
              <Text className={styles.taskTabBadgeText}>{acceptedCount}</Text>
            </View>
          ) : null}
        </View>
        <View
          className={[styles.taskTab, tab === 'pending' ? styles.taskTabActive : ''].join(' ')}
          onClick={() => setTab('pending')}
        >
          <Text className={[styles.taskTabText, tab === 'pending' ? styles.taskTabTextActive : ''].join(' ')}>
            待确认任务
          </Text>
          {pendingCount > 0 ? (
            <View className={[styles.taskTabBadge, tab === 'pending' ? styles.taskTabBadgeActive : ''].join(' ')}>
              <Text className={styles.taskTabBadgeText}>{pendingCount}</Text>
            </View>
          ) : null}
        </View>
      </View>

      <View className={styles.list}>
        {tasks.length === 0 ? (
          <View className={styles.emptyCard}>
            <Text className={styles.emptyTitle}>
              {tab === 'accepted' ? '暂无已接任务' : '暂无待确认任务'}
            </Text>
            <Text className={styles.emptyDesc}>
              {tab === 'accepted'
                ? '去接单大厅接单，或等待平台派单。'
                : '没有待回访或待客户确认的任务。'}
            </Text>
            <View
              className={styles.emptyBtn}
              onClick={() => Taro.redirectTo({ url: '/pages/pilot/hall' })}
            >
              <Text className={styles.emptyBtnText}>去接单大厅</Text>
            </View>
          </View>
        ) : (
          tasks.map(task => {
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
                    <Text className={styles.metaLabel}>任务号</Text>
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
                  <Text className={styles.priceText}>{task.price.startsWith('¥') ? task.price : (task.price.includes('待') ? task.price : `¥${task.price}`)}</Text>
                </View>
              </View>
            );
          })
        )}
      </View>

      <View className={styles.safeBottom} />
      <PilotTabBar active="tasks" />
    </View>
  );
};

export default PilotIndex;
