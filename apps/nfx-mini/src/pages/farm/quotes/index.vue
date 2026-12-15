<template>
  <view class="page-root quotes-page">
    <view v-if="!orderId" class="wrap">
      <NfxEmpty icon="🔗" text="请从订单详情进入报价对比" />
    </view>
    <template v-else>
      <view class="hero">
        <view class="t">报价对比 · 竞价</view>
        <view class="s">{{ order?.location_name || '订单 ' + orderId.slice(0,8) }}</view>
      </view>

      <view v-if="loading && !quotes.length" class="loading-wrap">加载中…</view>
      <scroll-view
        v-else
        scroll-y class="list-wrap"
        :show-scrollbar="false"
        :refresher-enabled="true"
        :refresher-triggered="refreshing"
        @refresherrefresh="onRefresh"
      >
        <view v-if="quotes.length" class="list">
          <view v-for="q in sortedQuotes" :key="q.id" :class="['q-card', q.is_won && 'is-won']">
            <view class="head">
              <view class="name">{{ q.pilot_name || '飞手 ' + q.id }}</view>
              <view class="price">¥ {{ q.price }} <text class="u">/亩</text></view>
            </view>
            <view class="meta-row">
              <text v-if="q.score" class="chip">评分 {{ q.score }}</text>
              <text v-if="q.distance" class="chip">{{ q.distance }}</text>
              <text v-if="q.type_label" class="chip primary">{{ q.type_label }}</text>
              <text v-if="q.arrival_hint" class="chip">{{ q.arrival_hint }}</text>
              <view v-if="q.is_won" class="chip won">✓ 已中标</view>
            </view>
            <view v-if="(q.tags||[]).length" class="tags">
              <text v-for="tg in q.tags" :key="tg" class="tag">{{ tg }}</text>
            </view>
            <view class="foot">
              <view v-if="canWin(q)" class="win-btn" @tap="onWin(q)">确认此飞手中标</view>
              <view v-else-if="q.is_won" class="won-tip">已选择此飞手执行作业</view>
            </view>
          </view>
          <view class="list-bottom">— 共 {{ quotes.length }} 位飞手报价 —</view>
        </view>
        <NfxEmpty v-else icon="💰" text="暂无飞手报价" desc="等待飞手响应，或返回订单降低门槛" />
      </scroll-view>
    </template>
    <NfxTabBar :current="isPilot ? 'hall' : 'orders'" />
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onLoad, onPullDownRefresh } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import NfxEmpty from '@/components/NfxEmpty.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore, useQuotesStore } from '@/stores/orders';
import type { OrderItem, QuoteItem } from '@/types';

const auth = useAuthStore();
const store = useOrdersStore();
const qs = useQuotesStore();

const orderId = ref('');
const order = ref<OrderItem | null>(null);
const quotes = ref<QuoteItem[]>([]);
const loading = ref(false);
const refreshing = ref(false);
const isPilot = computed(() => auth.isPilot);

const sortedQuotes = computed(() =>
  [...quotes.value].sort((a, b) => (b.is_won || 0) - (a.is_won || 0) || a.price - b.price)
);

function canWin(q: QuoteItem) {
  if (!auth.isCustomer || !order.value) return false;
  if (order.value.status !== 'pending_quote') return false;
  if (q.is_won) return false;
  return true;
}

onLoad((opts: any) => { orderId.value = opts?.id || ''; });
onMounted(load);
onPullDownRefresh?.(() => { onRefresh().finally(() => uni.stopPullDownRefresh()); });

async function load() {
  if (!orderId.value) return;
  loading.value = true;
  try {
    await auth.ensureLogin(true).catch(() => {});
    order.value = await store.loadDetail(orderId.value, true);
    quotes.value = await qs.byOrder(orderId.value, true) || [];
  } finally { loading.value = false; }
}
async function onRefresh() {
  refreshing.value = true;
  try { await load(); } finally { refreshing.value = false; }
}
async function onWin(q: QuoteItem) {
  uni.showModal({
    title: '确认中标',
    content: `确认 ${q.pilot_name || '飞手'} 中标？`,
    success: async (m) => {
      if (!m.confirm) return;
      const ok = await qs.win(q.id, orderId.value);
      if (ok) {
        uni.showToast({ title: '已确认中标', icon: 'success' });
        setTimeout(load, 500);
      }
    },
  });
}
</script>

<style lang="scss">
.quotes-page { background: $nfx-bg; min-height: 100vh; }
.wrap { padding: 200rpx 0; }
.hero { padding: calc(80rpx + env(safe-area-inset-top)) 32rpx 40rpx; background: linear-gradient(180deg,#ecfeff,$nfx-bg); }
.hero .t { font-size: 40rpx; font-weight: 800; color: $nfx-text; }
.hero .s { margin-top: 8rpx; font-size: 24rpx; color: $nfx-text-2; }
.list-wrap { height: calc(100vh - 280rpx); padding: 16rpx 32rpx 180rpx; }
.list { display: flex; flex-direction: column; gap: 18rpx; }
.q-card {
  padding: 26rpx; background: #fff; border-radius: 24rpx;
  box-shadow: $nfx-shadow; position: relative;
  &.is-won { border: 2rpx solid $nfx-primary; background: linear-gradient(180deg,#f0fdf4,#ffffff); }
}
.q-card .head { display: flex; align-items: center; justify-content: space-between; }
.q-card .name { font-size: 30rpx; font-weight: 700; }
.q-card .price { font-size: 36rpx; font-weight: 800; color: $nfx-primary; .u { font-size: 22rpx; font-weight: 500; color: $nfx-text-2; } }
.meta-row { margin-top: 16rpx; display: flex; flex-wrap: wrap; gap: 10rpx; }
.chip {
  padding: 4rpx 14rpx; border-radius: 999rpx;
  background: #f3f4f6; color: $nfx-text-2; font-size: 22rpx;
  &.primary { background: #ecfeff; color: #0e7490; }
  &.won { background: #dcfce7; color: #166534; font-weight: 700; }
}
.tags { margin-top: 12rpx; display: flex; gap: 10rpx; flex-wrap: wrap; }
.tag { padding: 4rpx 14rpx; background: #eff6ff; color: #1d4ed8; border-radius: 8rpx; font-size: 22rpx; }
.foot { margin-top: 20rpx; }
.win-btn {
  height: 80rpx; line-height: 80rpx; text-align: center;
  background: linear-gradient(135deg,#14a66b,#148653); color: #fff;
  border-radius: 40rpx; font-weight: 700; font-size: 28rpx;
}
.won-tip { text-align: center; color: #166534; font-weight: 700; font-size: 26rpx; padding: 14rpx 0; }
.list-bottom { padding: 40rpx 0 10rpx; text-align: center; color: $nfx-text-3; font-size: 22rpx; }
.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }
</style>
