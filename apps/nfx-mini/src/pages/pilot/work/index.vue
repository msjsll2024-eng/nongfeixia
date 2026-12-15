<template>
  <view class="page-root work-page">
    <view class="hero">
      <view class="t">我的任务</view>
      <view class="s">已接单的订单任务 · 到达后开始作业</view>
    </view>

    <view class="tab-bar">
      <view
        v-for="tab in tabs"
        :key="tab.key"
        :class="['tab-item', { active: activeTab === tab.key }]"
        @tap="activeTab = tab.key"
      >
        {{ tab.label }}
        <text class="tab-count">{{ countByTab(tab.key) }}</text>
      </view>
    </view>

    <view v-if="loading && !filteredList.length" class="loading-wrap">加载中…</view>
    <scroll-view
      v-else
      scroll-y class="list-wrap"
      :show-scrollbar="false"
      :refresher-enabled="true"
      :refresher-triggered="refreshing"
      @refresherrefresh="onRefresh"
    >
      <view v-if="filteredList.length" class="task-section">
        <view v-for="o in filteredList" :key="o.id" class="task-card" @tap="onTap(o)">
          <view class="task-top">
            <view class="task-title">
              <view :class="['type-pill', `type-${classifyOrder(o)}`]">
                {{ orderTypeLabel(classifyOrder(o)) }}
              </view>
              <text class="task-sep"> · </text>
              <text class="task-name">{{ o.location_name }}</text>
            </view>
            <view :class="['status-chip', statusClass(o)]">
              {{ statusLabel(o) }}
            </view>
          </view>

          <view v-if="isRejected(o)" class="reject-banner">
            <text class="rj-ico">⚠️</text>
            <view class="rj-body">
              <text class="rj-title">验收未通过</text>
              <text class="rj-reason">{{ rejectReason(o) }}</text>
            </view>
            <view class="rj-detail" @tap.stop="viewReject(o)">查看原因</view>
          </view>

          <view class="task-stepper">
            <NfxStepper :current="statusToStep(o.status)" />
          </view>

          <view class="task-meta">
            <text class="meta-text">{{ o.acreage || 0 }}亩</text>
            <text class="meta-dot"> · </text>
            <text class="meta-text">{{ o.crop }}</text>
            <text class="meta-dot"> · </text>
            <text class="meta-price">¥{{ finalPrice(o) }}/亩</text>
          </view>

          <view class="task-loc">
            <text class="loc-ico">📍</text>
            <text class="loc-text">{{ o.location_name }}</text>
          </view>

          <view class="task-actions">
            <view class="act-btn ghost" @tap.stop="gotoMap(o)">{{ o.status === 'completed' ? '作业详情' : '查看地图' }}</view>
            <view
              v-if="o.status === 'completed'"
              class="act-btn main"
              @tap.stop="showReport(o)"
            >作业报告</view>
            <view
              v-else-if="isRejected(o)"
              class="act-btn main"
              @tap.stop="gotoPrepare(o)"
            >重新准备</view>
            <view
              v-else-if="o.status === 'working'"
              class="act-btn main"
              @tap.stop="gotoMonitor(o)"
            >进入作业</view>
            <view
              v-else-if="o.status === 'pending_acceptance'"
              class="act-btn main"
              @tap.stop="gotoAccept(o)"
            >去验收</view>
            <view
              v-else
              class="act-btn main"
              @tap.stop="gotoPrepare(o)"
            >开始准备</view>
          </view>
        </view>
      </view>

      <view v-else class="empty-wrap">
        <NfxEmpty icon="🛩️" text="暂无任务" :desc="emptyDesc" />
      </view>
    </scroll-view>

    <view v-if="reportOpen && reportOrder" class="report-modal" @tap="reportOpen = false" @touchmove.stop.prevent>
      <view class="report-modal-inner" @tap.stop @touchmove.stop.prevent>
        <view class="report-modal-head">
          <text class="rm-title">作业报告</text>
          <text class="rm-close" @tap.stop="reportOpen = false">✕</text>
        </view>
        <scroll-view scroll-y class="report-scroll">
          <view v-if="reportLoading" class="loading-wrap">加载中…</view>
          <template v-else-if="reportData">
            <view class="rm-row"><text class="rm-k">报告编号</text><text class="rm-v">{{ reportData.report_no }}</text></view>
            <view class="rm-row"><text class="rm-k">作业地点</text><text class="rm-v">{{ reportData.location }}</text></view>
            <view class="rm-row"><text class="rm-k">作业面积</text><text class="rm-v">{{ reportData.acreage }} 亩</text></view>
            <view class="rm-row"><text class="rm-k">天气</text><text class="rm-v">{{ reportData.weather || '—' }}</text></view>
            <view class="rm-row"><text class="rm-k">评分</text><text class="rm-v">{{ reportData.rating || '—' }}</text></view>
            <view v-if="reportData.trace_grid" class="rm-section">
              <view class="rm-sec-title">飞行作业数据</view>
              <view class="rm-grid">
                <view v-for="(v, k) in reportData.trace_grid" :key="k" class="rm-cell">
                  <text class="rm-ck">{{ k }}</text>
                  <text class="rm-cv">{{ v }}</text>
                </view>
              </view>
            </view>
            <view v-if="reportData.timeline?.length" class="rm-section">
              <view class="rm-sec-title">作业时间线</view>
              <view v-for="(s, idx) in reportData.timeline" :key="idx" class="rm-step">
                <view class="rm-st-title">{{ s.title }}</view>
                <view class="rm-st-time">{{ s.time }}</view>
                <view class="rm-st-desc">{{ s.desc }}</view>
                <view v-if="s.items && s.items.length" class="rm-st-items">
                  <view v-for="(it, j) in s.items" :key="j" class="rm-st-item">
                    <text :class="['rm-item-tag', it.status === '已完成' ? 'done' : 'todo']">{{ it.status }}</text>
                    <text class="rm-item-name">{{ it.title }}</text>
                  </view>
                </view>
              </view>
            </view>
            <view v-if="reportData.attachments && reportData.attachments.length" class="rm-section">
              <view class="rm-sec-title">作业基本数据</view>
              <view class="rm-atts">
                <view v-for="(a, i) in reportData.attachments" :key="i" class="rm-att" @tap="previewAtt(a)">
                  <image v-if="a.type === 'image'" :src="fullUrl(a.url)" mode="aspectFill" class="rm-att-img" />
                  <view v-else class="rm-att-other">
                    <text class="rm-att-title">{{ a.title }}</text>
                    <text class="rm-att-type">{{ a.type === 'link' ? '链接' : '数据' }}</text>
                  </view>
                  <text class="rm-att-name">{{ a.title }}</text>
                </view>
              </view>
            </view>
            <view v-if="reportData.conclusion" class="rm-section">
              <view class="rm-sec-title">平台结论</view>
              <view class="rm-conclusion">{{ reportData.conclusion }}</view>
            </view>
          </template>
          <view v-else class="empty-wrap">
            <NfxEmpty icon="⏳" text="暂未生成报告" desc="验收通过后自动生成" />
          </view>
        </scroll-view>
        <view v-if="reportData" class="rm-actions">
          <view class="rm-btn ghost" @tap="saveReportImages">保存图片</view>
          <view class="rm-btn main" @tap="shareReport">转发</view>
        </view>
      </view>
    </view>

    <NfxTabBar current="work" />
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onShow } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import NfxEmpty from '@/components/NfxEmpty.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import { useReportsStore } from '@/stores/reports';
import { classifyOrder, orderTypeLabel, statusToStep } from '@/types';
import NfxStepper from '@/components/NfxStepper.vue';
import { fullUrl, request } from '@/utils/request';
import { showLoading, hideLoading } from '@/utils/loading';
import { normalizeCertState, extractRejectReason, promptPilotCertGuide } from '@/utils/pilotCert';
import type { OrderItem } from '@/types';

const auth = useAuthStore();
const store = useOrdersStore();
const reportsStore = useReportsStore();
const loading = ref(false);
const refreshing = ref(false);
let firstShown = false;

const tabs = [
  { key: 'pending', label: '待执行' },
  { key: 'acceptance', label: '待验收' },
  { key: 'completed', label: '已完成' },
];
const activeTab = ref('pending');

const PENDING_STATUSES = ['pending_confirm', 'pending_start', 'working', 'pending_supplement', 'acceptance_failed'];

const list = computed<OrderItem[]>(() => store.tasks);
const filteredList = computed<OrderItem[]>(() => {
  if (activeTab.value === 'pending') {
    return list.value.filter((o) => PENDING_STATUSES.includes(o.status));
  }
  if (activeTab.value === 'acceptance') {
    return list.value.filter((o) => o.status === 'pending_acceptance');
  }
  return list.value.filter((o) => o.status === 'completed');
});
function countByTab(key: string): number {
  if (key === 'pending') return list.value.filter((o) => PENDING_STATUSES.includes(o.status)).length;
  if (key === 'acceptance') return list.value.filter((o) => o.status === 'pending_acceptance').length;
  return list.value.filter((o) => o.status === 'completed').length;
}
const emptyDesc = computed(() => {
  if (activeTab.value === 'pending') return '前往抢单大厅接单，即可在此查看任务';
  if (activeTab.value === 'acceptance') return '暂无待验收任务';
  return '暂无已完成任务';
});

const reportOpen = ref(false);
const reportOrder = ref<OrderItem | null>(null);
const reportData = ref<any>(null);
const reportLoading = ref(false);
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

async function showReport(o: OrderItem) {
  reportOrder.value = o;
  reportOpen.value = true;
  reportLoading.value = true;
  reportData.value = null;
  try {
    reportData.value = await reportsStore.getByOrder(o.id, true);
  } finally {
    reportLoading.value = false;
  }
}
function saveReportImages() {
  if (!reportData.value) return;
  const imgs: string[] = [];
  if (reportData.value.attachments) {
    for (const a of reportData.value.attachments) {
      if (a.url && /\.(jpe?g|png|gif|webp)/i.test(a.url)) imgs.push(a.url);
    }
  }
  if (!imgs.length) {
    uni.showToast({ title: '暂无图片可保存', icon: 'none' });
    return;
  }
  showLoading('保存中…');
  let saved = 0;
  imgs.forEach((url) => {
    uni.downloadFile({
      url,
      success: (res) => {
        if (res.statusCode === 200) {
          uni.saveImageToPhotosAlbum({
            filePath: res.tempFilePath,
            success: () => { saved++; if (saved === imgs.length) { hideLoading(); uni.showToast({ title: `已保存 ${saved} 张图片`, icon: 'success' }); } },
            fail: () => { saved++; if (saved === imgs.length) { hideLoading(); uni.showToast({ title: `已保存 ${saved} 张`, icon: 'none' }); } },
          });
        }
      },
      fail: () => { saved++; if (saved === imgs.length) hideLoading(); },
    });
  });
}
function shareReport() {
  if (!reportOrder.value) return;
  uni.showActionSheet({
    itemList: ['转发给微信好友', '生成图片分享'],
    success: (res) => {
      if (res.tapIndex === 0) {
        uni.showToast({ title: '请点击右上角转发', icon: 'none' });
      } else if (res.tapIndex === 1) {
        uni.showToast({ title: '长按报告截图可保存', icon: 'none' });
      }
    },
  });
}
function previewAtt(a: any) {
  if (a.type === 'image') {
    const imgs = (reportData.value?.attachments || [])
      .filter((x: any) => x.type === 'image')
      .map((x: any) => fullUrl(x.url));
    uni.previewImage({ urls: imgs, current: fullUrl(a.url) });
  } else if (a.type === 'link') {
    uni.setClipboardData({ data: a.url, success: () => uni.showToast({ title: '链接已复制', icon: 'none' }) });
  } else {
    uni.showToast({ title: a.title + ': ' + a.url, icon: 'none' });
  }
}

async function load(force = false) {
  loading.value = true;
  try {
    await auth.ensureLogin(force).catch(() => {});
    const ok = await ensurePilotAccess();
    if (!ok) return;
    if (auth.isLoggedIn) await store.refresh(true);
  } finally { loading.value = false; }
}
async function onRefresh() {
  refreshing.value = true;
  try { await load(true); } finally { refreshing.value = false; }
}

onMounted(() => { load(); });
onShow(() => {
  if (!firstShown) { firstShown = true; return; }
  load();
});

function finalPrice(o: OrderItem) {
  return typeof o.selected_quote_price === 'number' ? o.selected_quote_price : o.price || 0;
}

function statusLabel(o: OrderItem) {
  if (isRejected(o)) return '验收失败';
  const map: Record<string, string> = {
    pending_supplement: '待补充',
    pending_confirm: '待确认',
    pending_start: '待开始',
    working: '作业中',
    pending_acceptance: '待验收',
    acceptance_failed: '验收失败',
  };
  return map[o.status] || '处理中';
}
function statusClass(o: OrderItem) {
  if (isRejected(o)) return 'status-reject';
  const map: Record<string, string> = {
    pending_supplement: 'status-warn',
    pending_confirm: 'status-warn',
    pending_start: 'status-warn',
    working: 'status-running',
    pending_acceptance: 'status-info',
    acceptance_failed: 'status-reject',
  };
  return map[o.status] || '';
}

function isRejected(o: OrderItem): boolean {
  if (o.status === 'acceptance_failed') return true;
  // 兼容历史数据：验收失败且仍停留在待重新准备阶段
  const acc: any = (o as any).acceptance;
  return !!acc && acc.result === 'fail' && ['pending_confirm', 'pending_start'].includes(o.status);
}
function rejectReason(o: OrderItem): string {
  const acc: any = (o as any).acceptance;
  return acc?.comment || '作业质量未达标，请重新作业';
}
function viewReject(o: OrderItem) {
  uni.showModal({
    title: '验收未通过',
    content: rejectReason(o),
    showCancel: false,
    confirmText: '我知道了',
  });
}

function onTap(o: OrderItem) { uni.navigateTo({ url: `/pages/farm/order-detail/index?id=${o.id}`, fail: () => {} }); }
function gotoMap(o: OrderItem) { uni.navigateTo({ url: `/pages/farm/order-detail/index?id=${o.id}`, fail: () => {} }); }
function gotoPrepare(o: OrderItem) { uni.navigateTo({ url: `/pages/pilot/prepare/index?id=${o.id}`, fail: () => {} }); }
function gotoMonitor(o: OrderItem) { uni.navigateTo({ url: `/pages/farm/monitor-detail/index?id=${o.id}`, fail: () => {} }); }
function gotoAccept(o: OrderItem) { uni.navigateTo({ url: `/pages/public/acceptance/index?id=${o.id}`, fail: () => {} }); }
function goHall() { uni.switchTab({ url: '/pages/pilot/hall/index', fail: () => { uni.reLaunch({ url: '/pages/pilot/hall/index' }); } }); }
</script>

<style lang="scss">
.work-page {
  background: $nfx-bg;
  min-height: 100vh;
  padding-bottom: 220rpx;
}

.hero {
  padding: calc(100rpx + env(safe-area-inset-top)) 32rpx 40rpx;
  background: linear-gradient(180deg, #148653 0%, #14a66b 100%);
}
.hero .t {
  font-size: 44rpx;
  font-weight: 800;
  color: #fff;
}
.hero .s {
  margin-top: 10rpx;
  color: rgba(255,255,255,0.85);
  font-size: 24rpx;
}

.loading-wrap { padding: 120rpx 0; text-align: center; color: #83998c; }

.list-wrap {
  height: calc(100vh - 280rpx);
  padding: 24rpx 0 180rpx;
  box-sizing: border-box;
}

.task-section {
  padding: 0 32rpx;
}

.tab-bar {
  display: flex;
  background: #fff;
  margin: 24rpx 32rpx 0;
  border-radius: 20rpx;
  box-shadow: $nfx-shadow;
  overflow: hidden;
}
.tab-item {
  flex: 1;
  text-align: center;
  padding: 24rpx 0;
  font-size: 28rpx;
  font-weight: 600;
  color: #6b7c70;
  position: relative;
  &.active {
    color: $nfx-primary;
    background: linear-gradient(180deg, rgba(16,185,129,0.08), transparent);
  }
  &.active::after {
    content: '';
    position: absolute;
    bottom: 0;
    left: 50%;
    transform: translateX(-50%);
    width: 48rpx;
    height: 6rpx;
    border-radius: 3rpx;
    background: $nfx-primary;
  }
}
.tab-count {
  margin-left: 6rpx;
  font-size: 22rpx;
  color: #83998c;
}
.tab-item.active .tab-count { color: $nfx-primary; }

.report-modal {
  position: fixed;
  top: 0; left: 0; right: 0; bottom: 0;
  background: rgba(0,0,0,0.55);
  z-index: 100;
  display: flex;
  align-items: center;
  justify-content: center;
}
.report-modal-inner {
  width: 86%;
  max-width: 640rpx;
  max-height: 78vh;
  background: #fff;
  border-radius: 24rpx;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}
.report-modal-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 24rpx 28rpx;
  border-bottom: 1rpx solid #f1f5f2;
}
.rm-title { font-size: 30rpx; font-weight: 700; color: #183d2c; }
.rm-close { font-size: 32rpx; color: #83998c; padding: 0 8rpx; line-height: 1; }
.report-scroll { flex: 1; padding: 8rpx 28rpx; }
.rm-row { display: flex; justify-content: space-between; align-items: center; padding: 16rpx 0; border-bottom: 1rpx solid #f1f5f2; }
.rm-k { color: #6b7c70; font-size: 24rpx; flex-shrink: 0; }
.rm-v { color: #183d2c; font-size: 24rpx; font-weight: 600; text-align: right; word-break: break-all; margin-left: 20rpx; }
.rm-section { margin-top: 24rpx; }
.rm-sec-title { font-size: 26rpx; font-weight: 700; color: #183d2c; margin-bottom: 12rpx; }
.rm-grid { display: flex; flex-wrap: wrap; gap: 12rpx; }
.rm-cell { flex: 0 0 calc(50% - 6rpx); background: #f5f9f7; border-radius: 10rpx; padding: 14rpx; box-sizing: border-box; }
.rm-ck { display: block; font-size: 20rpx; color: #6b7c70; }
.rm-cv { display: block; font-size: 24rpx; font-weight: 700; color: #183d2c; margin-top: 4rpx; }
.rm-step { padding: 10rpx 0; border-bottom: 1rpx solid #f1f5f2; }
.rm-st-title { font-size: 24rpx; font-weight: 600; }
.rm-st-time { font-size: 20rpx; color: #83998c; margin-top: 2rpx; }
.rm-st-desc { font-size: 22rpx; color: #6b7c70; margin-top: 2rpx; }
.rm-st-items { margin-top: 8rpx; }
.rm-st-item { display: flex; align-items: center; padding: 4rpx 0; }
.rm-item-tag { font-size: 18rpx; padding: 2rpx 10rpx; border-radius: 8rpx; margin-right: 10rpx; flex-shrink: 0; }
.rm-item-tag.done { background: #dcfce7; color: #16a34a; }
.rm-item-tag.todo { background: #f1f5f2; color: #6b7c70; }
.rm-item-name { font-size: 22rpx; color: #183d2c; }
.rm-atts { display: flex; flex-wrap: wrap; gap: 16rpx; }
.rm-att { width: calc(50% - 8rpx); box-sizing: border-box; }
.rm-att-img { width: 100%; height: 180rpx; border-radius: 12rpx; display: block; background: #f1f5f2; }
.rm-att-other { width: 100%; height: 180rpx; border-radius: 12rpx; background: #f1f5f2; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 8rpx; }
.rm-att-title { font-size: 24rpx; color: #183d2c; font-weight: 600; }
.rm-att-type { font-size: 20rpx; color: #83998c; }
.rm-att-name { display: block; font-size: 22rpx; color: #6b7c70; text-align: center; margin-top: 6rpx; }
.rm-conclusion { background: #f0fdf4; color: #166534; padding: 16rpx; border-radius: 10rpx; font-size: 24rpx; line-height: 1.6; }
.rm-actions { display: flex; gap: 16rpx; padding: 16rpx 28rpx 20rpx; border-top: 1rpx solid #f1f5f2; }
.rm-btn {
  flex: 1;
  text-align: center;
  padding: 18rpx 0;
  border-radius: 12rpx;
  font-size: 26rpx;
  font-weight: 600;
  &.ghost { background: #f1f5f2; color: #183d2c; }
  &.main { background: $nfx-primary; color: #fff; }
}
.section-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 8rpx 0 20rpx;
}
.section-title {
  font-size: 30rpx;
  font-weight: 700;
  color: #183d2c;
}
.section-count {
  font-size: 24rpx;
  color: #83998c;
}

.task-card {
  background: #fff;
  border-radius: 20rpx;
  padding: 28rpx;
  margin-bottom: 20rpx;
  box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.05);
  box-sizing: border-box;
}

.task-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.task-title {
  display: flex;
  align-items: center;
  flex: 1;
  min-width: 0;
}
.type-pill {
  padding: 4rpx 16rpx;
  border-radius: 999rpx;
  font-size: 22rpx;
  font-weight: 700;
  color: #fff;
  flex-shrink: 0;
}
.type-pill.type-dispatch { background: linear-gradient(135deg,#3b82f6,#6366f1); }
.type-pill.type-rush { background: linear-gradient(135deg,#f59e0b,#ef4444); }
.type-pill.type-quote { background: linear-gradient(135deg,#14a66b,#14b8a6); }
.type-pill.type-unknown { background: #94a3b8; }
.task-sep {
  color: #e7efea;
  margin: 0 6rpx;
  font-size: 28rpx;
}
.task-name {
  font-size: 32rpx;
  font-weight: 700;
  color: #183d2c;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  max-width: 360rpx;
}

.status-chip {
  flex-shrink: 0;
  padding: 6rpx 20rpx;
  border-radius: 999rpx;
  font-size: 24rpx;
  font-weight: 600;
}
.status-warn {
  background: #fef3c7;
  color: #d97706;
}
.status-running {
  background: #dcfce7;
  color: #16a34a;
}
.status-info {
  background: #dbeafe;
  color: #2563eb;
}
.status-reject {
  background: #fef2f2;
  color: #dc2626;
}

.reject-banner {
  margin: 16rpx 0;
  padding: 18rpx 20rpx;
  background: #fef2f2;
  border: 1rpx solid #fecaca;
  border-radius: 14rpx;
  display: flex;
  align-items: center;
  gap: 14rpx;
}
.rj-ico { font-size: 32rpx; flex-shrink: 0; }
.rj-body { flex: 1; min-width: 0; }
.rj-title { font-size: 26rpx; font-weight: 700; color: #dc2626; }
.rj-reason { display: block; margin-top: 4rpx; font-size: 22rpx; color: #991b1b; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.rj-detail { flex-shrink: 0; padding: 8rpx 20rpx; background: #fff; color: #dc2626; border: 1rpx solid #fecaca; border-radius: 999rpx; font-size: 22rpx; font-weight: 600; }

.task-stepper {
  margin: 20rpx 0 8rpx;
}

.task-meta {
  margin-top: 14rpx;
  display: flex;
  align-items: baseline;
}
.meta-text {
  font-size: 28rpx;
  color: #666;
}
.meta-dot {
  color: #e7efea;
  margin: 0 8rpx;
  font-size: 24rpx;
}
.meta-price {
  font-size: 28rpx;
  color: #f59e0b;
  font-weight: 700;
}

.task-loc {
  margin-top: 14rpx;
  display: flex;
  align-items: center;
}
.loc-ico { font-size: 24rpx; margin-right: 8rpx; }
.loc-text {
  font-size: 26rpx;
  color: #83998c;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.task-actions {
  margin-top: 24rpx;
  display: flex;
  gap: 20rpx;
}
.act-btn {
  flex: 1;
  height: 80rpx;
  line-height: 80rpx;
  text-align: center;
  border-radius: 40rpx;
  font-size: 28rpx;
  font-weight: 600;
}
.act-btn.ghost {
  background: #f5f5f5;
  color: #666;
  border: 1rpx solid #e5e5e5;
}
.act-btn.main {
  background: linear-gradient(135deg, #14a66b, #148653);
  color: #fff;
  box-shadow: 0 6rpx 16rpx rgba(15,156,88,0.25);
}

.empty-wrap {
  padding: 160rpx 40rpx 0;
  text-align: center;
}
.go-hall {
  display: inline-block;
  margin-top: 40rpx;
  padding: 20rpx 50rpx;
  background: linear-gradient(135deg, #14a66b, #148653);
  color: #fff;
  border-radius: 999rpx;
  font-size: 28rpx;
  font-weight: 700;
}
</style>
