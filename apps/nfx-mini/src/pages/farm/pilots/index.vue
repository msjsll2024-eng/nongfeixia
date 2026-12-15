<template>
  <view class="page-root pilots-page">
    <view class="page-head">
      <text class="page-title">全部飞手</text>
    </view>

    <view class="tabs">
      <view
        v-for="t in tabs" :key="t.key"
        :class="['tab', { active: active === t.key }]"
        @tap="onTab(t.key)"
      >
        {{ t.label }}
      </view>
    </view>

    <scroll-view
      scroll-y class="pilots-list"
      :show-scrollbar="false"
      :refresher-enabled="true"
      :refresher-triggered="refreshing"
      @refresherrefresh="onRefresh"
    >
      <view class="pilots-scroll-inner">
        <view v-if="loading && !list.length" class="loading-wrap">加载中…</view>
        <view v-else-if="visible.length" class="list">
          <view
            v-for="p in visible" :key="p.id"
            class="pilot-card"
            @tap="goDetail(p.id)"
          >
            <view class="pc-head">
              <view class="ava">
                <image v-if="p.avatar" class="img" :src="displayImage(p.avatar)" mode="aspectFill" />
                <view v-else class="img default">{{ (p.name || '飞').slice(0, 1) }}</view>
              </view>
              <view class="info">
                <view class="name-row">
                  <text class="name">{{ p.name }}</text>
                  <view :class="['type-badge', typeClass(p)]">{{ typeLabel(p) }}</view>
                </view>
                <view class="meta">
                  <text class="rating">★ {{ p.rating || '4.8' }}</text>
                  <text class="sep">·</text>
                  <text class="exp">从业{{ p.experience_years || 0 }}年</text>
                  <text class="sep">·</text>
                  <text class="cert">{{ p.certified ? '已认证' : '未认证' }}</text>
                </view>
              </view>
            </view>
            <view v-if="p.address || p.city" class="loc">
              📍 {{ p.address || [p.province, p.city, p.district, p.town].filter(Boolean).join('') || '暂无位置' }}
            </view>
            <view v-if="p.tags && p.tags.length" class="tags">
              <text v-for="(t, i) in p.tags.slice(0, 4)" :key="i" class="tag">{{ t }}</text>
            </view>
            <view class="foot">
              <text class="org">{{ p.pilot_organization_name || p.organization || '个人飞手' }}</text>
            </view>
          </view>
        </view>
        <view v-else class="empty-wrap">
          <view class="empty-text">该分类暂无飞手</view>
        </view>
      </view>
    </scroll-view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onShow, onPullDownRefresh } from '@dcloudio/uni-app';
import { request } from '@/utils/request';
import { fullUrl } from '@/utils/request';

const tabs = [
  { key: 'all', label: '全部' },
  { key: 'platform', label: '平台飞手' },
  { key: 'organization', label: '组织飞手' },
  { key: 'personal', label: '个人飞手' },
];
const active = ref('all');
const loading = ref(false);
const refreshing = ref(false);
const list = ref<any[]>([]);

const visible = computed(() => {
  if (active.value === 'all') return list.value;
  return list.value.filter((p) => {
    if (active.value === 'platform') return p.type === 'platformPilot';
    if (active.value === 'organization') return p.pilot_organization_id || p.pilot_organization_name;
    if (active.value === 'personal') return p.type !== 'platformPilot' && !p.pilot_organization_id;
    return true;
  });
});

function typeLabel(p: any) {
  if (p.pilot_organization_id || p.pilot_organization_name) return '组织飞手';
  if (p.type === 'platformPilot') return '平台飞手';
  return '个人飞手';
}
function typeClass(p: any) {
  if (p.pilot_organization_id || p.pilot_organization_name) return 'is-org';
  if (p.type === 'platformPilot') return 'is-platform';
  return 'is-personal';
}
function displayImage(url: string) {
  if (!url) return '';
  if (/^(https?:\/\/|wxfile:\/\/|data:)/.test(url)) return url;
  return fullUrl(url);
}

async function load() {
  loading.value = true;
  try {
    const res = await request<any>({
      url: '/pilots',
      method: 'GET',
      data: { pageSize: 100, status: 1 },
      silent: true,
      loading: false,
    });
    if (res?.code === 0 && Array.isArray(res.data?.list)) {
      list.value = res.data.list.map((p: any) => ({
        ...p,
        tags: Array.isArray(p.tags) ? p.tags : (typeof p.tags === 'string' ? JSON.parse(p.tags || '[]') : []),
      }));
    }
  } finally {
    loading.value = false;
  }
}
async function onRefresh() {
  refreshing.value = true;
  try { await load(); } finally { refreshing.value = false; }
}
function onTab(k: string) { active.value = k; }

onMounted(load);
onShow(() => setTimeout(load, 300));
onPullDownRefresh?.(() => { onRefresh().finally(() => uni.stopPullDownRefresh()); });

function goDetail(id: number) { uni.navigateTo({ url: `/pages/farm/pilot-detail/index?id=${id}`, fail: () => {} }); }
</script>

<style lang="scss">
.pilots-page { background: $nfx-bg; min-height: 100vh; }
.page-head {
  background: #fff; padding: 24rpx 32rpx 16rpx;
}
.page-title { font-size: 36rpx; font-weight: 700; color: $nfx-text; }

.tabs {
  display: flex; background: #fff; padding: 0 32rpx;
  border-bottom: 1rpx solid #f1f5f2;
}
.tab {
  flex: 1; padding: 20rpx 0; text-align: center;
  color: $nfx-text-2; font-size: 26rpx; position: relative; font-weight: 500;
}
.tab.active { color: $nfx-primary; font-weight: 700; }
.tab.active::after {
  content: ''; position: absolute; bottom: 0; left: 50%; transform: translateX(-50%);
  width: 48rpx; height: 6rpx; border-radius: 4rpx; background: $nfx-primary;
}

.pilots-list { height: calc(100vh - 180rpx); box-sizing: border-box; }
.pilots-scroll-inner { padding: 24rpx 32rpx 40rpx; }
.list { display: flex; flex-direction: column; gap: 20rpx; }
.pilot-card {
  background: #fff; border-radius: 24rpx; padding: 28rpx;
  box-shadow: $nfx-shadow;
}
.pc-head { display: flex; gap: 20rpx; align-items: center; }
.ava {
  width: 96rpx; height: 96rpx; border-radius: 50%; overflow: hidden;
  background: #eaf6ef; flex-shrink: 0;
}
.ava .img {
  width: 100%; height: 100%; display: flex; align-items: center; justify-content: center;
  color: #148653; font-size: 36rpx; font-weight: 700;
}
.info { flex: 1; min-width: 0; }
.name-row { display: flex; align-items: center; gap: 12rpx; }
.name { font-size: 30rpx; font-weight: 700; color: $nfx-text; }
.type-badge {
  padding: 4rpx 16rpx; border-radius: 999rpx; font-size: 20rpx; font-weight: 600;
}
.type-badge.is-platform { background: #e8f1fe; color: #3b82f6; }
.type-badge.is-org { background: #f2ebfe; color: #8b5cf6; }
.type-badge.is-personal { background: #fff3e8; color: #f59e0b; }
.meta { margin-top: 8rpx; font-size: 22rpx; color: $nfx-text-3; display: flex; align-items: center; gap: 8rpx; }
.rating { color: #f59e0b; font-weight: 600; }
.sep { color: #c9d6cf; }

.loc { margin-top: 16rpx; font-size: 24rpx; color: $nfx-text-2; }
.tags { margin-top: 12rpx; display: flex; flex-wrap: wrap; gap: 10rpx; }
.tag {
  padding: 4rpx 16rpx; background: #f1f5f2; color: $nfx-text-2;
  border-radius: 8rpx; font-size: 20rpx;
}
.foot {
  margin-top: 16rpx; padding-top: 16rpx; border-top: 1rpx solid #f1f5f2;
  display: flex; align-items: center; justify-content: space-between;
}
.org { font-size: 22rpx; color: $nfx-text-3; }
.cta { font-size: 24rpx; color: $nfx-primary; font-weight: 600; }

.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }
.empty-wrap { padding: 120rpx 0; text-align: center; }
.empty-text { font-size: 28rpx; color: $nfx-text-2; }
</style>
