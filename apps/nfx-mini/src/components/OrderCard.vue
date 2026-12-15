<template>
  <view :class="['order-card', featured && 'is-featured']" @tap="$emit('tap')">
    <view class="head">
      <view class="loc">
        <text class="ico">📍</text>
        <text class="loc-text">{{ location_name }}</text>
      </view>
      <StatusPill v-if="status" :status="status" />
      <view v-else-if="featured" class="pulse-tag">🔥 最新需求</view>
    </view>
    <view class="meta">
      <view class="meta-item"><text class="k">作物</text><text class="v">{{ crop || '未填' }}</text></view>
      <view class="meta-item"><text class="k">类型</text><text class="v">{{ service_type || '未填' }}</text></view>
      <view v-if="acreage" class="meta-item"><text class="k">面积</text><text class="v">{{ acreage }}亩</text></view>
      <view v-if="price" class="meta-item"><text class="k">预算</text><text class="v price">¥{{ price }}/亩</text></view>
    </view>
    <view class="foot">
      <view v-if="quotes_count !== undefined" class="foot-left">
        <text class="count">{{ quotes_count }} 人报价</text>
      </view>
      <view v-else class="foot-left">{{ distanceLabel }}</view>
      <view class="foot-right">
        <slot name="right">
          <view class="cta">{{ status === 'pending_quote' ? '去报价' : '查看详情' }}</view>
        </slot>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed } from 'vue';
import StatusPill from './StatusPill.vue';
const props = defineProps<{
  id?: string;
  location_name: string;
  crop?: string;
  service_type?: string;
  acreage?: number;
  price?: number | string | null;
  note?: string;
  status?: string;
  quotes_count?: number;
  distance_label?: string;
  featured?: boolean;
}>();
defineEmits<{ (e: 'tap'): void }>();
const distanceLabel = computed(() => props.distance_label || `编号 ${props.id ? props.id.slice(0,8) : '--'}`);
</script>

<style lang="scss">
.order-card {
  background: #fff;
  border-radius: $nfx-radius-lg;
  padding: 28rpx 28rpx 24rpx;
  box-shadow: $nfx-shadow;
  margin-bottom: 24rpx;
  &.is-featured {
    border: 1rpx solid rgba(25,181,107,0.2);
    background: linear-gradient(180deg, #ffffff 0%, #f0fdf5 100%);
  }
}
.head { display: flex; align-items: center; justify-content: space-between; }
.loc { display: flex; align-items: center; color: $nfx-text; font-weight: 600; font-size: 30rpx; max-width: 66%;
  .ico { margin-right: 8rpx; }
  .loc-text { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
}
.pulse-tag {
  padding: 6rpx 18rpx; border-radius: 999rpx;
  background: #fee2e2; color: #b91c1c; font-size: 22rpx;
  animation: pulse 1.6s ease-in-out infinite;
}
@keyframes pulse { 0%,100% { opacity: 1; } 50% { opacity: 0.7; } }
.meta { margin-top: 20rpx; display: flex; flex-wrap: wrap; gap: 14rpx 28rpx; }
.meta-item { display: flex; align-items: baseline;
  .k { color: $nfx-text-3; font-size: 22rpx; margin-right: 8rpx; }
  .v { color: $nfx-text; font-size: 26rpx; }
  .v.price { color: $nfx-accent; font-weight: 700; }
}
.note {
  margin-top: 18rpx; padding: 16rpx 20rpx;
  background: #f3f4f6; border-radius: 16rpx;
  font-size: 24rpx; color: $nfx-text-2; line-height: 1.6;
}
.foot { margin-top: 22rpx; display: flex; align-items: center; justify-content: space-between; }
.foot-left .count { color: $nfx-text-2; font-size: 22rpx; }
.foot-right .cta {
  padding: 10rpx 26rpx; background: $nfx-primary; color: #fff; border-radius: 999rpx; font-size: 24rpx; font-weight: 600;
}
</style>
