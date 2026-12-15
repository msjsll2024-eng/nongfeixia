<template>
  <view class="pilots-page">
    <view class="nav-bar" :style="{ paddingTop: statusBarHeight + 'px' }">
      <view class="nav-inner">
        <view class="nav-back" @tap="goBack">
          <text class="back-icon">‹</text>
        </view>
        <view class="nav-title">飞手管理</view>
        <view class="nav-right" @tap="onSearch">
          <text class="search-icon">🔍</text>
        </view>
      </view>
    </view>

    <view class="tabs">
      <view
        v-for="t in tabs"
        :key="t.key"
        :class="['tab-item', { active: currentTab === t.key }]"
        @tap="switchTab(t.key)"
      >
        <text class="tab-label">{{ t.label }}</text>
        <text class="tab-count">{{ counts[t.key] || 0 }}</text>
      </view>
    </view>

    <view v-if="searchVisible" class="search-bar">
      <input
        class="search-input"
        v-model="keyword"
        placeholder="搜索飞手姓名 / 手机号"
        confirm-type="search"
        @confirm="onSearchConfirm"
      />
      <view class="search-cancel" @tap="onSearchCancel">取消</view>
    </view>

    <scroll-view scroll-y class="list-scroll" :style="{ height: scrollHeight + 'px' }" @scrolltolower="onLoadMore">
      <view v-if="list.length" class="list">
        <view v-for="p in list" :key="p.id" class="pilot-card">
          <view class="pilot-header">
            <view class="pilot-avatar">{{ avatarText(p.name) }}</view>
            <view class="pilot-info">
              <view class="pilot-name-row">
                <text class="pilot-name">{{ p.name }}</text>
                <text :class="['badge', badgeClass(p)]">{{ badgeText(p) }}</text>
              </view>
              <view class="pilot-phone">
                <text v-if="p.phone" class="phone-link" @tap.stop="callPhone(p.phone)">{{ p.phone }}</text>
                <text v-else>-</text>
              </view>
            </view>
          </view>

          <view class="pilot-meta">
            <template v-if="isPending(p)">
              <view class="meta-item">
                <view class="meta-label">服务区域</view>
                <view class="meta-value">{{ p.certification_region || '-' }}</view>
              </view>
              <view class="meta-item">
                <view class="meta-label">资质证书</view>
                <view class="meta-value">{{ p.certification_submitted_at ? '已提交' : '未提交' }}</view>
              </view>
              <view class="meta-item">
                <view class="meta-label">注册时间</view>
                <view class="meta-value">{{ formatDate(p.created_at) }}</view>
              </view>
            </template>
            <template v-else>
              <view class="meta-item">
                <view class="meta-label">完成订单</view>
                <view class="meta-value">{{ p.completed_count }}</view>
              </view>
              <view class="meta-item">
                <view class="meta-label">服务评分</view>
                <view class="meta-value rating">{{ p.rating }}</view>
              </view>
              <view class="meta-item">
                <view class="meta-label">服务区域</view>
                <view class="meta-value">{{ p.certification_region || p.organization || '-' }}</view>
              </view>
            </template>
          </view>

          <view class="pilot-actions">
            <view class="btn btn-ghost" @tap="onViewDetail(p)">查看详情</view>
            <template v-if="isPending(p)">
              <view class="btn btn-primary" @tap="onApprove(p)">通过审核</view>
              <view class="btn btn-danger" @tap="onReject(p)">驳回</view>
            </template>
            <template v-else-if="isDisabled(p)">
              <view class="btn btn-primary" @tap="onEnable(p)">启用账号</view>
            </template>
            <template v-else>
              <view class="btn btn-danger-outline" @tap="onDisable(p)">停用账号</view>
            </template>
            <view class="btn btn-delete" @tap="onDelete(p)">删除</view>
          </view>
        </view>
      </view>

      <view v-else-if="!loading" class="empty">
        <view class="empty-icon">📭</view>
        <view class="empty-text">{{ errorMsg || '暂无飞手数据' }}</view>
      </view>

      <view v-if="loading" class="loading">加载中...</view>
      <view v-if="!hasMore && list.length" class="no-more">— 没有更多了 —</view>
    </scroll-view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, onUnmounted, ref } from 'vue';
import { onLoad, onPullDownRefresh } from '@dcloudio/uni-app';
import { useAuthStore } from '@/stores/auth';
import { request } from '@/utils/request';

const auth = useAuthStore();

const tabs = [
  { key: 'all', label: '全部' },
  { key: 'pending', label: '待审核' },
  { key: 'approved', label: '已通过' },
  { key: 'disabled', label: '已停用' },
];

const statusBarHeight = ref(44);
const scrollHeight = ref(600);
const currentTab = ref('all');
const list = ref<any[]>([]);
const counts = ref<Record<string, number>>({ all: 0, pending: 0, approved: 0, disabled: 0 });
const page = ref(1);
const pageSize = 20;
const hasMore = ref(true);
const loading = ref(false);
const keyword = ref('');
const searchVisible = ref(false);
const errorMsg = ref('');
let pollTimer: any = null;

try {
  const sys = uni.getSystemInfoSync();
  statusBarHeight.value = Number(sys.statusBarHeight || 44);
  const baseHeight = Number(sys.windowHeight || 667) - statusBarHeight.value - 44 - 50;
  scrollHeight.value = baseHeight;
} catch {}

function updateScrollHeight() {
  const sys = uni.getSystemInfoSync();
  const baseHeight = Number(sys.windowHeight || 667) - statusBarHeight.value - 44 - 50;
  scrollHeight.value = searchVisible.value ? baseHeight - 48 : baseHeight;
}

onLoad((q: any) => {
  if (q?.tab && tabs.some(t => t.key === q.tab)) {
    currentTab.value = q.tab;
  }
});

onMounted(() => {
  load(true);
  startPolling();
});

onUnmounted(() => {
  stopPolling();
});

onPullDownRefresh(async () => {
  try { await load(true); } finally { uni.stopPullDownRefresh(); }
});

function startPolling() {
  stopPolling();
  pollTimer = setInterval(() => {
    load(true, true);
  }, 8000);
}

function stopPolling() {
  if (pollTimer) { clearInterval(pollTimer); pollTimer = null; }
}

async function load(reset = false, silent = false) {
  if (loading.value) return;
  loading.value = true;
  errorMsg.value = '';
  if (reset && !silent) { page.value = 1; hasMore.value = true; list.value = []; }
  if (reset && silent) { page.value = 1; hasMore.value = true; }
  try {
    await auth.checkManager();
    if (!auth.isManager) {
      errorMsg.value = '无管理员权限';
      uni.showToast({ title: '无管理员权限', icon: 'none' });
      setTimeout(() => { uni.navigateBack(); }, 800);
      return;
    }
    const res = await request<any>({
      url: '/platform-operations/mini/pilots',
      method: 'GET',
      auth: true,
      silent: true,
      data: {
        tab: currentTab.value,
        keyword: keyword.value,
        page: page.value,
        pageSize,
      },
    });
    if (res.code === 0 && res.data) {
      counts.value = res.data.counts || counts.value;
      const rows = Array.isArray(res.data.list) ? res.data.list : [];
      if (reset) {
        list.value = rows;
      } else {
        list.value = [...list.value, ...rows];
      }
      hasMore.value = rows.length >= pageSize;
      if (hasMore.value) page.value++;
    } else {
      if (!silent) errorMsg.value = res.msg || '加载失败';
    }
  } catch (e: any) {
    if (!silent) errorMsg.value = e?.message || '网络错误';
  } finally {
    loading.value = false;
  }
}

function switchTab(key: string) {
  if (currentTab.value === key) return;
  currentTab.value = key;
  load(true);
}

function onLoadMore() {
  if (hasMore.value && !loading.value) load(false);
}

function onSearch() { searchVisible.value = true; updateScrollHeight(); }
function onSearchCancel() { searchVisible.value = false; keyword.value = ''; updateScrollHeight(); load(true); }
function onSearchConfirm() { load(true); }

function avatarText(name: string) {
  return (name || '?').charAt(0);
}
function maskPhone(phone: string) {
  if (!phone || phone.length < 7) return phone || '-';
  return phone.slice(0, 3) + '****' + phone.slice(-4);
}
function formatDate(ts: number) {
  if (!ts) return '-';
  const d = new Date(ts);
  const m = String(d.getMonth() + 1).padStart(2, '0');
  const day = String(d.getDate()).padStart(2, '0');
  return `${m}-${day}`;
}
function isPending(p: any) { return p.certification_status === 'pending'; }
function isDisabled(p: any) { return Number(p.status) === 0; }
function isApproved(p: any) { return p.certification_status === 'approved' || Number(p.certified) === 1; }

function badgeText(p: any) {
  if (isPending(p)) return '待审核';
  if (isDisabled(p)) return '已停用';
  if (isApproved(p)) return '已通过';
  return '未认证';
}
function badgeClass(p: any) {
  if (isPending(p)) return 'badge-pending';
  if (isDisabled(p)) return 'badge-disabled';
  if (isApproved(p)) return 'badge-approved';
  return 'badge-none';
}

function callPhone(phone: string) {
  if (!phone) return;
  uni.makePhoneCall({ phoneNumber: phone, fail: () => {} });
}

function onViewDetail(p: any) {
  uni.navigateTo({ url: `/pages/admin/pilots/detail?id=${p.id}` });
}

function onApprove(p: any) {
  uni.showModal({
    title: '确认通过',
    content: `确定通过 ${p.name} 的飞手认证审核吗？`,
    success: async (r) => {
      if (!r.confirm) return;
      const res = await request({ url: `/platform-operations/mini/pilots/${p.id}/approve`, method: 'POST', auth: true });
      if (res.code === 0) { uni.showToast({ title: '已通过', icon: 'success' }); load(true); }
    },
  });
}

function onReject(p: any) {
  uni.showModal({
    title: '确认驳回',
    content: `确定驳回 ${p.name} 的飞手认证申请吗？`,
    success: async (r) => {
      if (!r.confirm) return;
      const res = await request({ url: `/platform-operations/mini/pilots/${p.id}/reject`, method: 'POST', auth: true });
      if (res.code === 0) { uni.showToast({ title: '已驳回', icon: 'success' }); load(true); }
    },
  });
}

function onDisable(p: any) {
  uni.showModal({
    title: '确认停用',
    content: `确定停用 ${p.name} 的账号吗？`,
    success: async (r) => {
      if (!r.confirm) return;
      const res = await request({ url: `/platform-operations/mini/pilots/${p.id}/disable`, method: 'POST', auth: true });
      if (res.code === 0) { uni.showToast({ title: '已停用', icon: 'success' }); load(true); }
    },
  });
}

function onEnable(p: any) {
  uni.showModal({
    title: '确认启用',
    content: `确定启用 ${p.name} 的账号吗？`,
    success: async (r) => {
      if (!r.confirm) return;
      const res = await request({ url: `/platform-operations/mini/pilots/${p.id}/enable`, method: 'POST', auth: true });
      if (res.code === 0) { uni.showToast({ title: '已启用', icon: 'success' }); load(true); }
    },
  });
}

function onDelete(p: any) {
  uni.showModal({
    title: '确认删除',
    content: `确定删除 ${p.name} 吗？删除后该飞手的所有微信授权、openid 等信息将被清除，可重新注册。`,
    confirmColor: '#ef4444',
    success: async (r) => {
      if (!r.confirm) return;
      const res = await request({ url: `/platform-operations/mini/pilots/${p.id}`, method: 'DELETE', auth: true });
      if (res.code === 0) {
        uni.showToast({ title: '已删除', icon: 'success' });
        load(true);
      } else {
        uni.showToast({ title: res.msg || '删除失败', icon: 'none' });
      }
    },
  });
}

function goBack() {
  uni.navigateBack({ fail: () => { uni.reLaunch({ url: '/pages/admin/index' }); } });
}
</script>

<style lang="scss">
.pilots-page {
  min-height: 100vh;
  background: $nfx-bg;
  display: flex;
  flex-direction: column;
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
.nav-right {
  width: 72rpx; height: 88rpx;
  display: flex; align-items: center; justify-content: center;
}
.search-icon { font-size: 34rpx; }

.tabs {
  display: flex;
  background: #fff;
  border-bottom: 1rpx solid #eef1f5;
}
.tab-item {
  flex: 1;
  text-align: center;
  padding: 20rpx 0;
  position: relative;
  display: flex;
  flex-direction: column;
  align-items: center;
}
.tab-label { font-size: 28rpx; color: #6b7280; }
.tab-count { font-size: 22rpx; color: #9ca3af; margin-top: 2rpx; }
.tab-item.active .tab-label { color: #148653; font-weight: 700; }
.tab-item.active .tab-count { color: #148653; }
.tab-item.active::after {
  content: '';
  position: absolute;
  bottom: 0; left: 50%;
  transform: translateX(-50%);
  width: 48rpx; height: 6rpx;
  background: #148653;
  border-radius: 3rpx;
}

.search-bar {
  display: flex;
  align-items: center;
  padding: 16rpx 24rpx;
  background: #fff;
  border-bottom: 1rpx solid #eef1f5;
}
.search-input {
  flex: 1;
  height: 64rpx;
  background: #f3f4f6;
  border-radius: 32rpx;
  padding: 0 24rpx;
  font-size: 26rpx;
}
.search-cancel { margin-left: 16rpx; font-size: 28rpx; color: #148653; }

.list-scroll {
  width: 100%;
}
.list { padding: 20rpx 24rpx 40rpx; }

.pilot-card {
  background: #fff;
  border-radius: 20rpx;
  padding: 28rpx;
  margin-bottom: 20rpx;
  box-shadow: 0 8rpx 20rpx rgba(15,23,42,0.05);
}

.pilot-header {
  display: flex;
  align-items: center;
}
.pilot-avatar {
  width: 96rpx; height: 96rpx;
  border-radius: 50%;
  background: #d1fae5;
  color: #148653;
  font-size: 40rpx;
  font-weight: 700;
  display: flex; align-items: center; justify-content: center;
  margin-right: 20rpx;
  flex-shrink: 0;
}
.pilot-info { flex: 1; min-width: 0; }
.pilot-name-row { display: flex; align-items: center; flex-wrap: wrap; }
.pilot-name { font-size: 32rpx; font-weight: 700; color: #111827; margin-right: 16rpx; }
.pilot-phone { margin-top: 8rpx; font-size: 26rpx; color: #9ca3af; }
.phone-link { color: #3b82f6; text-decoration: underline; }

.badge {
  font-size: 22rpx;
  padding: 4rpx 14rpx;
  border-radius: 8rpx;
  font-weight: 600;
  flex-shrink: 0;
}
.badge-pending { background: #fef3c7; color: #d97706; }
.badge-approved { background: #d1fae5; color: #148653; }
.badge-disabled { background: #fee2e2; color: #dc2626; }
.badge-none { background: #f3f4f6; color: #6b7280; }

.pilot-meta {
  display: flex;
  margin-top: 28rpx;
  padding-top: 24rpx;
  border-top: 1rpx solid #f3f4f6;
}
.meta-item { flex: 1; text-align: center; min-width: 0; }
.meta-label { font-size: 24rpx; color: #9ca3af; }
.meta-value { margin-top: 8rpx; font-size: 28rpx; color: #111827; font-weight: 600; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.meta-value.rating { color: #f59e0b; }

.pilot-actions {
  display: flex;
  gap: 16rpx;
  margin-top: 28rpx;
}
.btn {
  flex: 1;
  height: 72rpx;
  border-radius: 14rpx;
  display: flex; align-items: center; justify-content: center;
  font-size: 28rpx;
  font-weight: 600;
}
.btn-ghost { background: #f3f4f6; color: #6b7280; }
.btn-primary { background: #148653; color: #fff; }
.btn-danger { background: #ef4444; color: #fff; }
.btn-danger-outline { background: #fff; color: #ef4444; border: 2rpx solid #fecaca; }
.btn-delete { background: #fee2e2; color: #b91c1c; border: 2rpx solid #fecaca; }
.btn:active { opacity: 0.8; }

.loading, .no-more {
  text-align: center;
  padding: 30rpx 0;
  font-size: 24rpx;
  color: #9ca3af;
}
.empty {
  padding: 160rpx 0;
  text-align: center;
}
.empty-icon { font-size: 96rpx; }
.empty-text { margin-top: 20rpx; font-size: 28rpx; color: #9ca3af; }
</style>
