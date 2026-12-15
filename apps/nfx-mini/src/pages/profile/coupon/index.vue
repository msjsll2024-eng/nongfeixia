<template>
  <view class="coupon-page">
    <view class="empty">
      <view class="empty-icon">🎟️</view>
      <view class="empty-text">暂无优惠券可用</view>
    </view>
  </view>
</template>

<script setup lang="ts">
</script>

<style lang="scss">
.coupon-page { min-height: 100vh; background: $nfx-bg; }
.empty {
  padding-top: 240rpx; display: flex; flex-direction: column; align-items: center;
}
.empty-icon { font-size: 96rpx; opacity: 0.6; }
.empty-text { margin-top: 24rpx; font-size: 28rpx; color: $nfx-text-3; }
</style>
