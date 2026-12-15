<template>
  <view class="role-page">
    <view class="page-bg left" />
    <view class="page-bg right" />

    <view class="cards-wrap">
      <button
        class="role-card customer-card customer-btn"
        open-type="getPhoneNumber"
        @getphonenumber="onCustomerPhoneAuth"
        :loading="loading === 'customer'"
      >
        <view class="avatar-badge">
          <text class="avatar-emoji">🙂</text>
        </view>
        <view class="hero customer-hero">
          <view class="role-name">农场主</view>
          <view class="farm-hill hill-back" />
          <view class="farm-hill hill-front" />
          <view class="farm-land" />
          <view class="farm-row row-a" />
          <view class="farm-row row-b" />
          <view class="farm-row row-c" />
          <view class="farm-tree tree-a" />
          <view class="farm-tree tree-b" />
          <view class="clipboard">
            <view class="clipboard-clip" />
            <view class="clipboard-line" />
            <view class="clipboard-line short" />
            <view class="clipboard-line" />
          </view>
          <view class="coin customer-coin">¥</view>
        </view>
        <view class="card-bottom">
          <view class="feature-item">
            <view class="feature-icon customer">✓</view>
            <text class="feature-text">发布任务</text>
          </view>
          <view class="feature-item">
            <view class="feature-icon customer">✓</view>
            <text class="feature-text">等待接单</text>
          </view>
        </view>
      </button>

      <view :class="['role-card', 'pilot-card', { loading: loading === 'pilot' }]" @tap="onPickPilot">
        <view class="avatar-badge pilot-avatar">
          <text class="avatar-emoji">👨‍✈️</text>
        </view>
        <view class="hero pilot-hero">
          <view class="role-name">飞手</view>
          <view class="route-line route-a" />
          <view class="route-line route-b" />
          <view class="route-line route-c" />
          <view class="route-node node-a" />
          <view class="route-node node-b" />
          <view class="route-node node-c" />
          <view class="drone drone-a">
            <view class="drone-body" />
            <view class="drone-arm arm-lt" />
            <view class="drone-arm arm-rt" />
            <view class="drone-arm arm-lb" />
            <view class="drone-arm arm-rb" />
          </view>
          <view class="drone drone-b">
            <view class="drone-body" />
            <view class="drone-arm arm-lt" />
            <view class="drone-arm arm-rt" />
            <view class="drone-arm arm-lb" />
            <view class="drone-arm arm-rb" />
          </view>
          <view class="coin pilot-coin">¥</view>
        </view>
        <view class="card-bottom">
          <view class="feature-item">
            <view class="feature-icon pilot">➜</view>
            <text class="feature-text">查看订单</text>
          </view>
          <view class="feature-item">
            <view class="feature-icon pilot">➜</view>
            <text class="feature-text">开始作业</text>
          </view>
        </view>
        <view v-if="loading === 'pilot'" class="loading-mask">
          <view class="loading-spinner" />
          <text class="loading-text">进入中...</text>
        </view>
      </view>
    </view>

    <view class="why-card">
      <view class="section-title">为什么选择叫个飞手</view>
      <view class="section-desc">
        已有
        <text class="count-strong">{{ pilotSettledCount }}</text>
        名飞手入驻平台，平台为农场主提供更快响应、更稳妥的农业无人机作业服务。
      </view>
      <view class="reason-grid">
        <view class="reason-item">
          <view class="reason-icon">☑</view>
          <view class="reason-title">智能匹配</view>
          <view class="reason-sub">快速找到合适订单</view>
        </view>
        <view class="reason-item">
          <view class="reason-icon">📄</view>
          <view class="reason-title">作业留痕</view>
          <view class="reason-sub">任务进度清晰可查</view>
        </view>
        <view class="reason-item">
          <view class="reason-icon">🛡</view>
          <view class="reason-title">平台保障</view>
          <view class="reason-sub">押金结算更安心</view>
        </view>
      </view>
    </view>

    <view class="action-wrap">
      <view class="action-title">选择身份，进入对应工作台</view>
    </view>

    <view v-if="auth.isCaptain" class="manager-entry organization-entry" @tap="auth.enterOrganization()">
      <view class="manager-icon">组</view>
      <view class="manager-info">
        <view class="manager-title">服务组织</view>
        <view class="manager-sub">{{ auth.organization?.name }} · 团队管理与订单分派</view>
      </view>
      <view class="manager-arrow">›</view>
    </view>
    <view v-if="showManagerEntry" class="manager-entry" @tap="onPickManager">
      <view class="manager-icon">🛡</view>
      <view class="manager-info">
        <view class="manager-title">管理员后台</view>
        <view class="manager-sub">进入平台运营管理工作台</view>
      </view>
      <view class="manager-arrow">›</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue';
import { onShow } from '@dcloudio/uni-app';
import { useAuthStore, type UserRole } from '@/stores/auth';
import { request } from '@/utils/request';

const auth = useAuthStore();
const loading = ref<UserRole | ''>('');
const pilotSettledCount = ref(22);
const showManagerEntry = ref(false);

onMounted(() => {
  bootPage().catch(() => null);
});

onShow(() => {
  loadPlatformOperation().catch(() => null);
  auth.checkCaptain().catch(() => null);
  auth.checkManager().then((v) => { showManagerEntry.value = v; }).catch(() => { showManagerEntry.value = false; });
});

async function bootPage() {
  auth.restoreFromStorage();
  loadPlatformOperation().catch(() => null);
  auth.checkManager().then((v) => { showManagerEntry.value = v; }).catch(() => { showManagerEntry.value = false; });
  setTimeout(() => {
    if (auth.isLoggedIn && auth.role) {
      goHome(auth.role);
    }
  }, 300);
}

async function loadPlatformOperation() {
  const res = await request<{ pilot_settled_count: number }>({
    url: `/platform-operations/public?_t=${Date.now()}`,
    method: 'GET',
    auth: false,
    silent: true,
    loading: false,
  });
  if (res.code === 0 && res.data) {
    pilotSettledCount.value = Number(res.data.pilot_settled_count || 22);
  }
}

function goHome(role: UserRole) {
  if (role === 'organization') { auth.enterOrganization(); return; }
  // 按身份进入对应工作台：客户→需求端首页，飞手→抢单大厅，管理员→后台
  const url = role === 'manager'
    ? '/pages/admin/index'
    : role === 'pilot'
      ? '/pages/pilot/hall/index'
      : '/pages/farm/home/index';
  setTimeout(() => {
    uni.reLaunch({ url, fail: () => { uni.redirectTo({ url, fail: () => {} }); } });
  }, 220);
}

function onPickManager() {
  if (loading.value) return;
  auth.enterManager();
}

async function onPickPilot() {
  if (loading.value) return;
  loading.value = 'pilot';
  try { uni.vibrateShort && uni.vibrateShort({}); } catch {}
  const user = await auth.loginByRole('pilot');
  if (user) {
    auth.saveRole('pilot');
    goHome('pilot');
    return;
  }
  loading.value = '';
}

async function ensureCustomerSession() {
  auth.restoreFromStorage();
  if (auth.token && auth.me?.userType === 'customer') return true;
  const user = await auth.loginByRole('customer', { silent: true });
  return !!user;
}

async function onCustomerPhoneAuth(e: any) {
  const code = String(e?.detail?.code || '');
  const errMsg = String(e?.detail?.errMsg || '');
  if (!code || (errMsg && !errMsg.includes('ok'))) {
    uni.showToast({ title: '手机号授权取消', icon: 'none' });
    return;
  }
  if (loading.value) return;

  loading.value = 'customer';
  const ok = await ensureCustomerSession();
  if (!ok) {
    loading.value = '';
    uni.showToast({ title: '微信登录失败，请重试', icon: 'none' });
    return;
  }

  const phone = await auth.bindPhone(code);
  if (!phone) {
    loading.value = '';
    uni.showToast({ title: '手机号授权失败', icon: 'none' });
    return;
  }

  auth.saveRole('customer');
  loading.value = '';
  goHome('customer');
}
</script>

<style lang="scss">
.role-page {
  position: relative;
  min-height: 100vh;
  padding: 238rpx 18rpx 64rpx;
  background: $nfx-bg;
  overflow: hidden;
}

.page-bg {
  position: absolute;
  top: 200rpx;
  width: 320rpx;
  height: 320rpx;
  border-radius: 50%;
  border: 2rpx solid rgba(115, 175, 230, 0.22);
}

.page-bg.left { left: -180rpx; }
.page-bg.right { right: -180rpx; }

.cards-wrap {
  position: relative;
  z-index: 2;
  display: flex;
  align-items: flex-start;
  gap: 16rpx;
  margin-top: 22rpx;
}

.role-card {
  position: relative;
  flex: 1;
  border-radius: 34rpx;
  background: rgba(255, 255, 255, 0.94);
  box-shadow: 0 18rpx 48rpx rgba(31, 35, 41, 0.08);
  overflow: visible;
}

.role-card:active { transform: scale(0.988); }

.customer-btn {
  padding: 0;
  margin: 0;
  line-height: normal;
  border: none;
  text-align: left;
  background: transparent;
}
.customer-btn::after { border: none; }

.avatar-badge {
  position: absolute;
  left: 50%;
  top: -54rpx;
  z-index: 3;
  width: 112rpx;
  height: 112rpx;
  margin-left: -56rpx;
  border-radius: 50%;
  background: linear-gradient(180deg, #f7f5f2 0%, #e4e7e6 100%);
  border: 10rpx solid #f6f7f5;
  display: flex;
  align-items: center;
  justify-content: center;
  box-shadow: 0 8rpx 20rpx rgba(31, 35, 41, 0.1);
}

.pilot-avatar {
  background: linear-gradient(180deg, #f7f9fc 0%, #dfe8f6 100%);
}

.avatar-emoji {
  font-size: 58rpx;
  line-height: 1;
}

.hero {
  position: relative;
  height: 500rpx;
  border-radius: 34rpx 34rpx 24rpx 24rpx;
  overflow: hidden;
}

.customer-hero {
  background: linear-gradient(120deg, #096744 0%, #14a66b 100%);
}

.pilot-hero {
  background: linear-gradient(180deg, #4a9fff 0%, #3d90f0 44%, #418ff1 100%);
}

.role-name {
  position: relative;
  z-index: 2;
  padding-top: 126rpx;
  text-align: center;
  font-size: 54rpx;
  font-weight: 800;
  color: #fffcef;
  text-shadow: 0 6rpx 14rpx rgba(0, 0, 0, 0.14);
}

.farm-hill {
  position: absolute;
  left: -16rpx;
  right: -16rpx;
  border-radius: 50%;
}

.hill-back {
  bottom: 116rpx;
  height: 112rpx;
  background: linear-gradient(180deg, #d8f4b4 0%, #b2ea8d 100%);
}

.hill-front {
  bottom: 84rpx;
  height: 94rpx;
  background: linear-gradient(180deg, #b7f078 0%, #86d95b 100%);
}

.farm-land {
  position: absolute;
  left: 0;
  right: 0;
  bottom: 0;
  height: 164rpx;
  background: linear-gradient(180deg, #8ce553 0%, #5fbe35 100%);
}

.farm-row {
  position: absolute;
  left: -10rpx;
  right: 54rpx;
  height: 18rpx;
  border-radius: 999rpx;
  transform: rotate(-12deg);
  background: linear-gradient(90deg, #7d5b2b 0%, rgba(125, 91, 43, 0.18) 100%);
}

.row-a { bottom: 98rpx; }
.row-b { bottom: 60rpx; }
.row-c { bottom: 22rpx; }

.farm-tree {
  position: absolute;
  bottom: 106rpx;
  width: 16rpx;
  height: 36rpx;
  background: #7d5b34;
  border-radius: 10rpx;
}

.farm-tree::before {
  content: '';
  position: absolute;
  left: 50%;
  bottom: 18rpx;
  width: 36rpx;
  height: 36rpx;
  margin-left: -18rpx;
  border-radius: 50%;
  background: linear-gradient(180deg, #88de48 0%, #67ba36 100%);
}

.tree-a { left: 34rpx; }
.tree-b { left: 72rpx; }

.clipboard {
  position: absolute;
  left: 50%;
  bottom: 84rpx;
  width: 122rpx;
  height: 156rpx;
  margin-left: -61rpx;
  border-radius: 20rpx;
  background: linear-gradient(180deg, #ffffff 0%, #eef1f5 100%);
  box-shadow: 0 10rpx 24rpx rgba(0, 0, 0, 0.12);
}

.clipboard-clip {
  position: absolute;
  top: -8rpx;
  left: 50%;
  width: 44rpx;
  height: 18rpx;
  margin-left: -22rpx;
  border-radius: 12rpx;
  background: #f6c84a;
}

.clipboard-line {
  width: 60rpx;
  height: 8rpx;
  margin: 28rpx auto 0;
  border-radius: 999rpx;
  background: #dbe2ee;
}

.clipboard-line.short { width: 44rpx; }

.coin {
  position: absolute;
  right: 24rpx;
  bottom: 50rpx;
  width: 94rpx;
  height: 94rpx;
  border-radius: 50%;
  text-align: center;
  line-height: 94rpx;
  font-size: 46rpx;
  font-weight: 900;
}

.customer-coin,
.pilot-coin {
  background: linear-gradient(180deg, #f7ebcf 0%, #f1cd7a 100%);
  color: #d5961d;
  box-shadow: 0 12rpx 24rpx rgba(207, 156, 52, 0.22);
}

.route-line {
  position: absolute;
  height: 4rpx;
  border-radius: 999rpx;
  background: rgba(239, 248, 255, 0.9);
}

.route-a {
  left: 54rpx;
  bottom: 118rpx;
  width: 126rpx;
  transform: rotate(-28deg);
}

.route-b {
  left: 126rpx;
  bottom: 112rpx;
  width: 124rpx;
  transform: rotate(18deg);
}

.route-c {
  left: 56rpx;
  bottom: 42rpx;
  width: 4rpx;
  height: 82rpx;
}

.route-node {
  position: absolute;
  width: 18rpx;
  height: 18rpx;
  border-radius: 50%;
  background: #fff;
  box-shadow: 0 0 0 6rpx rgba(132, 198, 255, 0.42);
}

.node-a { left: 48rpx; bottom: 38rpx; }
.node-b { left: 124rpx; bottom: 104rpx; }
.node-c { right: 70rpx; bottom: 146rpx; }

.drone {
  position: absolute;
  width: 80rpx;
  height: 44rpx;
}

.drone-a { left: 40rpx; bottom: 178rpx; }
.drone-b { right: 24rpx; bottom: 206rpx; }

.drone-body {
  position: absolute;
  left: 18rpx;
  top: 12rpx;
  width: 42rpx;
  height: 18rpx;
  border-radius: 14rpx;
  background: linear-gradient(180deg, #eff4f8 0%, #d7dde6 100%);
}

.drone-arm {
  position: absolute;
  width: 24rpx;
  height: 4rpx;
  border-radius: 999rpx;
  background: #324253;
}

.arm-lt { left: 0; top: 8rpx; transform: rotate(28deg); }
.arm-rt { right: 0; top: 8rpx; transform: rotate(-28deg); }
.arm-lb { left: 0; bottom: 10rpx; transform: rotate(-28deg); }
.arm-rb { right: 0; bottom: 10rpx; transform: rotate(28deg); }

.card-bottom {
  padding: 28rpx 24rpx 26rpx;
  background: rgba(255, 255, 255, 0.96);
  border-radius: 0 0 34rpx 34rpx;
}

.feature-item {
  display: flex;
  align-items: center;
  margin-bottom: 24rpx;
}

.feature-item:last-child { margin-bottom: 0; }

.feature-icon {
  width: 34rpx;
  height: 34rpx;
  margin-right: 14rpx;
  border-radius: 50%;
  text-align: center;
  line-height: 34rpx;
  font-size: 20rpx;
  font-weight: 800;
  color: #fff;
}

.feature-icon.customer { background: linear-gradient(180deg, #f7c34f 0%, #eea52d 100%); }
.feature-icon.pilot { background: linear-gradient(180deg, #4ca2ff 0%, #2f80ed 100%); }

.feature-text {
  font-size: 28rpx;
  font-weight: 700;
  color: #181818;
}

.why-card {
  position: relative;
  z-index: 2;
  margin-top: 34rpx;
  padding: 32rpx 28rpx;
  border-radius: 34rpx;
  background: rgba(255, 255, 255, 0.96);
  box-shadow: 0 16rpx 40rpx rgba(31, 35, 41, 0.06);
}

.section-title {
  font-size: 56rpx;
  font-weight: 800;
  color: #090909;
}

.section-desc {
  margin-top: 18rpx;
  font-size: 28rpx;
  line-height: 1.8;
  color: #646b73;
}

.count-strong {
  margin: 0 8rpx;
  font-size: 42rpx;
  font-weight: 900;
  color: $nfx-primary;
}

.reason-grid {
  display: flex;
  margin-top: 28rpx;
  overflow: hidden;
  border-radius: 26rpx;
  background: #f6f8fb;
}

.reason-item {
  flex: 1;
  padding: 28rpx 14rpx 24rpx;
  text-align: center;
  border-right: 1rpx solid #ebedf0;
}

.reason-item:last-child { border-right: 0; }

.reason-icon {
  font-size: 42rpx;
  color: #4c8ad8;
}

.reason-title {
  margin-top: 16rpx;
  font-size: 28rpx;
  font-weight: 800;
  color: #111;
}

.reason-sub {
  margin-top: 10rpx;
  font-size: 24rpx;
  line-height: 1.5;
  color: #717781;
}

.action-wrap {
  position: relative;
  z-index: 2;
  padding-top: 34rpx;
  text-align: center;
}

.action-title {
  font-size: 34rpx;
  font-weight: 800;
  color: #111;
}

.manager-entry {
  position: relative;
  z-index: 2;
  margin-top: 28rpx;
  padding: 32rpx 28rpx;
  border-radius: 28rpx;
  background: linear-gradient(135deg, #111827 0%, #1f2937 100%);
  display: flex;
  align-items: center;
  box-shadow: 0 16rpx 40rpx rgba(17, 24, 39, 0.18);
}
.manager-entry:active { transform: scale(0.99); }
.organization-entry { background: linear-gradient(135deg, #117148, #12a76a); }
.manager-icon {
  width: 88rpx; height: 88rpx; border-radius: 24rpx;
  background: rgba(255,255,255,0.14);
  display: flex; align-items: center; justify-content: center;
  font-size: 44rpx;
}
.manager-info { margin-left: 24rpx; flex: 1; }
.manager-title { font-size: 32rpx; font-weight: 800; color: #fff; }
.manager-sub { margin-top: 6rpx; font-size: 24rpx; color: rgba(255,255,255,0.6); }
.manager-arrow { font-size: 40rpx; color: rgba(255,255,255,0.5); }

.loading-mask {
  position: absolute;
  inset: 0;
  z-index: 5;
  border-radius: 34rpx;
  background: rgba(255, 255, 255, 0.18);
  display: flex;
  align-items: center;
  justify-content: center;
  flex-direction: column;
}

.loading-spinner {
  width: 42rpx;
  height: 42rpx;
  border-radius: 50%;
  border: 5rpx solid rgba(255, 255, 255, 0.45);
  border-top-color: #ffffff;
  animation: spin 0.9s linear infinite;
}

.loading-text {
  margin-top: 16rpx;
  font-size: 24rpx;
  color: #fff;
  font-weight: 600;
}

@keyframes spin {
  to { transform: rotate(360deg); }
}
</style>
