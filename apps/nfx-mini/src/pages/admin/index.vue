<template>
  <view class="admin-page">
    <view class="hero">
      <view class="hero-top">
        <view class="home-icon" @tap="goHome">⌂</view>
        <view class="hero-title">管理员后台</view>
        <view class="hero-right" />
      </view>
      <view class="brand">叫个飞手 ›</view>

      <view class="todo-block">
        <view class="todo-label">今日待办</view>
        <view class="todo-num">{{ todayTodo }}</view>
      </view>

      <view class="stats-row">
        <view class="stat-col">
          <view class="stat-label">飞手入驻</view>
          <view class="stat-num">{{ pilotTotal }}</view>
        </view>
        <view class="stat-col">
          <view class="stat-label">农场入驻</view>
          <view class="stat-num">{{ customerTotal }}</view>
        </view>
        <view class="stat-col">
          <view class="stat-label">合作组织</view>
          <view class="stat-num">{{ orgTotal }}</view>
        </view>
      </view>
    </view>

    <view class="todo-section" @tap="onTodoTap">
      <view class="todo-left">
        <text class="todo-bell">🔔</text>
        <text class="todo-text">待办事项</text>
      </view>
      <view class="todo-right">
        <text class="todo-count">{{ todayTodo }}</text>
        <text class="todo-arrow">›</text>
      </view>
    </view>

    <view v-if="todoItems.length" class="todo-detail">
      <view v-for="(t, i) in todoItems" :key="i" class="todo-item">
        <text class="todo-dot" />
        <text class="todo-item-label">{{ t.label }}</text>
        <text class="todo-item-count">{{ t.count }}</text>
      </view>
    </view>

    <view class="grid">
      <view v-for="item in menuItems" :key="item.key" class="grid-item" @tap="onMenuTap(item)">
        <view class="grid-icon">{{ item.icon }}</view>
        <view class="grid-title">{{ item.title }}</view>
      </view>
    </view>

    <view class="footer">叫个飞手 · 管理端</view>

    <AdminTabBar current="home" />
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { onPullDownRefresh, onShow } from '@dcloudio/uni-app';
import AdminTabBar from '@/components/AdminTabBar.vue';
import { useAuthStore } from '@/stores/auth';
import { request } from '@/utils/request';

const auth = useAuthStore();

const todayTodo = ref(0);
const pilotTotal = ref(0);
const customerTotal = ref(0);
const orgTotal = ref(0);
const todoItems = ref<{ type: string; label: string; count: number }[]>([]);

const menuItems = [
  { key: 'pilots', title: '飞手管理', icon: '🗂' },
  { key: 'customers', title: '农场管理', icon: '🏠' },
  { key: 'orgs', title: '合作组织', icon: '🏢' },
  { key: 'orders', title: '订单管理', icon: '📋' },
  { key: 'dispatch', title: '派单中心', icon: '🚁' },
  { key: 'done', title: '已完成订单', icon: '✅' },
  { key: 'finance', title: '财务管理', icon: '💳' },
  { key: 'banner', title: '公告管理', icon: '📢' },
  { key: 'complaint', title: '投诉处理', icon: '💬' },
  { key: 'stats', title: '数据统计', icon: '📊' },
  { key: 'users', title: '用户管理', icon: '👥' },
  { key: 'settings', title: '系统设置', icon: '⚙️' },
];

onMounted(() => { load(); });
onShow(() => { load(); });
onPullDownRefresh(async () => { try { await load(); } finally { uni.stopPullDownRefresh(); } });

async function load() {
  try {
    await auth.checkManager();
    if (!auth.isManager) {
      uni.showToast({ title: '无管理员权限', icon: 'none' });
      setTimeout(() => { uni.reLaunch({ url: '/pages/select-role/index' }); }, 800);
      return;
    }
    const res = await request<any>({
      url: '/platform-operations/mini/dashboard',
      method: 'GET',
      auth: true,
      silent: true,
    });
    if (res.code === 0 && res.data) {
      todayTodo.value = Number(res.data.today_todo || 0);
      pilotTotal.value = Number(res.data.pilot_total || 0);
      customerTotal.value = Number(res.data.customer_total || 0);
      orgTotal.value = Number(res.data.organization_total || 0);
      todoItems.value = Array.isArray(res.data.todo_items) ? res.data.todo_items : [];
    }
  } catch {
    /* ignore */
  }
}

function goHome() {
  uni.reLaunch({ url: '/pages/select-role/index' });
}

function onTodoTap() {
  uni.navigateTo({ url: '/pages/admin/todos/index' });
}

function onMenuTap(item: any) {
  const routes: Record<string, string> = {
    pilots: '/pages/admin/pilots/index',
  };
  if (routes[item.key]) {
    uni.navigateTo({ url: routes[item.key] });
    return;
  }
  uni.showToast({ title: `${item.title} 功能开发中`, icon: 'none' });
}
</script>

<style lang="scss">
.admin-page {
  min-height: 100vh;
  background: $nfx-bg;
  padding-bottom: 200rpx;
}

.hero {
  padding: calc(96rpx + env(safe-area-inset-top)) 32rpx 48rpx;
  background: linear-gradient(120deg, #096744 0%, #14a66b 100%);
  color: #fff;
}
.hero-top {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.home-icon {
  width: 64rpx; height: 64rpx;
  display: flex; align-items: center; justify-content: center;
  font-size: 40rpx; color: #fff;
  border-radius: 18rpx;
  background: rgba(255,255,255,0.18);
}
.hero-title {
  font-size: 36rpx;
  font-weight: 700;
}
.hero-right { width: 64rpx; }

.brand {
  margin-top: 20rpx;
  text-align: center;
  font-size: 52rpx;
  font-weight: 800;
  letter-spacing: 2rpx;
}

.todo-block {
  margin-top: 36rpx;
  text-align: center;
}
.todo-label { font-size: 28rpx; opacity: 0.9; }
.todo-num {
  margin-top: 10rpx;
  font-size: 110rpx;
  font-weight: 800;
  line-height: 1;
}

.stats-row {
  margin-top: 36rpx;
  display: flex;
  background: rgba(255,255,255,0.12);
  border-radius: 24rpx;
  padding: 28rpx 0;
}
.stat-col {
  flex: 1;
  text-align: center;
  border-right: 1rpx solid rgba(255,255,255,0.2);
  &:last-child { border-right: 0; }
}
.stat-label { font-size: 26rpx; opacity: 0.9; }
.stat-num { margin-top: 10rpx; font-size: 48rpx; font-weight: 800; }

.todo-section {
  margin: -28rpx 28rpx 0;
  background: #fff;
  border: 1rpx solid $nfx-border;
  border-radius: 24rpx;
  padding: 32rpx 28rpx;
  display: flex;
  align-items: center;
  justify-content: space-between;
  box-shadow: $nfx-shadow;
  position: relative;
  z-index: 2;
}
.todo-left { display: flex; align-items: center; }
.todo-bell { font-size: 38rpx; margin-right: 16rpx; }
.todo-text { font-size: 32rpx; font-weight: 700; color: #111827; }
.todo-right { display: flex; align-items: center; }
.todo-count {
  min-width: 40rpx; height: 40rpx; line-height: 40rpx;
  padding: 0 12rpx; border-radius: 999rpx;
  background: #148653; color: #fff;
  font-size: 24rpx; font-weight: 700; text-align: center;
  margin-right: 12rpx;
}
.todo-arrow { font-size: 36rpx; color: #9ca3af; }

.todo-detail {
  margin: 16rpx 28rpx 0;
  background: #fff;
  border: 1rpx solid $nfx-border;
  border-radius: 20rpx;
  padding: 8rpx 0;
  box-shadow: $nfx-shadow;
}
.todo-item {
  display: flex; align-items: center;
  padding: 20rpx 28rpx;
  border-bottom: 1rpx solid $nfx-border;
  &:last-child { border-bottom: 0; }
}
.todo-dot {
  width: 12rpx; height: 12rpx; border-radius: 50%;
  background: #148653; margin-right: 16rpx;
}
.todo-item-label { flex: 1; font-size: 28rpx; color: #374151; }
.todo-item-count {
  font-size: 28rpx; font-weight: 700; color: #148653;
}

.grid {
  margin: 24rpx 28rpx 0;
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 16rpx;
}
.grid-item {
  background: #fff;
  border: 1rpx solid $nfx-border;
  border-radius: 22rpx;
  padding: 40rpx 16rpx 32rpx;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  box-shadow: $nfx-shadow;
}
.grid-item:active { transform: scale(0.97); }
.grid-icon {
  font-size: 56rpx;
  line-height: 1;
  color: #148653;
}
.grid-title {
  margin-top: 20rpx;
  font-size: 26rpx;
  color: #1f2937;
  font-weight: 600;
  text-align: center;
}

.footer {
  padding: 40rpx 0 20rpx;
  text-align: center;
  font-size: 22rpx;
  color: #9ca3af;
}
</style>
