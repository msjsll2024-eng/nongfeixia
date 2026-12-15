import React, { useState } from 'react';
import { Button, Input, Text, Textarea, View } from '@tarojs/components';
import Taro from '@tarojs/taro';
import styles from './index.module.scss';

const SurveyPage: React.FC = () => {
  const [acreage, setAcreage] = useState('26');
  const [note, setNote] = useState('已电话确认地块区域和风力情况');

  return (
    <View className={styles.page}>
      <Text className={styles.title}>回访补录</Text>
      <View className={styles.card}>
        <Text className={styles.label}>实际面积</Text>
        <Input className={styles.input} value={acreage} onInput={event => setAcreage(event.detail.value)} />
        <Text className={styles.label}>回访记录</Text>
        <Textarea className={styles.textarea} value={note} onInput={event => setNote(event.detail.value)} />
      </View>
      <Button className={styles.button} onClick={() => Taro.showToast({ title: '补录已提交', icon: 'success' })}>
        提交补录信息
      </Button>
    </View>
  );
};

export default SurveyPage;
