import React from 'react';
import { Button, Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import MapScene from '@/components/MapScene';
import { mapViewState, mockResources } from '@/data/mock';
import styles from './index.module.scss';

const MonitorPage: React.FC = () => {
  return (
    <View className={styles.page}>
      <Text className={styles.title}>实时监管</Text>
      <Text className={styles.status}>监管已开启 · 作业进行中</Text>

      <View className={styles.mapBox}>
        <MapScene resources={mockResources} mapView={mapViewState} />
      </View>

      <View className={styles.grid}>
        <View className={styles.metric}>
          <Text className={styles.metricLabel}>当前进度</Text>
          <Text className={styles.metricValue}>60%</Text>
        </View>
        <View className={styles.metric}>
          <Text className={styles.metricLabel}>预计剩余</Text>
          <Text className={styles.metricValue}>18分钟</Text>
        </View>
        <View className={styles.metric}>
          <Text className={styles.metricLabel}>视频状态</Text>
          <Text className={styles.metricValue}>在线</Text>
        </View>
        <View className={styles.metric}>
          <Text className={styles.metricLabel}>异常</Text>
          <Text className={styles.metricValue}>无</Text>
        </View>
      </View>

      <View className={styles.videoCard}>
        <Text className={styles.videoTitle}>现场视频</Text>
        <View className={styles.videoPlaceholder}>
          <Text>本地演示视频流占位</Text>
        </View>
      </View>

      <Button className={styles.button} onClick={() => Taro.showToast({ title: '轨迹回放开发中', icon: 'none' })}>
        查看轨迹回放
      </Button>
    </View>
  );
};

export default MonitorPage;
