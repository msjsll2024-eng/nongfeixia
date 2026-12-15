import React, { useMemo, useState } from 'react';
import { Button, Checkbox, CheckboxGroup, Text, View } from '@tarojs/components';
import Taro, { useRouter } from '@tarojs/taro';
import { usePilotStore } from '@/store/usePilotStore';
import styles from './index.module.scss';

const PreparePage: React.FC = () => {
  const router = useRouter();
  const { tasks, setCurrentTask } = usePilotStore();
  const task = useMemo(() => tasks.find(item => item.id === router.params.id) || tasks[0], [router.params.id, tasks]);
  const [checkedCount, setCheckedCount] = useState(0);

  if (!task) return <View className={styles.page}>暂无任务</View>;

  return (
    <View className={styles.page}>
      <Text className={styles.title}>作业准备</Text>
      <View className={styles.card}>
        <Text className={styles.line}>当前订单：{task.serviceType} / {task.locationName}</Text>
        <Text className={styles.line}>绑定无人机：{task.droneName}</Text>
        <Text className={styles.line}>摄像头状态：{task.cameraStatus}</Text>
      </View>

      <View className={styles.qrCard}>
        <Text className={styles.qrTitle}>请使用大疆遥控器扫码后开始作业</Text>
        <View className={styles.qrBox}>
          <Text className={styles.qrText}>动态二维码</Text>
        </View>
        <Text className={styles.countdown}>剩余有效期：02:36</Text>
      </View>

      <View className={styles.card}>
        <Text className={styles.line}>开工前检查</Text>
        <CheckboxGroup onChange={event => setCheckedCount(event.detail.value.length)}>
          <View className={styles.checkRow}><Checkbox value='a' color='#19B56B' />设备电量正常</View>
          <View className={styles.checkRow}><Checkbox value='b' color='#19B56B' />通信状态正常</View>
          <View className={styles.checkRow}><Checkbox value='c' color='#19B56B' />作业区域已确认</View>
          <View className={styles.checkRow}><Checkbox value='d' color='#19B56B' />摄像头状态已确认</View>
        </CheckboxGroup>
      </View>

      <Button className={styles.primary} onClick={() => Taro.showToast({ title: '二维码已刷新', icon: 'success' })}>
        刷新二维码
      </Button>
      <Button
        className={styles.secondary}
        onClick={() => {
          setCurrentTask(task.id);
          Taro.switchTab({ url: '/pages/work/index' });
        }}
      >
        {checkedCount === 4 ? '进入作业监管' : '查看作业页'}
      </Button>
    </View>
  );
};

export default PreparePage;
