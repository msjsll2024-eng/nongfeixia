<template>
  <view class="page-root profile-page">
    <view class="hero">
      <view class="hero-inner">
        <view class="user-main">
          <view class="ava">
            <image v-if="me?.avatar" class="img" :src="displayImage(me.avatar)" mode="aspectFill" />
            <view v-else class="img default">{{ (me?.nickname || '农').slice(0, 1) }}</view>
          </view>
          <view class="meta">
            <view class="nick-row">
              <text class="nick">{{ me?.nickname || (isPilot ? '飞手用户' : '种植户') }}</text>
              <view class="cert-chip">{{ certChipText }}</view>
            </view>
            <view class="change-row" @tap="onEditProfile">
              <text class="change-btn">更改</text>
            </view>
          </view>
        </view>
        <view class="settings-btn" @tap="onEditProfile">
          <view class="gear-icon"><view /><view /><view /><view /></view>
        </view>
      </view>
    </view>

    <view v-if="!auth.isManagerRole" class="stats-card">
      <view class="stat-item">
        <text class="n">{{ sPublished }}</text>
        <text class="l">{{ statLabels[0] }}</text>
      </view>
      <view class="stat-item">
        <text class="n">{{ sOngoing }}</text>
        <text class="l">{{ statLabels[1] }}</text>
      </view>
      <view class="stat-item">
        <text class="n">{{ sDone }}</text>
        <text class="l">{{ statLabels[2] }}</text>
      </view>
      <view class="stat-item">
        <text class="n money">¥{{ sSpent }}</text>
        <text class="l">{{ statLabels[3] }}</text>
      </view>
    </view>

    <view v-if="isPilot" class="menu-card">
      <view class="menu-row" @tap="navTo('/pages/pilot/hall/index')">
        <view class="menu-left">
          <view class="menu-icon box-1">
            <view class="grid-icon"><view /><view /><view /><view /></view>
          </view>
          <text class="menu-text">抢单大厅</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
      <view class="menu-row" @tap="navTo('/pages/pilot/work/index')">
        <view class="menu-left">
          <view class="menu-icon box-3">
            <view class="doc-icon" />
          </view>
          <text class="menu-text">我的任务</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
      <view class="menu-row" @tap="navTo('/pages/pilot/report/index')">
        <view class="menu-left">
          <view class="menu-icon box-2">
            <view class="doc-icon" />
          </view>
          <text class="menu-text">作业报告</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
      <button class="menu-row menu-contact" open-type="contact">
        <view class="menu-left">
          <view class="menu-icon box-5">
            <view class="headset-icon" />
          </view>
          <text class="menu-text">帮助与客服</text>
        </view>
        <view class="menu-arrow">›</view>
      </button>
      <view class="menu-row" @tap="navTo('/pages/profile/privacy/index')">
        <view class="menu-left">
          <view class="menu-icon box-6">
            <view class="shield-icon" />
          </view>
          <text class="menu-text">隐私与设置</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
    </view>

    <view v-if="isCustomer" class="menu-card">
      <view class="menu-row" @tap="go('/pages/farm/farms/index')">
        <view class="menu-left">
          <view class="menu-icon box-1">
            <view class="grid-icon"><view /><view /><view /><view /></view>
          </view>
          <text class="menu-text">我的农场</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
      <view class="menu-row" @tap="navTo('/pages/profile/payment/index')">
        <view class="menu-left">
          <view class="menu-icon box-2">
            <view class="card-icon" />
          </view>
          <text class="menu-text">支付方式</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
      <view class="menu-row" @tap="navTo('/pages/profile/invoice/index')">
        <view class="menu-left">
          <view class="menu-icon box-3">
            <view class="doc-icon" />
          </view>
          <text class="menu-text">发票管理</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
      <view class="menu-row" @tap="navTo('/pages/profile/coupon/index')">
        <view class="menu-left">
          <view class="menu-icon box-4">
            <view class="coupon-icon" />
          </view>
          <text class="menu-text">我的优惠券</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
      <button class="menu-row menu-contact" open-type="contact">
        <view class="menu-left">
          <view class="menu-icon box-5">
            <view class="headset-icon" />
          </view>
          <text class="menu-text">帮助与客服</text>
        </view>
        <view class="menu-arrow">›</view>
      </button>
      <view class="menu-row" @tap="navTo('/pages/profile/privacy/index')">
        <view class="menu-left">
          <view class="menu-icon box-6">
            <view class="shield-icon" />
          </view>
          <text class="menu-text">隐私与设置</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
    </view>

    <view class="menu-card">
      <view v-if="isPilot" class="menu-row" @tap="onCertEntry">
        <view class="menu-left">
          <text class="menu-emoji">🛡</text>
          <text class="menu-text">飞手认证</text>
        </view>
        <view class="menu-right">
          <text :class="['cert-badge', certState]">{{ certStateLabel }}</text>
          <text class="menu-arrow">›</text>
        </view>
      </view>
      <view class="menu-row" @tap="onSwitchRole">
        <view class="menu-left">
          <text class="menu-emoji">🪪</text>
          <text class="menu-text">切换身份</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
      <view class="menu-row" @tap="onEditProfile">
        <view class="menu-left">
          <text class="menu-emoji">📱</text>
          <text v-if="me?.phone" class="menu-text">{{ maskPhone(me.phone) }}</text>
          <text v-else class="menu-text danger">绑定个人信息</text>
        </view>
        <view class="menu-arrow">›</view>
      </view>
    </view>

    <view class="footer-meta">
      <text>叫个飞手 v1.0.0</text>
      <text class="dot">·</text>
      <text>{{ roleLabel }}</text>
    </view>

    <view v-if="editVisible" class="modal-mask" @tap="closeEdit">
      <view class="modal-box" @tap.stop>
        <view class="modal-title">编辑个人资料</view>
        <view class="avatar-row">
          <button class="avatar-btn" open-type="chooseAvatar" @chooseavatar="onChooseAvatar">
            <image v-if="editAvatar" class="avatar-img" :src="displayImage(editAvatar)" mode="aspectFill" />
            <view v-else class="avatar-placeholder">
              <text class="plus">+</text>
              <text class="tip">点击选择头像</text>
            </view>
          </button>
        </view>
        <view class="field-label">昵称</view>
        <input
          class="nick-input"
          type="nickname"
          :value="editNickname"
          placeholder="请输入昵称"
          @input="onNickInput"
          @blur="onNickInput"
        />
        <view class="field-label">手机号</view>
        <view class="phone-row">
          <text v-if="me?.phone" class="phone-text">{{ maskPhone(me.phone) }}</text>
          <text v-else class="phone-empty">未绑定</text>
          <button class="phone-btn" open-type="getPhoneNumber" @getphonenumber="onGetPhone">
            {{ me?.phone ? '更换手机号' : '微信一键获取' }}
          </button>
        </view>
        <view class="modal-actions">
          <view class="btn-cancel" @tap="closeEdit">取消</view>
          <view class="btn-save" @tap="saveProfile">保存</view>
        </view>
      </view>
    </view>

    <RoleSwitcher v-model="roleSwitchOpen" />
    <NfxTabBar v-if="!auth.isManagerRole" current="profile" />
    <AdminTabBar v-else current="profile" />
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onShow } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import AdminTabBar from '@/components/AdminTabBar.vue';
import RoleSwitcher from '@/components/RoleSwitcher.vue';
import { useAuthStore } from '@/stores/auth';
import { useStatsStore } from '@/stores/reports';
import { useOrdersStore } from '@/stores/orders';
import { getToken, CANDIDATE_BASES, fullUrl, request } from '@/utils/request';
import { showLoading, hideLoading } from '@/utils/loading';
import { normalizeCertState, extractRejectReason, promptPilotCertGuide, type PilotCertState } from '@/utils/pilotCert';

const auth = useAuthStore();
const roleSwitchOpen = ref(false);
const stats = useStatsStore();
const orders = useOrdersStore();

const me = computed(() => auth.me);
const isCustomer = computed(() => auth.isCustomer);
const isPilot = computed(() => auth.isPilot);
const roleLabel = computed(() => (auth.isManagerRole ? '管理端' : (isPilot.value ? '飞手端' : isCustomer.value ? '农场端' : '未选择身份')));
const certState = ref<PilotCertState>('none');
const certReason = ref('');
const certStateLabel = computed(() => ({ none: '去认证', pending: '审核中', rejected: '已驳回', approved: '已认证' }[certState.value]));

// 顶部身份标签：农户端依据数据库认证状态展示
const certChipText = computed(() => {
  if (isCustomer.value) return Number(me.value?.certified || 0) === 1 ? '已认证种植户' : '未认证种植户';
  if (isPilot.value) return '认证飞手';
  return '未选择身份';
});

const ONGOING_STATUSES = ['pending_pickup', 'platform_guarantee', 'pending_supplement', 'pending_confirm', 'pending_start', 'working', 'pending_acceptance', 'acceptance_failed'];

// 仅统计当前登录用户自己的订单
const myOrders = computed(() => {
  const myId = auth.me?.id;
  if (!myId) return [];
  if (auth.isCustomer) return orders.list.filter((o) => Number(o.customer_id) === Number(myId));
  if (auth.isPilot) return orders.list.filter((o) => Number(o.pilot_id) === Number(myId));
  return orders.list;
});

// 统计标签按端区分：飞手端看接单与收入，农户端看发布与支出
const statLabels = computed(() => (isPilot.value
  ? ['累计接单', '进行中', '已完成', '累计收入']
  : ['发布订单', '进行中', '已完成', '累计支出']));

const sPublished = computed(() => myOrders.value.length);
const sOngoing = computed(() => myOrders.value.filter((o) => ONGOING_STATUSES.includes(o.status)).length);
const sDone = computed(() => myOrders.value.filter((o) => o.status === 'completed').length);
const sSpent = computed(() => {
  const total = myOrders.value
    .filter((o) => o.status === 'completed')
    .reduce((sum, o) => sum + (Number(o.price) || 0) * (Number(o.acreage) || 0), 0);
  return total.toLocaleString();
});

const editVisible = ref(false);
const editAvatar = ref('');
const editNickname = ref('');
let firstShown = false;

onMounted(() => { init(); });
onShow(() => {
  if (!firstShown) { firstShown = true; return; }
  init();
});

async function init() {
  if (auth.isOrganizationRole) {
    uni.reLaunch({ url: '/pages/organization/index?tab=mine' });
    return;
  }
  auth.restoreFromStorage();
  // 新用户默认以农户身份进入：静默登录农户端，直接展示「我的」页面，不再跳转角色选择页
  if (!auth.isLoggedIn) {
    await auth.ensureCustomer().catch(() => false);
  } else {
    // 已登录：同步最新的认证状态、手机号等资料
    await auth.fetchMe().catch(() => null);
  }
  auth.checkManager().catch(() => {});
  auth.checkCaptain().catch(() => {});
  if (auth.isLoggedIn) {
    if (isPilot.value) {
      const profile = await request<any>({ url: '/pilots/mine/profile', silent: true, loading: false });
      if (profile.code === 0) {
        certState.value = normalizeCertState(profile.data?.pilot, profile.data?.latest_certification);
        certReason.value = extractRejectReason(profile.data?.pilot, profile.data?.latest_certification);
      }
    }
    const rows = await orders.refresh(true);
    await stats.recompute(rows);
  }
}

function maskPhone(p: string) {
  if (!p || p.length < 7) return p;
  return p.slice(0, 3) + '****' + p.slice(-4);
}
function onCertEntry() {
  if (certState.value === 'approved') {
    uni.showToast({ title: '飞手认证已通过', icon: 'success' });
    return;
  }
  promptPilotCertGuide(certState.value, certReason.value);
}
function displayImage(url: string) {
  if (!url) return '';
  if (/^(https?:\/\/|wxfile:\/\/|data:)/.test(url)) return url;
  return fullUrl(url);
}

async function ensurePilotApproved() {
  if (!isPilot.value) return true;
  const res = await request<any>({ url: '/pilots/mine/profile', method: 'GET', auth: true, silent: true, loading: false });
  const profile = res.data?.pilot;
  const latest = res.data?.latest_certification;
  const state = normalizeCertState(profile, latest);
  if (state === 'approved') return true;
  promptPilotCertGuide(state, extractRejectReason(profile, latest));
  return false;
}

// 微信一键获取/更换手机号
function onGetPhone(e: any) {
  const code = String(e?.detail?.code || '');
  if (!code) { uni.showToast({ title: '已取消授权', icon: 'none' }); return; }
  auth.bindPhone(code).then((ph) => {
    uni.showToast({ title: ph ? '绑定成功' : '绑定失败', icon: ph ? 'success' : 'none' });
  });
}

function onEditProfile() {
  editAvatar.value = me.value?.avatar || '';
  editNickname.value = me.value?.nickname || '';
  editVisible.value = true;
}
function closeEdit() { editVisible.value = false; }

function onChooseAvatar(e: any) {
  const url = e?.detail?.avatarUrl || '';
  if (url) editAvatar.value = url;
}
function onNickInput(e: any) {
  editNickname.value = String(e?.detail?.value || editNickname.value || '');
}

async function uploadAvatar(tempPath: string): Promise<string> {
  const tryUpload = (idx: number): Promise<string> => {
    return new Promise((resolve) => {
      const base = CANDIDATE_BASES[idx] || CANDIDATE_BASES[0];
      uni.uploadFile({
        url: base.replace(/\/$/, '') + '/api/mini/auth/upload/avatar',
        filePath: tempPath,
        name: 'file',
        header: { Authorization: `Bearer ${getToken()}` },
        success: (res) => {
          try {
            const data = JSON.parse(res.data);
            if (data.code === 0 && data.data?.url) resolve(data.data.url);
            else resolve('');
          } catch { resolve(''); }
        },
        fail: () => {
          if (idx + 1 < CANDIDATE_BASES.length) {
            tryUpload(idx + 1).then(resolve);
          } else {
            resolve('');
          }
        },
      });
    });
  };
  showLoading('上传中…');
  try {
    return await tryUpload(0);
  } finally {
    hideLoading();
  }
}

async function saveProfile() {
  let avatarUrl = editAvatar.value;
  if (avatarUrl && (avatarUrl.startsWith('wxfile://') || avatarUrl.includes('tmp'))) {
    const uploaded = await uploadAvatar(avatarUrl);
    if (uploaded) avatarUrl = uploaded;
    else { uni.showToast({ title: '头像上传失败', icon: 'none' }); return; }
  }
  const nickname = editNickname.value.trim();
  if (!nickname) { uni.showToast({ title: '请输入昵称', icon: 'none' }); return; }
  const ok = await auth.updateProfile({ nickname, avatar: avatarUrl } as any);
  if (ok) {
    uni.showToast({ title: '保存成功', icon: 'success' });
    editVisible.value = false;
  } else {
    uni.showToast({ title: '保存失败', icon: 'none' });
  }
}

function go(url: string) { uni.reLaunch({ url, fail: () => uni.navigateTo({ url }).catch(() => {}) }); }
function navTo(url: string) { uni.navigateTo({ url, fail: () => {} }); }
function onSwitchRole() { roleSwitchOpen.value = true; }
</script>

<style lang="scss">
.profile-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 220rpx; }
.hero {
  position: relative;
  padding: calc(88rpx + env(safe-area-inset-top)) 32rpx 60rpx;
  background: linear-gradient(135deg, #096744 0%, #0f4d2e 100%);
}
.hero-inner {
  position: relative; z-index: 2;
  display: flex; align-items: center; justify-content: space-between;
}
.user-main { display: flex; align-items: center; min-width: 0; gap: 20rpx; }
.ava {
  width: 108rpx; height: 108rpx; border-radius: 50%; overflow: hidden;
  background: rgba(255,255,255,0.3); border: 4rpx solid rgba(255,255,255,0.9);
}
.ava .img {
  width: 100%; height: 100%; display: flex; align-items: center; justify-content: center;
  color: #fff; font-weight: 800; font-size: 44rpx;
}
.meta { min-width: 0; }
.nick-row { display: flex; align-items: center; gap: 14rpx; flex-wrap: wrap; }
.nick { font-size: 36rpx; font-weight: 700; color: #fff; }
.cert-chip {
  padding: 6rpx 18rpx; border-radius: 999rpx;
  background: rgba(255,255,255,0.2); border: 1rpx solid rgba(255,255,255,0.4);
  color: #fff; font-size: 22rpx; font-weight: 600;
}
.change-row { margin-top: 12rpx; }
.change-btn {
  display: inline-block; padding: 4rpx 20rpx; border-radius: 999rpx;
  background: rgba(255,255,255,0.15); border: 1rpx solid rgba(255,255,255,0.4);
  color: #fff; font-size: 22rpx;
}
.settings-btn {
  width: 64rpx; height: 64rpx; border-radius: 50%;
  background: rgba(255,255,255,0.15);
  display: flex; align-items: center; justify-content: center;
}
.gear-icon { position: relative; width: 32rpx; height: 32rpx; }
.gear-icon view {
  position: absolute; width: 6rpx; height: 6rpx; background: #fff; border-radius: 1rpx;
}
.gear-icon view:nth-child(1) { top: 0; left: 13rpx; }
.gear-icon view:nth-child(2) { top: 13rpx; right: 0; }
.gear-icon view:nth-child(3) { bottom: 0; left: 13rpx; }
.gear-icon view:nth-child(4) { top: 13rpx; left: 0; }

.stats-card {
  margin: -24rpx 32rpx 0;
  background: #fff; border-radius: 24rpx; padding: 36rpx 0 32rpx;
  display: flex; box-shadow: $nfx-shadow;
  position: relative; z-index: 10;
}
.stat-item {
  flex: 1; display: flex; flex-direction: column; align-items: center;
  border-right: 1rpx solid #f1f5f2;
}
.stat-item:last-child { border-right: 0; }
.stat-item .n { font-size: 44rpx; font-weight: 800; color: #183d2c; }
.stat-item .n.money { color: #f59e0b; font-size: 38rpx; }
.stat-item .l { margin-top: 8rpx; font-size: 22rpx; color: #83998c; }

.menu-card {
  margin: 24rpx 32rpx 0;
  background: #fff; border-radius: 24rpx;
  overflow: hidden; box-shadow: $nfx-shadow;
}
.menu-row {
  display: flex; align-items: center; justify-content: space-between;
  padding: 28rpx 28rpx;
  border-bottom: 1rpx solid #f1f5f2;
}
.menu-row:last-child { border-bottom: 0; }
button.menu-contact {
  width: 100%; margin: 0; background: #fff; border-radius: 0;
  line-height: normal; font-size: inherit; text-align: left;
}
button.menu-contact::after { border: none; }
.menu-left { display: flex; align-items: center; gap: 20rpx; }
.menu-icon {
  width: 52rpx; height: 52rpx; border-radius: 14rpx;
  display: flex; align-items: center; justify-content: center;
}
.menu-icon.box-1 { background: #eaf6ef; }
.menu-icon.box-2 { background: #e8f1fe; }
.menu-icon.box-3 { background: #fef3e8; }
.menu-icon.box-4 { background: #fef0f0; }
.menu-icon.box-5 { background: #f0f3ff; }
.menu-icon.box-6 { background: #e8f1fe; }

.grid-icon { width: 28rpx; height: 28rpx; display: grid; grid-template-columns: 1fr 1fr; gap: 4rpx; }
.grid-icon view { background: #148653; border-radius: 3rpx; }
.card-icon { width: 28rpx; height: 20rpx; border: 3rpx solid #3b82f6; border-radius: 4rpx; position: relative; }
.card-icon::after { content: ''; position: absolute; bottom: 4rpx; left: 4rpx; width: 8rpx; height: 3rpx; background: #3b82f6; border-radius: 1rpx; }
.doc-icon { width: 22rpx; height: 28rpx; border: 3rpx solid #f59e0b; border-radius: 2rpx 6rpx 2rpx 2rpx; position: relative; }
.doc-icon::after { content: ''; position: absolute; top: 4rpx; left: 4rpx; right: 4rpx; height: 2rpx; background: #f59e0b; box-shadow: 0 6rpx 0 #f59e0b, 0 12rpx 0 #f59e0b; }
.coupon-icon { width: 30rpx; height: 18rpx; background: #f59e0b; border-radius: 3rpx; position: relative; }
.coupon-icon::before, .coupon-icon::after { content: ''; position: absolute; width: 10rpx; height: 10rpx; border-radius: 50%; background: #fff; top: 4rpx; }
.coupon-icon::before { left: -5rpx; }
.coupon-icon::after { right: -5rpx; }
.headset-icon { width: 28rpx; height: 24rpx; border: 3rpx solid #6366f1; border-bottom: none; border-radius: 16rpx 16rpx 0 0; position: relative; }
.headset-icon::after { content: ''; position: absolute; bottom: -3rpx; left: -3rpx; right: -3rpx; height: 8rpx; border: 3rpx solid #6366f1; border-top: none; border-radius: 0 0 8rpx 8rpx; }
.shield-icon { width: 26rpx; height: 28rpx; border: 3rpx solid #3b82f6; border-radius: 6rpx 6rpx 12rpx 12rpx; position: relative; }
.shield-icon::after { content: ''; position: absolute; top: 8rpx; left: 6rpx; width: 10rpx; height: 6rpx; border-left: 3rpx solid #3b82f6; border-bottom: 3rpx solid #3b82f6; transform: rotate(-45deg); }

.menu-text { font-size: 28rpx; color: $nfx-text; }
.menu-text.danger { color: #ef4444; }
.menu-emoji { width: 52rpx; font-size: 34rpx; text-align: center; }
.menu-right { display: flex; align-items: center; gap: 10rpx; }
.menu-arrow { font-size: 36rpx; color: #c9d6cf; }
.cert-badge {
  padding: 4rpx 16rpx; border-radius: 999rpx; font-size: 22rpx; font-weight: 600;
}
.cert-badge.none { background: #fff3e8; color: #f59e0b; }
.cert-badge.pending { background: #e8f1fe; color: #3b82f6; }
.cert-badge.rejected { background: #fef0f0; color: #ef4444; }
.cert-badge.approved { background: #eaf6ef; color: #148653; }

.footer-meta { padding: 40rpx 0 20rpx; text-align: center; color: $nfx-text-3; font-size: 22rpx; }
.footer-meta .dot { margin: 0 12rpx; }

.modal-mask {
  position: fixed; inset: 0; background: rgba(0,0,0,0.5); z-index: 9999;
  display: flex; align-items: center; justify-content: center; padding: 0 60rpx;
}
.modal-box {
  width: 100%; background: #fff; border-radius: 32rpx; padding: 48rpx 40rpx 32rpx;
}
.modal-title { font-size: 34rpx; font-weight: 800; color: $nfx-text; text-align: center; margin-bottom: 36rpx; }
.avatar-row { display: flex; justify-content: center; margin-bottom: 32rpx; }
.avatar-btn {
  width: 160rpx; height: 160rpx; border-radius: 50%; padding: 0; margin: 0;
  background: #f3f4f6; overflow: hidden; display: flex; align-items: center; justify-content: center;
  border: none; line-height: normal;
}
.avatar-btn::after { border: none; }
.avatar-img { width: 100%; height: 100%; border-radius: 50%; }
.avatar-placeholder { display: flex; flex-direction: column; align-items: center; color: #9ca3af; }
.avatar-placeholder .plus { font-size: 56rpx; line-height: 1; }
.avatar-placeholder .tip { font-size: 20rpx; margin-top: 8rpx; }
.field-label { font-size: 26rpx; color: $nfx-text-2; margin-bottom: 12rpx; }
.nick-input {
  width: 100%; height: 80rpx; background: #f5f7fa; border-radius: 16rpx;
  padding: 0 24rpx; font-size: 28rpx; color: $nfx-text; box-sizing: border-box;
}
.phone-row {
  display: flex; align-items: center; justify-content: space-between;
  height: 80rpx; padding: 0 24rpx; background: #f5f7fa; border-radius: 16rpx;
}
.phone-text { font-size: 28rpx; color: $nfx-text; }
.phone-empty { font-size: 28rpx; color: #9ca3af; }
.phone-btn {
  margin: 0; padding: 0 24rpx; line-height: 56rpx; height: 56rpx;
  background: #148653; color: #fff; font-size: 24rpx; border-radius: 999rpx;
}
.phone-btn::after { border: none; }
.modal-actions { display: flex; gap: 20rpx; margin-top: 40rpx; }
.btn-cancel, .btn-save {
  flex: 1; height: 84rpx; display: flex; align-items: center; justify-content: center;
  border-radius: 16rpx; font-size: 28rpx; font-weight: 600;
}
.btn-cancel { background: #f3f4f6; color: $nfx-text-2; }
.btn-save { background: #148653; color: #fff; }
</style>
