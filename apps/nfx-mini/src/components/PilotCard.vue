<template>
  <view class="pilot-card" @tap="$emit('tap')">
    <view class="avatar-stack">
      <image v-if="avatar" class="ava" :src="avatar" mode="aspectFill" />
      <view v-else class="ava default-ava">{{ (name || '飞').slice(0,1) }}</view>
      <view class="type-chip">{{ typeLabel }}</view>
    </view>
    <view class="info">
      <view class="line1">
        <text class="name">{{ name }}</text>
        <view v-if="certified" class="cert-chip">已认证</view>
        <view v-if="is_vip" class="vip-chip">VIP</view>
      </view>
      <view class="line2">{{ subtitle || defaultSubtitle }}</view>
      <view v-if="tags && tags.length" class="tags">
        <view v-for="(t, i) in tags.slice(0,3)" :key="i" class="tag">{{ t }}</view>
      </view>
    </view>
    <view class="right-col">
      <view class="rate" v-if="rating">{{ rating }}<text class="rate-unit">分</text></view>
      <view class="dist" v-else-if="distanceLabel">{{ distanceLabel }}</view>
      <view class="cta">接单</view>
    </view>
  </view>
</template>
<script setup lang="ts">
import { computed } from 'vue';
const props = defineProps<{
  name?: string; avatar?: string; type?: 'platformPilot' | 'socialPilot';
  certified?: number; is_vip?: number; rating?: string;
  subtitle?: string; experience_years?: number; age?: number; tags?: string[];
  distance?: number; distanceLabel?: string;
}>();
defineEmits<{ (e: 'tap'): void }>();
const typeLabel = computed(() => props.type === 'platformPilot' ? '平台飞手' : '社会飞手');
const defaultSubtitle = computed(() => {
  const parts: string[] = [];
  if (props.age) parts.push(`${props.age}岁`);
  if (props.experience_years) parts.push(`从业${props.experience_years}年`);
  return parts.join(' · ') || '专业可靠';
});
</script>
<style lang="scss">
.pilot-card {
  display: flex; gap: 24rpx; padding: 24rpx; background: #fff;
  border-radius: $nfx-radius; box-shadow: $nfx-shadow; margin-bottom: 20rpx; align-items: center;
}
.avatar-stack { position: relative; width: 120rpx; height: 120rpx; flex-shrink: 0; }
.ava { width: 120rpx; height: 120rpx; border-radius: 24rpx; background: #e5e7eb; font-size: 48rpx; color: #fff; font-weight: 700; display: flex; align-items: center; justify-content: center; }
.default-ava { background: linear-gradient(135deg, #3b82f6, #14a66b); color: #fff; }
.type-chip {
  position: absolute; left: -8rpx; top: -8rpx; padding: 2rpx 10rpx; border-radius: 8rpx;
  background: #148653; color: #fff; font-size: 18rpx;
}
.info { flex: 1; min-width: 0; }
.line1 { display: flex; align-items: center; gap: 10rpx; flex-wrap: wrap; }
.name { font-size: 30rpx; font-weight: 700; color: $nfx-text; }
.cert-chip { padding: 2rpx 10rpx; background: #dcfce7; color: #166534; border-radius: 6rpx; font-size: 18rpx; }
.vip-chip { padding: 2rpx 10rpx; background: #fef3c7; color: #92400e; border-radius: 6rpx; font-size: 18rpx; font-weight: 700; }
.line2 { margin-top: 8rpx; color: $nfx-text-2; font-size: 24rpx; }
.tags { margin-top: 10rpx; display: flex; flex-wrap: wrap; gap: 8rpx; }
.tag { padding: 2rpx 12rpx; background: #f3f4f6; color: $nfx-text-2; border-radius: 6rpx; font-size: 20rpx; }
.right-col { width: 140rpx; flex-shrink: 0; display: flex; flex-direction: column; align-items: flex-end; }
.rate { font-size: 36rpx; font-weight: 800; color: $nfx-primary; .rate-unit { font-size: 20rpx; font-weight: 500; color: $nfx-text-2; margin-left: 2rpx; } }
.dist { font-size: 22rpx; color: $nfx-text-2; }
.cta { margin-top: 14rpx; padding: 8rpx 22rpx; background: linear-gradient(135deg,#3b82f6,#14a66b); color: #fff; border-radius: 999rpx; font-size: 22rpx; font-weight: 600; }
</style>
