<template>
  <view class="page-root pilot-hall">
    <view class="hall-header">
      <view class="header-content">
        <view class="header-top">
          <view class="title-block">
            <text class="page-title">抢单大厅</text>
            <text class="user-sub">
              <text v-if="me?.nickname" class="user-name">{{ me.nickname }}</text>
              <text class="dot"> · </text>
              <text class="user-tip">{{ certifyText }}</text>
            </text>
          </view>
          <view class="switch-btn" @tap="onSwitch">
            <text>切换身份</text>
          </view>
        </view>
      </view>
    </view>

    <view class="stats-card">
      <view class="stat-item">
        <text class="stat-num">{{ allCount }}</text>
        <text class="stat-label">全部订单</text>
        <text class="stat-sub">大厅可查看</text>
      </view>
      <view class="stat-divider" />
      <view class="stat-item">
        <text class="stat-num">{{ rushCount }}</text>
        <text class="stat-label">一口价</text>
        <text class="stat-sub">可直接抢单</text>
      </view>
      <view class="stat-divider" />
      <view class="stat-item">
        <text class="stat-num">{{ quoteCount }}</text>
        <text class="stat-label">竞价</text>
        <text class="stat-sub">可提交报价</text>
      </view>
    </view>

    <view class="tabs-bar">
      <view
        v-for="t in TABS" :key="t.key"
        :class="['tab-item', { active: activeTab === t.key }]"
        @tap="activeTab = t.key"
      >
        <text class="tab-text">{{ t.label }}</text>
        <view class="tab-underline" />
      </view>
    </view>

    <scroll-view
      v-if="!loading || filtered.length"
      scroll-y class="list-wrap"
      :show-scrollbar="false"
      :refresher-enabled="true"
      :refresher-triggered="refreshing"
      @refresherrefresh="onRefresh"
    >
      <view v-if="filtered.length" class="list">
        <view v-if="hallNotice.text" :class="['hall-notice', hallNotice.type]">
          <text class="hall-notice-icon">{{ hallNotice.type === 'dispatch' ? '🔔' : '📢' }}</text>
          <text class="hall-notice-text">{{ hallNotice.text }}</text>
        </view>
        <view
          v-for="o in filtered"
          :key="o.id"
          class="order-card"
          @tap="onCardTap(o)"
        >
          <view class="card-head">
            <view class="card-head-left">
              <view :class="['type-tag', `tag-${classifyOrder(o)}`]">
                {{ orderTypeLabel(classifyOrder(o)) }}
              </view>
              <view :class="['status-tag', `status-${o.status}`]">{{ statusLabel(o.status) }}</view>
            </view>
            <view class="order-no">{{ o.location_name }}</view>
          </view>

          <view class="card-price" v-if="o.price && classifyOrder(o) === 'rush'">
            <text class="price-symbol">¥</text>
            <text class="price-num">{{ o.price }}</text>
          </view>
          <view class="card-price" v-else-if="o.price">
            <text class="price-symbol">¥</text>
            <text class="price-num">{{ o.price }}</text>
            <text class="price-unit">/亩</text>
          </view>
          <view class="card-price" v-else>
            <text class="price-num quote-text">竞价</text>
          </view>

          <view class="card-info">
            <text class="info-text">作物：{{ o.crop }}</text>
            <text class="info-sep">|</text>
            <text class="info-text">作业：{{ o.service_type }}</text>
            <text class="info-sep">|</text>
            <text class="info-text">面积：{{ o.acreage || 0 }}亩</text>
          </view>

          <view v-if="classifyOrder(o) === 'dispatch'" class="dispatch-tip">
            <text class="dispatch-label">定向派单</text>
            <text class="dispatch-name">定向给：{{ o.pilot_name || '指定飞手' }}</text>
          </view>

          <view class="card-foot">
            <text class="fresh-tag">{{ footLabel(o) }}</text>
            <view class="foot-actions">
              <view class="action-btn btn-plain" @tap.stop="onCardTap(o)">查看详情</view>
              <view
                v-if="canRush(o)"
                :class="['action-btn', hasActed(o.id) ? 'btn-gray' : 'btn-green']"
                @tap.stop="onRush(o)"
              >{{ hasActed(o.id) ? '已提交意向' : '立即抢单' }}</view>
              <view
                v-else-if="canQuote(o)"
                :class="['action-btn', hasActed(o.id) ? 'btn-gray' : 'btn-green']"
                @tap.stop="onQuote(o)"
              >{{ hasActed(o.id) ? '已报价' : '报价抢单' }}</view>
            </view>
          </view>
        </view>
        <view class="list-bottom">— 共 {{ filtered.length }} 条，下拉刷新获取最新 —</view>
      </view>
      <NfxEmpty v-else icon="🎯" text="暂无订单数据" desc="下拉刷新获取大厅最新订单" />
    </scroll-view>
    <view v-else class="loading-wrap">加载中…</view>

    <RoleSwitcher v-model="roleSwitchOpen" />
    <OrganizationTabBar v-if="auth.isOrganizationRole" current="" />
    <NfxTabBar v-else current="hall" />

    <view v-if="quoteOpen" class="quote-mask" @tap="onMaskTap" @touchmove.stop.prevent>
      <view class="quote-panel" @tap.stop @touchmove.stop.prevent>
        <view class="q-handle" />
        <view class="q-header">
          <text class="q-title">{{ panelTitle }}</text>
          <view class="q-close" @tap="quoteOpen = false">✕</view>
        </view>
        <view class="q-sub">{{ current?.location_name }} · {{ current?.crop }} · {{ current?.acreage || '--' }}亩</view>

        <view v-if="isRush" class="rush-tip">
          一口价：¥ {{ current?.price }}，接单即可生效
        </view>

        <view class="q-field">
          <view class="q-label">{{ isRush ? '一口价（元）' : '你的报价（元/亩）' }}</view>
          <input
            class="q-input" type="digit"
            v-model="priceStr"
            placeholder="例如：8.5"
            :disabled="isRush && !!current?.price"
            :value="isRush && current?.price ? String(current.price) : priceStr"
          />
        </view>
        <view class="q-field">
          <view class="q-label">备注（可选）</view>
          <textarea v-model="note" class="q-input q-ta" placeholder="预计到达时间 / 作业说明" maxlength="100" />
        </view>
        <view class="q-foot">
          <view class="q-cancel" @tap="quoteOpen = false">取消</view>
          <view :class="['q-submit', submitting && 'disabled']" @tap="submitQuote">
            {{ isRush ? '确认抢单' : '提交报价' }}
          </view>
        </view>
      </view>
    </view>

    <view v-if="notifyModalOpen" class="cert-mask" @tap="closeNotifyModal" @touchmove.stop.prevent>
      <view class="cert-modal" @tap.stop @touchmove.stop.prevent>
        <view class="notify-icon">🔔</view>
        <view class="cert-title">开启订单通知</view>
        <view class="cert-desc">
          开启后，新订单发布时会通过微信服务通知提醒你，即使关闭了小程序也能收到，避免错过抢单。
        </view>
        <view class="cert-actions">
          <view class="cert-btn self" @tap="closeNotifyModal">暂不开启</view>
          <view class="cert-btn assist" @tap="onEnableNotify">开启通知</view>
        </view>
      </view>
    </view>

    <view v-if="certModalOpen" class="cert-mask" @tap="closeCertModal" @touchmove.stop.prevent>
      <view class="cert-modal" :key="isCertPending ? 'pending' : 'editable'" @tap.stop @touchmove.stop.prevent>
        <template v-if="isCertPending">
          <view class="cert-title">认证资料审核中</view>
          <view class="cert-desc">你的认证资料已经提交，平台审核通过后会电话通知，当前暂不能接单。</view>
          <view class="cert-pending-only">认证资料审核中</view>
        </template>
        <template v-else>
          <view class="cert-title">{{ isCertRejected ? '认证已驳回' : '接单前请先完成飞手认证' }}</view>
          <view class="cert-desc">{{ certEditableDesc }}</view>
          <view v-if="isCertRejected && rejectReason" class="cert-tip reject-tip">
            驳回原因：{{ rejectReason }}
          </view>
          <view class="cert-tip">
            协助认证飞手会通过电话形式进行沟通，请注意接听 177 开头的海南地区手机号码。
          </view>
          <view class="cert-actions">
            <view class="cert-btn self" @tap="goSelfCertify">自行认证飞手</view>
            <button class="cert-btn assist" open-type="getPhoneNumber" @getphonenumber="onAssistCertPhone">
              协助认证飞手
            </button>
          </view>
        </template>
        <view class="cert-close" @tap="closeCertModal">稍后再说</view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onShow, onUnload } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import OrganizationTabBar from '@/components/OrganizationTabBar.vue';
import RoleSwitcher from '@/components/RoleSwitcher.vue';
import NfxEmpty from '@/components/NfxEmpty.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore, useQuotesStore } from '@/stores/orders';
import { classifyOrder, orderTypeLabel } from '@/types';
import type { OrderItem } from '@/types';
import { request } from '@/utils/request';
import { normalizeCertState } from '@/utils/pilotCert';
import { reportCurrentPilotLocation } from '@/utils/location';

const TABS = [
  { key: 'all', label: '全部' },
  { key: 'rush', label: '一口价' },
  { key: 'dispatch', label: '定向派单' },
  { key: 'quote', label: '竞价' },
] as const;

type TabKey = typeof TABS[number]['key'];

const activeTab = ref<TabKey>('all');
const loading = ref(false);
const refreshing = ref(false);

const auth = useAuthStore();
const store = useOrdersStore();
const qs = useQuotesStore();
const me = computed(() => auth.me);
const hallOrders = ref<OrderItem[]>([]);
// 抢单大厅不展示已取消 / 异常状态的订单
const HALL_HIDDEN_STATUSES = ['canceled', 'acceptance_failed'];
const orders = computed(() => hallOrders.value.filter((o) => !HALL_HIDDEN_STATUSES.includes(o.status as any)));

const certModalOpen = ref(false);
const notifyModalOpen = ref(false);
const notifyTemplateId = ref('');
const quoteOpen = ref(false);
const current = ref<OrderItem | null>(null);
const priceStr = ref('');
const note = ref('');
const submitting = ref(false);
const actedIds = ref<Set<string>>(new Set());
const pilotProfile = ref<any>(null);
const latestCertification = ref<any>(null);
const hallNotice = ref<{ text: string; type: 'default' | 'dispatch' }>({ text: '', type: 'default' });
let noticeTimer: any = null;

const allCount = computed(() => orders.value.length);
const rushCount = computed(() => orders.value.filter((o) => classifyOrder(o) === 'rush').length);
const quoteCount = computed(() => orders.value.filter((o) => classifyOrder(o) === 'quote').length);
const isCertified = computed(() => {
  const status = normalizeCertState(pilotProfile.value, latestCertification.value);
  return status === 'approved';
});
const isCertPending = computed(() => {
  return normalizeCertState(pilotProfile.value, latestCertification.value) === 'pending';
});
const isCertRejected = computed(() => normalizeCertState(pilotProfile.value, latestCertification.value) === 'rejected');
const certifyText = computed(() => {
  if (isCertified.value) return '已认证飞手';
  if (isCertPending.value) return '认证审核中';
  if (isCertRejected.value) return '认证已驳回';
  return '未认证飞手';
});
const rejectReason = computed(() => {
  return String(
    latestCertification.value?.note
    || pilotProfile.value?.certification_note
    || '',
  ).trim();
});
const certEditableDesc = computed(() => {
  if (isCertRejected.value) return '你的飞手认证未通过，请检查认证资料后重新提交认证。';
  return '一口价订单和竞价订单在接单前都需要先完成飞手认证。';
});

const filtered = computed(() => {
  if (activeTab.value === 'all') return orders.value;
  return orders.value.filter((o) => classifyOrder(o) === activeTab.value);
});

const isRush = computed(() => current.value ? classifyOrder(current.value) === 'rush' : false);
const panelTitle = computed(() => {
  if (!current.value) return '';
  return isRush.value ? '一口价抢单' : '对订单报价';
});

function hasActed(id: string) { return actedIds.value.has(id); }
function canRush(o: OrderItem) { return classifyOrder(o) === 'rush' && o.status === 'pending_pickup'; }
function canQuote(o: OrderItem) { return classifyOrder(o) === 'quote' && o.status === 'pending_quote'; }
function statusLabel(status: string) {
  const map: Record<string, string> = {
    pending_quote: '竞价中',
    pending_pickup: '待接单',
    platform_guarantee: '平台保障',
    pending_supplement: '待补充',
    pending_confirm: '待确认',
    pending_start: '待开始',
    working: '作业中',
    pending_acceptance: '待验收',
    acceptance_failed: '验收失败',
    completed: '已完成',
    canceled: '已取消',
  };
  return map[status] || '处理中';
}
function footLabel(o: OrderItem) {
  if (classifyOrder(o) === 'dispatch') return o.pilot_name ? `已定向给 ${o.pilot_name}` : '平台定向派单';
  if (o.status === 'completed') return '订单已完成';
  if (o.status === 'working') return '作业进行中';
  if (o.status === 'pending_acceptance') return '等待验收';
  if (classifyOrder(o) === 'rush') return o.quotes_count ? `${o.quotes_count} 人有意向` : '可直接抢单';
  if (classifyOrder(o) === 'quote') return o.quotes_count ? `已有 ${o.quotes_count} 人报价` : '可立即报价';
  return statusLabel(o.status);
}

function redirectTo(url: string) {
  uni.reLaunch({ url, fail: () => { uni.redirectTo({ url, fail: () => {} }); } });
}
function guardEntry() {
  auth.restoreFromStorage();
  if (!auth.role) {
    redirectTo('/pages/select-role/index');
    return false;
  }
  if (auth.role === 'customer') {
    redirectTo('/pages/farm/home/index');
    return false;
  }
  return true;
}

function showHallNotice(notice: { text: string; type: 'default' | 'dispatch' }) {
  if (!notice?.text) return;
  if (noticeTimer) clearTimeout(noticeTimer);
  hallNotice.value = notice;
  // 5 秒后自动消失，新订单发布时再次显示
  noticeTimer = setTimeout(() => {
    hallNotice.value = { text: '', type: 'default' };
    noticeTimer = null;
  }, 5000);
}

async function loadPilotProfile() {
  const res = await request<any>({ url: '/pilots/mine/profile', method: 'GET', auth: true, silent: true });
  if (res.code === 0 && res.data?.pilot) {
    pilotProfile.value = res.data.pilot;
    latestCertification.value = res.data.latest_certification || null;
  }
}

function onGlobalOrders(list: OrderItem[]) {
  hallOrders.value = Array.isArray(list) ? list : [];
}

async function syncHallData() {
  await Promise.all([
    store.refreshHall(true),
    loadPilotProfile(),
  ]);
  hallOrders.value = store.list;
}

async function load(force = false) {
  if (!guardEntry()) return;
  loading.value = true;
  try {
    await auth.ensureLogin(force).catch(() => null);
    if (auth.isPilot) reportCurrentPilotLocation('daily').catch(() => {});
    await syncHallData();
  } finally {
    loading.value = false;
  }
}

async function syncRealtime() {
  if (!guardEntry()) return;
  await auth.ensureLogin().catch(() => null);
  if (auth.isPilot) reportCurrentPilotLocation('daily').catch(() => {});
  await syncHallData();
}

async function onRefresh() {
  refreshing.value = true;
  try {
    await auth.ensureLogin(true).catch(() => null);
    await syncHallData();
  } finally {
    refreshing.value = false;
  }
}

onMounted(() => {
  load();
  uni.$on('nfx:new-order-notice', showHallNotice);
  uni.$on('nfx:orders-synced', onGlobalOrders);
});
onShow(() => {
  setTimeout(() => {
    syncRealtime().catch(() => null);
    checkOrderNotify().catch(() => null);
  }, 280);
});
onUnload(() => {
  uni.$off('nfx:new-order-notice', showHallNotice);
  uni.$off('nfx:orders-synced', onGlobalOrders);
  if (noticeTimer) clearTimeout(noticeTimer);
});

const roleSwitchOpen = ref(false);
function onSwitch() { roleSwitchOpen.value = true; }
function onCardTap(o: OrderItem) {
  uni.navigateTo({ url: `/pages/farm/order-detail/index?id=${o.id}`, fail: () => {} });
}
function onMaskTap() { quoteOpen.value = false; }
function closeCertModal() { certModalOpen.value = false; }
function closeNotifyModal() { notifyModalOpen.value = false; }

/** 每次进入抢单大厅刷新订单通知接收状态，无可用配额时引导授权 */
async function checkOrderNotify() {
  if (!auth.isPilot) return;
  const res = await request<any>({ url: '/subscribe/status', method: 'GET', auth: true, silent: true });
  if (res.code !== 0) return;
  notifyTemplateId.value = String(res.data?.template_id || '');
  notifyModalOpen.value = !!notifyTemplateId.value && Number(res.data?.remain || 0) <= 0;
}

function requestSubscribe(tmplId: string): Promise<boolean> {
  return new Promise((resolve) => {
    try {
      uni.requestSubscribeMessage({
        tmplIds: [tmplId],
        success: (r: any) => resolve(r?.[tmplId] === 'accept'),
        fail: () => resolve(false),
      });
    } catch {
      resolve(false);
    }
  });
}

async function onEnableNotify() {
  const tmplId = notifyTemplateId.value;
  notifyModalOpen.value = false;
  if (!tmplId) return;
  const accepted = await requestSubscribe(tmplId);
  if (!accepted) {
    uni.showToast({ title: '未开启通知，可在右上角「设置」中打开', icon: 'none', duration: 2500 });
    return;
  }
  await request<any>({ url: '/subscribe/grant', method: 'POST', data: { template_id: tmplId }, auth: true, silent: true });
  uni.showToast({ title: '已开启订单通知', icon: 'none' });
}
function openCertModal() { certModalOpen.value = true; }
function goSelfCertify() {
  certModalOpen.value = false;
  uni.navigateTo({ url: '/pages/pilot/certify/index', fail: () => {} });
}

async function onAssistCertPhone(e: any) {
  const code = e?.detail?.code || '';
  const errMsg = String(e?.detail?.errMsg || '');
  if (!code || (errMsg && !errMsg.includes('ok'))) {
    uni.showToast({ title: '手机号授权取消', icon: 'none' });
    return;
  }
  const phone = await auth.bindPhone(code);
  if (!phone) {
    uni.showToast({ title: '手机号授权失败', icon: 'none' });
    return;
  }
  const res = await request<any>({
    url: '/pilots/mine/certification/assist',
    method: 'POST',
    auth: true,
    data: { phone },
  });
  if (res.code === 0) {
    certModalOpen.value = false;
    uni.showToast({ title: '已提交协助认证', icon: 'success' });
    await loadPilotProfile();
  }
}

function openQuote(o: OrderItem, prefillPrice = '') {
  if (!auth.isLoggedIn) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  if (hasActed(o.id)) return;
  current.value = o;
  priceStr.value = prefillPrice;
  note.value = '';
  quoteOpen.value = true;
}

function ensureCertified() {
  if (isCertified.value) return true;
  openCertModal();
  return false;
}

function onQuote(o: OrderItem) {
  if (hasActed(o.id)) return;
  if (!ensureCertified()) return;
  openQuote(o);
}

function onRush(o: OrderItem) {
  if (hasActed(o.id)) return;
  if (!ensureCertified()) return;
  if (typeof o.price === 'number' && o.price > 0) openQuote(o, String(o.price));
  else openQuote(o);
}

async function submitQuote() {
  if (submitting.value || !current.value) return;
  let price = Number(priceStr.value);
  if (isRush.value && typeof current.value.price === 'number' && current.value.price > 0) {
    price = current.value.price;
  }
  if (!price || price <= 0) {
    uni.showToast({ title: '请输入正确报价', icon: 'none' });
    return;
  }
  if (!auth.me) {
    uni.showToast({ title: '请先登录', icon: 'none' });
    return;
  }
  submitting.value = true;
  try {
    const ok = await qs.submit({
      order_id: current.value.id,
      pilot_id: auth.me.id,
      pilot_name: auth.me.nickname || auth.me.phone || `飞手${auth.me.id}`,
      price,
      note: note.value || undefined,
      arrival_hint: note.value || undefined,
      type_label: isRush.value ? '一口价抢单' : '报价',
      score: '4.8',
    });
    if (ok != null) {
      actedIds.value.add(current.value.id);
      uni.showToast({ title: isRush.value ? '已提交意向，等待确认' : '报价提交成功', icon: 'success' });
      quoteOpen.value = false;
      setTimeout(() => store.refreshHall(true), 500);
    }
  } finally {
    submitting.value = false;
  }
}
</script>

<style lang="scss">
.pilot-hall {
  background: $nfx-bg;
  min-height: 100vh;
  padding-bottom: 180rpx;
}

.hall-header {
  background: linear-gradient(120deg, #096744 0%, #14a66b 100%);
  padding: calc(88rpx + env(safe-area-inset-top)) 32rpx 80rpx;
}
.header-content { position: relative; }
.header-top {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
}
.title-block { display: flex; flex-direction: column; }
.page-title {
  font-size: 52rpx;
  font-weight: 800;
  color: #fff;
  letter-spacing: 2rpx;
}
.user-sub {
  margin-top: 10rpx;
  font-size: 26rpx;
  color: rgba(255,255,255,0.85);
}
.user-name { font-weight: 600; }
.dot { margin: 0 4rpx; }
.switch-btn {
  padding: 12rpx 28rpx;
  background: rgba(255,255,255,0.2);
  color: #fff;
  border-radius: 999rpx;
  font-size: 24rpx;
  font-weight: 600;
  backdrop-filter: blur(10rpx);
}

.stats-card {
  margin: -50rpx 32rpx 0;
  background: #fff;
  border-radius: 24rpx;
  padding: 32rpx 0;
  border: 1rpx solid $nfx-border;
  box-shadow: $nfx-shadow;
  display: flex;
  align-items: center;
  position: relative;
  z-index: 2;
}
.stat-item {
  flex: 1;
  display: flex;
  flex-direction: column;
  align-items: center;
}
.stat-divider {
  width: 1rpx;
  height: 60rpx;
  background: #f0f0f0;
}
.stat-num {
  font-size: 48rpx;
  font-weight: 800;
  color: #148653;
  line-height: 1.1;
}
.stat-label {
  margin-top: 8rpx;
  font-size: 26rpx;
  color: #183d2c;
  font-weight: 600;
}
.stat-sub {
  margin-top: 2rpx;
  font-size: 22rpx;
  color: #83998c;
}

.tabs-bar {
  margin: 24rpx 32rpx 0;
  display: flex;
  background: #fff;
  border-radius: 20rpx;
  border: 1rpx solid $nfx-border;
  padding: 0 16rpx;
  box-shadow: $nfx-shadow;
}
.tab-item {
  flex: 1;
  padding: 24rpx 0;
  display: flex;
  flex-direction: column;
  align-items: center;
  position: relative;
}
.tab-text {
  font-size: 28rpx;
  color: #6b7c70;
  font-weight: 500;
}
.tab-item.active .tab-text {
  color: #148653;
  font-weight: 700;
}
.tab-underline {
  position: absolute;
  bottom: 12rpx;
  width: 40rpx;
  height: 6rpx;
  background: #148653;
  border-radius: 3rpx;
  opacity: 0;
  transition: opacity 0.2s;
}
.tab-item.active .tab-underline { opacity: 1; }

.list-wrap {
  height: calc(100vh - 600rpx);
  padding: 20rpx 0 40rpx;
  box-sizing: border-box;
}
.list {
  display: flex;
  flex-direction: column;
  gap: 20rpx;
  padding: 0 32rpx;
  box-sizing: border-box;
}
.hall-notice {
  display: flex;
  align-items: center;
  gap: 12rpx;
  min-height: 76rpx;
  padding: 0 22rpx;
  border-radius: 18rpx;
  color: #fff;
  font-size: 26rpx;
  font-weight: 700;
  box-shadow: 0 10rpx 24rpx rgba(15, 156, 88, 0.18);
}
.hall-notice.default {
  background: linear-gradient(135deg, #14a66b, #148653);
}
.hall-notice.dispatch {
  background: linear-gradient(135deg, #ef4444, #f97316);
  box-shadow: 0 10rpx 24rpx rgba(239, 68, 68, 0.18);
}
.hall-notice-icon {
  font-size: 28rpx;
}
.hall-notice-text {
  flex: 1;
  line-height: 1.5;
}

.order-card {
  background: #fff;
  border-radius: 24rpx;
  padding: 28rpx;
  border: 1rpx solid $nfx-border;
  box-sizing: border-box;
  box-shadow: $nfx-shadow;
  width: 100%;
}

.card-head {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 12rpx;
}
.card-head-left {
  display: flex;
  align-items: center;
  gap: 10rpx;
  flex-wrap: wrap;
}
.type-tag,
.status-tag {
  padding: 6rpx 18rpx;
  border-radius: 8rpx;
  font-size: 22rpx;
  font-weight: 600;
}
.tag-dispatch { background: #eef2ff; color: #4f46e5; }
.tag-rush { background: #ecfdf5; color: #148653; }
.tag-quote { background: #dcfce7; color: #15803d; }
.tag-unknown { background: #f3f4f6; color: #6b7280; }
.status-pending_quote,
.status-pending_pickup,
.status-pending_confirm,
.status-pending_start,
.status-pending_acceptance { background: #fef3c7; color: #d97706; }
.status-working { background: #dcfce7; color: #16a34a; }
.status-platform_guarantee,
.status-pending_supplement { background: #dbeafe; color: #2563eb; }
.status-acceptance_failed,
.status-canceled { background: #fee2e2; color: #dc2626; }
.status-completed { background: #e5e7eb; color: #374151; }
.order-no {
  font-size: 28rpx;
  color: #183d2c;
  font-weight: 700;
  flex: 1;
  text-align: right;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-price {
  margin-top: 16rpx;
  display: flex;
  align-items: baseline;
}
.price-symbol {
  font-size: 30rpx;
  color: #f59e0b;
  font-weight: 700;
}
.price-num {
  font-size: 60rpx;
  color: #f59e0b;
  font-weight: 800;
  line-height: 1;
  margin: 0 4rpx;
}
.price-unit {
  font-size: 26rpx;
  color: #83998c;
  font-weight: 500;
}
.quote-text {
  color: #148653;
  font-size: 40rpx;
}

.card-info {
  margin-top: 16rpx;
  display: flex;
  align-items: center;
  flex-wrap: wrap;
}
.info-text { font-size: 26rpx; color: #6b7c70; }
.info-sep { margin: 0 12rpx; color: #e7efea; font-size: 24rpx; }

.dispatch-tip {
  margin-top: 18rpx;
  padding: 18rpx 20rpx;
  border-radius: 16rpx;
  background: #eef2ff;
  display: flex;
  align-items: center;
  gap: 12rpx;
}
.dispatch-label {
  padding: 6rpx 14rpx;
  border-radius: 999rpx;
  background: #4f46e5;
  color: #fff;
  font-size: 22rpx;
  font-weight: 700;
}
.dispatch-name {
  flex: 1;
  color: #4338ca;
  font-size: 26rpx;
  font-weight: 600;
}

.card-foot {
  margin-top: 20rpx;
  padding-top: 20rpx;
  border-top: 1rpx solid #f1f5f2;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 16rpx;
}
.fresh-tag {
  flex: 1;
  font-size: 24rpx;
  color: #83998c;
}
.foot-actions { display: flex; align-items: center; gap: 14rpx; }
.action-btn {
  padding: 14rpx 28rpx;
  border-radius: 12rpx;
  font-size: 26rpx;
  font-weight: 600;
  color: #fff;
}
.btn-green {
  background: #128653;
  box-shadow: 0 4rpx 12rpx rgba(15,156,88,0.2);
}
.btn-gray {
  background: #d1d5db;
  color: #fff;
  box-shadow: none;
}
.btn-plain {
  background: #edf5f0;
  color: #168451;
}

.loading-wrap { padding: 120rpx 0; text-align: center; color: #83998c; }
.list-bottom {
  padding: 30rpx 0 10rpx;
  text-align: center;
  color: #b5c4ba;
  font-size: 22rpx;
}

.quote-mask,
.cert-mask {
  position: fixed;
  inset: 0;
  background: rgba(0,0,0,0.5);
  z-index: 999;
}
.quote-mask {
  display: flex;
  align-items: flex-end;
}
.quote-panel {
  width: 100%;
  background: #fff;
  border-top-left-radius: 32rpx;
  border-top-right-radius: 32rpx;
  padding: 16rpx 32rpx calc(40rpx + env(safe-area-inset-bottom));
}
.q-handle {
  width: 64rpx;
  height: 8rpx;
  background: #e5e5e5;
  border-radius: 4rpx;
  margin: 0 auto 24rpx;
}
.q-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.q-title { font-size: 34rpx; font-weight: 800; color: #183d2c; }
.q-close {
  width: 56rpx;
  height: 56rpx;
  line-height: 56rpx;
  text-align: center;
  color: #83998c;
  font-size: 32rpx;
}
.q-sub { margin-top: 10rpx; color: #83998c; font-size: 24rpx; }
.rush-tip {
  margin-top: 24rpx;
  padding: 20rpx 24rpx;
  background: #eaf6ef;
  color: #15834f;
  border-radius: 16rpx;
  font-size: 26rpx;
  font-weight: 600;
}
.q-field { margin-top: 28rpx; }
.q-label { font-size: 26rpx; color: #183d2c; margin-bottom: 14rpx; font-weight: 600; }
.q-input {
  width: 100%;
  height: 88rpx;
  border: 1rpx solid #e7efea;
  border-radius: 16rpx;
  padding: 0 24rpx;
  font-size: 30rpx;
  background: #f5f9f7;
  color: #183d2c;
  box-sizing: border-box;
}
.q-input:disabled { background: #f1f5f2; color: #83998c; }
.q-ta {
  height: 180rpx;
  min-height: 180rpx;
  padding: 20rpx 24rpx;
  line-height: 1.6;
}
.q-foot { display: flex; gap: 20rpx; margin-top: 40rpx; }
.q-cancel,
.q-submit {
  height: 92rpx;
  line-height: 92rpx;
  text-align: center;
  border-radius: 12rpx;
  font-size: 30rpx;
}
.q-cancel {
  flex: 1;
  background: #edf5f0;
  color: #168451;
  font-weight: 600;
}
.q-submit {
  flex: 2;
  background: #128653;
  color: #fff;
  font-weight: 700;
  box-shadow: 0 8rpx 20rpx rgba(15,156,88,0.2);
}
.q-submit.disabled { opacity: 0.5; }

.cert-mask {
  display: flex;
  align-items: center;
  justify-content: center;
  padding: 0 48rpx;
}
.cert-modal {
  width: 100%;
  background: #fff;
  border-radius: 28rpx;
  padding: 42rpx 34rpx 30rpx;
  text-align: center;
}
.cert-title { font-size: 34rpx; font-weight: 800; color: #183d2c; }
.cert-desc { margin-top: 14rpx; color: #6b7c70; font-size: 26rpx; line-height: 1.7; }
.cert-tip {
  margin-top: 18rpx;
  padding: 18rpx 20rpx;
  border-radius: 16rpx;
  background: #fff7ed;
  color: #9a3412;
  font-size: 22rpx;
  line-height: 1.7;
  text-align: left;
}
.reject-tip {
  background: #fee2e2;
  color: #991b1b;
}
.cert-actions {
  margin-top: 28rpx;
  display: flex;
  gap: 16rpx;
}
.cert-pending-only {
  margin-top: 28rpx;
  height: 92rpx;
  line-height: 92rpx;
  text-align: center;
  border-radius: 12rpx;
  background: #edf5f0;
  color: #168451;
  font-size: 28rpx;
  font-weight: 700;
}
.cert-btn {
  flex: 1;
  height: 92rpx;
  line-height: 92rpx;
  text-align: center;
  border-radius: 12rpx;
  font-size: 28rpx;
  font-weight: 700;
  border: none;
  padding: 0;
}
.cert-btn::after { border: none; }
.cert-btn.self { background: #edf5f0; color: #168451; }
.cert-btn.assist { background: #128653; color: #fff; }
.cert-close { margin-top: 22rpx; font-size: 24rpx; color: #83998c; }
.notify-icon { font-size: 64rpx; line-height: 1; margin-bottom: 18rpx; }
</style>
