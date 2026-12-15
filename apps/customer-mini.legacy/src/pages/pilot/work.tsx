import React, { useEffect, useMemo, useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro, { useRouter } from '@tarojs/taro';
import PilotTabBar from '@/components/PilotTabBar';
import { setUserRole } from '@/utils/role';
import { useCustomerStore } from '@/store/useCustomerStore';
import styles from './work.module.scss';

const PAGE_TITLE_EMPTY = '选择作业任务';
const PAGE_SUB_EMPTY = '请先选择一个作业中的任务再进入作业监管';
const PAGE_TITLE_SELECT = '选择作业任务';

const telemetry = {
  speed: '12m/s',
  height: '8m',
  battery: '68%',
  progress: '45%',
  eta: '18分钟',
  distance: '6.4km',
  acreageDone: '11.7',
};

const progressStages = [
  { key: 'prepare', label: '准备完成' },
  { key: 'working', label: '飞行作业' },
  { key: 'finished', label: '作业结束' },
  { key: 'accepted', label: '验收完成' },
];

type PilotTaskStatus = 'pending_prepare' | 'pending_survey' | 'working' | 'pending_acceptance' | 'completed';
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

const staticTasks: PilotTask[] = [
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
    tags: ['待回访确认', '个人任务'],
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

const PilotWork: React.FC = () => {
  const router = useRouter();
  const [stage, setStage] = useState<'prepare' | 'working' | 'finished' | 'accepted'>('working');
  const { orders, updateOrder } = useCustomerStore();

  useEffect(() => {
    setUserRole('pilot');
  }, []);

  const mergedTasks: PilotTask[] = useMemo(() => {
    const byId = new Map(staticTasks.map(t => [t.id, { ...t }]));
    orders.forEach(o => {
      const isMine = o.pilotName && (o.pilotName.includes('王师傅') || o.pilotName.includes('王建军'));
      if (!isMine) return;
      if (byId.has(o.id)) {
        const existing = byId.get(o.id)!;
        const next: PilotTaskStatus =
          o.status === 'pending_acceptance' ? 'pending_acceptance' :
          o.status === 'completed' ? 'completed' :
          o.status === 'working' ? 'working' : existing.status;
        byId.set(o.id, {
          ...existing,
          status: next,
          price: String(o.selectedQuotePrice || existing.price),
          serviceType: o.serviceType || existing.serviceType,
          locationName: o.locationName || existing.locationName,
          acreage: String(o.acreage || existing.acreage),
          crop: o.crop || existing.crop,
        });
      } else {
        const next: PilotTaskStatus =
          o.status === 'pending_acceptance' ? 'pending_acceptance' :
          o.status === 'completed' ? 'completed' :
          o.status === 'working' ? 'working' : 'pending_prepare';
        byId.set(o.id, {
          id: o.id,
          orderCode: `NFX-${o.id.slice(-8).padStart(8, '0')}`,
          serviceType: o.serviceType,
          locationName: o.locationName,
          acreage: String(o.acreage),
          crop: o.crop,
          status: next,
          price: String(o.selectedQuotePrice || 0),
          customer: o.pilotName ? '平台派单' : '个人任务',
          phone: '138****8821',
          updatedAt: o.updatedAt,
          tags: ['平台保障'],
        });
      }
    });
    return Array.from(byId.values());
  }, [orders]);

  const workingTasks = useMemo(
    () => mergedTasks.filter(t => t.status === 'working' || t.status === 'pending_prepare' || t.status === 'pending_acceptance' || t.status === 'completed'),
    [mergedTasks],
  );

  const currentId = router.params.id || '';
  const target = useMemo<PilotTask | null>(() => {
    if (currentId) {
      return mergedTasks.find(t => t.id === currentId) || null;
    }
    return workingTasks[0] || null;
  }, [currentId, workingTasks, mergedTasks]);

  useEffect(() => {
    if (!target) return;
    if (target.status === 'completed') setStage('accepted');
    else if (target.status === 'pending_acceptance') setStage('finished');
    else if (target.status === 'working' || target.status === 'pending_prepare') setStage('working');
  }, [target?.status, target?.id]);

  if (!target) {
    return (
      <View className={styles.page}>
        <View className={styles.header}>
          <View className={styles.headTop}>
            <View className={styles.titleWrap}>
              <Text className={styles.title}>{PAGE_TITLE_EMPTY}</Text>
              <Text className={styles.subTitle}>{PAGE_SUB_EMPTY}</Text>
            </View>
            <View className={styles.headPlaceholder} />
          </View>
        </View>

        <View className={styles.emptyWrap}>
          <View className={styles.emptyCard}>
            <Text className={styles.emptyTitle}>当前没有作业中的任务</Text>
            <Text className={styles.emptyDesc}>可以先在任务页选择一个待开工任务，或去接单大厅接新单。</Text>
            <View className={styles.emptyActions}>
              <View
                className={styles.ghostBtn}
                onClick={() => Taro.redirectTo({ url: '/pages/pilot/index' })}
              >
                <Text className={styles.ghostBtnText}>去任务页</Text>
              </View>
              <View
                className={styles.primaryBtnSmall}
                onClick={() => Taro.redirectTo({ url: '/pages/pilot/hall' })}
              >
                <Text className={styles.primaryBtnTextSmall}>去接单大厅</Text>
              </View>
            </View>
          </View>
        </View>

        <View className={styles.safeBottom} />
        <PilotTabBar active="work" />
      </View>
    );
  }

  if (!currentId && workingTasks.length > 1) {
    return (
      <View className={styles.page}>
        <View className={styles.header}>
          <View className={styles.headTop}>
            <View className={styles.titleWrap}>
              <Text className={styles.title}>{PAGE_TITLE_SELECT}</Text>
              <Text className={styles.subTitle}>有 {workingTasks.length} 个任务可进入作业监管</Text>
            </View>
            <View className={styles.headPlaceholder} />
          </View>
        </View>

        <View className={styles.selectList}>
          {workingTasks.map(task => (
            <View
              key={task.id}
              className={styles.selectCard}
              onClick={() => Taro.redirectTo({ url: `/pages/pilot/work?id=${task.id}` })}
            >
              <View className={styles.selectHead}>
                <View className={styles.serviceChip}>{task.serviceType}</View>
                <Text className={styles.selectSub}>
                  {task.status === 'working' ? '作业中'
                    : task.status === 'pending_acceptance' ? '待验收 · 作业已结束'
                    : task.status === 'completed' ? '已完成 · 可查看报告'
                    : '待开工 · 准备完成'}
                </Text>
              </View>
              <Text className={styles.selectLoc}>{task.locationName}</Text>
              <View className={styles.selectMeta}>
                <Text className={styles.selectMetaCell}>
                  面积 <Text style={{ color: '#111827', fontWeight: 700 }}>{task.acreage}亩</Text>
                </Text>
                <Text className={styles.selectMetaCell}>
                  作物 <Text style={{ color: '#111827', fontWeight: 700 }}>{task.crop}</Text>
                </Text>
                <Text className={styles.selectMetaCell}>
                  金额 <Text style={{ color: '#16a34a', fontWeight: 700 }}>¥{task.price}</Text>
                </Text>
              </View>
              <View className={styles.selectFoot}>
                <Text className={styles.selectCust}>需求方：{task.customer} · {task.phone}</Text>
                <View className={styles.selectAction}>
                  <Text className={styles.selectActionText}>
                    {task.status === 'completed' ? '查看作业报告 →' : '进入作业 →'}
                  </Text>
                </View>
              </View>
            </View>
          ))}
        </View>

        <View className={styles.safeBottom} />
        <PilotTabBar active="work" />
      </View>
    );
  }

  const totalAcreage = Number(target.acreage) || 0;
  const done = totalAcreage
    ? ((Number(telemetry.acreageDone) / totalAcreage) * 100).toFixed(0) + '%'
    : telemetry.progress;

  const handleFinish = () => {
    Taro.showModal({
      title: '结束作业',
      content: '确认结束后，任务将进入待验收状态，同时移除上传留痕/上报异常按钮，是否继续？',
      confirmColor: '#ef4444',
      confirmText: '结束作业',
      success: r => {
        if (!r.confirm) return;
        setStage('finished');
        orders.forEach(o => {
          if (o.id === target.id || target.id === 'task-3') {
            if (o.pilotName && (o.pilotName.includes('王师傅') || o.pilotName.includes('王建军'))) {
              updateOrder(o.id, { status: 'pending_acceptance' });
            }
          }
        });
        Taro.showToast({ title: '已进入待验收', icon: 'success' });
      },
    });
  };

  const handlePendingAcceptance = () => {
    Taro.showModal({
      title: '待验收',
      content: '作业数据与留痕影像已同步给需求方，等待客户在任务详情里点击「验收完成」后会自动归档到接单记录-已完成，是否提醒客户验收？',
      confirmText: '提醒客户',
      cancelText: '知道了',
      confirmColor: '#19b56b',
      success: r => {
        if (r.confirm) {
          Taro.showToast({ title: '已发送验收提醒', icon: 'success' });
        }
      },
    });
  };

  return (
    <View className={styles.page}>
      <View className={styles.header}>
        <View className={styles.headTop}>
          <View className={styles.titleWrap}>
            <Text className={styles.title}>
              {target.serviceType}作业{target.status === 'working' ? '中' :
                target.status === 'pending_acceptance' ? '·待验收' :
                  target.status === 'completed' ? '·已完成' :
                    '·准备完成'}
            </Text>
            <Text className={styles.subTitle}>
              {target.locationName} · {target.acreage}亩{target.crop}
            </Text>
          </View>
          <View className={styles.headPlaceholder} />
        </View>

        <View className={styles.stages}>
          {progressStages.map((s, idx) => {
            const currentIndex = progressStages.findIndex(item => item.key === stage);
            const isActive = idx <= currentIndex;
            const isCurrent = idx === currentIndex;
            return (
              <View key={s.key} className={styles.stageItem}>
                <View
                  className={[
                    styles.stageDot,
                    isActive ? styles.stageDotActive : '',
                    isCurrent ? styles.stageDotCurrent : '',
                  ].join(' ')}
                >
                  {isCurrent ? <View className={styles.stageInner} /> : null}
                </View>
                <Text
                  className={[styles.stageText, isActive ? styles.stageTextActive : ''].join(' ')}
                >
                  {s.label}
                </Text>
                {idx < progressStages.length - 1 ? (
                  <View
                    className={[
                      styles.stageLine,
                      isActive && idx < currentIndex ? styles.stageLineActive : '',
                    ].join(' ')}
                  />
                ) : null}
              </View>
            );
          })}
        </View>
      </View>

      {target.status === 'completed' ? (
        <View className={styles.completedCard}>
          <View className={styles.completedHead}>
            <View className={styles.completedBadge}>✓ 验收完成</View>
            <Text className={styles.completedTime}>{target.updatedAt}</Text>
          </View>
          <Text className={styles.completedTitle}>作业已归档，可在我的页查看完整接单记录</Text>
          <View
            className={styles.primaryBtnWide}
            onClick={() => Taro.redirectTo({ url: `/pages/pilot/report?id=${target.id}` })}
          >
            <Text className={styles.primaryBtnText}>查看作业报告</Text>
          </View>
        </View>
      ) : (
        <>
          <View className={styles.mapCard}>
            <View className={styles.mapOverlayTop}>
              <View className={styles.chipGreen}>监管已开启</View>
              <View className={styles.chipBlue}>数据同步中</View>
            </View>
            <View className={styles.mapBody}>
              <View className={styles.mapLandLayer} />
              <View className={styles.mapTrack} />
              <View className={styles.mapDrone}>
                <View className={styles.mapDronePulse} />
                <View className={styles.mapDroneDot} />
              </View>
            </View>
            <View className={styles.mapOverlayBottom}>
              <View className={styles.mapInfo}>
                <Text className={styles.mapInfoLabel}>已作业</Text>
                <Text className={styles.mapInfoValue}>
                  {telemetry.acreageDone}亩 / {target.acreage}亩
                </Text>
              </View>
              <View className={styles.progressBar}>
                <View className={styles.progressFill} style={{ width: done }} />
              </View>
            </View>
          </View>

          <View className={styles.metricsGrid}>
            {[
              { label: '飞行速度', value: telemetry.speed, tone: 'green' },
              { label: '飞行高度', value: telemetry.height, tone: 'blue' },
              { label: '电池电量', value: telemetry.battery, tone: 'orange' },
              { label: '剩余时间', value: telemetry.eta, tone: 'green' },
              { label: '已飞距离', value: telemetry.distance, tone: 'blue' },
              { label: '作业进度', value: done, tone: 'orange' },
            ].map(item => (
              <View key={item.label} className={styles.metricCard}>
                <Text className={[styles.metricTone, styles[`metricTone${item.tone}`]].join(' ')} />
                <Text className={styles.metricLabel}>{item.label}</Text>
                <Text className={styles.metricValue}>{item.value}</Text>
              </View>
            ))}
          </View>

          <View className={styles.card}>
            <View className={styles.cardHead}>
              <Text className={styles.cardTitle}>现场视频与设备</Text>
              <Text className={styles.cardMore}>
                {stage === 'finished' ? '已上传归档' : '实时同步'}
              </Text>
            </View>
            <View className={styles.videoGrid}>
              <View className={styles.videoSlot}>
                <View className={styles.videoPlaceholder}>
                  <View className={styles.videoBlink} />
                  <Text className={styles.videoLabel}>现场摄像头</Text>
                </View>
                <Text className={styles.videoState}>
                  {stage === 'finished' ? '留痕已归档' : '在线 · 1080P'}
                </Text>
              </View>
              <View className={styles.videoSlot}>
                <View className={styles.videoPlaceholder}>
                  <View className={[styles.videoBlink, styles.videoBlinkBlue]} />
                  <Text className={styles.videoLabel}>无人机图传</Text>
                </View>
                <Text className={styles.videoState}>
                  {stage === 'finished' ? '航迹已保存' : '稳定 · 延迟 180ms'}
                </Text>
              </View>
            </View>
          </View>
        </>
      )}

      <View className={styles.actionRow}>
        {target.status === 'completed' ? (
          <>
            <View
              className={styles.ghostBtn}
              onClick={() => Taro.redirectTo({ url: '/pages/pilot/index' })}
            >
              <Text className={styles.ghostBtnText}>返回任务列表</Text>
            </View>
            <View
              className={styles.primaryBtn}
              onClick={() => Taro.redirectTo({ url: `/pages/pilot/report?id=${target.id}` })}
            >
              <Text className={styles.primaryBtnText}>作业报告</Text>
            </View>
          </>
        ) : stage === 'finished' || target.status === 'pending_acceptance' ? (
          <View className={styles.primaryBtnWide} onClick={handlePendingAcceptance}>
            <Text className={styles.primaryBtnText}>待验收 · 等待客户确认</Text>
          </View>
        ) : (
          <>
            <View
              className={styles.ghostBtn}
              onClick={() => Taro.showToast({ title: '留痕已上传', icon: 'success' })}
            >
              <Text className={styles.ghostBtnText}>上传留痕</Text>
            </View>
            <View
              className={styles.ghostBtn}
              onClick={() => Taro.showToast({ title: '异常已记录', icon: 'none' })}
            >
              <Text className={styles.ghostBtnText}>上报异常</Text>
            </View>
            <View className={styles.primaryBtn} onClick={handleFinish}>
              <Text className={styles.primaryBtnText}>结束作业</Text>
            </View>
          </>
        )}
      </View>

      <View className={styles.safeBottom} />
      <PilotTabBar active="work" />
    </View>
  );
};

export default PilotWork;
