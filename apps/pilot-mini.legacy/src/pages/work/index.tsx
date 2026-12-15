import React, { useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import styles from './index.module.scss';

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

const WorkPage: React.FC = () => {
  const [stage] = useState<'prepare' | 'working' | 'finished' | 'accepted'>('working');

  return (
    <View className={styles.page}>
      <View className={styles.header}>
        <View className={styles.headTop}>
          <View className={styles.titleWrap}>
            <Text className={styles.title}>飞防作业中</Text>
            <Text className={styles.subTitle}>海棠区藤桥东侧地块 · 26亩水稻</Text>
          </View>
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
                    className={[styles.stageLine, isActive && idx < currentIndex ? styles.stageLineActive : ''].join(' ')}
                  />
                ) : null}
              </View>
            );
          })}
        </View>
      </View>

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
            <Text className={styles.mapInfoValue}>{telemetry.acreageDone}亩 / {26}亩</Text>
          </View>
          <View className={styles.progressBar}>
            <View className={styles.progressFill} style={{ width: telemetry.progress }} />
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
          { label: '作业进度', value: telemetry.progress, tone: 'orange' },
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
          <Text className={styles.cardMore}>实时同步</Text>
        </View>
        <View className={styles.videoGrid}>
          <View className={styles.videoSlot}>
            <View className={styles.videoPlaceholder}>
              <View className={styles.videoBlink} />
              <Text className={styles.videoLabel}>现场摄像头</Text>
            </View>
            <Text className={styles.videoState}>在线 · 1080P</Text>
          </View>
          <View className={styles.videoSlot}>
            <View className={styles.videoPlaceholder}>
              <View className={[styles.videoBlink, styles.videoBlinkBlue]} />
              <Text className={styles.videoLabel}>无人机图传</Text>
            </View>
            <Text className={styles.videoState}>稳定 · 延迟 180ms</Text>
          </View>
        </View>
      </View>

      <View className={styles.actionRow}>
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
        <View
          className={styles.primaryBtn}
          onClick={() =>
            Taro.showModal({
              title: '结束作业',
              content: '确认结束后，订单将进入待验收状态，是否继续？',
              confirmColor: '#ef4444',
              confirmText: '结束作业',
              success: r => {
                if (r.confirm) {
                  Taro.showToast({ title: '已进入待验收', icon: 'success' });
                }
              },
            })
          }
        >
          <Text className={styles.primaryBtnText}>结束作业</Text>
        </View>
      </View>
    </View>
  );
};

export default WorkPage;
