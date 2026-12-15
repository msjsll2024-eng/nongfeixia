<template>
  <view class="page-root monitor-detail">
    <view v-if="!id" class="wrap"><NfxEmpty icon="📡" text="请选择要监管的订单" /></view>
    <template v-else>
      <view class="hero">
        <view class="t">作业数据监测</view>
        <view class="s">{{ order?.location_name || '订单 ' + id.slice(0,8) }}</view>
      </view>
      <view class="stepper-wrap">
        <NfxStepper :current="order ? statusToStep(order.status) : 2" />
      </view>
      <view v-if="!order" class="loading-wrap">加载中…</view>
      <template v-else>
        <view class="status-row">
          <view class="chip running" v-if="order.status === 'working'">✈️ 作业中</view>
          <view class="chip pending" v-else-if="order.status === 'pending_acceptance'">📸 待验收</view>
          <view class="chip done" v-else-if="order.status === 'completed'">✅ 已完成</view>
          <view class="chip" v-else>⏳ {{ order.status }}</view>
          <view class="meta">面积 {{ order.acreage }} 亩 · 飞手 {{ order.pilot_name || '未指派' }}</view>
        </view>

        <view class="map-card">
          <view class="map-head">
            <text class="map-title">📍 作业位置</text>
            <text class="map-loc">{{ order.location_name }}</text>
          </view>
          <map
            v-if="hasMap"
            class="map"
            :longitude="mapCenter.lng"
            :latitude="mapCenter.lat"
            :scale="16"
            :include-points="mapIncludePoints"
            :markers="mapMarkers"
            :polygons="mapPolygons"
            :enable-3D="false"
            :show-compass="false"
            :enable-satellite="true"
          />
          <view v-else class="map-placeholder">
            <text class="ph-ico">🗺️</text>
            <text class="ph-text">未设置地图位置</text>
          </view>
        </view>

        <view class="progress-card">
          <view class="progress-head">
            <text class="progress-title">作业进度</text>
            <text class="progress-pct">{{ progressPct }}%</text>
          </view>
          <view class="progress-bar">
            <view class="progress-fill" :style="{ width: progressPct + '%' }" />
          </view>
          <view class="progress-info">
            <view class="pi-item">
              <text class="pi-k">已作业</text>
              <text class="pi-v">{{ doneAcreage }} 亩</text>
            </view>
            <view class="pi-item">
              <text class="pi-k">剩余</text>
              <text class="pi-v">{{ remainAcreage }} 亩</text>
            </view>
            <view class="pi-item">
              <text class="pi-k">架次</text>
              <text class="pi-v">{{ sorties }} 架</text>
            </view>
            <view class="pi-item">
              <text class="pi-k">用时</text>
              <text class="pi-v">{{ workTime }}</text>
            </view>
          </view>
        </view>

        <view class="live-grid">
          <view class="g-item">
            <text class="g-ico">🔋</text>
            <text class="k">电量</text>
            <text class="v">{{ battery }}%</text>
          </view>
          <view class="g-item">
            <text class="g-ico">💨</text>
            <text class="k">速度</text>
            <text class="v">{{ speed }} m/s</text>
          </view>
          <view class="g-item">
            <text class="g-ico">📏</text>
            <text class="k">高度</text>
            <text class="v">{{ height }} m</text>
          </view>
          <view class="g-item">
            <text class="g-ico">💧</text>
            <text class="k">流量</text>
            <text class="v">{{ flow }} L</text>
          </view>
        </view>

        <view class="device-card">
          <view class="device-title">设备状态</view>
          <view class="device-list">
            <view class="d-item">
              <view class="d-ico">🛩️</view>
              <text class="d-name">大疆 T40</text>
              <text class="d-status online">在线</text>
            </view>
            <view class="d-item">
              <view class="d-ico">📷</view>
              <text class="d-name">摄像头</text>
              <text class="d-status online">已连接</text>
            </view>
            <view class="d-item">
              <view class="d-ico">🎮</view>
              <text class="d-name">遥控器</text>
              <text class="d-status online">已配对</text>
            </view>
          </view>
        </view>

        <view class="log-card">
          <view class="log-title">作业日志</view>
          <view class="log-row" v-for="(l, idx) in logs" :key="idx">
            <text class="time">{{ l.time }}</text>
            <text class="text">{{ l.text }}</text>
          </view>
        </view>

        <view v-if="rejectReason" class="reject-box">
          <text class="reject-ico">⚠️</text>
          <view class="reject-body">
            <text class="reject-title">验收未通过</text>
            <text class="reject-reason">{{ rejectReason }}</text>
          </view>
        </view>

        <view class="actions">
          <view class="btn btn-ghost" @tap="goBack">返回任务列表</view>
          <view class="btn btn-main" @tap="goAccept" v-if="order.status === 'pending_acceptance'">已提交验收 · 查看</view>
          <view class="btn btn-main" @tap="onRework" v-else-if="order.status === 'acceptance_failed'">返回重新准备</view>
          <view class="btn btn-main" @tap="onFinishWork" v-else-if="order.status === 'working' && !rejectReason">完成作业</view>
          <view class="btn btn-main" @tap="goAccept" v-else-if="order.status === 'working' && rejectReason">查看验收详情</view>
        </view>
      </template>
    </template>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import NfxEmpty from '@/components/NfxEmpty.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import { normalizeMarkers, normalizePolygons, statusToStep } from '@/types';
import NfxStepper from '@/components/NfxStepper.vue';
import type { OrderItem } from '@/types';
import { showLoading, hideLoading } from '@/utils/loading';

const auth = useAuthStore();
const store = useOrdersStore();
const id = ref('');
const order = ref<OrderItem | null>(null);

const logs = ref([
  { time: '14:32:05', text: '第 2 架次起飞，航线 A-东半区' },
  { time: '14:28:41', text: '首架次作业完成，已喷洒 4.8 亩' },
  { time: '14:16:12', text: '飞手到场，设备启动 + 配药' },
  { time: '14:02:30', text: '业主确认作业条件 OK' },
]);

const battery = ref(78);
const speed = ref(6.2);
const height = ref(2.2);
const flow = ref(14.6);
const sorties = ref(2);
const startTime = ref(Date.now() - 30 * 60 * 1000);

const workTime = computed(() => {
  const mins = Math.floor((Date.now() - startTime.value) / 60000);
  const h = Math.floor(mins / 60);
  const m = mins % 60;
  return h > 0 ? `${h}h${m}m` : `${m}m`;
});

const doneAcreage = computed(() => {
  const total = order.value?.acreage || 0;
  return Number((total * 0.4).toFixed(1));
});
const remainAcreage = computed(() => {
  const total = order.value?.acreage || 0;
  return Number((total - doneAcreage.value).toFixed(1));
});
const progressPct = computed(() => {
  const total = order.value?.acreage || 0;
  if (!total) return 0;
  return Math.round((doneAcreage.value / total) * 100);
});

function parseJson<T>(v: any, fallback: T): T {
  if (!v) return fallback;
  if (typeof v === 'string') {
    try { return JSON.parse(v); } catch { return fallback; }
  }
  return v;
}

const markers = computed(() => {
  if (!order.value) return [];
  const arr = normalizeMarkers(order.value.location_markers);
  if (arr.length) return arr;
  const lng = order.value.location_longitude ?? order.value.location_lng ?? order.value.longitude;
  const lat = order.value.location_latitude ?? order.value.location_lat ?? order.value.latitude;
  if (lng != null && lat != null) return [{ lng, lat, name: order.value.location_name }];
  return [];
});

const polygons = computed(() => {
  if (!order.value) return [] as { lng: number; lat: number }[][];
  const arr = normalizePolygons(order.value.location_polygons);
  if (arr.length) return arr;
  const single = normalizeMarkers(order.value.location_polygon);
  return single.length ? [single] : [];
});

const mapCenter = computed(() => {
  const m = markers.value;
  if (m.length) return { lng: m[0].lng, lat: m[0].lat };
  const ring = polygons.value[0];
  if (ring && ring.length) return { lng: ring[0].lng, lat: ring[0].lat };
  const lng = order.value?.location_longitude ?? order.value?.location_lng;
  const lat = order.value?.location_latitude ?? order.value?.location_lat;
  if (lng != null && lat != null) {
    return { lng: Number(lng), lat: Number(lat) };
  }
  return { lng: 116.407526, lat: 39.90403 };
});

// 让地图自动缩放到地块范围，避免地块在视野外
const mapIncludePoints = computed(() => {
  const pts: { longitude: number; latitude: number }[] = [];
  markers.value.forEach((m) => pts.push({ longitude: m.lng, latitude: m.lat }));
  polygons.value.forEach((ring) => ring.forEach((pt) => pts.push({ longitude: pt.lng, latitude: pt.lat })));
  return pts;
});

const hasMap = computed(() => markers.value.length > 0 || polygons.value.length > 0);

const rejectReason = computed(() => {
  if (!order.value) return '';
  const acc: any = (order.value as any).acceptance;
  if (acc && acc.result === 'fail') return acc.comment || '验收未通过，请查看详情';
  return '';
});

const mapMarkers = computed(() => markers.value.map((m, i) => ({
  id: i + 1,
  longitude: m.lng,
  latitude: m.lat,
  width: 28,
  height: 28,
  callout: {
    content: m.name || `标记点${i + 1}`,
    color: '#0f172a',
    fontSize: 12,
    borderRadius: 6,
    bgColor: '#ffffff',
    padding: 6,
    display: 'ALWAYS',
  },
})));

const mapPolygons = computed(() => polygons.value.map((p, i) => ({
  points: p.map((pt) => ({ longitude: pt.lng, latitude: pt.lat })),
  strokeWidth: 3,
  strokeColor: '#14a66b',
  fillColor: '#10B9812E',
})));

onLoad((opts: any) => { id.value = opts?.id || ''; });
onMounted(async () => {
  if (!id.value) return;
  await auth.ensureLogin(true).catch(() => {});
  order.value = await store.loadDetail(id.value, true);
});

function goAccept() { uni.navigateTo({ url: `/pages/public/acceptance/index?id=${id.value}`, fail: () => {} }); }
function goBack() { uni.navigateBack({ fail: () => uni.switchTab({ url: '/pages/pilot/work/index' }) }); }
function onRework() { uni.redirectTo({ url: `/pages/pilot/prepare/index?id=${id.value}`, fail: () => {} }); }
function onFinishWork() {
  uni.showModal({ title: '完成作业？', content: '提交后进入作业验收审查流程', success: async (m) => {
    if (!m.confirm) return;
    showLoading('提交中…');
    const ok = await store.updateStatus(id.value, 'pending_acceptance');
    hideLoading();
    if (ok) {
      uni.showToast({ title: '已提交验收', icon: 'success' });
      setTimeout(() => {
        uni.redirectTo({ url: `/pages/public/acceptance/index?id=${id.value}`, fail: () => {} });
      }, 500);
    }
  }});
}
</script>

<style lang="scss">
.monitor-detail { background: $nfx-bg; min-height: 100vh; padding-bottom: 40rpx; }
.wrap { padding: 200rpx 0; }
.hero { padding: calc(80rpx + env(safe-area-inset-top)) 32rpx 40rpx; background: linear-gradient(180deg, #148653, #14a66b); }
.hero .t { font-size: 44rpx; font-weight: 800; color: #fff; }
.hero .s { margin-top: 8rpx; color: rgba(255,255,255,0.85); font-size: 24rpx; }
.stepper-wrap { margin: -24rpx 32rpx 0; padding: 24rpx 28rpx; background: #fff; border-radius: 20rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.06); position: relative; z-index: 2; }

.status-row { margin: 24rpx 32rpx 0; padding: 18rpx 24rpx; background: #fff; border-radius: 16rpx; display: flex; align-items: center; gap: 16rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.05); }
.chip { padding: 6rpx 20rpx; border-radius: 999rpx; background: #e5e7eb; color: #333; font-size: 22rpx; font-weight: 700; }
.chip.running { background: #dcfce7; color: #16a34a; }
.chip.pending { background: #fef3c7; color: #d97706; }
.chip.done { background: #dcfce7; color: #166534; }
.status-row .meta { margin-left: auto; color: #999; font-size: 22rpx; }

.map-card { margin: 24rpx 32rpx 0; padding: 24rpx; background: #fff; border-radius: 20rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.05); }
.map-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 16rpx; }
.map-title { font-size: 28rpx; font-weight: 700; color: #111; }
.map-loc { font-size: 24rpx; color: #999; max-width: 55%; text-align: right; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.map { width: 100%; height: 360rpx; border-radius: 16rpx; }
.map-placeholder { width: 100%; height: 360rpx; border-radius: 16rpx; background: #f1f5f9; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 12rpx; }
.ph-ico { font-size: 60rpx; }
.ph-text { font-size: 24rpx; color: #94a3b8; }

.progress-card { margin: 24rpx 32rpx 0; padding: 24rpx; background: #fff; border-radius: 20rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.05); }
.progress-head { display: flex; align-items: center; justify-content: space-between; }
.progress-title { font-size: 28rpx; font-weight: 700; color: #111; }
.progress-pct { font-size: 36rpx; font-weight: 800; color: #148653; }
.progress-bar { margin-top: 16rpx; height: 16rpx; background: #f0f0f0; border-radius: 8rpx; overflow: hidden; }
.progress-fill { height: 100%; background: linear-gradient(90deg, #14a66b, #148653); border-radius: 8rpx; transition: width 0.3s; }
.progress-info { margin-top: 20rpx; display: grid; grid-template-columns: repeat(4, 1fr); gap: 10rpx; }
.pi-item { text-align: center; }
.pi-k { display: block; color: #999; font-size: 22rpx; }
.pi-v { display: block; margin-top: 6rpx; font-size: 28rpx; font-weight: 700; color: #333; }

.live-grid { margin: 24rpx 32rpx 0; display: grid; grid-template-columns: repeat(4, 1fr); gap: 14rpx; }
.g-item { padding: 20rpx 12rpx; background: #fff; border-radius: 16rpx; text-align: center; box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.05); }
.g-ico { font-size: 32rpx; }
.g-item .k { display: block; color: #999; font-size: 22rpx; margin-top: 4rpx; }
.g-item .v { display: block; margin-top: 6rpx; font-size: 28rpx; font-weight: 800; color: #148653; }

.device-card { margin: 24rpx 32rpx 0; padding: 24rpx; background: #fff; border-radius: 20rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.05); }
.device-title { font-size: 28rpx; font-weight: 700; color: #111; }
.device-list { margin-top: 16rpx; display: flex; gap: 16rpx; }
.d-item { flex: 1; display: flex; flex-direction: column; align-items: center; padding: 20rpx 10rpx; background: #f8fafc; border-radius: 16rpx; }
.d-ico { font-size: 36rpx; }
.d-name { margin-top: 8rpx; font-size: 22rpx; color: #666; }
.d-status { margin-top: 6rpx; font-size: 22rpx; font-weight: 700; }
.d-status.online { color: #148653; }

.log-card { margin: 24rpx 32rpx 0; padding: 24rpx 26rpx; background: #fff; border-radius: 20rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.05); }
.log-title { font-size: 28rpx; font-weight: 700; color: #111; }
.log-row { display: flex; gap: 14rpx; margin-top: 18rpx; font-size: 24rpx; }
.log-row .time { color: #999; width: 150rpx; flex-shrink: 0; font-family: monospace; }
.log-row .text { color: #333; flex: 1; }

.actions { margin: 32rpx; display: flex; gap: 20rpx; }
.btn { height: 92rpx; line-height: 92rpx; text-align: center; border-radius: 46rpx; font-size: 30rpx; font-weight: 700; }
.btn-ghost { flex: 1; background: #fff; color: #666; border: 1rpx solid #e5e5e5; }
.btn-main { flex: 2; background: linear-gradient(135deg, #14a66b, #148653); color: #fff; box-shadow: 0 12rpx 28rpx rgba(15,156,88,0.25); }
.loading-wrap { padding: 120rpx 0; text-align: center; color: #999; }

.reject-box { margin: 24rpx 32rpx 0; padding: 24rpx; background: #fef2f2; border: 1rpx solid #fecaca; border-radius: 16rpx; display: flex; gap: 16rpx; }
.reject-ico { font-size: 40rpx; flex-shrink: 0; }
.reject-body { flex: 1; }
.reject-title { font-size: 28rpx; font-weight: 700; color: #dc2626; }
.reject-reason { display: block; margin-top: 8rpx; font-size: 26rpx; color: #991b1b; line-height: 1.5; }
</style>
