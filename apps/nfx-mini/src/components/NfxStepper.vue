<template>
  <view class="stepper">
    <view v-for="(s, i) in steps" :key="i" class="step">
      <view class="step-line" v-if="i > 0" :class="{ done: current > i + 1 }" />
      <view :class="['step-circle', { done: current > i + 1, active: current === i + 1 }]">
        <text v-if="current > i + 1" class="check">✓</text>
        <text v-else class="num">{{ i + 1 }}</text>
      </view>
      <text :class="['step-label', { done: current > i + 1, active: current === i + 1 }]">{{ s }}</text>
    </view>
  </view>
</template>

<script setup lang="ts">
defineProps<{ current: number }>();
const steps = ['准备', '作业', '验收', '完成'];
</script>

<style lang="scss" scoped>
.stepper {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  padding: 8rpx 0 4rpx;
}
.step {
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
  flex: 1;
}
.step-line {
  position: absolute;
  top: 26rpx;
  right: 50%;
  width: 100%;
  height: 4rpx;
  background: #e5e7eb;
  z-index: 0;
}
.step-line.done { background: #14a66b; }
.step-circle {
  width: 52rpx;
  height: 52rpx;
  border-radius: 50%;
  display: flex;
  align-items: center;
  justify-content: center;
  background: #fff;
  border: 3rpx solid #d1d5db;
  z-index: 1;
  font-size: 26rpx;
  font-weight: 700;
  color: #9ca3af;
}
.step-circle.done {
  background: #14a66b;
  border-color: #14a66b;
  color: #fff;
}
.step-circle.active {
  background: #14a66b;
  border-color: #14a66b;
  color: #fff;
  box-shadow: 0 0 0 8rpx rgba(16,185,129,0.18);
}
.step-label {
  margin-top: 12rpx;
  font-size: 24rpx;
  color: #9ca3af;
  font-weight: 500;
}
.step-label.done { color: #14a66b; }
.step-label.active { color: #14a66b; font-weight: 700; }
</style>
