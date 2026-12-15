<template>
  <view class="page-root report-page">
    <view class="hero">
      <view class="t">作业报告</view>
      <view class="s">每笔订单验收通过后，自动生成一份可追溯作业报告</view>
    </view>
    <view v-if="loading && !list.length" class="loading-wrap">加载中…</view>
    <scroll-view
      v-else
      scroll-y class="list-wrap"
      :show-scrollbar="false"
      :refresher-enabled="true"
      :refresher-triggered="refreshing"
      @refresherrefresh="onRefresh"
    >
      <view v-if="list.length" class="list">
        <view v-for="r in list" :key="r.id" class="report-card" @tap="goDetail(r.order_id)">
          <view class="head">
            <view class="no">{{ r.report_no }}</view>
            <view class="score" v-if="r.rating">评分 {{ r.rating }}</view>
          </view>
          <view class="loc">📍 {{ r.location }}</view>
          <view class="row2">
            <text class="chip">面积 {{ r.acreage || '--' }} 亩</text>
            <text class="chip">{{ r.weather || '—' }}</text>
            <text class="chip green">已验收归档</text>
          </view>
          <view class="foot">
            <text class="k">{{ r.timeline?.length || 0 }} 项作业节点</text>
            <text class="go">查看详情 ›</text>
          </view>
        </view>
      </view>
      <view v-else class="empty-wrap"><NfxEmpty icon="📑" text="暂无报告" desc="当已验收订单完成后，将在这里展示" /></view>
    </scroll-view>
    <NfxTabBar current="profile" />
  </view>
</template>
<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onShow, onPullDownRefresh } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import NfxEmpty from '@/components/NfxEmpty.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import { useReportsStore } from '@/stores/reports';
import { request } from '@/utils/request';
import { normalizeCertState, extractRejectReason, promptPilotCertGuide } from '@/utils/pilotCert';
import type { ReportItem } from '@/types';

const auth = useAuthStore();
const orders = useOrdersStore();
const store = useReportsStore();

const loading = ref(false);
const refreshing = ref(false);
const list = ref<ReportItem[]>([]);
let firstShown = false;
let accessModalOpen = false;

async function ensurePilotAccess() {
  if (!auth.isPilot) return true;
  const res = await request<any>({ url: '/pilots/mine/profile', method: 'GET', auth: true, silent: true, loading: false });
  const profile = res.data?.pilot;
  const latest = res.data?.latest_certification;
  const state = normalizeCertState(profile, latest);
  if (state === 'approved') return true;
  if (accessModalOpen) return false;
  accessModalOpen = true;
  promptPilotCertGuide(state, extractRejectReason(profile, latest), (wentCertify) => {
    accessModalOpen = false;
    if (!wentCertify) {
      uni.switchTab({ url: '/pages/profile/index', fail: () => { uni.reLaunch({ url: '/pages/profile/index' }); } });
    }
  });
  return false;
}

async function load(force = false) {
  loading.value = true;
  try {
    await auth.ensureLogin(force).catch(() => {});
    const ok = await ensurePilotAccess();
    if (!ok) return;
    if (!auth.isLoggedIn) return;
    const rows = await orders.refresh(true);
    const completed = rows.filter((o) => o.status === 'completed');
    const results = await Promise.all(completed.map((o) => store.getByOrder(o.id, true)));
    list.value = results.filter((r): r is ReportItem => !!r);
  } finally { loading.value = false; }
}
async function onRefresh() {
  refreshing.value = true;
  try { store.invalidate(); await load(true); } finally { refreshing.value = false; }
}
onMounted(() => { load(); });
onShow(() => {
  if (!firstShown) { firstShown = true; return; }
  load();
});
onPullDownRefresh?.(() => { onRefresh().finally(() => uni.stopPullDownRefresh()); });

function goDetail(orderId: string) {
  uni.navigateTo({ url: `/pages/pilot/report-detail/index?id=${orderId}`, fail: () => {} });
}
</script>
<style lang="scss">
.report-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 220rpx; }
.hero { padding: calc(100rpx + env(safe-area-inset-top)) 32rpx 40rpx; background: linear-gradient(180deg,#ecfdf5,$nfx-bg); }
.hero .t { font-size: 40rpx; font-weight: 800; color: $nfx-text; }
.hero .s { margin-top: 10rpx; color: $nfx-text-2; font-size: 24rpx; }
.list-wrap { height: calc(100vh - 340rpx); padding: 0 32rpx 180rpx; }
.list { display: flex; flex-direction: column; gap: 18rpx; padding-top: 6rpx; }
.report-card {
  background: #fff; border-radius: 28rpx; padding: 28rpx;
  box-shadow: $nfx-shadow;
  border: 1rpx solid rgba(16,185,129,0.12);
}
.report-card .head { display: flex; align-items: center; justify-content: space-between; }
.report-card .no { font-size: 26rpx; font-weight: 700; color: #064e3b; }
.report-card .score { padding: 4rpx 14rpx; background: #fff7ed; color: #b45309; border-radius: 999rpx; font-size: 22rpx; font-weight: 700; }
.report-card .loc { margin-top: 14rpx; font-size: 28rpx; font-weight: 600; }
.report-card .row2 { margin-top: 14rpx; display: flex; gap: 10rpx; flex-wrap: wrap; }
.chip { padding: 4rpx 14rpx; background: #f3f4f6; color: $nfx-text-2; border-radius: 999rpx; font-size: 22rpx; }
.chip.green { background: #dcfce7; color: #166534; }
.foot { margin-top: 18rpx; padding-top: 16rpx; border-top: 1rpx solid #f3f4f6; display: flex; justify-content: space-between; align-items: center; }
.foot .k { color: $nfx-text-3; font-size: 22rpx; }
.foot .go { color: $nfx-primary; font-weight: 700; font-size: 26rpx; }
.empty-wrap { padding: 120rpx 0 0; }
.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }
</style>
