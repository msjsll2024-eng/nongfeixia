import React, { useMemo, useState } from 'react';
import { Text, View, ScrollView, Image } from '@tarojs/components';
import Taro, { useRouter } from '@tarojs/taro';
import { useCustomerStore } from '@/store/useCustomerStore';
import styles from './report.module.scss';

const staticReports: Record<string, {
  id: string;
  serviceType: string;
  locationName: string;
  acreage: string;
  crop: string;
  price: string;
  customer: string;
  pilotName: string;
  finishedAt: string;
  rating: string;
  weather: string;
  temperature: string;
  wind: string;
  drone: string;
  duration: string;
  volume: string;
  acreageDone: string;
  tags: string[];
  steps: Array<{ key: string; title: string; time: string; desc: string }>;
  traces: Array<{ label: string; value: string }>;
  conclusion: string;
}> = {
  'task-1': {
    id: 'task-1',
    serviceType: '飞防',
    locationName: '三亚市海棠区藤桥东侧地块',
    acreage: '26', crop: '水稻', price: '980',
    customer: '李建军', pilotName: '王建军（王师傅）',
    finishedAt: '2026-07-16 17:42', rating: '5.0',
    weather: '晴', temperature: '32℃', wind: '东南风 2级',
    drone: '大疆T40 x 2', duration: '1小时22分', volume: '260L', acreageDone: '26.3',
    tags: ['双机作业', '平台保障', '用药：吡虫啉'],
    steps: [
      { key: 'step1', title: '电话回访确认', time: '15:30', desc: '与需求方确认 15:50 到场，起降点位于地块东侧田埂，周边无高压线。' },
      { key: 'step2', title: '到场签到', time: '15:52', desc: 'GPS 签到成功，偏差距离 58m，绕地块边界走一圈复核面积 26.1 亩。' },
      { key: 'step3', title: '设备与药剂准备', time: '16:05', desc: '2 架 T40 电池 8 块满电，吡虫啉悬浮剂 260L 配药完成，水质检测 TDS 合格。' },
      { key: 'step4', title: '飞行作业', time: '16:20', desc: '飞行高度 2.5m、速度 6.8m/s、行距 5.2m；共 3 架次，中途换电池 1 次。' },
      { key: 'step5', title: '作业结束留痕', time: '17:42', desc: '作业前后对比照片 8 张、视频 2 段、完整 KML 航迹 1 条、气象快照 1 张。' },
    ],
    traces: [
      { label: '飞行总时长', value: '1小时22分' },
      { label: '累计航程', value: '18.6km' },
      { label: '作业架次', value: '3架次' },
      { label: '平均高度', value: '2.5m' },
      { label: '亩用药液', value: '9.9L/亩' },
      { label: '覆盖率', value: '98.2%' },
    ],
    conclusion: '本次作业按照植保方案执行，航线覆盖率 98.2%，现场留痕完整，可进入验收结算。平台承保作业期间无人身财产损失，T+1 打款。',
  },
  'task-3': {
    id: 'task-3',
    serviceType: '播撒',
    locationName: '藤桥镇北侧坡地果园',
    acreage: '42', crop: '香蕉', price: '1280',
    customer: '陈老板', pilotName: '王建军（王师傅）',
    finishedAt: '2026-07-15 12:08', rating: '4.9',
    weather: '多云', temperature: '30℃', wind: '东风 3级',
    drone: '大疆T40 x 1', duration: '2小时06分', volume: '780kg(肥料)', acreageDone: '42.0',
    tags: ['平台调度', '坡度作业', '缓释复合肥'],
    steps: [
      { key: 'step1', title: '电话回访确认', time: '09:10', desc: '确认坡度区域起降点在南侧平台，肥料用缓释复合肥，播撒量 18kg/亩。' },
      { key: 'step2', title: '到场签到', time: '09:36', desc: '签到完成，现场复核面积 42 亩，按果行走向分 6 条作业带。' },
      { key: 'step3', title: '设备与肥料准备', time: '09:55', desc: 'T40 作业箱校准，复合肥 756kg 分批装料，风速连续监测小于 5m/s。' },
      { key: 'step4', title: '飞行作业', time: '10:02', desc: '作业高度 4.0m、速度 5.2m/s、行距 6.0m；分 2 批次装料，坡度段手动补线 1 次。' },
      { key: 'step5', title: '作业结束留痕', time: '12:08', desc: '留痕照片 10 张、播撒密度采样点 12 处、航迹 KML 1 条、落粒均匀度报告 1 份。' },
    ],
    traces: [
      { label: '飞行总时长', value: '2小时06分' },
      { label: '累计航程', value: '25.4km' },
      { label: '作业架次', value: '5架次' },
      { label: '平均高度', value: '4.0m' },
      { label: '亩用量', value: '18.0kg/亩' },
      { label: '覆盖率', value: '96.8%' },
    ],
    conclusion: '坡地作业已按 6 条果行带逐行飞完，落粒均匀度抽检 12 点，偏差 ≤ ±10%，符合平台播撒作业质量标准。',
  },
  'h-1': {
    id: 'h-1',
    serviceType: '飞防',
    locationName: '三亚市天涯区槟榔村西地块',
    acreage: '30', crop: '水稻', price: '960',
    customer: '王大姐', pilotName: '王建军（王师傅）',
    finishedAt: '2026-07-14 16:40', rating: '5.0',
    weather: '晴', temperature: '33℃', wind: '南风 2级',
    drone: '大疆T30 x 1', duration: '1小时05分', volume: '300L', acreageDone: '30.1',
    tags: ['已结算', '连续合作'],
    steps: [
      { key: 'step1', title: '联系确认', time: '14:30', desc: '提前 2 小时与客户确认起降点与用药方案。' },
      { key: 'step2', title: '到场签到', time: '15:20', desc: '现场签到并复核面积。' },
      { key: 'step3', title: '配药准备', time: '15:35', desc: '三环唑 + 吡虫啉，300L 配药完成。' },
      { key: 'step4', title: '飞行作业', time: '15:50', desc: '2 架次完成，平均高度 2.5m。' },
      { key: 'step5', title: '验收留痕', time: '16:40', desc: '上传作业前后对比照片与航迹 KML。' },
    ],
    traces: [
      { label: '飞行总时长', value: '1小时05分' },
      { label: '累计航程', value: '15.2km' },
      { label: '作业架次', value: '2架次' },
      { label: '平均高度', value: '2.5m' },
      { label: '亩用药液', value: '10L/亩' },
      { label: '覆盖率', value: '99.0%' },
    ],
    conclusion: '本次作业顺利完成，客户当场通过验收，已结算 T+1 打款 ¥960。',
  },
  'h-2': {
    id: 'h-2',
    serviceType: '播撒',
    locationName: '海棠区林旺中巷稻田',
    acreage: '16', crop: '水稻', price: '480',
    customer: '林先生', pilotName: '王建军（王师傅）',
    finishedAt: '2026-07-12 10:26', rating: '4.8',
    weather: '多云', temperature: '29℃', wind: '东风 2级',
    drone: '大疆T40 x 1', duration: '42分', volume: '320kg(种子)', acreageDone: '16.0',
    tags: ['已结算'],
    steps: [
      { key: 'step1', title: '联系确认', time: '09:00', desc: '确认水稻种子播撒量 20kg/亩。' },
      { key: 'step2', title: '到场签到', time: '09:32', desc: '签到完成并复核面积。' },
      { key: 'step3', title: '设备与种子准备', time: '09:40', desc: '种子装料 320kg 并校准流量。' },
      { key: 'step4', title: '飞行作业', time: '09:45', desc: '高度 3m、行距 5.5m，1 架次完成。' },
      { key: 'step5', title: '验收留痕', time: '10:26', desc: '上传播撒采样点 8 处，均匀度达标。' },
    ],
    traces: [
      { label: '飞行总时长', value: '42分' },
      { label: '累计航程', value: '8.8km' },
      { label: '作业架次', value: '1架次' },
      { label: '平均高度', value: '3.0m' },
      { label: '亩用量', value: '20.0kg/亩' },
      { label: '覆盖率', value: '97.5%' },
    ],
    conclusion: '播种作业顺利完成，播撒均匀度合格，客户验收通过并给予 4.8 星好评。',
  },
  'h-3': {
    id: 'h-3',
    serviceType: '飞防',
    locationName: '育才生态区明善村北',
    acreage: '52', crop: '芒果', price: '2340',
    customer: '周总', pilotName: '王建军（王师傅）',
    finishedAt: '2026-07-08 15:18', rating: '4.9',
    weather: '晴', temperature: '31℃', wind: '南风 3级',
    drone: '大疆T40 x 2', duration: '3小时15分', volume: '520L', acreageDone: '52.2',
    tags: ['连续合作', '已结算'],
    steps: [
      { key: 'step1', title: '联系确认', time: '11:00', desc: '确认芒果保果方案，重点打冠层内膛。' },
      { key: 'step2', title: '到场签到', time: '11:48', desc: '签到完成，分 4 区作业。' },
      { key: 'step3', title: '配药准备', time: '12:00', desc: '药剂分两批次配制。' },
      { key: 'step4', title: '飞行作业', time: '12:10', desc: '两台 T40 分区作业，冠层穿透补飞 2 次。' },
      { key: 'step5', title: '验收留痕', time: '15:18', desc: '上传叶片正反对比照片、穿透率检测。' },
    ],
    traces: [
      { label: '飞行总时长', value: '3小时15分' },
      { label: '累计航程', value: '34.6km' },
      { label: '作业架次', value: '6架次' },
      { label: '平均高度', value: '3.5m' },
      { label: '亩用药液', value: '10L/亩' },
      { label: '覆盖率', value: '95.8%' },
    ],
    conclusion: '芒果冠层穿透率抽检 18 点合格率 96%，平台作业质量达标，客户连续合作任务。',
  },
};

const ReportPage: React.FC = () => {
  const router = useRouter();
  const id = router.params.id || 'h-1';
  const { orders } = useCustomerStore();
  const [showCard, setShowCard] = useState(false);

  const report = useMemo(() => {
    if (staticReports[id]) return staticReports[id];
    const order = orders.find(o => o.id === id);
    if (order) {
      const acreage = String(order.acreage);
      const acreageDone = String((Number(order.acreage) * 0.98).toFixed(1));
      return {
        id,
        serviceType: order.serviceType,
        locationName: order.locationName,
        acreage,
        crop: order.crop,
        price: String(order.selectedQuotePrice || 0),
        customer: '平台客户',
        pilotName: order.pilotName || '王建军（王师傅）',
        finishedAt: order.updatedAt,
        rating: '-',
        weather: '晴',
        temperature: '30℃',
        wind: '东南风 2级',
        drone: '大疆T40 x 1',
        duration: '1小时20分',
        volume: `${(Number(acreage) * 10).toFixed(0)}L`,
        acreageDone,
        tags: ['平台保障', '已验收'],
        steps: [
          { key: 's1', title: '联系确认', time: '作业前', desc: '已电话确认作业方案与起降点。' },
          { key: 's2', title: '到场签到', time: '作业前', desc: 'GPS 签到完成并复核面积。' },
          { key: 's3', title: '设备准备', time: '作业前', desc: '无人机、药剂/肥料清点完毕。' },
          { key: 's4', title: '飞行作业', time: '作业中', desc: '按飞行参数完成全航线作业。' },
          { key: 's5', title: '验收留痕', time: order.updatedAt, desc: '平台已归档全部留痕材料。' },
        ],
        traces: [
          { label: '飞行总时长', value: '1小时20分' },
          { label: '累计航程', value: `${(Number(acreage) * 0.8).toFixed(1)}km` },
          { label: '作业架次', value: `${Math.max(1, Math.round(Number(acreage) / 15))}架次` },
          { label: '平均高度', value: '3.0m' },
          { label: '亩用量', value: order.serviceType === '播撒' ? '18kg/亩' : '10L/亩' },
          { label: '覆盖率', value: '97%' },
        ],
        conclusion: '本次作业已按平台流程完成，留痕齐全，客户验收通过。',
      };
    }
    return staticReports['h-1'];
  }, [id, orders]);

  const buildReportNo = () => `NF-REP-${report.id.replace(/\D/g, '').slice(-8).padStart(8, '0')}`;

  const handleGenerateShare = () => {
    Taro.showModal({
      title: '生成转发图片',
      content: '平台将把作业报告生成一张长图，保存到手机相册后可直接转发给客户，是否立即生成？',
      confirmText: '生成图片',
      confirmColor: '#19b56b',
      success: r => {
        if (!r.confirm) return;
        setShowCard(true);
        Taro.showLoading({ title: '生成报告图中', mask: true });
        setTimeout(() => {
          Taro.hideLoading();
          Taro.showActionSheet({
            itemList: ['保存图片到相册', '转发给微信好友', '取消'],
            success: (res: any) => {
              if (res.tapIndex === 0) {
                Taro.showToast({ title: '图片已保存到相册', icon: 'success' });
              } else if (res.tapIndex === 1) {
                Taro.showToast({ title: '请在报告卡片上长按转发', icon: 'none' });
              }
            },
          });
        }, 900);
      },
    });
  };

  return (
    <View className={styles.page}>
      <View className={styles.header}>
        <View className={styles.headTop}>
          <Text
            className={styles.backBtn}
            onClick={() => Taro.navigateBack({ delta: 1, fail: () => Taro.redirectTo({ url: '/pages/pilot/profile' }) })}
          >
            ‹ 返回
          </Text>
          <Text className={styles.headTitle}>作业报告</Text>
          <View className={styles.headPlaceholder} />
        </View>
        <View className={styles.reportNo}>报告编号：{buildReportNo()}</View>
      </View>

      <ScrollView className={styles.scroll} scrollY enhanced showScrollbar={false}>
        <View className={styles.summaryCard}>
          <View className={styles.summaryHead}>
            <View>
              <Text className={styles.serviceTag}>{report.serviceType}作业报告</Text>
              <Text className={styles.summaryLoc}>{report.locationName}</Text>
            </View>
            <View className={styles.summaryRating}>
              <Text className={styles.ratingStars}>⭐</Text>
              <Text className={styles.ratingValue}>{report.rating}</Text>
            </View>
          </View>
          <View className={styles.summaryGrid}>
            {[
              ['作业面积', `${report.acreage}亩`],
              ['作业亩数', `${report.acreageDone}亩`],
              ['作物类型', report.crop],
              ['作业天气', `${report.weather} · ${report.temperature}`],
              ['完成时间', report.finishedAt],
              ['风力条件', report.wind],
            ].map(([k, v]) => (
              <View key={k} className={styles.summaryCell}>
                <Text className={styles.summaryLabel}>{k}</Text>
                <Text className={styles.summaryValue}>{v}</Text>
              </View>
            ))}
          </View>
          <View className={styles.summaryTags}>
            {report.tags.map(t => (
              <Text key={t} className={styles.summaryTag}>{t}</Text>
            ))}
          </View>
        </View>

        <View className={styles.card}>
          <View className={styles.cardHead}>
            <Text className={styles.cardTitle}>服务过程记录</Text>
            <Text className={styles.cardHint}>共 {report.steps.length} 个环节</Text>
          </View>
          {report.steps.map((s, idx) => (
            <View key={s.key} className={styles.stepRow}>
              <View className={styles.stepLeft}>
                <View className={styles.stepDot}>
                  <Text className={styles.stepDotText}>{idx + 1}</Text>
                </View>
                {idx < report.steps.length - 1 ? <View className={styles.stepLine} /> : null}
              </View>
              <View className={styles.stepRight}>
                <View className={styles.stepMeta}>
                  <Text className={styles.stepTitle}>{s.title}</Text>
                  <Text className={styles.stepTime}>{s.time}</Text>
                </View>
                <Text className={styles.stepDesc}>{s.desc}</Text>
              </View>
            </View>
          ))}
        </View>

        <View className={styles.card}>
          <View className={styles.cardHead}>
            <Text className={styles.cardTitle}>作业数据汇总</Text>
            <Text className={styles.cardHint}>无人机：{report.drone}</Text>
          </View>
          <View className={styles.traceGrid}>
            {report.traces.map(item => (
              <View key={item.label} className={styles.traceCard}>
                <Text className={styles.traceLabel}>{item.label}</Text>
                <Text className={styles.traceValue}>{item.value}</Text>
              </View>
            ))}
          </View>
          <View className={styles.durationRow}>
            <View className={styles.durationChip}>
              <Text className={styles.durationLabel}>作业时长</Text>
              <Text className={styles.durationValue}>{report.duration}</Text>
            </View>
            <View className={styles.durationChip}>
              <Text className={styles.durationLabel}>物料用量</Text>
              <Text className={styles.durationValue}>{report.volume}</Text>
            </View>
            <View className={styles.durationChip}>
              <Text className={styles.durationLabel}>任务金额</Text>
              <Text className={styles.durationValue}>¥{report.price}</Text>
            </View>
          </View>
        </View>

        <View className={styles.card}>
          <View className={styles.cardHead}>
            <Text className={styles.cardTitle}>作业质量与留痕</Text>
            <Text className={styles.cardHint}>客户验收通过</Text>
          </View>
          <View className={styles.attachmentGrid}>
            {[
              { label: '作业前照片', tone: 'before' },
              { label: '作业后照片', tone: 'after' },
              { label: '现场视频摘要', tone: 'video' },
              { label: '完整航迹 KML', tone: 'map' },
            ].map(item => (
              <View key={item.label} className={styles.attachmentCard}>
                <View className={[styles.attachmentThumb, styles[`attachmentThumb${item.tone}`]].join(' ')}>
                  <Text className={styles.attachmentThumbText}>
                    {item.tone === 'before' ? '前' : item.tone === 'after' ? '后' : item.tone === 'video' ? '视频' : '地图'}
                  </Text>
                </View>
                <Text className={styles.attachmentLabel}>{item.label}</Text>
              </View>
            ))}
          </View>
          <View className={styles.conclusionCard}>
            <View className={styles.conclusionHead}>
              <Text className={styles.conclusionBadge}>平台结论</Text>
              <Text className={styles.conclusionResult}>质量合格 · 验收通过</Text>
            </View>
            <Text className={styles.conclusionText}>{report.conclusion}</Text>
          </View>
        </View>

        <View className={styles.card}>
          <View className={styles.cardHead}>
            <Text className={styles.cardTitle}>供需双方信息</Text>
          </View>
          <View className={styles.infoRow}>
            <Text className={styles.infoLabel}>需求方</Text>
            <Text className={styles.infoValue}>{report.customer}</Text>
          </View>
          <View className={styles.infoRow}>
            <Text className={styles.infoLabel}>执行飞手</Text>
            <Text className={styles.infoValue}>{report.pilotName}</Text>
          </View>
          <View className={styles.infoRow}>
            <Text className={styles.infoLabel}>报告生成</Text>
            <Text className={styles.infoValue}>叫个飞手 · 平台自动生成</Text>
          </View>
        </View>

        {showCard ? (
          <View className={styles.shareCard}>
            <View className={styles.shareCardInner}>
              <View className={styles.shareCardHead}>
                <Text className={styles.shareBrand}>叫个飞手 · 作业报告</Text>
                <Text className={styles.shareNo}>{buildReportNo()}</Text>
              </View>
              <Text className={styles.shareService}>{report.serviceType} · {report.crop}</Text>
              <Text className={styles.shareLoc}>{report.locationName}</Text>
              <View className={styles.shareStats}>
                <View className={styles.shareStat}>
                  <Text className={styles.shareStatValue}>{report.acreage}亩</Text>
                  <Text className={styles.shareStatLabel}>作业面积</Text>
                </View>
                <View className={styles.shareStat}>
                  <Text className={styles.shareStatValue}>{report.rating}</Text>
                  <Text className={styles.shareStatLabel}>客户评分</Text>
                </View>
                <View className={styles.shareStat}>
                  <Text className={styles.shareStatValue}>¥{report.price}</Text>
                  <Text className={styles.shareStatLabel}>任务金额</Text>
                </View>
              </View>
              <View className={styles.shareConclusion}>{report.conclusion}</View>
              <View className={styles.shareFoot}>
                <Text className={styles.shareDate}>{report.finishedAt}</Text>
                <Text className={styles.shareSign}>—— {report.pilotName}</Text>
              </View>
            </View>
            <Text className={styles.shareTip}>（长按卡片或截图即可转发给客户）</Text>
          </View>
        ) : null}

        <View className={styles.scrollSafe} />
      </ScrollView>

      <View className={styles.bottomBar}>
        <View
          className={styles.ghostBtn}
          onClick={() => Taro.redirectTo({ url: '/pages/pilot/profile' })}
        >
          <Text className={styles.ghostBtnText}>返回接单记录</Text>
        </View>
        <View className={styles.primaryBtn} onClick={handleGenerateShare}>
          <Text className={styles.primaryBtnText}>生成转发图片</Text>
        </View>
      </View>
    </View>
  );
};

export default ReportPage;
