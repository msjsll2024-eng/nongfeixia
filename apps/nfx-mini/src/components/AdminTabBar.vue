<template>
  <view class="admin-tabbar">
    <view class="tabbar-inner">
      <view
        v-for="t in tabs"
        :key="t.key"
        :class="['tabbar-item', { active: current === t.key }]"
        @tap="onTap(t)"
      >
        <view class="t-icon">{{ t.icon }}</view>
        <view class="t-label">{{ t.label }}</view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { useAuthStore } from '@/stores/auth';

defineProps<{ current: string }>();

const auth = useAuthStore();

const tabs = [
  { key: 'home', icon: '🏠', label: '首页', path: '/pages/admin/index' },
  { key: 'profile', icon: '👤', label: '个人中心', path: '/pages/profile/index' },
];

function onTap(t: any) {
  if (t.key === 'profile') {
    auth.saveRole(auth.role || 'manager');
  }
  uni.reLaunch({ url: t.path, fail: () => { uni.redirectTo({ url: t.path }); } });
}
</script>

<style lang="scss">
.admin-tabbar {
  position: fixed;
  left: 0; right: 0; bottom: 0;
  background: #ffffff;
  border-top: 1rpx solid #eef1f5;
  padding-bottom: env(safe-area-inset-bottom);
  z-index: 98;
}
.tabbar-inner { display: flex; height: 110rpx; }
.tabbar-item {
  flex: 1;
  display: flex; flex-direction: column; align-items: center; justify-content: center;
  color: #6b7280;
  &.active { color: #148653; }
}
.t-icon { font-size: 44rpx; line-height: 1; margin-top: 4rpx; }
.t-label { margin-top: 6rpx; font-size: 22rpx; }
</style>
