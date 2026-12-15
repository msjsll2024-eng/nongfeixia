import React, { useMemo, useState } from 'react';
import { Text, View } from '@tarojs/components';
import Taro, { useRouter } from '@tarojs/taro';
import styles from './prepare.module.scss';

const tasks: Record<string, {
  id: string; orderCode: string; serviceType: string; locationName: string;
  acreage: string; crop: string; price: string; customer: string; phone: string;
  contactTime: string; tags: string[];
}> = {
  'task-1': {
    id: 'task-1', orderCode: 'NFX20260716001', serviceType: '飞防',
    locationName: '三亚市海棠区藤桥东侧地块', acreage: '26', crop: '水稻',
    price: '980', customer: '李建军', phone: '138****8821',
    contactTime: '今天 15:30 电话确认', tags: ['平台保障', '已回访确认', '双机作业'],
  },
};

const PreparePage: React.FC = () => {
  const router = useRouter();
  const id = router.params.id || 'task-1';
  const task = useMemo(() => tasks[id] || Object.values(tasks)[0], [id]);
  const [step, setStep] = useState<'contact' | 'arrival' | 'ready'>('contact');

  const infoRows: Array<[string, string]> = [
    ['作业类型', task.serviceType],
    ['地块位置', task.locationName],
    ['作业面积', `${task.acreage}亩`],
    ['作物类型', task.crop],
    ['约定时间', task.contactTime],
    ['需求方', `${task.customer} · ${task.phone}`],
    ['任务金额', `¥${task.price}（平台打款T+1）`],
  ];

  const goWork = () => {
    Taro.showModal({
      title: '开始作业',
      content: '确认无人机已在起降点，地块无人员干扰？确认后进入作业监管。',
      confirmColor: '#19b56b',
      confirmText: '开始作业',
      success: r => {
        if (r.confirm) {
          Taro.redirectTo({ url: `/pages/pilot/work?id=${task.id}` });
        }
      },
    });
  };

  return (
    <View className={styles.page}>
      <View className={styles.header}>
        <View className={styles.headTop}>
          <Text className={styles.backBtn} onClick={() => Taro.navigateBack({ delta: 1, fail: () => Taro.redirectTo({ url: '/pages/pilot/index' }) })}>‹ 返回</Text>
          <Text className={styles.headTitle}>作业准备</Text>
          <View className={styles.headPlaceholder} />
        </View>

        <View className={styles.headCard}>
          <Text className={styles.headService}>{task.serviceType}准备中</Text>
          <Text className={styles.headLoc}>{task.locationName}</Text>
          <View className={styles.headMeta}>
            <Text className={styles.headMetaCell}>{task.acreage}亩{task.crop}</Text>
            <Text className={styles.headMetaCell}>¥{task.price}</Text>
            <Text className={styles.headMetaCell}>{task.orderCode}</Text>
          </View>
        </View>

        <View className={styles.steps}>
          {[
            { key: 'contact', label: '联系确认', hint: '电话确认' },
            { key: 'arrival', label: '到场签到', hint: '定位签到' },
            { key: 'ready', label: '设备准备', hint: '无人机/药剂' },
          ].map((s, idx) => {
            const keys = ['contact', 'arrival', 'ready'] as const;
            const current = keys.indexOf(step);
            const isActive = idx <= current;
            const isNow = idx === current;
            return (
              <View key={s.key} className={styles.stepItem}>
                <View
                  className={[
                    styles.stepDot,
                    isActive ? styles.stepDotActive : '',
                    isNow ? styles.stepDotNow : '',
                  ].join(' ')}
                >{idx + 1}</View>
                <View className={styles.stepTexts}>
                  <Text className={[styles.stepLabel, isActive ? styles.stepLabelActive : ''].join(' ')}>
                    {s.label}
                  </Text>
                  <Text className={styles.stepHint}>{s.hint}</Text>
                </View>
                {idx < 2 ? (
                  <View className={[styles.stepLine, idx < current ? styles.stepLineActive : ''].join(' ')} />
                ) : null}
              </View>
            );
          })}
        </View>
      </View>

      <View className={styles.body}>
        <View className={styles.card}>
          <View className={styles.cardHead}>
            <Text className={styles.cardTitle}>任务信息</Text>
            <Text className={styles.cardTag}>NF-{task.id.slice(-4)}</Text>
          </View>
          {infoRows.map(([k, v]) => (
            <View key={k} className={styles.row}>
              <Text className={styles.rowLabel}>{k}</Text>
              <Text className={styles.rowValue}>{v}</Text>
            </View>
          ))}
          <View className={styles.tagsRow}>
            {task.tags.map(tag => (
              <Text key={tag} className={styles.tagPill}>{tag}</Text>
            ))}
          </View>
        </View>

        <View className={styles.card}>
          <View className={styles.cardHead}>
            <Text className={styles.cardTitle}>准备事项清单</Text>
          </View>
          {[
            { label: '电话确认地块可达性与起降点', done: step !== 'contact' },
            { label: '到达起降点完成签到', done: step === 'arrival' || step === 'ready' },
            { label: '无人机/电池/药剂数量清点', done: step === 'ready' },
            { label: '植保方案与用量确认', done: step === 'ready' },
          ].map(item => (
            <View key={item.label} className={styles.checkRow}>
              <View className={[styles.checkDot, item.done ? styles.checkDotDone : ''].join(' ')}>
                {item.done ? <Text className={styles.checkMark}>✓</Text> : null}
              </View>
              <Text className={[styles.checkText, item.done ? styles.checkTextDone : ''].join(' ')}>
                {item.label}
              </Text>
            </View>
          ))}
        </View>

        <View className={styles.card}>
          <View className={styles.cardHead}>
            <Text className={styles.cardTitle}>平台提示</Text>
          </View>
          <Text className={styles.tipText}>
            1. 到场后请先绕地块走一圈，确认边界无障碍物再起飞。{'\n'}
            2. 飞防注意风速与气温，高温正午时段建议暂停避免药害。{'\n'}
            3. 每架次结束及时上传作业留痕，便于后续验收与结算。
          </Text>
        </View>
      </View>

      <View className={styles.bottomBar}>
        {step === 'contact' ? (
          <View
            className={styles.primaryBtn}
            onClick={() => {
              Taro.makePhoneCall({ phoneNumber: task.phone.replace(/\*/g, '0') })
                .catch(() => Taro.showToast({ title: '已拨打', icon: 'none' }));
              setStep('arrival');
            }}
          >
            <Text className={styles.primaryBtnText}>电话确认并下一步</Text>
          </View>
        ) : step === 'arrival' ? (
          <View
            className={styles.primaryBtn}
            onClick={() => {
              Taro.showToast({ title: '签到成功', icon: 'success' });
              setStep('ready');
            }}
          >
            <Text className={styles.primaryBtnText}>到场签到并下一步</Text>
          </View>
        ) : (
          <View className={styles.bottomRow}>
            <View
              className={styles.ghostBtn}
              onClick={() => Taro.showToast({ title: '清单已复核', icon: 'success' })}
            >
              <Text className={styles.ghostBtnText}>清单复核</Text>
            </View>
            <View className={styles.primaryBtn} onClick={goWork}>
              <Text className={styles.primaryBtnText}>开始作业</Text>
            </View>
          </View>
        )}
      </View>
    </View>
  );
};

export default PreparePage;
