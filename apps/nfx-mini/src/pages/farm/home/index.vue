<template>
  <view class="page-root farm-home">
    <view class="hero">
      <view class="hero-top">
        <view class="hi">
          <view class="greet">{{ greet }}，{{ me?.nickname || defaultName }}</view>
          <view class="sub">
            <text v-if="me?.region">{{ me.region }} · </text>
            <text>{{ roleLabel }}</text>
          </view>
        </view>
        <view class="settings-btn" @tap="onSwitch">
          <view class="gear-icon"><view /><view /><view /><view /><view /><view /></view>
        </view>
      </view>

      <view class="publish-banner" @tap="onOpenPublish">
        <view class="banner-left">
          <view class="banner-title">一键发布作业，快速匹配飞手</view>
          <view class="banner-sub">农业飞防 · 植保巡检 · 播撒作业 · 吊运作业</view>
        </view>
        <view class="banner-btn">发布作业</view>
      </view>
    </view>

    <view class="section">
      <view class="sec-title">核心服务</view>
      <view class="service-grid">
        <view v-for="(s, i) in displayServices" :key="s.id || i" class="svc-item" @tap="onOpenPublish">
          <view :class="['svc-icon', `color-${i % 4}`]">
            <text>{{ serviceIcon(s) }}</text>
          </view>
          <view class="svc-name">{{ s.name }}</view>
        </view>
      </view>
    </view>

    <view class="section">
      <view class="sec-head">
        <view class="sec-title">附近飞手</view>
        <view class="sec-more" @tap="go('/pages/farm/pilots/index')">全部飞手 ›</view>
      </view>
      <view class="map-card">
        <map
          class="map"
          :latitude="mapCenter.lat"
          :longitude="mapCenter.lng"
          :markers="mapMarkers"
          :scale="11"
          :enable-satellite="true"
          show-location
          @markertap="onMarkerTap"
        />
        <view class="map-full-btn" @tap="onFullScreen">
          <view class="fs-icon"><view /><view /><view /><view /></view>
          <text>全屏</text>
        </view>
        <view v-if="!mapMarkers.length" class="map-empty-tip">
          <text>附近暂无飞手，飞手端开启定位后自动显示</text>
        </view>
      </view>
    </view>

    <view class="section">
      <view class="sec-head">
        <view class="sec-title">最近需求</view>
        <view class="sec-more" @tap="go('/pages/farm/orders/index')">全部订单 ›</view>
      </view>
      <view v-if="myOrders.length">
        <view
          v-for="o in myOrders.slice(0, 3)"
          :key="o.id"
          class="order-card"
          @tap="goDetail(o.id)"
        >
          <view class="oc-head">
            <text class="oc-name">{{ o.service_type || '作业服务' }}</text>
            <view :class="['oc-status', statusClass(o.status)]">{{ statusText(o.status) }}</view>
          </view>
          <view class="oc-meta">{{ o.location_name }} · {{ o.crop || '未填' }} · {{ o.acreage || 0 }}亩</view>
          <view class="oc-foot">
            <text class="oc-price">¥{{ o.price || '--' }}<text class="oc-unit">/亩</text></text>
            <text class="oc-quote-info">{{ orderActionText(o) }}</text>
            <view class="oc-cta">查看详情</view>
          </view>
        </view>
      </view>
      <view v-else class="empty-hint">暂无订单，点击发布作业创建需求</view>
    </view>

    <view class="bottom-space" />

    <NfxTabBar current="home" />
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onShow } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import { useAuthStore } from '@/stores/auth';
import { useHomeStore } from '@/stores/home';
import { request } from '@/utils/request';
import { getPilotLocation } from '@/utils/location';
import { buildNearbyMarkers, pilotByMarkerId, fetchNearbyPilots as fetchNearbyList } from '@/utils/nearby';
import { classifyOrder } from '@/types';

const auth = useAuthStore();
const home = useHomeStore();

const loading = ref(true);
const nearbyPilots = ref<any[]>([]);
const myOrders = ref<any[]>([]);
const myLoc = ref<{ latitude: number; longitude: number } | null>(null);

const me = computed(() => auth.me);
const banners = computed(() => home.banners);
const displayServices = computed(() => home.services.slice(0, 4));
const pilots = computed(() => nearbyPilots.value.length ? nearbyPilots.value : home.pilots);

const showPublishFab = computed(() => !auth.isLoggedIn || auth.isCustomer);

const defaultName = computed(() => {
  if (!auth.role) return '种植户';
  if (auth.role === 'organization') return '服务组织';
  if (auth.role === 'manager') return '管理员';
  return auth.isPilot ? '飞手' : '种植户';
});

const SERVICE_ICON_MAP: Record<string, string> = {
  '农业飞防': '🚁', '植保巡检': '🔍', '播撒作业': '🌱', '农业吊运': '⚖️',
  '测绘服务': '🗺️', '综合植保': '🛡️',
};
function serviceIcon(s: any): string {
  const raw = String(s?.icon || s?.icon_name || '').trim();
  if (raw && !/^[a-zA-Z]/.test(raw)) return raw;
  return SERVICE_ICON_MAP[s?.name] || '🌾';
}
const roleLabel = computed(() => {
  if (!auth.role) return '未登录浏览';
  if (auth.role === 'organization') return '服务组织';
  if (auth.role === 'manager') return '管理员';
  if (auth.isPilot) return '飞手身份';
  // 农户认证状态与「我的」页保持一致，依据数据库 certified 字段
  return Number(me.value?.certified || 0) === 1 ? '已认证农户' : '未认证农户';
});

const greet = computed(() => {
  const h = new Date().getHours();
  return h < 6 ? '凌晨好' : h < 11 ? '早上好' : h < 14 ? '中午好' : h < 18 ? '下午好' : '晚上好';
});

const mapMarkers = computed(() => buildNearbyMarkers(pilots.value, myLoc.value));

const mapCenter = computed(() => {
  if (myLoc.value) {
    return { lat: myLoc.value.latitude, lng: myLoc.value.longitude };
  }
  if (mapMarkers.value.length) {
    return { lat: mapMarkers.value[0].latitude, lng: mapMarkers.value[0].longitude };
  }
  return { lat: 18.25, lng: 109.51 };
});

function statusText(s: string) {
  const map: Record<string, string> = {
    pending_review: '待审核',
    pending_quote: '待报价', pending_pickup: '待接单', platform_guarantee: '平台保障',
    pending_supplement: '待补充', pending_confirm: '待确认', pending_start: '待开始',
    working: '作业中', pending_acceptance: '待验收', acceptance_failed: '验收失败',
    completed: '已完成', canceled: '已取消',
  };
  return map[s] || '处理中';
}
function statusClass(s: string) {
  if (['working'].includes(s)) return 'is-green';
  if (['completed', 'accepted'].includes(s)) return 'is-gray';
  if (['pending_review', 'pending_pickup', 'pending_quote'].includes(s)) return 'is-orange';
  return 'is-blue';
}
function orderActionText(o: any) {
  const t = classifyOrder(o);
  if (t === 'dispatch') {
    const confirmed = !['pending_pickup', 'pending_quote', 'pending_review'].includes(o.status);
    return confirmed ? '定向飞手已确认' : '定向飞手待确认';
  }
  const n = Number(o.quotes_count || 0);
  if (t === 'rush') return n ? `${n}人抢单` : '暂无抢单';
  if (t === 'quote') return n ? `${n}人报价` : '暂无报价';
  return n ? `${n}人参与` : '';
}

async function fetchNearbyPilots() {
  const loc = await getPilotLocation().catch(() => null);
  if (loc) myLoc.value = { latitude: loc.latitude, longitude: loc.longitude };
  nearbyPilots.value = await fetchNearbyList(myLoc.value);
}

// 最近需求：仅展示当前登录农户自己发布的订单
async function fetchMyOrders() {
  if (!auth.isLoggedIn || !auth.isCustomer) { myOrders.value = []; return; }
  try {
    const res = await request<{ list: any[] }>({ url: '/orders', method: 'GET', auth: true, silent: true, loading: false, data: { pageSize: 20 } });
    const rows: any[] = res?.code === 0 ? (res.data?.list || []) : [];
    const myId = auth.me?.id;
    myOrders.value = myId ? rows.filter((o) => Number(o.customer_id) === Number(myId) || Number(o.is_demo) === 1) : [];
  } catch {
    myOrders.value = [];
  }
}

async function load() {
  auth.restoreFromStorage();
  loading.value = true;
  try {
    // 先确保身份（新用户静默以农户身份登录），再拉取仅属于本人的数据
    await auth.ensureCustomer().catch(() => false);
    // 同步最新认证状态（认证文字依据数据库 certified）
    if (auth.isLoggedIn) await auth.fetchMe().catch(() => null);
    await Promise.all([
      home.refreshHome(true).catch(() => null),
      fetchNearbyPilots(),
      fetchMyOrders(),
    ]);
  } finally {
    loading.value = false;
  }
}

// onMounted 与 onShow 首次都会触发，统一走防抖调度，避免重复定位/重复请求
let loadTimer: any = null;
let hasLoaded = false;
function scheduleLoad(delay = 0) {
  clearTimeout(loadTimer);
  loadTimer = setTimeout(load, delay);
}
onMounted(() => { hasLoaded = true; scheduleLoad(0); });
onShow(() => { if (hasLoaded) scheduleLoad(400); });
async function onSwitch() { await auth.switchRole('pilot'); }
async function onOpenPublish() {
  try {
    if (auth.isLoggedIn && auth.isPilot) {
      uni.showToast({ title: '当前为飞手身份，请先切换到农场主', icon: 'none' });
      return;
    }
    if (!auth.isLoggedIn || !auth.isCustomer) {
      await auth.ensureCustomer();
    }
    uni.navigateTo({
      url: '/pages/farm/publish/index',
      fail: (e) => {
        uni.showToast({ title: '跳转失败，请重试', icon: 'none' });
        console.error('[publish] navigateTo failed:', e);
      },
    });
  } catch (e) {
    console.error('[publish] onOpenPublish error:', e);
    uni.navigateTo({ url: '/pages/farm/publish/index' });
  }
}
function onMarkerTap(e: any) {
  const p = pilotByMarkerId(pilots.value, Number(e.detail?.markerId));
  if (p && p.id) goPilotDetail(p.id);
}
function onFullScreen() {
  uni.navigateTo({
    url: `/pages/farm/nearby-map/index?lat=${myLoc.value?.latitude || ''}&lng=${myLoc.value?.longitude || ''}`,
    fail: () => {},
  });
}
function goPilotDetail(id: number) { uni.navigateTo({ url: `/pages/farm/pilot-detail/index?id=${id}`, fail: () => {} }); }
function go(url: string) { uni.reLaunch({ url, fail: () => uni.navigateTo({ url }).catch(() => {}) }); }
function goDetail(id: string) { uni.navigateTo({ url: `/pages/farm/order-detail/index?id=${id}`, fail: () => {} }); }
</script>

<style lang="scss">
.farm-home { background: $nfx-bg; min-height: 100vh; padding-bottom: 180rpx; }
.hero {
  padding: calc(88rpx + env(safe-area-inset-top)) 32rpx 48rpx;
  background: linear-gradient(135deg, #096744 0%, #0f4d2e 100%);
  color: #fff;
}
.hero-top { display: flex; align-items: center; justify-content: space-between; }
.hi { flex: 1; min-width: 0; }
.greet { font-size: 38rpx; font-weight: 700; color: #fff; }
.sub { margin-top: 8rpx; color: rgba(255,255,255,.75); font-size: 24rpx; }
.settings-btn {
  width: 64rpx; height: 64rpx; border-radius: 50%;
  background: rgba(255,255,255,.15);
  display: flex; align-items: center; justify-content: center;
}
.gear-icon {
  position: relative; width: 28rpx; height: 28rpx;
}
.gear-icon view {
  position: absolute; width: 8rpx; height: 8rpx; border-radius: 2rpx;
  background: #fff;
}
.gear-icon view:nth-child(1) { top: 0; left: 10rpx; }
.gear-icon view:nth-child(2) { top: 10rpx; right: 0; }
.gear-icon view:nth-child(3) { bottom: 0; left: 10rpx; }
.gear-icon view:nth-child(4) { top: 10rpx; left: 0; }
.gear-icon view:nth-child(5) { top: 10rpx; left: 10rpx; width: 8rpx; height: 8rpx; border-radius: 50%; background: rgba(255,255,255,.5); }

.publish-banner {
  margin-top: 36rpx;
  background: linear-gradient(135deg, rgba(255,255,255,.18), rgba(255,255,255,.08));
  border: 1rpx solid rgba(255,255,255,.25);
  border-radius: 24rpx;
  padding: 28rpx 28rpx;
  display: flex; align-items: center; justify-content: space-between; gap: 16rpx;
}
.banner-left { flex: 1; min-width: 0; }
.banner-title { font-size: 30rpx; font-weight: 700; color: #fff; }
.banner-sub { margin-top: 8rpx; font-size: 22rpx; color: rgba(255,255,255,.75); }
.banner-btn {
  flex-shrink: 0;
  padding: 16rpx 32rpx;
  background: #fff;
  color: #096744;
  border-radius: 999rpx;
  font-size: 26rpx;
  font-weight: 700;
}

.section { padding: 32rpx 32rpx 0; }
.sec-head { display: flex; align-items: center; justify-content: space-between; margin-bottom: 20rpx; }
.sec-title { font-size: 32rpx; font-weight: 700; color: $nfx-text; }
.sec-more { font-size: 24rpx; color: $nfx-text-2; }

.service-grid {
  background: #fff; border-radius: 24rpx; padding: 32rpx 16rpx;
  display: grid; grid-template-columns: repeat(4, 1fr); gap: 16rpx 0;
  box-shadow: $nfx-shadow;
}
.svc-item { display: flex; flex-direction: column; align-items: center; }
.svc-icon {
  width: 80rpx; height: 80rpx; border-radius: 24rpx;
  display: flex; align-items: center; justify-content: center;
  font-size: 36rpx;
}
.svc-icon.color-0 { background: #eaf6ef; }
.svc-icon.color-0 text { color: #148653; }
.svc-icon.color-1 { background: #e8f1fe; }
.svc-icon.color-1 text { color: #3b82f6; }
.svc-icon.color-2 { background: #fef3e8; }
.svc-icon.color-2 text { color: #f59e0b; }
.svc-icon.color-3 { background: #f2ebfe; }
.svc-icon.color-3 text { color: #8b5cf6; }
.svc-name { margin-top: 12rpx; font-size: 24rpx; color: $nfx-text; }

.map-card {
  position: relative;
  background: #fff; border-radius: 24rpx; overflow: hidden;
  box-shadow: $nfx-shadow;
}
.map { width: 100%; height: 360rpx; }
.map-full-btn {
  position: absolute; right: 20rpx; top: 20rpx;
  display: flex; align-items: center; gap: 8rpx;
  padding: 10rpx 20rpx; border-radius: 999rpx;
  background: rgba(0, 0, 0, 0.55); color: #fff; font-size: 22rpx;
}
.fs-icon { position: relative; width: 22rpx; height: 22rpx; }
.fs-icon view {
  position: absolute; width: 8rpx; height: 8rpx;
  border-color: #fff; border-style: solid; border-width: 0;
}
.fs-icon view:nth-child(1) { top: 0; left: 0; border-top-width: 3rpx; border-left-width: 3rpx; }
.fs-icon view:nth-child(2) { top: 0; right: 0; border-top-width: 3rpx; border-right-width: 3rpx; }
.fs-icon view:nth-child(3) { bottom: 0; left: 0; border-bottom-width: 3rpx; border-left-width: 3rpx; }
.fs-icon view:nth-child(4) { bottom: 0; right: 0; border-bottom-width: 3rpx; border-right-width: 3rpx; }
.map-empty-tip {
  position: absolute; left: 50%; top: 24rpx; transform: translateX(-50%);
  padding: 10rpx 24rpx; border-radius: 999rpx;
  background: rgba(0, 0, 0, 0.55); color: #fff; font-size: 22rpx;
  white-space: nowrap;
}

.order-card {
  background: #fff; border-radius: 20rpx; padding: 24rpx;
  margin-bottom: 16rpx; box-shadow: $nfx-shadow;
}
.oc-head { display: flex; align-items: center; justify-content: space-between; }
.oc-name { font-size: 28rpx; font-weight: 700; color: $nfx-text; }
.oc-status {
  padding: 6rpx 18rpx; border-radius: 999rpx; font-size: 22rpx; font-weight: 600;
}
.oc-status.is-green { background: #eaf6ef; color: #148653; }
.oc-status.is-orange { background: #fff3e8; color: #f59e0b; }
.oc-status.is-blue { background: #e8f1fe; color: #3b82f6; }
.oc-status.is-gray { background: #f1f5f2; color: #83998c; }
.oc-meta { margin-top: 12rpx; font-size: 24rpx; color: $nfx-text-2; }
.oc-foot { margin-top: 16rpx; display: flex; align-items: center; justify-content: space-between; gap: 12rpx; }
.oc-price { font-size: 36rpx; font-weight: 800; color: #f59e0b; flex-shrink: 0; }
.oc-unit { font-size: 22rpx; color: $nfx-text-3; font-weight: 400; margin-left: 2rpx; }
.oc-quote-info { font-size: 22rpx; color: #148653; flex: 1; text-align: center; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.oc-cta {
  padding: 10rpx 28rpx; background: #148653; color: #fff;
  border-radius: 999rpx; font-size: 24rpx; font-weight: 600; flex-shrink: 0;
}
.empty-hint { padding: 60rpx 0; text-align: center; color: $nfx-text-3; font-size: 26rpx; }
.bottom-space { height: 40rpx; }
</style>
