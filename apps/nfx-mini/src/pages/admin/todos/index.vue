<template>
  <view class="todos-page">
    <view class="nav-bar" :style="{ paddingTop: statusBarHeight + 'px' }">
      <view class="nav-inner">
        <view class="nav-back" @tap="goBack">
          <text class="back-icon">‹</text>
        </view>
        <view class="nav-title">待办事项</view>
        <view class="nav-right" />
      </view>
    </view>

    <view class="summary-card">
      <view class="summary-label">今日待办</view>
      <view class="summary-num">{{ totalTodo }}</view>
    </view>

    <view v-if="todoItems.length" class="list">
      <view
        v-for="(t, i) in todoItems"
        :key="t.type || i"
        class="todo-card"
        @tap="onTapItem(t)"
      >
        <view class="todo-icon">{{ iconOf(t.type) }}</view>
        <view class="todo-info">
          <view class="todo-label">{{ t.label }}</view>
          <view class="todo-sub">{{ subText(t.type) }}</view>
        </view>
        <view class="todo-right">
          <view class="todo-count">{{ t.count }}</view>
          <text class="todo-arrow">›</text>
        </view>
      </view>
    </view>

    <view v-else class="empty">
      <view class="empty-icon">🎉</view>
      <view class="empty-text">暂无待办事项</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { useAuthStore } from '@/stores/auth';
import { request } from '@/utils/request';

const auth = useAuthStore();

const statusBarHeight = ref(44);
try {
  const sys = uni.getSystemInfoSync();
  statusBarHeight.value = Number(sys.statusBarHeight || 44);
} catch {}

const totalTodo = ref(0);
const todoItems = ref<{ type: string; label: string; count: number }[]>([]);

const typeMeta: Record<string, { icon: string; sub: string; route?: string }> = {
  cert: { icon: '📋', sub: '点击查看待审核飞手列表', route: '/pages/admin/pilots/index?tab=pending' },
  quote: { icon: '💰', sub: '有订单等待报价或抢单' },
  working: { icon: '🚁', sub: '作业正在进行中' },
  acceptance: { icon: '✅', sub: '有作业等待验收' },
};

function iconOf(type: string) { return typeMeta[type]?.icon || '🔔'; }
function subText(type: string) { return typeMeta[type]?.sub || ''; }

onMounted(() => { load(); });

async function load() {
  await auth.checkManager();
  if (!auth.isManager) {
    uni.showToast({ title: '无管理员权限', icon: 'none' });
    setTimeout(() => { uni.navigateBack(); }, 800);
    return;
  }
  try {
    const res = await request<any>({
      url: '/platform-operations/mini/dashboard',
      method: 'GET',
      auth: true,
      silent: true,
    });
    if (res.code === 0 && res.data) {
      totalTodo.value = Number(res.data.today_todo || 0);
      todoItems.value = Array.isArray(res.data.todo_items) ? res.data.todo_items : [];
    }
  } catch { /* ignore */ }
}

function onTapItem(t: any) {
  const route = typeMeta[t.type]?.route;
  if (route) {
    uni.navigateTo({ url: route });
  } else {
    uni.showToast({ title: `${t.label} 功能开发中`, icon: 'none' });
  }
}

function goBack() {
  uni.navigateBack({ fail: () => { uni.reLaunch({ url: '/pages/admin/index' }); } });
}
</script>

<style lang="scss">
.todos-page {
  min-height: 100vh;
  background: $nfx-bg;
}

.nav-bar {
  background: #148653;
  color: #fff;
}
.nav-inner {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 88rpx;
  padding: 0 8rpx;
}
.nav-back {
  width: 72rpx; height: 88rpx;
  display: flex; align-items: center; justify-content: center;
}
.back-icon {
  font-size: 56rpx; line-height: 1;
  font-weight: 300;
}
.nav-title {
  font-size: 34rpx;
  font-weight: 700;
  flex: 1;
  text-align: center;
}
.nav-right { width: 72rpx; }

.summary-card {
  margin: 24rpx 28rpx;
  background: linear-gradient(135deg, #14a66b, #096744);
  border-radius: 24rpx;
  padding: 48rpx 0;
  text-align: center;
  color: #fff;
}
.summary-label { font-size: 28rpx; opacity: 0.9; }
.summary-num { margin-top: 12rpx; font-size: 96rpx; font-weight: 800; line-height: 1; }

.list { padding: 0 28rpx 40rpx; }
.todo-card {
  display: flex;
  align-items: center;
  background: #fff;
  border-radius: 20rpx;
  padding: 32rpx 28rpx;
  margin-bottom: 16rpx;
  box-shadow: 0 8rpx 20rpx rgba(15,23,42,0.05);
}
.todo-card:active { transform: scale(0.98); }
.todo-icon {
  width: 80rpx; height: 80rpx;
  border-radius: 20rpx;
  background: #ecfdf5;
  display: flex; align-items: center; justify-content: center;
  font-size: 40rpx;
  margin-right: 24rpx;
}
.todo-info { flex: 1; }
.todo-label { font-size: 30rpx; font-weight: 700; color: #111827; }
.todo-sub { margin-top: 6rpx; font-size: 24rpx; color: #9ca3af; }
.todo-right { display: flex; align-items: center; }
.todo-count {
  min-width: 44rpx; height: 44rpx; line-height: 44rpx;
  padding: 0 14rpx; border-radius: 999rpx;
  background: #148653; color: #fff;
  font-size: 26rpx; font-weight: 700; text-align: center;
  margin-right: 12rpx;
}
.todo-arrow { font-size: 40rpx; color: #d1d5db; }

.empty {
  padding: 160rpx 0;
  text-align: center;
}
.empty-icon { font-size: 96rpx; }
.empty-text { margin-top: 20rpx; font-size: 28rpx; color: #9ca3af; }
</style>
