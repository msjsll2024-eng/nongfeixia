import React from 'react';
import { Text, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import styles from './index.module.scss';

type PilotTabKey = 'tasks' | 'hall' | 'work' | 'profile';

const tabs: Array<{ key: PilotTabKey; label: string; page: string; desc: string }> = [
  { key: 'tasks', label: '任务', page: '/pages/pilot/index', desc: '待办任务' },
  { key: 'hall', label: '接单', page: '/pages/pilot/hall', desc: '接单大厅' },
  { key: 'work', label: '作业', page: '/pages/pilot/work', desc: '作业监管' },
  { key: 'profile', label: '我的', page: '/pages/pilot/profile', desc: '飞手信息' },
];

interface Props {
  active?: PilotTabKey;
}

const PilotTabBar: React.FC<Props> = ({ active = 'tasks' }) => {
  const switchTab = (key: PilotTabKey, page: string) => {
    if (key === active) return;
    Taro.redirectTo({ url: page });
  };

  return (
    <View className={styles.tabBar}>
      {tabs.map(tab => {
        const isActive = tab.key === active;
        return (
          <View
            key={tab.key}
            className={[styles.tabItem, isActive ? styles.tabItemActive : ''].join(' ')}
            onClick={() => switchTab(tab.key, tab.page)}
          >
            <View className={[styles.tabIcon, styles[`tabIcon${tab.key}`]].join(' ')}>
              <View className={styles.tabIconDot} />
            </View>
            <Text className={[styles.tabText, isActive ? styles.tabTextActive : ''].join(' ')}>
              {tab.label}
            </Text>
          </View>
        );
      })}
    </View>
  );
};

export default PilotTabBar;
