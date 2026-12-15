import React from 'react';
import { Text, View } from '@tarojs/components';

const SurveyPage: React.FC = () => {
  return (
    <View style={{ minHeight: '100vh', padding: '24rpx', background: '#F7F8FA' }}>
      <Text style={{ fontSize: '36rpx', fontWeight: '600' }}>补充作业信息</Text>
      <Text style={{ display: 'block', marginTop: '16rpx', color: '#4B5563' }}>
        该页用于后续拆分飞手回访补录与需求方确认的独立流程，当前演示版已合并到需求详情。
      </Text>
    </View>
  );
};

export default SurveyPage;
