<template>
  <view class="organization-tabs">
    <view v-for="tab in tabs" :key="tab.key" :class="['organization-tab', { active: current === tab.key }]" @tap="select(tab.key)">
      <view :class="['organization-tab-icon', tab.key]"><view /><view /><view /><view /></view>
      <text>{{ tab.label }}</text>
    </view>
  </view>
</template>
<script setup lang="ts">
const props = defineProps<{ current: string; embedded?: boolean }>();
const emit = defineEmits<{ (e: 'change', tab: string): void }>();
const tabs = [
  { key: 'overview', label: '总览' }, { key: 'members', label: '管理' },
  { key: 'orders', label: '订单' }, { key: 'mine', label: '我的' },
];
let lastTap = 0;
function select(tab: string) {
  if (Date.now() - lastTap < 400) return;
  lastTap = Date.now();
  if (props.embedded) emit('change', tab);
  else uni.reLaunch({ url: `/pages/organization/index?tab=${tab}` });
}
</script>
<style scoped>
.organization-tabs { position:fixed; bottom:0; left:0; right:0; z-index:98; display:flex; border-top:1rpx solid #e6eeea; padding:12rpx 16rpx calc(12rpx + env(safe-area-inset-bottom)); background:#fff; }
.organization-tab { flex:1; display:flex; flex-direction:column; align-items:center; justify-content:center; height:88rpx; color:#93a59b; gap:8rpx; font-size:22rpx; }
.organization-tab.active { color:#0b8754; font-weight:600; }
.organization-tab-icon { width:34rpx; height:34rpx; display:grid; grid-template-columns:1fr 1fr; gap:5rpx; }
.organization-tab-icon view { border:2rpx solid currentColor; border-radius:3rpx; }
.organization-tab-icon.orders { border:2rpx solid currentColor; padding:5rpx; grid-template-columns:1fr; border-radius:3rpx; gap:4rpx; }
.organization-tab-icon.orders view { border-width:1rpx; }
.organization-tab-icon.mine { display:block; border:2rpx solid currentColor; border-radius:50%; padding:6rpx; }
.organization-tab-icon.mine view { display:none; }
.organization-tab-icon.mine view:first-child { display:block; height:12rpx; width:12rpx; border-radius:50%; margin:auto; }
.organization-tab-icon.members view { border-radius:50%; }
</style>
