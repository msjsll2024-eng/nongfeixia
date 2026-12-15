<template>
  <view class="page-root orders-page">
    <view class="orders-head">
      <view class="head-inner">
        <text class="page-title">我的订单</text>
        <view class="more-btn" @tap="goHome">
          <view class="dot" /><view class="dot" /><view class="dot" />
        </view>
      </view>
      <view class="tabs">
        <view
          v-for="(t, i) in tabs" :key="t.key"
          :class="['tab', { active: active === t.key }]"
          @tap="onTab(t.key)"
        >
          {{ t.label }}
          <text v-if="countOf(t.key) > 0" class="tab-count">{{ countOf(t.key) }}</text>
        </view>
      </view>
    </view>

    <scroll-view
      scroll-y class="orders-list"
      :show-scrollbar="false"
      :refresher-enabled="true"
      :refresher-triggered="refreshing"
      @refresherrefresh="onRefresh"
    >
      <view v-if="loading && !list.length" class="loading-wrap">加载中…</view>
      <view v-else-if="visible.length" class="list">
        <view
          v-for="o in visible" :key="o.id"
          class="order-card"
          @tap="goDetail(o.id)"
        >
          <view class="oc-head">
            <text class="oc-name">{{ o.service_type || '作业服务' }}</text>
            <view :class="['oc-status', statusClass(o.status)]">{{ statusText(o.status) }}</view>
          </view>
          <view class="oc-loc">{{ o.location_name }} · {{ o.crop || '未填' }} · {{ o.acreage || 0 }}亩</view>
          <view class="oc-price-row">
            <text class="oc-price">¥{{ o.price || '--' }}<text class="oc-unit">/亩</text></text>
            <text class="oc-budget">预算 ¥{{ budget(o) }}</text>
          </view>
          <view class="oc-foot">
            <view class="oc-foot-left">
              <text v-if="classifyOrder(o) === 'dispatch'" :class="['oc-dispatch', dispatchConfirmed(o) ? 'is-done' : 'is-pending']">
                定向飞手{{ dispatchConfirmed(o) ? '已确认' : '待确认' }}
              </text>
              <text v-else-if="classifyOrder(o) === 'rush'" class="oc-quotes">{{ o.quotes_count || 0 }}人抢单</text>
              <text v-else class="oc-quotes">{{ o.quotes_count || 0 }}人报价</text>
            </view>
            <view class="oc-cta" @tap.stop="onAction(o)">
              {{ actionText(o) }}
            </view>
          </view>
        </view>
        <view class="list-bottom">— 已显示全部 {{ visible.length }} 条 —</view>
      </view>
      <view v-else class="empty-wrap">
        <view class="empty-text">该分类暂无订单</view>
        <view class="empty-sub">点击下方发布按钮创建新需求</view>
      </view>
    </scroll-view>

    <NfxTabBar current="orders" />
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onShow, onPullDownRefresh } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import { useStatsStore } from '@/stores/reports';
import type { OrderItem } from '@/types';
import { classifyOrder } from '@/types';

const auth = useAuthStore();
const store = useOrdersStore();
const stats = useStatsStore();

const tabs = [
  { key: 'all', label: '全部' },
  { key: 'pending', label: '待接单' },
  { key: 'working', label: '作业中' },
  { key: 'completed', label: '已完成' },
];
const active = ref('all');
const loading = ref(false);
const refreshing = ref(false);

const list = computed(() => {
  const myId = auth.me?.id;
  // 只展示当前登录用户自己发布的订单，避免未登录/共享缓存带出他人订单
  if (auth.isCustomer) {
    if (!myId) return [];
    return store.list.filter((o) => Number(o.customer_id) === Number(myId) || Number(o.is_demo) === 1);
  }
  if (auth.isPilot) {
    if (!myId) return [];
    return store.list.filter((o) => Number(o.pilot_id) === Number(myId));
  }
  return store.list;
});
const visible = computed(() => {
  if (active.value === 'all') return list.value;
  return list.value.filter((o) => inTab(o.status, active.value));
});

function inTab(status: string, tab: string) {
  if (tab === 'pending') return ['pending_review', 'pending_quote', 'pending_pickup', 'platform_guarantee', 'pending_supplement'].includes(status);
  if (tab === 'working') return ['pending_confirm', 'pending_start', 'working', 'pending_acceptance', 'acceptance_failed'].includes(status);
  if (tab === 'completed') return ['completed'].includes(status);
  return true;
}
function countOf(key: string) {
  if (key === 'all') return list.value.length;
  return list.value.filter((o) => inTab(o.status, key)).length;
}
function budget(o: OrderItem) {
  const p = Number(o.price || 0);
  const a = Number(o.acreage || 0);
  return (p * a).toFixed(0);
}
function statusText(s: string) {
  const map: Record<string, string> = {
    pending_review: '待审核',
    pending_quote: '待报价', pending_pickup: '待接单', platform_guarantee: '平台保障',
    pending_supplement: '待补充', pending_confirm: '待确认', pending_start: '待开始',
    working: '作业中', pending_acceptance: '待验收', acceptance_failed: '验收失败',
    completed: '已完成', canceled: '已取消',
  };
  return map[s] || '处理中';
}
function statusClass(s: string) {
  if (['working'].includes(s)) return 'is-green';
  if (['completed'].includes(s)) return 'is-gray';
  if (['pending_review', 'pending_pickup', 'pending_quote', 'pending_supplement'].includes(s)) return 'is-orange';
  return 'is-blue';
}
function actionText(o: OrderItem) {
  if (o.status === 'completed') return '再次下单';
  if (['working', 'pending_acceptance', 'acceptance_failed'].includes(o.status)) return '查看进度';
  if (['pending_pickup', 'pending_quote'].includes(o.status)) {
    const t = classifyOrder(o);
    if (t === 'rush') return (o.quotes_count || 0) + '人抢单';
    if (t === 'quote') return (o.quotes_count || 0) + '人报价';
  }
  return '查看详情';
}
function dispatchConfirmed(o: OrderItem) {
  return !['pending_pickup', 'pending_quote', 'pending_review'].includes(o.status);
}

async function load(force = false) {
  loading.value = true;
  try {
    auth.restoreFromStorage();
    // 农户端订单列表：确保以农户身份登录后再拉取，仅返回本人订单
    if (!auth.isLoggedIn || !auth.isCustomer) {
      await auth.ensureCustomer().catch(() => false);
    } else if (force) {
      await auth.fetchMe().catch(() => null);
    }
    const rows = await store.refresh(true);
    await stats.recompute(rows);
  } finally { loading.value = false; }
}
async function onRefresh() {
  refreshing.value = true;
  try { await load(true); } finally { refreshing.value = false; }
}
function onTab(k: string) { active.value = k; }

onMounted(load);
onShow(() => setTimeout(() => load(false), 380));
onPullDownRefresh?.(() => { onRefresh().finally(() => uni.stopPullDownRefresh()); });

function goDetail(id: string) { uni.navigateTo({ url: `/pages/farm/order-detail/index?id=${id}`, fail: () => {} }); }
function goHome() { uni.reLaunch({ url: '/pages/farm/home/index' }); }
function onAction(o: OrderItem) {
  if (o.status === 'completed') { onOpenPublish(); return; }
  goDetail(o.id);
}
async function onOpenPublish() {
  if (auth.isLoggedIn && auth.isPilot) {
    uni.showToast({ title: '当前为飞手身份，请先切换到农场主', icon: 'none' });
    return;
  }
  // 新用户默认以农户身份进入，可直接发单
  if (!auth.isLoggedIn || !auth.isCustomer) {
    const ok = await auth.ensureCustomer();
    if (!ok) { uni.showToast({ title: '网络异常，请稍后重试', icon: 'none' }); return; }
  }
  uni.navigateTo({ url: '/pages/farm/publish/index' });
}
</script>

<style lang="scss">
.orders-page { background: $nfx-bg; min-height: 100vh; }
.orders-head {
  background: #fff;
  padding: calc(16rpx + env(safe-area-inset-top)) 32rpx 0;
}
.head-inner {
  display: flex; align-items: center; justify-content: space-between;
  padding: 16rpx 0 8rpx;
}
.page-title { font-size: 36rpx; font-weight: 700; color: $nfx-text; }
.more-btn { display: flex; gap: 6rpx; padding: 12rpx; }
.more-btn .dot { width: 8rpx; height: 8rpx; border-radius: 50%; background: $nfx-text-3; }

.tabs { display: flex; padding: 8rpx 0 0; }
.tab {
  flex: 1; padding: 20rpx 0 24rpx; text-align: center;
  color: $nfx-text-2; font-size: 28rpx; position: relative; font-weight: 500;
  display: flex; align-items: center; justify-content: center; gap: 6rpx;
}
.tab-count {
  min-width: 32rpx; height: 32rpx; line-height: 32rpx; padding: 0 8rpx;
  background: #edf5f0; color: $nfx-primary; border-radius: 16rpx;
  font-size: 20rpx; font-weight: 600;
}
.tab.active { color: $nfx-primary; font-weight: 700; }
.tab.active .tab-count { background: $nfx-primary; color: #fff; }
.tab.active::after {
  content: ''; position: absolute; bottom: 10rpx; left: 50%; transform: translateX(-50%);
  width: 48rpx; height: 6rpx; border-radius: 4rpx; background: $nfx-primary;
}

.orders-list { height: calc(100vh - 220rpx); padding: 24rpx 32rpx 40rpx; }
.list { display: flex; flex-direction: column; gap: 20rpx; }
.order-card {
  background: #fff; border-radius: 24rpx; padding: 28rpx;
  box-shadow: $nfx-shadow;
}
.oc-head { display: flex; align-items: center; justify-content: space-between; }
.oc-name { font-size: 30rpx; font-weight: 700; color: $nfx-text; }
.oc-status {
  padding: 6rpx 18rpx; border-radius: 999rpx; font-size: 22rpx; font-weight: 600;
}
.oc-status.is-green { background: #eaf6ef; color: #148653; }
.oc-status.is-orange { background: #fff3e8; color: #f59e0b; }
.oc-status.is-blue { background: #e8f1fe; color: #3b82f6; }
.oc-status.is-gray { background: #f1f5f2; color: #83998c; }

.oc-loc { margin-top: 14rpx; font-size: 24rpx; color: $nfx-text-2; }
.oc-price-row { margin-top: 16rpx; display: flex; align-items: baseline; gap: 16rpx; }
.oc-price { font-size: 40rpx; font-weight: 800; color: #f59e0b; }
.oc-unit { font-size: 22rpx; color: $nfx-text-3; font-weight: 400; margin-left: 2rpx; }
.oc-budget { font-size: 22rpx; color: $nfx-text-3; }

.oc-foot {
  margin-top: 20rpx; padding-top: 20rpx;
  border-top: 1rpx solid #f1f5f2;
  display: flex; align-items: center; justify-content: space-between;
}
.oc-foot-left { font-size: 24rpx; color: $nfx-text-2; }
.oc-pilot { color: $nfx-text; font-weight: 600; }
.oc-dispatch { font-weight: 600; }
.oc-dispatch.is-done { color: #148653; }
.oc-dispatch.is-pending { color: #f59e0b; }
.oc-cta {
  padding: 12rpx 32rpx; background: #148653; color: #fff;
  border-radius: 999rpx; font-size: 24rpx; font-weight: 600;
}

.list-bottom {
  padding: 40rpx 0 10rpx; text-align: center;
  color: $nfx-text-3; font-size: 22rpx;
}
.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }
.empty-wrap { padding: 120rpx 0; text-align: center; }
.empty-text { font-size: 28rpx; color: $nfx-text-2; }
.empty-sub { margin-top: 12rpx; font-size: 24rpx; color: $nfx-text-3; }
</style>
