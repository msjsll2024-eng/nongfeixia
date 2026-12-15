<template>
  <OrganizationTabBar v-if="auth.isOrganizationRole" current="" />
  <view v-else class="nfx-tabbar">
    <view class="tabbar-inner">
      <view
        v-for="t in tabs"
        :key="t.key"
        :class="['tabbar-item', { active: activeKey === t.key }, t.key === 'publish' && 'is-publish']"
        @tap="onTap(t)"
      >
        <template v-if="t.key === 'publish'">
          <view class="publish-btn">
            <text class="publish-plus">＋</text>
          </view>
          <text class="publish-label">{{ t.label }}</text>
        </template>
        <template v-else>
          <view :class="['t-icon', `icon-${t.key}`]"><view /><view /><view /><view /></view>
          <view class="t-label">{{ t.label }}</view>
        </template>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed } from 'vue';
import OrganizationTabBar from './OrganizationTabBar.vue';
import { useAuthStore } from '@/stores/auth';
import { request } from '@/utils/request';
import { normalizeCertState, extractRejectReason, promptPilotCertGuide } from '@/utils/pilotCert';

const props = defineProps<{
  current: string;
}>();
const emit = defineEmits<{ (e: 'change', key: string): void }>();

const auth = useAuthStore();

const farmTabs = [
  { key: 'home', label: '首页', path: '/pages/farm/home/index' },
  { key: 'orders', label: '订单', path: '/pages/farm/orders/index' },
  { key: 'publish', label: '发布' },
  { key: 'monitor', label: '监管', path: '/pages/farm/monitor/index' },
  { key: 'profile', label: '我的', path: '/pages/profile/index' },
];
const pilotTabs = [
  { key: 'hall', label: '抢单', path: '/pages/pilot/hall/index' },
  { key: 'work', label: '任务', path: '/pages/pilot/work/index' },
  { key: 'profile', label: '我的', path: '/pages/profile/index' },
];

const tabs = computed(() => (auth.isPilot ? pilotTabs : farmTabs));
const activeKey = computed(() => props.current || tabs.value[0].key);

async function onTap(t: any) {
  if (t.key === 'publish') {
    auth.restoreFromStorage();
    if (auth.isLoggedIn && auth.isPilot) {
      uni.showToast({ title: '请切换到农场主身份后发布', icon: 'none' });
      return;
    }
    // 新用户默认以农户身份进入，可直接发单
    if (!auth.isLoggedIn || !auth.isCustomer) {
      const ok = await auth.ensureCustomer();
      if (!ok) { uni.showToast({ title: '网络异常，请稍后重试', icon: 'none' }); return; }
    }
    uni.navigateTo({ url: '/pages/farm/publish/index' });
    return;
  }
  if (auth.isPilot && t.key === 'work') {
    request<any>({ url: '/pilots/mine/profile', method: 'GET', auth: true, silent: true, loading: false }).then((res) => {
      const profile = res.data?.pilot;
      const latest = res.data?.latest_certification;
      const state = normalizeCertState(profile, latest);
      if (state !== 'approved') {
        promptPilotCertGuide(state, extractRejectReason(profile, latest));
        return;
      }
      emit('change', t.key);
      uni.switchTab({ url: t.path, fail: () => { uni.reLaunch({ url: t.path }); } });
    }).catch(() => {
      promptPilotCertGuide('none');
    });
    return;
  }
  emit('change', t.key);
  if (t.path) {
    uni.switchTab({ url: t.path, fail: () => { uni.reLaunch({ url: t.path }); } });
  }
}
</script>

<style lang="scss">
.nfx-tabbar {
  position: fixed;
  left: 0; right: 0; bottom: 0;
  background: #ffffff;
  border-top: 1rpx solid #e6eeea;
  padding-bottom: env(safe-area-inset-bottom);
  z-index: 98;
}
.tabbar-inner { display: flex; height: 118rpx; align-items: flex-start; padding-top: 10rpx; }
.tabbar-item {
  flex: 1;
  display: flex; flex-direction: column; align-items: center; justify-content: flex-start;
  color: #93a59b;
  gap: 6rpx;
  font-size: 22rpx;
}
.tabbar-item.active { color: #0b8754; font-weight: 600; }
.tabbar-item.is-publish {
  position: relative;
}
.publish-btn {
  width: 84rpx; height: 84rpx; border-radius: 50%;
  background: linear-gradient(135deg, #14a66b 0%, #148653 100%);
  box-shadow: 0 8rpx 20rpx rgba(25,181,107,0.35);
  display: flex; align-items: center; justify-content: center;
  margin-top: -26rpx;
}
.publish-plus { color: #fff; font-size: 48rpx; line-height: 1; font-weight: 300; }
.publish-label { font-size: 22rpx; color: #0b8754; font-weight: 600; margin-top: 4rpx; }

.t-icon {
  width: 34rpx; height: 34rpx;
  display: grid; grid-template-columns: 1fr 1fr; gap: 5rpx;
}
.t-icon view { border: 2rpx solid currentColor; border-radius: 3rpx; }

.t-icon.icon-home {
  display: grid; grid-template-columns: 1fr 1fr; gap: 5rpx;
}
.t-icon.icon-orders {
  border: 2rpx solid currentColor; padding: 5rpx;
  grid-template-columns: 1fr; gap: 4rpx; border-radius: 3rpx;
}
.t-icon.icon-orders view { border-width: 1rpx; }
.t-icon.icon-monitor {
  display: flex; align-items: center; justify-content: center;
  border: 2rpx solid currentColor; border-radius: 50%;
}
.t-icon.icon-monitor view { display: none; }
.t-icon.icon-monitor view:first-child {
  display: block; width: 14rpx; height: 14rpx; border-radius: 50%;
  border-width: 2rpx;
}
.t-icon.icon-profile {
  display: block; border: 2rpx solid currentColor; border-radius: 50%; padding: 6rpx;
}
.t-icon.icon-profile view { display: none; }
.t-icon.icon-profile view:first-child {
  display: block; height: 12rpx; width: 12rpx; border-radius: 50%; margin: auto;
}
.t-icon.icon-hall {
  display: flex; align-items: center; justify-content: center;
  border: 2rpx solid currentColor; border-radius: 50%;
}
.t-icon.icon-hall view { display: none; }
.t-icon.icon-hall view:first-child {
  display: block; width: 10rpx; height: 10rpx; border-radius: 50%;
  background: currentColor; border: none;
}
.t-icon.icon-work {
  display: grid; grid-template-columns: 1fr 1fr; gap: 5rpx;
}
.t-icon.icon-work view { border-radius: 50%; }

.t-label { font-size: 22rpx; }
</style>
