<template>
  <view class="page-root lands-page">
    <view class="search-bar">
      <view class="search-inner">
        <text class="search-ico">⌕</text>
        <input class="search-input" v-model="keyword" placeholder="搜索地块名称" confirm-type="search" @confirm="load" />
      </view>
    </view>

    <view class="summary">
      <view>
        <text class="sum-title">{{ farmName || '农场地块' }}</text>
        <view class="sum-caption">农场内地块</view>
      </view>
      <text class="sum-meta">共{{ list.length }}块 · 总面积{{ totalAcreage }}亩</text>
    </view>

    <view v-if="loading" class="loading-tip">加载中…</view>
    <view v-else-if="!list.length" class="empty">
      <text class="empty-emoji">田</text>
      <text class="empty-text">暂无地块，点击下方按钮新增</text>
    </view>

    <view v-else class="land-list">
      <view
        v-for="item in list"
        :key="item.id"
        class="land-card"
        @tap="goEdit(item.id)"
      >
        <view class="land-thumb">
          <image v-if="item.images && item.images.length" :src="fullUrl(item.images[0])" mode="aspectFill" class="thumb-img" />
          <view v-else class="thumb-placeholder"><text>田</text></view>
        </view>
        <view class="land-info">
          <view class="land-name">{{ item.name }}</view>
          <view class="land-loc">{{ locationText(item) }}</view>
          <view class="land-tags">
            <view class="tag crop">{{ item.crop || '未指定作物' }}</view>
            <view class="tag area">{{ item.acreage }}亩</view>
          </view>
          <view v-if="item.last_service_type" class="land-last">
            最近作业：{{ formatDate(item.last_work_at) }} {{ item.last_service_type }}
          </view>
        </view>
        <view class="land-arrow">›</view>
      </view>
    </view>

    <view class="bottom-space" />
    <view class="fab-wrap" @tap="goEdit()">
      <view class="fab-btn">＋ 新增地块</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { onLoad, onPullDownRefresh, onShow } from '@dcloudio/uni-app';
import { request, fullUrl } from '@/utils/request';

interface LandItem {
  id: number;
  name: string;
  crop?: string;
  acreage: number;
  province?: string; city?: string; district?: string; town?: string; village?: string;
  address?: string; location_name?: string;
  images?: string[];
  last_service_type?: string;
  last_work_at?: number;
}

const list = ref<LandItem[]>([]);
const loading = ref(false);
const keyword = ref('');
const totalAcreage = ref(0);
const farmId = ref(0);
const farmName = ref('');

async function load() {
  if (!farmId.value) return;
  loading.value = true;
  try {
    const params: any = {};
    if (keyword.value.trim()) params.keyword = keyword.value.trim();
    params.farm_id = farmId.value;
    const res = await request<{ list: LandItem[]; total: number; total_acreage: number }>({
      url: '/farm-lands', method: 'GET', data: params, silent: true, loading: false,
    });
    if (res.code === 0 && res.data) {
      list.value = res.data.list || [];
      totalAcreage.value = Number(res.data.total_acreage || 0);
    }
    const farmRes = await request<any>({ url: `/farms/${farmId.value}`, method: 'GET', silent: true, loading: false });
    if (farmRes.code === 0) farmName.value = farmRes.data?.name || '';
  } finally {
    loading.value = false;
  }
}

onLoad((options: any) => {
  farmId.value = Number(options?.farmId || 0);
  if (!farmId.value) {
    uni.showToast({ title: '请先选择农场', icon: 'none' });
    setTimeout(() => uni.redirectTo({ url: '/pages/farm/farms/index' }), 500);
  }
});
onShow(load);
onPullDownRefresh(async () => { await load(); uni.stopPullDownRefresh(); });

function locationText(item: LandItem): string {
  const parts = [item.province, item.city, item.district, item.town, item.village].filter(Boolean);
  if (parts.length) return parts.join('');
  return item.address || item.location_name || '未设置位置';
}
function formatDate(ts?: number): string {
  if (!ts) return '';
  const d = new Date(ts);
  return `${d.getMonth() + 1}月${d.getDate()}日`;
}
function goEdit(id?: number) {
  const url = id
    ? `/pages/farm/lands/form?id=${id}&farmId=${farmId.value}`
    : `/pages/farm/lands/form?farmId=${farmId.value}`;
  uni.navigateTo({ url, fail: () => {} });
}
</script>

<style lang="scss">
.lands-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 200rpx; }
.search-bar { padding: 24rpx 32rpx 16rpx; }
.search-inner {
  display: flex; align-items: center; gap: 12rpx;
  height: 80rpx; background: #fff; border-radius: 40rpx; padding: 0 28rpx;
  box-shadow: $nfx-shadow;
}
.search-ico { font-size: 28rpx; opacity: .5; }
.search-input { flex: 1; font-size: 28rpx; color: $nfx-text; }

.summary {
  display: flex; align-items: baseline; justify-content: space-between;
  padding: 24rpx 32rpx 16rpx;
}
.sum-title { font-size: 34rpx; font-weight: 800; color: $nfx-text; }
.sum-caption { margin-top: 4rpx; color: $nfx-text-3; font-size: 21rpx; }
.sum-meta { font-size: 24rpx; color: $nfx-text-2; }

.loading-tip, .empty { padding: 120rpx 0; text-align: center; color: $nfx-text-3; font-size: 28rpx; }
.empty-emoji { display: block; font-size: 80rpx; margin-bottom: 20rpx; }
.empty-text { display: block; }

.land-list { padding: 0 32rpx; }
.land-card {
  display: flex; gap: 24rpx; align-items: center;
  background: #fff; border-radius: 24rpx; padding: 24rpx;
  margin-bottom: 20rpx; box-shadow: $nfx-shadow;
}
.land-thumb { width: 180rpx; height: 180rpx; border-radius: 18rpx; overflow: hidden; flex-shrink: 0; background: #eaf6ef; display: flex; align-items: center; justify-content: center; }
.thumb-img { width: 100%; height: 100%; }
.thumb-placeholder text { font-size: 64rpx; }
.land-info { flex: 1; min-width: 0; }
.land-name { font-size: 32rpx; font-weight: 700; color: $nfx-text; }
.land-loc { margin-top: 8rpx; font-size: 24rpx; color: $nfx-text-2; }
.land-tags { display: flex; gap: 14rpx; margin-top: 14rpx; }
.tag { padding: 6rpx 18rpx; border-radius: 10rpx; font-size: 22rpx; }
.tag.crop { background: #eaf6ef; color: #148653; }
.tag.area { background: #f3f4f6; color: $nfx-text-2; }
.land-last { margin-top: 16rpx; padding-top: 16rpx; border-top: 1rpx solid #f1f5f2; font-size: 24rpx; color: $nfx-text-2; }
.land-arrow { font-size: 40rpx; color: #c9d6cf; flex-shrink: 0; }

.bottom-space { height: 40rpx; }
.fab-wrap {
  position: fixed; left: 0; right: 0; bottom: 0;
  padding: 24rpx 32rpx calc(32rpx + env(safe-area-inset-bottom));
  background: linear-gradient(180deg, rgba(245,247,250,0), $nfx-bg 40%);
}
.fab-btn {
  height: 96rpx; line-height: 96rpx; text-align: center;
  background: linear-gradient(135deg, #14a66b, #148653); color: #fff;
  border-radius: 48rpx; font-size: 30rpx; font-weight: 700;
  box-shadow: 0 18rpx 40rpx rgba(25,181,107,0.3);
}
</style>
