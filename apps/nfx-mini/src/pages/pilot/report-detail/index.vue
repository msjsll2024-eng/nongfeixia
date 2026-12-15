<template>
  <view class="page-root report-detail">
    <view v-if="!id" class="wrap"><NfxEmpty icon="📑" text="请选择订单查看报告" /></view>
    <template v-else>
      <view v-if="loading" class="loading-wrap">加载中…</view>
      <template v-else-if="report">
        <view class="hero">
          <view class="t">作业报告</view>
          <view class="s">报告编号 {{ report.report_no }}</view>
          <view class="s2">{{ report.location }} · 面积 {{ report.acreage }} 亩 · 天气 {{ report.weather }}</view>
        </view>

        <view class="stepper-wrap">
          <NfxStepper :current="4" />
        </view>

        <view class="score-row">
          <view class="chip">评分 {{ report.rating || '—' }}</view>
          <view class="chip primary">业主验收通过</view>
        </view>

        <view class="trace-card">
          <view class="title">飞行作业数据</view>
          <view class="grid">
            <view class="cell" v-for="(v, k) in report.trace_grid" :key="k">
              <text class="k">{{ k }}</text>
              <text class="v">{{ v }}</text>
            </view>
          </view>
        </view>

        <view class="timeline-card">
          <view class="title">作业时间线</view>
          <view class="line-list">
            <view v-for="(s, idx) in report.timeline" :key="idx" class="step">
              <view class="dot" />
              <view class="sline" v-if="idx < report.timeline.length - 1" />
              <view class="main">
                <view class="st-title">{{ s.title }}</view>
                <view class="st-time">{{ s.time }}</view>
                <view class="st-desc">{{ s.desc }}</view>
              </view>
            </view>
          </view>
        </view>

        <view v-if="report.attachments?.length" class="attach-card">
          <view class="title">作业附件（{{ report.attachments.length }}）</view>
          <view class="attachs">
            <view v-for="a in report.attachments" :key="a.title" class="at">
              <text class="ico">📎</text>
              <text class="at-title">{{ a.title }}</text>
            </view>
          </view>
        </view>

        <view v-if="report.conclusion" class="conclusion-card">
          <view class="title">平台结论</view>
          <view class="text">{{ report.conclusion }}</view>
        </view>

        <view v-if="report.tags?.length" class="tags-row">
          <text v-for="tg in report.tags" :key="tg" class="tag">{{ tg }}</text>
        </view>
      </template>
      <view v-else class="wrap">
        <NfxEmpty icon="⏳" text="该订单暂未生成报告" desc="农场主验收通过后自动生成作业报告" />
      </view>
    </template>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import NfxEmpty from '@/components/NfxEmpty.vue';
import NfxStepper from '@/components/NfxStepper.vue';
import { useReportsStore } from '@/stores/reports';
import type { ReportItem } from '@/types';

const store = useReportsStore();
const id = ref('');
const report = ref<ReportItem | null>(null);
const loading = ref(false);

onLoad((opts: any) => { id.value = opts?.id || ''; });
onMounted(async () => {
  if (!id.value) return;
  loading.value = true;
  try {
    report.value = await store.getByOrder(id.value, true);
  } finally { loading.value = false; }
});
</script>

<style lang="scss">
.report-detail { background: $nfx-bg; min-height: 100vh; padding-bottom: 40rpx; }
.wrap { padding: 200rpx 0; }
.hero {
  padding: calc(100rpx + env(safe-area-inset-top)) 32rpx 40rpx;
  background: linear-gradient(135deg,#14a66b 0%, #3b82f6 100%);
  color: #fff;
}
.hero .t { font-size: 42rpx; font-weight: 800; }
.hero .s { margin-top: 10rpx; font-size: 24rpx; opacity: 0.9; }
.hero .s2 { margin-top: 6rpx; font-size: 22rpx; opacity: 0.82; }

.score-row { margin: 0 32rpx; padding: 18rpx 24rpx; background: #fff; border-radius: 22rpx; display: flex; gap: 14rpx; box-shadow: $nfx-shadow; }
.stepper-wrap { margin: 0 32rpx 24rpx; padding: 24rpx 28rpx; background: #fff; border-radius: 20rpx; box-shadow: $nfx-shadow; }
.chip {
  padding: 6rpx 18rpx; border-radius: 999rpx;
  background: #f3f4f6; color: $nfx-text; font-size: 22rpx; font-weight: 700;
  &.primary { background: #dcfce7; color: #166534; }
}

.trace-card, .timeline-card, .attach-card, .conclusion-card {
  margin: 24rpx 32rpx 0; padding: 28rpx; background: #fff; border-radius: 28rpx; box-shadow: $nfx-shadow;
}
.title { font-size: 30rpx; font-weight: 800; color: $nfx-text; }
.grid { margin-top: 22rpx; display: grid; grid-template-columns: repeat(2, 1fr); gap: 14rpx; }
.cell { padding: 16rpx 18rpx; background: #f9fafb; border-radius: 16rpx; border: 1rpx solid #f3f4f6;
  .k { display: block; color: $nfx-text-3; font-size: 22rpx; }
  .v { display: block; color: $nfx-text; font-weight: 700; font-size: 28rpx; margin-top: 6rpx; }
}

.line-list { margin-top: 20rpx; }
.step { position: relative; padding-left: 42rpx; padding-bottom: 22rpx; }
.step .dot { position: absolute; left: 6rpx; top: 8rpx; width: 18rpx; height: 18rpx; border-radius: 50%; background: $nfx-primary; box-shadow: 0 0 0 6rpx rgba(16,185,129,0.18); }
.step .sline { position: absolute; left: 14rpx; top: 26rpx; bottom: 0; width: 2rpx; background: rgba(16,185,129,0.25); }
.st-title { font-size: 26rpx; font-weight: 700; }
.st-time { margin-top: 2rpx; font-size: 22rpx; color: $nfx-primary; }
.st-desc { margin-top: 4rpx; font-size: 22rpx; color: $nfx-text-2; line-height: 1.5; }

.attachs { margin-top: 18rpx; display: grid; grid-template-columns: repeat(2, 1fr); gap: 14rpx; }
.at { display: flex; align-items: center; gap: 10rpx; padding: 14rpx 16rpx; background: #f9fafb; border-radius: 14rpx; border: 1rpx solid #f3f4f6; font-size: 24rpx; }

.conclusion-card .text { margin-top: 16rpx; color: #065f46; font-size: 26rpx; line-height: 1.7; }

.tags-row { margin: 24rpx 32rpx 0; display: flex; gap: 10rpx; flex-wrap: wrap; }
.tag { padding: 6rpx 18rpx; border-radius: 999rpx; background: #ecfeff; color: #0e7490; font-size: 22rpx; }
.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }
</style>
