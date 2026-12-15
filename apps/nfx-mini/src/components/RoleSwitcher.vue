<template>
  <view v-if="modelValue" class="role-switch-mask" @tap="close" @touchmove.stop.prevent>
    <view class="role-switch-sheet" @tap.stop>
      <view class="role-switch-heading"><text>切换身份</text><button @tap="close">关闭</button></view>
      <view v-for="item in choices" :key="item.role" class="role-switch-option" @tap="pick(item.role)">
        <view class="role-switch-icon">{{ item.icon }}</view>
        <view class="role-switch-copy"><view>{{ item.title }}</view><text>{{ item.description }}</text></view>
        <text class="role-switch-current">{{ auth.role === item.role ? '当前' : '进入' }}</text>
      </view>
      <view v-if="busy" class="role-switch-note">正在确认身份...</view>
    </view>
  </view>
</template>
<script setup lang="ts">
import { computed, ref, watch } from 'vue';
import { useAuthStore, type UserRole } from '@/stores/auth';
const props = defineProps<{ modelValue: boolean }>();
const emit = defineEmits<{ (e: 'update:modelValue', value: boolean): void }>();
const auth = useAuthStore();
const busy = ref(false);
const choices = computed(() => {
  const list: { role: UserRole; title: string; description: string; icon: string }[] = [
    { role: 'pilot', title: '飞手', description: '接单、作业、报告', icon: '飞' },
  ];
  if (auth.isCaptain) list.push({ role: 'organization', title: '服务组织', description: '团队总览、成员管理、订单分派', icon: '组' });
  list.push({ role: 'customer', title: '农场 / 需求方', description: '发需求、看进度、验收', icon: '农' });
  if (auth.isManager) list.push({ role: 'manager', title: '平台管理员', description: '审核、运营、平台管理', icon: '管' });
  return list;
});
watch(() => props.modelValue, async open => {
  if (!open) return;
  busy.value = true;
  try { await Promise.all([auth.checkCaptain(), auth.checkManager()]); }
  finally { busy.value = false; }
});
function close() { if (!busy.value) emit('update:modelValue', false); }
async function pick(role: UserRole) {
  if (busy.value) return;
  if (auth.role === role) return close();
  busy.value = true;
  try {
    await auth.switchRole(role);
    emit('update:modelValue', false);
  } finally { busy.value = false; }
}
</script>
<style scoped>
.role-switch-mask { position:fixed; inset:0; z-index:999; background:rgba(13,39,29,.4); display:flex; align-items:flex-end; }
.role-switch-sheet { width:100%; padding:32rpx 28rpx calc(32rpx + env(safe-area-inset-bottom)); background:#fff; border-radius:32rpx 32rpx 0 0; }
.role-switch-heading { display:flex; align-items:center; justify-content:space-between; font-weight:600; margin-bottom:24rpx; }
.role-switch-heading button { margin:0; font-size:24rpx; color:#628076; background:#f0f5f3; line-height:64rpx; }
.role-switch-heading button::after { border:0; }
.role-switch-option { display:flex; align-items:center; gap:20rpx; padding:24rpx; border:1rpx solid #e4eeea; border-radius:20rpx; margin-top:16rpx; }
.role-switch-option:active { background:#f3f8f5; }
.role-switch-icon { width:64rpx; height:64rpx; line-height:64rpx; text-align:center; border-radius:50%; background:#dcefe5; color:#17754c; }
.role-switch-copy { flex:1; min-width:0; font-weight:600; }
.role-switch-copy text { font-size:24rpx; color:#80968c; font-weight:400; }
.role-switch-current { color:#148451; font-size:22rpx; }
.role-switch-note { margin-top:20rpx; color:#80968c; font-size:24rpx; text-align:center; }
</style>
