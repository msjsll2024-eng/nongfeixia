<template>
  <view class="pay-page">
    <view class="tip-bar">当前仅支持线下支付，更多支付方式敬请期待</view>

    <view class="card">
      <view class="pay-item">
        <view class="pay-icon">¥</view>
        <view class="pay-info">
          <text class="pay-name">线下支付</text>
          <text class="pay-desc">与飞手协商线下结算，平台保障交易安全</text>
        </view>
        <view class="check">✓</view>
      </view>
    </view>

    <view class="note">如需开通其他支付方式，请联系平台客服</view>
  </view>
</template>

<script setup lang="ts">
</script>

<style lang="scss">
.pay-page { min-height: 100vh; background: $nfx-bg; padding: 24rpx 32rpx; box-sizing: border-box; }
.tip-bar {
  background: #eaf6ef; color: #148653; font-size: 24rpx;
  padding: 20rpx 24rpx; border-radius: 16rpx; line-height: 1.5;
}
.card {
  margin-top: 24rpx; background: #fff; border-radius: 24rpx;
  overflow: hidden; box-shadow: $nfx-shadow;
}
.pay-item { display: flex; align-items: center; gap: 20rpx; padding: 32rpx 28rpx; }
.pay-icon {
  width: 64rpx; height: 64rpx; border-radius: 16rpx;
  background: #eaf6ef; color: #148653; font-size: 34rpx; font-weight: 800;
  display: flex; align-items: center; justify-content: center; flex-shrink: 0;
}
.pay-info { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 8rpx; }
.pay-name { font-size: 30rpx; font-weight: 700; color: $nfx-text; }
.pay-desc { font-size: 24rpx; color: $nfx-text-3; }
.check {
  width: 44rpx; height: 44rpx; border-radius: 50%;
  background: #148653; color: #fff; font-size: 26rpx;
  display: flex; align-items: center; justify-content: center; flex-shrink: 0;
}
.note { margin-top: 32rpx; text-align: center; font-size: 24rpx; color: $nfx-text-3; }
</style>
