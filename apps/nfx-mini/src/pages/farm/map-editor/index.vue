<template>
  <view class="map-editor-page">
    <map
      class="full-map"
      :latitude="center.latitude"
      :longitude="center.longitude"
      :scale="scale"
      :markers="markers"
      :polygons="polygons"
      :polyline="polylines"
      :enable-satellite="true"
      show-location
      @tap="onMapTap"
    />

    <view class="top-panel">
      <view class="top-title">{{ mode === 'center' ? '选择农场中心点' : '绘制地块边界' }}</view>
      <view v-if="mode === 'center'" class="top-hint">点击地图选择农场的位置中心</view>
      <template v-else>
        <view class="top-hint">
          {{ points.length < 3 ? `点击地图添加边界点（至少3个），当前${points.length}点` : `已圈定约 ${areaMu.toFixed(2)} 亩` }}
        </view>
        <view class="boundary-actions">
          <view class="small-button" @tap="undoPoint">撤销</view>
          <view class="small-button" @tap="clearPoints">清除</view>
          <view class="small-button locate" @tap="locateMe">定位</view>
        </view>
      </template>
    </view>

    <view v-if="mode === 'center' && selected" class="selection-card">
      <view class="selection-title">已选择农场中心</view>
      <view class="selection-coord">{{ selected.latitude.toFixed(6) }}, {{ selected.longitude.toFixed(6) }}</view>
      <view class="selection-hint">地图上的标记点将作为农场中心坐标保存</view>
    </view>
    <view v-else-if="mode === 'boundary' && points.length" class="selection-card">
      <view class="selection-title">地块边界 {{ points.length }} 个顶点</view>
      <view class="selection-coord">{{ points.length >= 3 ? `${areaMu.toFixed(2)} 亩 · ${(areaMu * 2000 / 3).toFixed(0)} 平方米` : '继续点击地图添加顶点' }}</view>
      <view class="selection-hint">按顺时针或逆时针依次点击地块边缘，最后自动闭合</view>
    </view>

    <view class="bottom-actions">
      <view class="secondary-button" @tap="cancel">取消</view>
      <view :class="['confirm-button', !canConfirm && 'disabled']" @tap="confirm">
        {{ mode === 'center' ? '确认中心点' : '确认边界' }}
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';

interface Point {
  latitude: number;
  longitude: number;
}

const mode = ref<'center' | 'boundary'>('center');
const center = ref<Point>({ latitude: 18.25, longitude: 109.51 });
const selected = ref<Point | null>(null);
const points = ref<Point[]>([]);
const scale = ref(16);
const MU_SQUARE_METERS = 2000 / 3;
const EARTH_RADIUS_M = 6371008.8;

onLoad((options: any) => {
  mode.value = options?.mode === 'boundary' ? 'boundary' : 'center';
  const lat = Number(options?.latitude);
  const lng = Number(options?.longitude);
  if (Number.isFinite(lat) && Number.isFinite(lng) && options?.latitude !== '' && options?.longitude !== '') {
    center.value = { latitude: lat, longitude: lng };
    if (mode.value === 'center') selected.value = { ...center.value };
  } else {
    locateMe();
  }
  if (mode.value === 'boundary') {
    const draft = uni.getStorageSync('farm_map_draft');
    uni.removeStorageSync('farm_map_draft');
    if (Array.isArray(draft?.boundary)) points.value = draft.boundary.map((p: any) => ({
      latitude: Number(p.latitude),
      longitude: Number(p.longitude),
    }));
    if (draft?.center?.latitude != null && draft?.center?.longitude != null) {
      center.value = { latitude: Number(draft.center.latitude), longitude: Number(draft.center.longitude) };
    }
    if (points.value.length) center.value = polygonCenter(points.value);
  }
});

const areaMu = computed(() => polygonAreaMu(points.value));
const canConfirm = computed(() => mode.value === 'center'
  ? !!selected.value
  : points.value.length >= 3 && areaMu.value > 0);

const markers = computed(() => {
  if (mode.value === 'center') {
    return selected.value ? [{
      id: 1,
      latitude: selected.value.latitude,
      longitude: selected.value.longitude,
      width: 34,
      height: 34,
      callout: { content: '农场中心', display: 'ALWAYS', padding: 8, borderRadius: 8, fontSize: 13, color: '#183d2c', bgColor: '#ffffff' },
    }] : [];
  }
  return points.value.map((p, index) => ({
    id: index + 1,
    latitude: p.latitude,
    longitude: p.longitude,
    width: 24,
    height: 24,
    callout: { content: String(index + 1), display: 'ALWAYS', padding: 4, borderRadius: 12, fontSize: 11, color: '#ffffff', bgColor: '#128653' },
  }));
});

const polygons = computed(() => points.value.length >= 3 ? [{
  points: points.value,
  strokeWidth: 3,
  strokeColor: '#147a45',
  fillColor: '#14865355',
  zIndex: 2,
}] : []);
const polylines = computed(() => points.value.length >= 2 ? [{
  points: points.value,
  color: '#147a45',
  width: 4,
  dottedLine: false,
  arrowLine: false,
}] : []);

function onMapTap(event: any) {
  const latitude = Number(event.detail?.latitude);
  const longitude = Number(event.detail?.longitude);
  if (!Number.isFinite(latitude) || !Number.isFinite(longitude)) return;
  const point = { latitude, longitude };
  if (mode.value === 'center') {
    selected.value = point;
    center.value = point;
    scale.value = Math.max(scale.value, 16);
    return;
  }
  points.value = [...points.value, point];
  center.value = point;
}

function undoPoint() {
  points.value = points.value.slice(0, -1);
  if (points.value.length) center.value = polygonCenter(points.value);
}
function clearPoints() {
  points.value = [];
}

async function locateMe() {
  try {
    const location: any = await uni.getLocation({ type: 'gcj02', isHighAccuracy: true });
    const point = { latitude: Number(location.latitude), longitude: Number(location.longitude) };
    center.value = point;
    if (mode.value === 'center') selected.value = point;
    scale.value = 16;
  } catch (error) {
    console.error('[FarmMapEditor] location failed', error);
    uni.showToast({ title: '定位失败，请直接点击地图选点', icon: 'none' });
  }
}

function confirm() {
  if (!canConfirm.value) {
    uni.showToast({ title: mode.value === 'center' ? '请先点击地图选点' : '请至少绘制3个边界点', icon: 'none' });
    return;
  }
  if (mode.value === 'center' && selected.value) {
    uni.setStorageSync('farm_map_result', { mode: 'center', ...selected.value });
  } else {
    uni.setStorageSync('farm_map_result', {
      mode: 'boundary',
      boundary: points.value,
      area_mu: areaMu.value,
      center: polygonCenter(points.value),
    });
  }
  uni.navigateBack({ fail: () => {} });
}

function cancel() {
  uni.navigateBack({ fail: () => {} });
}

function polygonCenter(coords: Point[]): Point {
  if (!coords.length) return center.value;
  return {
    latitude: coords.reduce((sum, p) => sum + p.latitude, 0) / coords.length,
    longitude: coords.reduce((sum, p) => sum + p.longitude, 0) / coords.length,
  };
}

function polygonAreaMu(coords: Point[]): number {
  if (coords.length < 3) return 0;
  let twiceArea = 0;
  for (let i = 0; i < coords.length; i += 1) {
    const current = coords[i];
    const next = coords[(i + 1) % coords.length];
    const lat1 = current.latitude * Math.PI / 180;
    const lat2 = next.latitude * Math.PI / 180;
    const dLng = (next.longitude - current.longitude) * Math.PI / 180;
    twiceArea += dLng * (2 + Math.sin(lat1) + Math.sin(lat2));
  }
  const squareMeters = Math.abs(twiceArea * EARTH_RADIUS_M * EARTH_RADIUS_M / 2);
  return Math.round(squareMeters / MU_SQUARE_METERS * 100) / 100;
}
</script>

<style lang="scss">
.map-editor-page { position: relative; width: 100%; height: 100vh; overflow: hidden; background: #eaf0ea; }
.full-map { position: absolute; inset: 0; width: 100%; height: 100%; }
.top-panel {
  position: absolute; top: calc(20rpx + env(safe-area-inset-top)); left: 24rpx; right: 24rpx;
  padding: 22rpx 24rpx; border: 1rpx solid rgba(255,255,255,.8); border-radius: 18rpx;
  background: rgba(255,255,255,.96); box-shadow: 0 6rpx 24rpx rgba(24,61,44,.14);
}
.top-title { color: $nfx-text; font-size: 30rpx; font-weight: 750; }
.top-hint { margin-top: 8rpx; color: $nfx-text-2; font-size: 22rpx; }
.boundary-actions { display: flex; gap: 12rpx; margin-top: 16rpx; }
.small-button { min-width: 92rpx; padding: 12rpx 18rpx; border-radius: 10rpx; background: #f1f5f2; color: $nfx-text; text-align: center; font-size: 22rpx; }
.small-button.locate { margin-left: auto; background: #eaf6ef; color: $nfx-primary; }
.selection-card { position: absolute; right: 24rpx; bottom: calc(132rpx + env(safe-area-inset-bottom)); left: 24rpx; padding: 18rpx 22rpx; border-radius: 16rpx; background: rgba(255,255,255,.96); box-shadow: 0 4rpx 18rpx rgba(0,0,0,.12); }
.selection-title { color: $nfx-text; font-size: 25rpx; font-weight: 700; }
.selection-coord { margin-top: 6rpx; color: $nfx-primary; font-size: 25rpx; font-weight: 650; }
.selection-hint { margin-top: 4rpx; color: $nfx-text-3; font-size: 20rpx; }
.bottom-actions { position: absolute; right: 24rpx; bottom: calc(24rpx + env(safe-area-inset-bottom)); left: 24rpx; display: flex; gap: 16rpx; }
.secondary-button, .confirm-button { height: 88rpx; border-radius: 12rpx; text-align: center; line-height: 88rpx; font-size: 28rpx; font-weight: 700; box-shadow: 0 4rpx 16rpx rgba(0,0,0,.12); }
.secondary-button { width: 180rpx; background: #fff; color: $nfx-text-2; }
.confirm-button { flex: 1; background: #128653; color: #fff; }
.confirm-button.disabled { opacity: .55; }
</style>
