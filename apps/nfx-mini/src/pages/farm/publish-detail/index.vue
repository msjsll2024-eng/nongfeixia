<template>
  <view class="page-root publish-detail-page">
    <view v-if="!id" class="wrap"><NfxEmpty icon="📝" text="请先选择订单" /></view>
    <template v-else>
      <view v-if="loading" class="loading-wrap">加载中…</view>
      <template v-else-if="order">
        <view class="hero">
          <view class="t">{{ order.location_name }}</view>
          <view class="s">订单ID：{{ order.id }}</view>
        </view>
        <view class="card">
          <view class="row"><text class="k">作物</text><text class="v">{{ order.crop }}</text></view>
          <view class="row"><text class="k">服务</text><text class="v">{{ order.service_type }}</text></view>
          <view class="row"><text class="k">面积</text><text class="v">{{ order.acreage }} 亩</text></view>
          <view class="row">
            <text class="k">预算</text>
            <text class="v">{{ order.price ? '¥ ' + order.price + ' /亩' : '由飞手报价' }}</text>
          </view>
          <view class="row"><text class="k">状态</text><text class="v">{{ order.status }}</text></view>
          <view v-if="order.note" class="note">📝 {{ order.note }}</view>
        </view>
        <view class="actions">
          <view class="btn btn-ghost" @tap="onEdit">编辑</view>
          <view class="btn btn-main" @tap="goDetail">查看完整详情</view>
        </view>
      </template>
      <view v-else class="wrap"><NfxEmpty icon="🔍" text="订单不存在" /></view>
    </template>
    <NfxTabBar current="home" />
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import NfxEmpty from '@/components/NfxEmpty.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import type { OrderItem } from '@/types';

const auth = useAuthStore();
const store = useOrdersStore();
const id = ref('');
const order = ref<OrderItem | null>(null);
const loading = ref(false);

onLoad((opts: any) => { id.value = opts?.id || ''; });
onMounted(load);
async function load() {
  if (!id.value) return;
  loading.value = true;
  try {
    await auth.ensureLogin(true).catch(() => {});
    order.value = await store.loadDetail(id.value, true);
  } finally { loading.value = false; }
}
function onEdit() { uni.navigateBack({ fail: () => uni.reLaunch({ url: '/pages/farm/home/index' }) }); }
function goDetail() { uni.navigateTo({ url: `/pages/farm/order-detail/index?id=${id.value}`, fail: () => {} }); }
</script>
<style lang="scss">
.publish-detail-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 220rpx; }
.wrap { padding: 200rpx 0; }
.hero { padding: calc(80rpx + env(safe-area-inset-top)) 32rpx 30rpx; background: linear-gradient(180deg,#fff7ed,$nfx-bg); }
.hero .t { font-size: 40rpx; font-weight: 800; color: $nfx-text; }
.hero .s { margin-top: 8rpx; color: $nfx-text-2; font-size: 22rpx; }
.card { margin: 24rpx 32rpx; padding: 28rpx; background: #fff; border-radius: 28rpx; box-shadow: $nfx-shadow; }
.row { display: flex; align-items: center; padding: 18rpx 0; border-bottom: 1rpx solid #f3f4f6;
  &:last-of-type { border-bottom: 0; }
  .k { color: $nfx-text-3; font-size: 26rpx; width: 160rpx; }
  .v { flex: 1; color: $nfx-text; font-size: 28rpx; }
}
.note { margin-top: 16rpx; padding: 18rpx 22rpx; background: #fff7ed; border-radius: 16rpx; color: #92400e; font-size: 24rpx; line-height: 1.6; }
.actions { margin: 30rpx 32rpx 0; display: flex; gap: 20rpx; }
.btn { height: 92rpx; line-height: 92rpx; text-align: center; border-radius: 46rpx; font-size: 28rpx; font-weight: 700; }
.btn-ghost { flex: 1; background: #fff; color: $nfx-secondary; border: 1rpx solid #dbeafe; }
.btn-main { flex: 2; background: linear-gradient(135deg,#14a66b,#148653); color: #fff; }
.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }
</style>
