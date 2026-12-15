<template>
  <view class="guide-page">
    <swiper
      class="guide-swiper"
      :current="current"
      :indicator-dots="false"
      :autoplay="false"
      :duration="300"
      :circular="false"
      @change="onSwiperChange"
    >
      <swiper-item v-for="(item, idx) in slides" :key="idx">
        <image class="guide-img" :src="item.src" mode="aspectFit" />
      </swiper-item>
    </swiper>

    <view class="dots">
      <view
        v-for="(_, idx) in slides"
        :key="idx"
        :class="['dot', { active: idx === current }]"
      />
    </view>

    <view class="next-btn" @tap="onNext">
      <text class="next-text">{{ current === slides.length - 1 ? '开始使用' : '下一页' }}</text>
      <view v-if="current !== slides.length - 1" class="arrow">›</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { ref } from 'vue';
import { useAuthStore } from '@/stores/auth';

const auth = useAuthStore();

const slides = [
  { src: '/static/guide/guide-1.jpg' },
  { src: '/static/guide/guide-2.jpg' },
  { src: '/static/guide/guide-3.jpg' },
];

const current = ref(0);

function onSwiperChange(e: any) {
  current.value = e.detail?.current ?? 0;
}

async function finishGuide() {
  if (!auth.isLoggedIn) {
    await auth.ensureCustomer().catch(() => {});
  }
  await auth.markGuideSeen().catch(() => {});
  const role: any = auth.role || 'customer';
  auth.reLaunchHome(role);
}

function onNext() {
  if (current.value === slides.length - 1) {
    finishGuide();
  } else if (current.value < slides.length - 1) {
    current.value += 1;
  }
}
</script>

<style lang="scss">
$green: #148653;

.guide-page {
  position: relative;
  width: 100vw;
  height: 100vh;
  background: #fff;
  overflow: hidden;
}
.guide-swiper {
  width: 100%;
  height: 100%;
}
.guide-img {
  width: 100%;
  height: 100%;
}
.dots {
  position: absolute;
  left: 0;
  right: 0;
  bottom: 140rpx;
  display: flex;
  justify-content: center;
  gap: 16rpx;
  z-index: 10;
}
.dot {
  width: 16rpx;
  height: 16rpx;
  border-radius: 50%;
  background: rgba(255, 255, 255, 0.5);
  transition: all 0.2s;
}
.dot.active {
  width: 40rpx;
  border-radius: 8rpx;
  background: $green;
}
.next-btn {
  position: absolute;
  right: 48rpx;
  bottom: calc(70rpx + env(safe-area-inset-bottom));
  display: flex;
  align-items: center;
  gap: 8rpx;
  padding: 20rpx 40rpx;
  background: $green;
  color: #fff;
  border-radius: 999rpx;
  box-shadow: 0 8rpx 24rpx rgba(20, 134, 83, 0.35);
  z-index: 10;
}
.next-text {
  font-size: 28rpx;
  font-weight: 600;
}
.arrow {
  font-size: 32rpx;
  line-height: 1;
  margin-left: 4rpx;
}
</style>
