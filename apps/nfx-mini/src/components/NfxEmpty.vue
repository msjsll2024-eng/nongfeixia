<template>
  <view class="nfx-empty">
    <view class="emoji">{{ icon }}</view>
    <view class="text">{{ text }}</view>
    <view v-if="desc" class="desc">{{ desc }}</view>
    <slot v-if="$slots.default" />
  </view>
</template>

<script setup lang="ts">
withDefaults(defineProps<{
  icon?: string; text?: string; desc?: string;
}>(), { icon: '📭', text: '暂无数据', desc: '' });
</script>

<style lang="scss">
.nfx-empty { padding: 120rpx 40rpx; text-align: center; }
.nfx-empty .emoji { font-size: 120rpx; }
.nfx-empty .text { margin-top: 20rpx; color: $nfx-text-2; font-size: 28rpx; }
.nfx-empty .desc { margin-top: 12rpx; color: $nfx-text-3; font-size: 24rpx; }
</style>
