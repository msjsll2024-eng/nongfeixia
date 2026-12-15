<template>
  <view class="fs-map-page">
    <map
      class="fs-map"
      :latitude="center.lat"
      :longitude="center.lng"
      :markers="markers"
      :scale="12"
      :enable-satellite="true"
      show-location
      @markertap="onMarkerTap"
    />

    <view class="fs-back" :style="{ top: statusBarTop }" @tap="goBack">‹ 返回</view>

    <view class="fs-legend">
      <view class="lg-item"><text class="lg-dot my" />我的位置</view>
      <view class="lg-item"><text class="lg-dot pilot" />附近飞手（含距离）</view>
    </view>

    <view v-if="!loading && !markers.length" class="fs-empty">附近暂无飞手</view>
  </view>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import { getPilotLocation } from '@/utils/location';
import { buildNearbyMarkers, pilotByMarkerId, fetchNearbyPilots } from '@/utils/nearby';

const statusBarTop = (() => {
  try {
    return `${(uni.getSystemInfoSync().statusBarHeight || 20) + 8}px`;
  } catch {
    return '28px';
  }
})();

const loading = ref(true);
const myLoc = ref<{ latitude: number; longitude: number } | null>(null);
const pilots = ref<any[]>([]);

const markers = computed(() => buildNearbyMarkers(pilots.value, myLoc.value));
const center = computed(() => {
  if (myLoc.value) return { lat: myLoc.value.latitude, lng: myLoc.value.longitude };
  const first = markers.value[0];
  if (first) return { lat: first.latitude, lng: first.longitude };
  return { lat: 18.25, lng: 109.51 };
});

async function init(query: any) {
  const lat = Number(query?.lat);
  const lng = Number(query?.lng);
  if (Number.isFinite(lat) && Number.isFinite(lng) && lat && lng) {
    myLoc.value = { latitude: lat, longitude: lng };
  } else {
    const loc = await getPilotLocation().catch(() => null);
    if (loc) myLoc.value = { latitude: loc.latitude, longitude: loc.longitude };
  }
  loading.value = true;
  try {
    pilots.value = await fetchNearbyPilots(myLoc.value);
  } finally {
    loading.value = false;
  }
}

function onMarkerTap(e: any) {
  const p = pilotByMarkerId(pilots.value, Number(e.detail?.markerId));
  if (p && p.id) uni.navigateTo({ url: `/pages/farm/pilot-detail/index?id=${p.id}`, fail: () => {} });
}
function goBack() { uni.navigateBack({ fail: () => uni.reLaunch({ url: '/pages/farm/home/index' }) }); }

onLoad(init);
</script>

<style lang="scss">
.fs-map-page { position: relative; width: 100%; height: 100vh; }
.fs-map { width: 100%; height: 100vh; }

.fs-back {
  position: absolute; left: 24rpx;
  display: flex; align-items: center;
  padding: 12rpx 28rpx; border-radius: 999rpx;
  background: rgba(0, 0, 0, 0.55); color: #fff; font-size: 26rpx;
}

.fs-legend {
  position: absolute; left: 24rpx; bottom: calc(48rpx + env(safe-area-inset-bottom));
  display: flex; flex-direction: column; gap: 12rpx;
  padding: 20rpx 24rpx; border-radius: 16rpx;
  background: rgba(255, 255, 255, 0.92); box-shadow: $nfx-shadow;
}
.lg-item { display: flex; align-items: center; gap: 12rpx; font-size: 24rpx; color: $nfx-text; }
.lg-dot { width: 16rpx; height: 16rpx; border-radius: 50%; }
.lg-dot.my { background: #0f4d2e; }
.lg-dot.pilot { background: #148653; }

.fs-empty {
  position: absolute; left: 50%; top: 40%; transform: translateX(-50%);
  padding: 16rpx 32rpx; border-radius: 999rpx;
  background: rgba(0, 0, 0, 0.55); color: #fff; font-size: 26rpx;
}
</style>
