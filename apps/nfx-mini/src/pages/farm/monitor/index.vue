<template>
  <view class="page-root monitor-page">
    <view class="hero">
      <view class="hero-inner">
        <text class="page-title">作业监管</text>
        <view class="loc-btn" @tap="onLocate">
          <view class="loc-icon" />
        </view>
      </view>
    </view>

    <view v-if="loading" class="loading-wrap">加载中…</view>

    <template v-else-if="activeOrder">
      <view class="map-wrap">
        <map
          class="map"
          :latitude="centerLat"
          :longitude="centerLng"
          :markers="markers"
          :polygons="polygons"
          :scale="16"
          :enable-satellite="true"
        />
      </view>

      <view class="op-card">
        <view class="op-head">
          <view class="op-title">
            <text class="op-name">正在作业 · {{ activeOrder.service_type || '作业服务' }}</text>
            <view class="op-badge">作业中</view>
          </view>
        </view>

        <view class="pilot-row">
          <view class="pilot-ava">{{ (activeOrder.pilot_name || '飞').slice(0, 1) }}</view>
          <view class="pilot-info">
            <view class="pilot-name">飞手{{ activeOrder.pilot_name || '待分配' }}</view>
            <view class="pilot-sub">从业5年 · 评分4.9</view>
          </view>
          <view class="pilot-actions">
            <view class="icon-btn call" @tap="onCall">
              <view class="phone-icon" />
            </view>
            <view class="icon-btn chat" @tap="onChat">
              <view class="chat-icon" />
            </view>
          </view>
        </view>

        <view class="progress-row">
          <view class="progress-num">{{ progressPercent }}<text class="percent">%</text></view>
          <view class="progress-info">
            <view class="progress-bar">
              <view class="progress-fill" :style="{ width: progressPercent + '%' }" />
            </view>
            <view class="progress-text">已作业 {{ doneAcreage }}亩 / 共 {{ activeOrder.acreage || 0 }}亩</view>
          </view>
        </view>

        <view class="metrics">
          <view class="metric">
            <view class="metric-val">{{ metrics.speed }}</view>
            <view class="metric-label">飞行速度</view>
          </view>
          <view class="metric">
            <view class="metric-val">{{ metrics.height }}</view>
            <view class="metric-label">作业高度</view>
          </view>
          <view class="metric">
            <view class="metric-val">{{ metrics.eta }}</view>
            <view class="metric-label">预计剩余</view>
          </view>
        </view>

        <view class="op-actions">
          <view class="btn-outline" @tap="onCall">联系飞手</view>
          <view class="btn-primary" @tap="onViewLive">查看实时画面</view>
        </view>
      </view>
    </template>

    <view v-else class="empty-wrap">
      <view class="empty-icon">🛩️</view>
      <view class="empty-text">暂无进行中的作业</view>
      <view class="empty-sub">当飞手开启作业时，这里将展示实时画面与数据</view>
    </view>

    <NfxTabBar current="monitor" />
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onShow } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import type { OrderItem } from '@/types';

const auth = useAuthStore();
const store = useOrdersStore();

const loading = ref(true);

const activeOrder = computed<OrderItem | null>(() => {
  return store.list.find((o) => o.status === 'working') || null;
});

const centerLat = computed(() => {
  const o = activeOrder.value;
  if (!o) return 18.25;
  return Number(o.location_lat || o.latitude || 18.25);
});
const centerLng = computed(() => {
  const o = activeOrder.value;
  if (!o) return 109.51;
  return Number(o.location_lng || o.longitude || 109.51);
});

const markers = computed(() => {
  const o = activeOrder.value;
  if (!o) return [];
  return [{
    id: 1,
    latitude: centerLat.value,
    longitude: centerLng.value,
    width: 40,
    height: 40,
    iconPath: '/static/drone.png',
    callout: { content: o.pilot_name || '作业中', display: 'ALWAYS', padding: 6, borderRadius: 6 },
  }];
});

const polygons = computed(() => {
  const o = activeOrder.value;
  if (!o || !o.location_polygon) return [];
  try {
    const poly = typeof o.location_polygon === 'string' ? JSON.parse(o.location_polygon) : o.location_polygon;
    if (Array.isArray(poly) && poly.length >= 3) {
      return [{
        points: poly.map((p: any) => ({ latitude: p.lat, longitude: p.lng })),
        strokeWidth: 2,
        strokeColor: '#148653',
        fillColor: '#14865326',
        dashArray: [8, 8],
      }];
    }
  } catch {}
  return [];
});

const progressPercent = computed(() => {
  const o = activeOrder.value;
  if (!o || !o.acreage) return 0;
  const total = Number(o.acreage);
  const done = Math.round(total * 0.68);
  return Math.min(100, Math.round((done / total) * 100));
});
const doneAcreage = computed(() => {
  const o = activeOrder.value;
  if (!o || !o.acreage) return 0;
  return Math.round(Number(o.acreage) * 0.68);
});

const metrics = computed(() => ({
  speed: '5.2 m/s',
  height: '2.5 m',
  eta: '40 分钟',
}));

async function load() {
  loading.value = true;
  try {
    await auth.ensureLogin(false).catch(() => {});
    await store.refresh(true).catch(() => {});
  } finally {
    loading.value = false;
  }
}
onMounted(load);
onShow(() => setTimeout(load, 300));

function onLocate() {
  uni.showToast({ title: '已定位到作业区域', icon: 'none' });
}
function onCall() {
  uni.showToast({ title: '正在呼叫飞手…', icon: 'none' });
}
function onChat() {
  uni.showToast({ title: '打开聊天', icon: 'none' });
}
function onViewLive() {
  uni.showToast({ title: '实时画面功能开发中', icon: 'none' });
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
.monitor-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 180rpx; }
.hero {
  background: #fff;
  padding: calc(16rpx + env(safe-area-inset-top)) 32rpx 24rpx;
}
.hero-inner { display: flex; align-items: center; justify-content: space-between; }
.page-title { font-size: 36rpx; font-weight: 700; color: $nfx-text; }
.loc-btn {
  width: 64rpx; height: 64rpx; border-radius: 50%;
  background: #f5f9f7; display: flex; align-items: center; justify-content: center;
}
.loc-icon {
  width: 24rpx; height: 24rpx; border: 3rpx solid #148653; border-radius: 50% 50% 50% 0;
  transform: rotate(-45deg); position: relative;
}
.loc-icon::after {
  content: ''; position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%);
  width: 8rpx; height: 8rpx; background: #148653; border-radius: 50%;
}

.map-wrap {
  margin: 24rpx 32rpx 0;
  border-radius: 24rpx; overflow: hidden;
  box-shadow: $nfx-shadow;
}
.map { width: 100%; height: 420rpx; }

.op-card {
  margin: 24rpx 32rpx 0;
  background: #fff; border-radius: 24rpx; padding: 28rpx;
  box-shadow: $nfx-shadow;
}
.op-head { margin-bottom: 24rpx; }
.op-title { display: flex; align-items: center; justify-content: space-between; }
.op-name { font-size: 30rpx; font-weight: 700; color: $nfx-text; }
.op-badge {
  padding: 6rpx 18rpx; border-radius: 999rpx;
  background: #eaf6ef; color: #148653; font-size: 22rpx; font-weight: 600;
}

.pilot-row {
  display: flex; align-items: center; gap: 16rpx;
  padding: 20rpx 0; border-top: 1rpx solid #f1f5f2;
}
.pilot-ava {
  width: 72rpx; height: 72rpx; border-radius: 50%;
  background: linear-gradient(135deg, #14a66b, #148653);
  color: #fff; font-size: 30rpx; font-weight: 700;
  display: flex; align-items: center; justify-content: center;
}
.pilot-info { flex: 1; min-width: 0; }
.pilot-name { font-size: 28rpx; font-weight: 600; color: $nfx-text; }
.pilot-sub { margin-top: 4rpx; font-size: 22rpx; color: $nfx-text-3; }
.pilot-actions { display: flex; gap: 12rpx; }
.icon-btn {
  width: 64rpx; height: 64rpx; border-radius: 50%;
  display: flex; align-items: center; justify-content: center;
}
.icon-btn.call { background: #eaf6ef; }
.icon-btn.chat { background: #e8f1fe; }
.phone-icon {
  width: 28rpx; height: 28rpx; border: 3rpx solid #148653; border-radius: 6rpx 6rpx 50% 50%;
  position: relative;
}
.chat-icon {
  width: 28rpx; height: 22rpx; border: 3rpx solid #3b82f6; border-radius: 8rpx;
  position: relative;
}
.chat-icon::after {
  content: ''; position: absolute; bottom: -8rpx; left: 6rpx;
  width: 0; height: 0;
  border-left: 6rpx solid transparent;
  border-right: 6rpx solid transparent;
  border-top: 8rpx solid #3b82f6;
}

.progress-row {
  display: flex; align-items: center; gap: 24rpx;
  padding: 24rpx 0; border-top: 1rpx solid #f1f5f2;
}
.progress-num { font-size: 56rpx; font-weight: 800; color: #148653; line-height: 1; }
.percent { font-size: 28rpx; font-weight: 600; margin-left: 2rpx; }
.progress-info { flex: 1; }
.progress-bar { height: 16rpx; background: #eaf6ef; border-radius: 8rpx; overflow: hidden; }
.progress-fill { height: 100%; background: #148653; border-radius: 8rpx; transition: width 0.5s; }
.progress-text { margin-top: 8rpx; font-size: 22rpx; color: $nfx-text-3; }

.metrics {
  display: flex; padding: 24rpx 0; border-top: 1rpx solid #f1f5f2;
}
.metric { flex: 1; text-align: center; }
.metric-val { font-size: 32rpx; font-weight: 700; color: $nfx-text; }
.metric-label { margin-top: 6rpx; font-size: 22rpx; color: $nfx-text-3; }

.op-actions {
  display: flex; gap: 20rpx; padding-top: 24rpx; border-top: 1rpx solid #f1f5f2;
}
.btn-outline, .btn-primary {
  flex: 1; height: 88rpx; border-radius: 16rpx;
  display: flex; align-items: center; justify-content: center;
  font-size: 28rpx; font-weight: 600;
}
.btn-outline {
  background: #fff; color: #148653;
  border: 2rpx solid #148653;
}
.btn-primary { background: #148653; color: #fff; }

.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }
.empty-wrap { padding: 160rpx 32rpx; text-align: center; }
.empty-icon { font-size: 80rpx; }
.empty-text { margin-top: 24rpx; font-size: 30rpx; color: $nfx-text; font-weight: 600; }
.empty-sub { margin-top: 12rpx; font-size: 24rpx; color: $nfx-text-3; }
</style>
