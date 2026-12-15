<template>
  <view class="page-root farms-page">
    <view class="search-bar">
      <view class="search-inner">
        <text class="search-icon">⌕</text>
        <input v-model="keyword" class="search-input" placeholder="搜索农场名称或地址" confirm-type="search" @confirm="load" />
      </view>
    </view>

    <view class="overview">
      <view>
        <view class="page-title">我的农场</view>
        <view class="page-subtitle">先建立农场，再在农场内管理地块</view>
      </view>
      <view class="overview-count">{{ farms.length }} 个农场</view>
    </view>

    <view v-if="loading" class="state-card">加载中…</view>
    <view v-else-if="!farms.length" class="empty-card">
      <view class="empty-visual">⌂</view>
      <view class="empty-title">还没有农场</view>
      <view class="empty-desc">创建农场并在地图上标记中心位置，然后就可以添加地块。</view>
    </view>

    <view v-else class="farm-list">
      <view v-for="farm in farms" :key="farm.id" class="farm-card">
        <view class="farm-card-head">
          <view class="farm-symbol">农</view>
          <view class="farm-heading">
            <view class="farm-name">{{ farm.name }}</view>
            <view class="farm-location">{{ locationText(farm) }}</view>
          </view>
          <view class="edit-action" @tap="editFarm(farm.id)">编辑</view>
        </view>

        <view class="farm-metrics">
          <view class="metric">
            <text class="metric-value">{{ formatArea(farm.acreage) }}</text>
            <text class="metric-label">农场登记面积（亩）</text>
          </view>
          <view class="metric-divider" />
          <view class="metric">
            <text class="metric-value">{{ farm.land_count }}</text>
            <text class="metric-label">地块数</text>
          </view>
          <view class="metric-divider" />
          <view class="metric">
            <text class="metric-value">{{ formatArea(farm.land_acreage) }}</text>
            <text class="metric-label">已绘制面积（亩）</text>
          </view>
        </view>

        <view class="farm-footer">
          <view class="coordinate" :class="{ missing: !farm.latitude || !farm.longitude }">
            {{ farm.latitude && farm.longitude ? '地图中心点已设置' : '尚未设置地图中心点' }}
          </view>
          <view class="land-action" @tap="openLands(farm.id)">管理地块 <text>›</text></view>
        </view>
      </view>
    </view>

    <view class="bottom-gap" />
    <view class="fixed-action">
      <view class="primary-button" @tap="editFarm()">＋ 新增农场</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { onPullDownRefresh, onShow } from '@dcloudio/uni-app';
import { request } from '@/utils/request';

interface FarmItem {
  id: number;
  name: string;
  acreage: number;
  province?: string;
  city?: string;
  district?: string;
  town?: string;
  village?: string;
  address?: string;
  location_name?: string;
  latitude?: number | null;
  longitude?: number | null;
  land_count: number;
  land_acreage: number;
}

const farms = ref<FarmItem[]>([]);
const keyword = ref('');
const loading = ref(false);

async function load() {
  loading.value = true;
  try {
    const res = await request<{ list: FarmItem[] }>({
      url: '/farms',
      method: 'GET',
      data: keyword.value.trim() ? { keyword: keyword.value.trim() } : {},
      silent: true,
      loading: false,
    });
    if (res.code === 0) farms.value = res.data?.list || [];
  } catch (error) {
    console.error('[FarmsPage] load failed', error);
  } finally {
    loading.value = false;
  }
}

onShow(load);
onPullDownRefresh(async () => {
  await load();
  uni.stopPullDownRefresh();
});

function locationText(farm: FarmItem) {
  const area = [farm.province, farm.city, farm.district, farm.town, farm.village].filter(Boolean).join('');
  return area || farm.address || farm.location_name || '请编辑农场并设置地图位置';
}
function formatArea(value: number) {
  return Number(value || 0).toLocaleString('zh-CN', { maximumFractionDigits: 2 });
}
function editFarm(id?: number) {
  uni.navigateTo({ url: id ? `/pages/farm/farms/edit?id=${id}` : '/pages/farm/farms/edit' });
}
function openLands(id: number) {
  uni.navigateTo({ url: `/pages/farm/lands/index?farmId=${id}` });
}
</script>

<style lang="scss">
.farms-page { min-height: 100vh; padding-bottom: 190rpx; background: $nfx-bg; }
.search-bar { padding: 24rpx 32rpx 8rpx; }
.search-inner {
  height: 80rpx; display: flex; align-items: center; gap: 16rpx;
  padding: 0 26rpx; border-radius: 18rpx; background: #fff; box-shadow: $nfx-shadow;
}
.search-icon { color: $nfx-text-3; font-size: 44rpx; line-height: 1; }
.search-input { flex: 1; font-size: 28rpx; color: $nfx-text; }
.overview { display: flex; align-items: center; justify-content: space-between; padding: 28rpx 32rpx 20rpx; }
.page-title { color: $nfx-text; font-size: 38rpx; font-weight: 800; }
.page-subtitle { margin-top: 8rpx; color: $nfx-text-2; font-size: 23rpx; }
.overview-count { padding: 10rpx 18rpx; border-radius: 999rpx; background: #eaf6ef; color: $nfx-primary; font-size: 23rpx; }
.state-card, .empty-card { margin: 16rpx 32rpx; padding: 56rpx 36rpx; border-radius: 24rpx; background: #fff; text-align: center; box-shadow: $nfx-shadow; }
.state-card { color: $nfx-text-3; }
.empty-visual { width: 120rpx; height: 120rpx; margin: 0 auto 22rpx; border-radius: 34rpx; background: #eaf6ef; color: $nfx-primary; font-size: 82rpx; line-height: 112rpx; }
.empty-title { font-size: 32rpx; font-weight: 700; color: $nfx-text; }
.empty-desc { margin-top: 14rpx; color: $nfx-text-2; font-size: 25rpx; line-height: 1.6; }
.farm-list { padding: 0 32rpx; }
.farm-card { margin-bottom: 22rpx; padding: 26rpx; border-radius: 24rpx; background: #fff; box-shadow: $nfx-shadow; }
.farm-card-head { display: flex; align-items: center; gap: 18rpx; }
.farm-symbol { width: 78rpx; height: 78rpx; flex: 0 0 78rpx; border-radius: 22rpx; background: #eaf6ef; color: $nfx-primary; text-align: center; line-height: 78rpx; font-size: 36rpx; font-weight: 800; }
.farm-heading { flex: 1; min-width: 0; }
.farm-name { overflow: hidden; color: $nfx-text; font-size: 31rpx; font-weight: 750; text-overflow: ellipsis; white-space: nowrap; }
.farm-location { overflow: hidden; margin-top: 8rpx; color: $nfx-text-2; font-size: 23rpx; text-overflow: ellipsis; white-space: nowrap; }
.edit-action { padding: 12rpx 18rpx; border-radius: 12rpx; background: #f1f5f2; color: $nfx-text-2; font-size: 23rpx; }
.farm-metrics { display: flex; align-items: center; margin-top: 24rpx; padding: 22rpx 4rpx; border-top: 1rpx solid #f1f5f2; border-bottom: 1rpx solid #f1f5f2; }
.metric { flex: 1; min-width: 0; display: flex; flex-direction: column; align-items: center; gap: 8rpx; }
.metric-value { color: $nfx-text; font-size: 30rpx; font-weight: 750; }
.metric-label { color: $nfx-text-3; font-size: 19rpx; text-align: center; }
.metric-divider { width: 1rpx; height: 48rpx; background: #e9efeb; }
.farm-footer { display: flex; align-items: center; justify-content: space-between; padding-top: 20rpx; }
.coordinate { color: $nfx-text-3; font-size: 22rpx; }
.coordinate::before { content: '●'; margin-right: 8rpx; color: $nfx-primary; font-size: 17rpx; }
.coordinate.missing::before { color: #f59e0b; }
.land-action { padding: 12rpx 0 12rpx 16rpx; color: $nfx-primary; font-size: 25rpx; font-weight: 650; }
.land-action text { margin-left: 8rpx; font-size: 34rpx; vertical-align: -2rpx; }
.bottom-gap { height: 32rpx; }
.fixed-action { position: fixed; right: 0; bottom: 0; left: 0; padding: 20rpx 32rpx calc(28rpx + env(safe-area-inset-bottom)); background: linear-gradient(180deg, rgba(245,247,250,0), $nfx-bg 38%); }
.primary-button { height: 92rpx; border-radius: 46rpx; background: #128653; color: #fff; text-align: center; line-height: 92rpx; font-size: 29rpx; font-weight: 700; }
.primary-button:active { opacity: .88; transform: scale(.99); }
</style>
