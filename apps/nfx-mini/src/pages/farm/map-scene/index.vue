<template>
  <view class="page-root map-scene">
    <view class="map-hero">
      <view class="panel">
        <view class="t">作业地图</view>
        <view class="s">{{ order?.location_name || '地图场景页' }} · 接入高德地图 SDK</view>
      </view>
      <view class="close-btn" @tap="onClose">✕</view>
    </view>
    <view class="map-area">
      <text class="emoji">🌾🌾🌾</text>
      <view class="map-info">
        <view class="row"><text class="k">地图组件</text><text class="v">uni-app map / 高德 AMap</text></view>
        <view class="row"><text class="k">定位</text><text class="v">{{ order?.location_name || '待指定' }}</text></view>
        <view class="row"><text class="k">面积</text><text class="v">{{ order?.acreage || '--' }} 亩</text></view>
      </view>
    </view>
    <view class="bottom-sheet">
      <view class="tabs">
        <view v-for="t in TABS" :key="t.key" :class="['tab', active===t.key && 'active']" @tap="active=t.key">{{ t.label }}</view>
      </view>
      <view class="sheet-body">
        <view v-if="active === 'trace'" class="sheet-row">
          <text class="ico">🛰️</text>
          <view>
            <view class="title">飞行轨迹</view>
            <view class="sub">接入高德轨迹回放/航线编辑器</view>
          </view>
        </view>
        <view v-if="active === 'video'" class="sheet-row">
          <text class="ico">🎥</text>
          <view>
            <view class="title">视频直播</view>
            <view class="sub">无人机图传/监管直播流</view>
          </view>
        </view>
        <view v-if="active === 'photos'" class="sheet-row">
          <text class="ico">🌄</text>
          <view>
            <view class="title">作业前后对比</view>
            <view class="sub">报告附件自动归档</view>
          </view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import type { OrderItem } from '@/types';

const TABS = [
  { key: 'trace', label: '飞行轨迹' },
  { key: 'video', label: '视频直播' },
  { key: 'photos', label: '作业照片' },
];
const active = ref('trace');
const id = ref('');
const order = ref<OrderItem | null>(null);

const auth = useAuthStore();
const store = useOrdersStore();

onLoad((opts: any) => { id.value = opts?.id || ''; });
onMounted(async () => {
  if (!id.value) return;
  await auth.ensureLogin(true).catch(() => {});
  order.value = await store.loadDetail(id.value, true);
});
function onClose() { uni.navigateBack({ fail: () => uni.reLaunch({ url: '/pages/farm/monitor/index' }) }); }
</script>

<style lang="scss">
.map-scene { background: #0f172a; min-height: 100vh; color: #fff; position: relative; }
.map-hero {
  position: absolute; top: 0; left: 0; right: 0; z-index: 5;
  padding: calc(80rpx + env(safe-area-inset-top)) 32rpx 0;
  display: flex; justify-content: space-between; align-items: flex-start;
}
.map-hero .panel .t { font-size: 36rpx; font-weight: 800; }
.map-hero .panel .s { margin-top: 8rpx; font-size: 24rpx; opacity: 0.85; }
.close-btn {
  width: 64rpx; height: 64rpx; line-height: 64rpx; text-align: center;
  background: rgba(255,255,255,0.2); border-radius: 32rpx; font-size: 28rpx;
}
.map-area {
  min-height: 70vh; padding: calc(200rpx + env(safe-area-inset-top)) 32rpx 40rpx;
  background:
    radial-gradient(circle at 30% 20%, rgba(20,166,107,0.25) 0%, transparent 45%),
    radial-gradient(circle at 70% 60%, rgba(59,130,246,0.25) 0%, transparent 45%),
    linear-gradient(180deg,#0f172a 0%, #1e293b 100%);
  text-align: center;
}
.map-area .emoji { font-size: 140rpx; }
.map-info {
  margin: 30rpx auto 0; max-width: 680rpx;
  background: rgba(255,255,255,0.08); backdrop-filter: blur(10px);
  border: 1rpx solid rgba(255,255,255,0.12);
  border-radius: 24rpx; padding: 22rpx 24rpx;
}
.map-info .row { display: flex; padding: 12rpx 0; border-bottom: 1rpx solid rgba(255,255,255,0.08);
  &:last-child { border-bottom: 0; }
  .k { width: 180rpx; color: rgba(255,255,255,0.6); font-size: 24rpx; }
  .v { flex: 1; color: #fff; font-size: 26rpx; }
}
.bottom-sheet {
  position: fixed; left: 0; right: 0; bottom: 0; z-index: 10;
  background: #fff; color: $nfx-text;
  border-top-left-radius: 32rpx; border-top-right-radius: 32rpx;
  padding: 20rpx 32rpx calc(40rpx + env(safe-area-inset-bottom));
}
.tabs { display: flex; border-bottom: 1rpx solid #f3f4f6; }
.tab {
  flex: 1; padding: 22rpx 0; text-align: center;
  color: $nfx-text-2; font-size: 26rpx; position: relative;
  &.active { color: $nfx-primary; font-weight: 700; }
  &.active::after {
    content: ''; position: absolute; bottom: 0; left: 50%; transform: translateX(-50%);
    width: 56rpx; height: 6rpx; background: $nfx-primary; border-radius: 4rpx;
  }
}
.sheet-body { padding: 24rpx 0 6rpx; }
.sheet-row { display: flex; align-items: center; gap: 18rpx; }
.sheet-row .ico { font-size: 48rpx; }
.sheet-row .title { font-size: 28rpx; font-weight: 700; }
.sheet-row .sub { color: $nfx-text-2; font-size: 24rpx; margin-top: 4rpx; }
</style>
