<script setup lang="ts">
import { onHide, onLaunch, onShow } from '@dcloudio/uni-app';
import { useAuthStore } from '@/stores/auth';
import { request } from '@/utils/request';
import { resetLoading } from '@/utils/loading';
import { resetOrderNotify, startOrderNotifyPolling, stopOrderNotifyPolling } from '@/utils/orderNotify';
import { normalizeCertState } from '@/utils/pilotCert';

let lastShowAt = 0;
let certPollTimer: any = null;
let certStateBooted = false;
let lastGlobalCertState = '';

function syncRoleToEntry(auth: ReturnType<typeof useAuthStore>) {
  const role = auth.role;
  if (!role) return;
  const pages = getCurrentPages();
  const current = pages.length ? pages[pages.length - 1]?.route || '' : '';
  let target = '';
  if (role === 'pilot') target = 'pages/pilot/hall/index';
  else if (role === 'customer') target = 'pages/farm/home/index';
  else if (role === 'manager') target = 'pages/admin/index';
  else if (role === 'organization') target = 'pages/organization/index';
  if (target && current && current !== target) {
    setTimeout(() => {
      uni.reLaunch({ url: '/' + target, fail: () => { uni.redirectTo({ url: '/' + target, fail: () => {} }); } });
    }, 120);
  }
}

// 小程序版本更新管理：在全局入口注册，覆盖分享卡片、扫码、任意页面进入的场景
let updateManagerRegistered = false;
function setupUpdateManager() {
  if (updateManagerRegistered) return;
  updateManagerRegistered = true;
  const um: any = typeof (uni as any).getUpdateManager === 'function' ? (uni as any).getUpdateManager() : null;
  if (!um) return;

  um.onCheckForUpdate(() => {});

  // 新版本已下载完成，此时才能调用 applyUpdate 触发重启
  um.onUpdateReady(() => {
    uni.showModal({
      title: '更新提示',
      content: '新版本已下载完成，重启后使用新版本。',
      confirmText: '立即重启',
      cancelText: '稍后',
      success: (res) => {
        if (res.confirm) um.applyUpdate();
      },
    });
  });

  um.onUpdateFailed(() => {
    uni.showModal({
      title: '更新提示',
      content: '新版本下载失败，请关闭小程序后重新打开以获取最新版本。',
      showCancel: false,
      confirmText: '知道了',
    });
  });
}

function stopCertPolling() {
  if (!certPollTimer) return;
  clearInterval(certPollTimer);
  certPollTimer = null;
}

async function pollPilotCertification() {
  const auth = useAuthStore();
  auth.restoreFromStorage();
  if (!auth.isPilot) {
    certStateBooted = false;
    lastGlobalCertState = '';
    return;
  }
  await auth.ensureLogin(false).catch(() => null);
  if (!auth.token) return;
  const res = await request<any>({ url: '/pilots/mine/profile', method: 'GET', auth: true, silent: true });
  if (res.code !== 0 || !res.data?.pilot) return;
  const nextState = normalizeCertState(res.data.pilot, res.data.latest_certification);
  const rejectReason = String(
    res.data?.latest_certification?.note
    || res.data?.pilot?.certification_note
    || '',
  ).trim();

  if (!certStateBooted) {
    certStateBooted = true;
    lastGlobalCertState = nextState;
    return;
  }
  if (lastGlobalCertState === nextState) return;
  const prevState = lastGlobalCertState;
  lastGlobalCertState = nextState;

  if (nextState === 'approved' && prevState !== 'approved') {
    uni.showModal({
      title: '认证已通过',
      content: '认证已通过，可以接单啦。',
      showCancel: false,
      confirmText: '知道了',
    });
    return;
  }

  if (nextState === 'rejected' && prevState !== 'rejected') {
    uni.showModal({
      title: '认证驳回',
      content: rejectReason || '认证未通过，请检查认证资料。',
      showCancel: false,
      confirmText: '知道了',
    });
  }
}

function startCertPolling() {
  if (certPollTimer) return;
  certPollTimer = setInterval(() => {
    pollPilotCertification().catch(() => null);
  }, 5000);
}

onLaunch(async () => {
  setupUpdateManager();
  const auth = useAuthStore();
  auth.restoreFromStorage();
  // 已登录用户先从服务器拉取最新的 hasSeenGuide，避免本地缓存导致引导页判断失效
  if (auth.isLoggedIn) {
    try { await auth.fetchMe(); } catch {}
  }
  // 新用户或未看过引导页的用户：先进入引导页
  if (!auth.isLoggedIn || Number(auth.me?.hasSeenGuide || 0) !== 1) {
    uni.reLaunch({ url: '/pages/guide/index' });
    return;
  }
  syncRoleToEntry(auth);
  pollPilotCertification().catch(() => null);
  startCertPolling();
  resetOrderNotify();
  startOrderNotifyPolling();
});
onShow(() => {
  resetLoading();
  startOrderNotifyPolling();
  const now = Date.now();
  if (now - lastShowAt < 1500) return;
  lastShowAt = now;
  const auth = useAuthStore();
  auth.restoreFromStorage();
  try {
    setTimeout(() => {
      auth.ensureLogin(false).catch(() => {});
    }, 600);
  } catch {}
  pollPilotCertification().catch(() => null);
  startCertPolling();
});
onHide(() => {
  stopCertPolling();
  stopOrderNotifyPolling();
});
</script>

<style lang="scss">
@import './uni.scss';
page {
  background: $nfx-bg;
  color: $nfx-text;
  font-family: -apple-system, BlinkMacSystemFont, 'PingFang SC', 'Helvetica Neue', sans-serif;
  font-size: 28rpx;
}
view, text { box-sizing: border-box; }
image { display: block; }
.page-root { min-height: 100vh; padding-bottom: 180rpx; }
button { background: $nfx-primary; color: #fff; font-size: 26rpx; line-height: 72rpx; border-radius: 14rpx; margin: 0; padding: 0 28rpx; white-space: nowrap; }
button::after { border: 0; }
button:active { opacity: .85; }
</style>
