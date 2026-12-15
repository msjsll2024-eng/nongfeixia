<template>
  <view class="page-root order-detail-page">
    <view v-if="loading" class="wrap"><view class="loading">加载中…</view></view>
    <template v-else-if="order">
      <view class="map-card">
        <view class="map-header">
          <text class="map-title">📍 作业位置</text>
          <text class="map-loc">{{ order.location_name }}</text>
        </view>
        <view class="map-wrap">
          <map
            v-if="hasMap"
            class="map"
            :longitude="mapCenter.lng"
            :latitude="mapCenter.lat"
            :scale="16"
            :include-points="mapIncludePoints"
            :markers="mapMarkers"
            :polygons="mapPolygons"
            :enable-3D="false"
            :show-compass="false"
            :enable-satellite="true"
          />
          <view v-else class="map-placeholder">
            <text class="ph-ico">🗺️</text>
            <text class="ph-text">未设置地图位置</text>
          </view>
          <view v-if="hasMap" class="map-full-btn" @tap="onFullScreen">
            <text>全屏</text>
          </view>
        </view>
        <view v-if="coordInfo" class="coord-bar">
          <text class="coord-item">中心：{{ coordInfo }}</text>
          <text v-if="markersInfo" class="coord-item">标记：{{ markersInfo }}</text>
        </view>
        <view v-if="hasMap" class="nav-btn" @tap="onNavigate">
          <text class="nav-ico">🧭</text>
          <text class="nav-text">导航到此地</text>
        </view>
      </view>

      <view v-if="mapFullscreen" class="fullscreen-map-mask" @tap="onCloseFull">
        <view class="fullscreen-map" @tap.stop>
          <map
            class="fs-map"
            :longitude="mapCenter.lng"
            :latitude="mapCenter.lat"
            :scale="16"
            :include-points="mapIncludePoints"
            :markers="mapMarkers"
            :polygons="mapPolygons"
            :enable-3D="false"
            :show-compass="true"
            :enable-satellite="true"
            :show-location="true"
          />
          <view class="fs-close" @tap="onCloseFull">✕</view>
          <view class="fs-nav-btn" @tap="onNavigate">
            <text class="nav-ico">🧭</text>
            <text class="nav-text">导航到此地</text>
          </view>
        </view>
      </view>

      <view class="h-card">
        <view class="row1">
          <view class="left-pills">
            <StatusPill :status="order.status" />
            <view :class="['type-pill', `type-${orderType}`]">
              {{ orderTypeLabel(orderType) }}
            </view>
          </view>
          <view v-if="finalPrice" class="price-big">
            <text class="sym">¥</text>
            <text class="num">{{ finalPrice }}</text>
            <text v-if="orderType !== 'rush'" class="unit">/亩</text>
          </view>
        </view>
        <view v-if="orderType === 'dispatch'" class="dispatch-row">
          🎯 定向派单给：<text class="name">{{ order.pilot_name || '指定飞手' }}</text>
          <text v-if="order.featured" class="feat-chip">平台推荐</text>
        </view>
        <view class="info-grid">
          <view class="info-cell">
            <text class="info-k">作物</text>
            <text class="info-v">{{ order.crop }}</text>
          </view>
          <view class="info-cell">
            <text class="info-k">服务类型</text>
            <text class="info-v">{{ order.service_type }}</text>
          </view>
          <view class="info-cell">
            <text class="info-k">面积</text>
            <text class="info-v strong">{{ order.acreage || 0 }} 亩</text>
          </view>
          <view class="info-cell">
            <text class="info-k">价格</text>
            <text class="info-v" v-if="finalPrice && orderType === 'rush'">¥{{ finalPrice }}</text>
            <text class="info-v" v-else-if="finalPrice">¥{{ finalPrice }}/亩</text>
            <text class="info-v gray" v-else-if="orderType === 'quote'">飞手报价</text>
          </view>
          <view v-if="order.expected_work_date" class="info-cell">
            <text class="info-k">期望作业时间</text>
            <text class="info-v">{{ order.expected_work_date }}</text>
          </view>
        </view>
      </view>

      <view v-if="order.note || order.customer_requirement || order.voice_url" class="desc-card">
        <view v-if="order.note" class="desc-block">
          <view class="desc-head">
            <text class="desc-ico">📝</text>
            <text class="desc-title">任务描述</text>
          </view>
          <text class="desc-text">{{ order.note }}</text>
        </view>
        <view v-if="order.customer_requirement" class="desc-block">
          <view class="desc-head">
            <text class="desc-ico">🎯</text>
            <text class="desc-title">客户要求</text>
          </view>
          <text class="desc-text">{{ order.customer_requirement }}</text>
        </view>
        <view v-if="order.voice_url" class="voice-play" @tap="playVoice">
          <text class="voice-play-icon">{{ voicePlaying ? 'Ⅱ' : '▶' }}</text>
          {{ voicePlaying ? '正在播放语音原件' : '播放语音原件' }}
        </view>
      </view>

      <view v-if="orderType !== 'rush' || quotes.length" class="quotes-card">
        <view class="qhead">
          <text class="qtitle">{{ orderType === 'quote' ? '飞手报价（竞价对比）' : orderType === 'dispatch' ? '派单报价信息' : '订单报价' }}</text>
          <text class="qsub">共 {{ quotes.length }} 条</text>
        </view>
        <view v-if="quotes.length" class="qlist">
          <view v-for="q in quotes" :key="q.id" class="qrow">
            <view class="qmain">
              <view class="qn">
                <text class="qname">{{ maskPilotName(q.pilot_name) || '飞手 ' + q.id }}</text>
                <view v-if="q.is_won" class="won-chip">✓ 已中标</view>
              </view>
              <view class="qmeta">
                <text v-if="q.type_label" class="qm">{{ q.type_label }}</text>
                <text v-if="q.distance" class="qm">{{ q.distance }}</text>
                <text v-if="q.score" class="qm">评分 {{ q.score }}</text>
                <text v-if="q.arrival_hint" class="qm">{{ q.arrival_hint }}</text>
              </view>
              <view v-if="(q.tags||[]).length" class="qtags">
                <text v-for="tg in q.tags" :key="tg" class="qtag">{{ tg }}</text>
              </view>
            </view>
            <view class="qright">
              <view class="qprice">¥{{ q.price }}<text class="u">/亩</text></view>
              <view v-if="canWin(q)" class="win-btn" @tap="onWin(q)">确认中标</view>
            </view>
          </view>
        </view>
        <view v-else class="empty">
          <NfxEmpty
            icon="💰"
            text="暂无报价"
            :desc="orderType === 'quote' ? '等待飞手报价，预计10分钟内会有匹配' : '一口价订单可由飞手直接抢单'"
          />
        </view>
      </view>

      <view v-if="report" class="report-card">
        <view class="r-head">
          <view class="r-title">📑 作业报告</view>
          <view class="r-no">编号 {{ report.report_no }}</view>
        </view>
        <view class="r-grid">
          <view class="r-g-item" v-for="(v, k) in report.trace_grid" :key="k">
            <text class="g-k">{{ k }}</text>
            <text class="g-v">{{ v }}</text>
          </view>
        </view>
        <view class="r-timeline">
          <view class="step" v-for="(s, idx) in report.timeline" :key="idx">
            <view class="dot" />
            <view class="line" v-if="idx < report.timeline.length - 1" />
            <view class="s-main">
              <view class="s-title">{{ s.title }}</view>
              <view class="s-time">{{ s.time }}</view>
              <view class="s-desc">{{ s.desc }}</view>
            </view>
          </view>
        </view>
        <view v-if="report.conclusion" class="r-conclusion">
          <text class="k">平台结论：</text><text class="v">{{ report.conclusion }}</text>
        </view>
        <view class="r-actions">
          <view class="r-btn" @tap="goReport">查看完整报告</view>
        </view>
      </view>

      <view v-if="rejectReason" class="reject-card">
        <text class="rej-ico">⚠️</text>
        <view class="rej-body">
          <text class="rej-title">验收失败，需重新作业</text>
          <text class="rej-reason">{{ rejectReason }}</text>
        </view>
      </view>

      <view class="action-bar">
        <view v-if="canCancel" class="btn btn-ghost" @tap="onCancel">取消订单</view>
        <view
          v-if="canAccept"
          class="btn btn-main"
          @tap="onAccept"
        >验收通过 ✅</view>
        <view
          v-else-if="canStartWork && isPilot"
          class="btn btn-main"
          @tap="onStartWork"
        >开始作业 🚁</view>
        <view
          v-else-if="canMonitor && isPilot"
          class="btn btn-main"
          @tap="onMonitor"
        >作业监测 📡</view>
        <view
          v-else-if="canRework && isPilot"
          class="btn btn-main"
          @tap="onRework"
        >重新准备 🔧</view>
        <view
          v-else-if="orderType === 'dispatch' && isPilot && pilotAccepted"
          class="btn btn-done"
        >已接单</view>
        <view
          v-else-if="canAcceptDirect && isPilot && orderType === 'dispatch'"
          class="btn btn-main"
          @tap="onAcceptDirect"
        >确认接单 ✅</view>
        <view
          v-else-if="orderType === 'rush' && isPilot && pilotQuoted"
          class="btn btn-done"
        >已提交意向</view>
        <view
          v-else-if="canPickup && isPilot && orderType === 'rush'"
          class="btn btn-main"
          @tap="onRushPickup"
        >一口价抢单 ✅</view>
        <view
          v-else-if="orderType === 'quote' && isPilot && pilotQuoted"
          class="btn btn-done"
        >已报价</view>
        <view
          v-else-if="canPickup && isPilot && orderType === 'quote'"
          class="btn btn-main"
          @tap="onQuotePickup"
        >报价抢单 ✅</view>
      </view>
    </template>
    <view v-else class="wrap not-found">
      <NfxEmpty icon="🔍" text="订单不存在或已被删除" />
    </view>

    <NfxTabBar v-if="isCustomer" current="orders" />
    <NfxTabBar v-else current="hall" />

    <view v-if="quoteOpen" class="q-mask" @tap="quoteOpen = false">
      <view class="q-sheet" @tap.stop>
        <view class="q-head">
          <text class="q-title">报价抢单</text>
          <text class="q-close" @tap="quoteOpen = false">✕</text>
        </view>
        <view class="q-sub">{{ order?.location_name }} · {{ order?.crop }} · {{ order?.acreage || '--' }}亩</view>
        <view class="q-field">
          <view class="q-label">你的报价（元/亩）</view>
          <input class="q-input" type="digit" v-model="priceStr" placeholder="例如：8.5" />
        </view>
        <view class="q-field">
          <view class="q-label">备注（选填）</view>
          <input class="q-input" v-model="note" placeholder="到达时间、作业说明等" />
        </view>
        <view class="q-actions">
          <view class="q-btn q-cancel" @tap="quoteOpen = false">取消</view>
          <view class="q-btn q-ok" @tap="submitQuote">提交报价</view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onLoad, onShow, onUnload } from '@dcloudio/uni-app';
import NfxTabBar from '@/components/NfxTabBar.vue';
import NfxEmpty from '@/components/NfxEmpty.vue';
import StatusPill from '@/components/StatusPill.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore, useQuotesStore } from '@/stores/orders';
import { useReportsStore } from '@/stores/reports';
import { classifyOrder, normalizeMarkers, normalizePolygons, orderTypeLabel } from '@/types';
import { showLoading, hideLoading } from '@/utils/loading';
import { fullUrl } from '@/utils/request';
import type { OrderItem, QuoteItem, ReportItem } from '@/types';

const auth = useAuthStore();
const orders = useOrdersStore();
const qs = useQuotesStore();
const reports = useReportsStore();

const orderId = ref('');
const order = ref<OrderItem | null>(null);
const quotes = ref<QuoteItem[]>([]);
const report = ref<ReportItem | null>(null);
const voicePlaying = ref(false);
let voicePlayer: any = null;
const loading = ref(false);
const quoteOpen = ref(false);
const priceStr = ref('');
const note = ref('');
const mapFullscreen = ref(false);

const onFullScreen = () => { mapFullscreen.value = true; };
const onCloseFull = () => { mapFullscreen.value = false; };
const onNavigate = () => {
  const c = mapCenter.value;
  const name = order.value?.location_name || '作业位置';
  uni.openLocation({
    latitude: c.lat,
    longitude: c.lng,
    name,
    address: name,
    scale: 16,
  });
};
const isCustomer = computed(() => auth.isCustomer);
const isPilot = computed(() => auth.isPilot);
const isOwner = computed(() => {
  const o = order.value;
  if (!o || !auth.me) return false;
  const cid = o.customer_id ?? (o as any).customerId;
  return cid != null && Number(cid) === Number(auth.me.id);
});

const orderType = computed(() => order.value ? classifyOrder(order.value) : 'unknown');
const finalPrice = computed(() => {
  const o = order.value;
  if (!o) return 0;
  if (typeof o.selected_quote_price === 'number') return o.selected_quote_price;
  if (typeof o.price === 'number') return o.price;
  return 0;
});

const markers = computed(() => {
  if (!order.value) return [];
  const arr = normalizeMarkers(order.value.location_markers);
  if (arr.length) return arr;
  const lng = order.value.location_longitude ?? order.value.location_lng ?? order.value.longitude;
  const lat = order.value.location_latitude ?? order.value.location_lat ?? order.value.latitude;
  if (lng && lat) return [{ lng, lat, name: order.value.location_name }];
  return [];
});

const polygons = computed(() => {
  if (!order.value) return [] as { lng: number; lat: number }[][];
  const arr = normalizePolygons(order.value.location_polygons);
  if (arr.length) return arr;
  const single = normalizeMarkers(order.value.location_polygon);
  return single.length ? [single] : [];
});

const mapCenter = computed(() => {
  const m = markers.value;
  if (m.length) return { lng: m[0].lng, lat: m[0].lat };
  const ring = polygons.value[0];
  if (ring && ring.length) return { lng: ring[0].lng, lat: ring[0].lat };
  const lng = order.value?.location_longitude ?? order.value?.location_lng;
  const lat = order.value?.location_latitude ?? order.value?.location_lat;
  if (lng != null && lat != null) {
    return { lng: Number(lng), lat: Number(lat) };
  }
  return { lng: 116.407526, lat: 39.90403 };
});

function playVoice() {
  if (!order.value?.voice_url) return;
  if (!voicePlayer) {
    voicePlayer = uni.createInnerAudioContext();
    voicePlayer.onEnded(() => { voicePlaying.value = false; });
    voicePlayer.onError((error: any) => {
      voicePlaying.value = false;
      console.error('[OrderDetail] voice playback failed', error);
      uni.showToast({ title: '语音播放失败', icon: 'none' });
    });
  }
  voicePlayer.stop();
  voicePlayer.src = fullUrl(order.value.voice_url);
  voicePlayer.play();
  voicePlaying.value = true;
}

onUnload(() => {
  voicePlayer?.destroy();
  voicePlayer = null;
});

// 让地图自动缩放到地块范围，避免地块在视野外
const mapIncludePoints = computed(() => {
  const pts: { longitude: number; latitude: number }[] = [];
  markers.value.forEach((m) => pts.push({ longitude: m.lng, latitude: m.lat }));
  polygons.value.forEach((ring) => ring.forEach((pt) => pts.push({ longitude: pt.lng, latitude: pt.lat })));
  return pts;
});

const hasMap = computed(() => markers.value.length > 0 || polygons.value.length > 0);

const mapMarkers = computed(() => markers.value.map((m, i) => ({
  id: i + 1,
  longitude: m.lng,
  latitude: m.lat,
  width: 28,
  height: 28,
  callout: {
    content: m.name || `标记点${i + 1}`,
    color: '#0f172a',
    fontSize: 12,
    borderRadius: 6,
    bgColor: '#ffffff',
    padding: 6,
    display: 'ALWAYS',
  },
})));

const mapPolygons = computed(() => polygons.value.map((p, i) => ({
  points: p.map((pt) => ({ longitude: pt.lng, latitude: pt.lat })),
  strokeWidth: 3,
  strokeColor: '#14a66b',
  fillColor: '#10B9812E',
})));

const coordInfo = computed(() => {
  const c = mapCenter.value;
  if (!order.value) return '';
  return `${c.lng.toFixed(6)}, ${c.lat.toFixed(6)}`;
});

const markersInfo = computed(() => {
  const mk = markers.value;
  const pg = polygons.value;
  const parts: string[] = [];
  if (mk.length) parts.push(`${mk.length} 个点`);
  if (pg.length) parts.push(`${pg.length} 个区域`);
  return parts.join(' / ');
});

const canCancel = computed(() =>
  !!order.value && ['pending_quote','pending_pickup'].includes(order.value.status) && isCustomer.value && isOwner.value
);
const canAccept = computed(() =>
  !!order.value && order.value.status === 'pending_acceptance' && isCustomer.value && isOwner.value
);
const canStartWork = computed(() =>
  !!order.value && order.value.status === 'pending_start' && isPilot.value
);
const canMonitor = computed(() =>
  !!order.value && order.value.status === 'working' && isPilot.value
);
const canRework = computed(() =>
  !!order.value && order.value.status === 'acceptance_failed' && isPilot.value
);
const rejectReason = computed(() => {
  const acc: any = (order.value as any)?.acceptance;
  if (!order.value || order.value.status !== 'acceptance_failed') return '';
  if (acc && acc.result === 'fail') return acc.comment || '作业质量未达标，请重新作业';
  return '';
});
const canPickup = computed(() =>
  !!order.value && order.value.status === 'pending_pickup'
);
const canAcceptDirect = computed(() =>
  !!order.value && order.value.status === 'pending_pickup'
);

function maskPilotName(name: string | undefined | null): string {
  if (!name) return '';
  const s = String(name).trim();
  if (!s) return '';
  if (s.length <= 1) return '**';
  if (s.length === 2) return s.charAt(0) + '*';
  return s.charAt(0) + '**' + s.charAt(s.length - 1);
}

const pilotQuoted = computed(() => {
  if (!isPilot.value || !auth.me) return false;
  const me = auth.me;
  return quotes.value.some((q) =>
    q.pilot_id === me.id ||
    q.pilot_name === me.nickname ||
    q.pilot_name === me.phone
  );
});

const pilotAccepted = computed(() => {
  if (!isPilot.value || !order.value || !auth.me) return false;
  if (order.value.status === 'pending_pickup') return false;
  if (order.value.pilot_id && order.value.pilot_id === auth.me.id) return true;
  if (order.value.pilot_name && (order.value.pilot_name === auth.me.nickname || order.value.pilot_name === auth.me.phone)) return true;
  return false;
});

onLoad((opts: any) => { orderId.value = opts?.id || ''; });
onMounted(load);
onShow(() => setTimeout(load, 300));

async function load() {
  if (!orderId.value) return;
  loading.value = true;
  try {
    await auth.ensureLogin(true).catch(() => {});
    const o = await orders.loadDetail(orderId.value, true);
    order.value = o;
    const qlist = await qs.byOrder(orderId.value, true);
    quotes.value = (qlist || []).slice().sort((a: any, b: any) => (b.is_won||0) - (a.is_won||0) || a.price - b.price);
    if (order.value?.status === 'completed') {
      report.value = await reports.getByOrder(orderId.value, true);
    } else {
      report.value = null;
    }
  } finally { loading.value = false; }
}

function canWin(q: QuoteItem) {
  if (!isCustomer.value || !order.value) return false;
  if (order.value.status !== 'pending_quote' || q.is_won) return false;
  return true;
}

async function onWin(q: QuoteItem) {
  uni.showModal({
    title: '确认中标',
    content: `确认 ${q.pilot_name || '飞手'} 中标？中标后订单将进入待确认流程`,
    success: async (m) => {
      if (!m.confirm) return;
      const ok = await qs.win(q.id, orderId.value);
      if (ok) {
        uni.showToast({ title: '已确认中标', icon: 'success' });
        setTimeout(load, 500);
      }
    },
  });
}
async function onCancel() {
  uni.showModal({ title: '确认取消？', content: '取消后订单将无法恢复', success: async (m) => {
    if (!m.confirm) return;
    const ok = await orders.updateStatus(orderId.value, 'canceled');
    if (ok) { uni.showToast({ title: '已取消', icon: 'success' }); setTimeout(load, 500); }
  }});
}
async function onAccept() {
  uni.showModal({ title: '确认验收？', content: '验收通过后将自动生成作业报告', success: async (m) => {
    if (!m.confirm) return;
    const ok = await orders.acceptanceOrder(orderId.value, 'pass');
    if (ok) {
      reports.invalidate(orderId.value);
      uni.showToast({ title: '验收成功，已生成报告', icon: 'success' });
      setTimeout(load, 700);
    }
  }});
}
function onStartWork() {
  uni.navigateTo({ url: `/pages/pilot/prepare/index?id=${orderId.value}`, fail: () => {} });
}
function onMonitor() {
  uni.navigateTo({ url: `/pages/farm/monitor-detail/index?id=${orderId.value}`, fail: () => {} });
}
function onRework() {
  uni.navigateTo({ url: `/pages/pilot/prepare/index?id=${orderId.value}`, fail: () => {} });
}
async function onRushPickup() {
  if (!auth.me) return uni.showToast({ title: '请先登录', icon: 'none' });
  const o = order.value;
  if (!o) return;
  const price = typeof o.price === 'number' ? o.price : 0;
  if (!price) return uni.showToast({ title: '价格错误', icon: 'none' });
  const id = await qs.submit({
    order_id: o.id,
    pilot_id: auth.me.id,
    pilot_name: auth.me.nickname || auth.me.phone || `飞手${auth.me.id}`,
    price, type_label: '一口价抢单',
    score: '4.8',
  });
  if (id != null) {
    uni.showToast({ title: '已提交意向，等待确认', icon: 'success' });
    setTimeout(load, 500);
  }
}
async function onQuotePickup() {
  if (!auth.me) return uni.showToast({ title: '请先登录', icon: 'none' });
  priceStr.value = '';
  note.value = '';
  quoteOpen.value = true;
}
async function submitQuote() {
  if (!auth.me || !order.value) return;
  const price = Number(priceStr.value);
  if (!price || price <= 0) return uni.showToast({ title: '请输入正确报价', icon: 'none' });
  const id = await qs.submit({
    order_id: order.value.id,
    pilot_id: auth.me.id,
    pilot_name: auth.me.nickname || auth.me.phone || `飞手${auth.me.id}`,
    price,
    note: note.value || undefined,
    arrival_hint: note.value || undefined,
    type_label: '报价',
    score: '4.8',
  });
  if (id != null) {
    quoteOpen.value = false;
    uni.showToast({ title: '报价提交成功', icon: 'success' });
    setTimeout(load, 500);
  }
}
async function onAcceptDirect() {
  if (!auth.me) return uni.showToast({ title: '请先登录', icon: 'none' });
  showLoading('接单中…');
  const ok = await orders.acceptOrder(orderId.value);
  hideLoading();
  if (ok) {
    uni.showToast({ title: '接单成功，快进入任务页面作业吧', icon: 'success', duration: 2000 });
    setTimeout(load, 500);
  }
}
function goReport() {
  uni.navigateTo({ url: `/pages/pilot/report-detail/index?id=${orderId.value}`, fail: () => {} });
}
</script>

<style lang="scss">
.order-detail-page { background: $nfx-bg; padding-bottom: 320rpx; }
.wrap { padding: 120rpx 0; text-align: center; color: #94a3b8; }
.not-found { padding-top: 200rpx; }

.map-card {
  margin: 24rpx 32rpx 0; padding: 24rpx;
  background: #fff; border-radius: 28rpx;
  box-shadow: 0 4rpx 24rpx rgba(15,23,42,0.05);
  overflow: hidden;
}
.map-header {
  display: flex; align-items: center; justify-content: space-between;
  margin-bottom: 18rpx;
}
.map-title { font-size: 28rpx; font-weight: 700; color: #0f172a; }
.map-loc { font-size: 24rpx; color: #64748b; max-width: 60%; text-align: right; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.map-wrap { position: relative; width: 100%; }
.map { width: 100%; height: 360rpx; border-radius: 20rpx; }
.map-placeholder {
  width: 100%; height: 360rpx; border-radius: 20rpx;
  background: #f1f5f9; display: flex; flex-direction: column;
  align-items: center; justify-content: center; gap: 12rpx;
}
.map-full-btn {
  position: absolute; top: 16rpx; right: 16rpx; z-index: 10;
  padding: 8rpx 20rpx; background: rgba(0,0,0,0.55);
  border-radius: 999rpx; color: #fff; font-size: 22rpx;
}
.nav-btn {
  margin-top: 18rpx;
  display: flex; align-items: center; justify-content: center; gap: 10rpx;
  height: 76rpx; background: #148653; border-radius: 14rpx; color: #fff;
  font-size: 26rpx; font-weight: 600;
}
.nav-ico { font-size: 28rpx; }
.nav-text { font-size: 26rpx; }
.fullscreen-map-mask {
  position: fixed; top: 0; left: 0; right: 0; bottom: 0; z-index: 9999;
  background: #000;
}
.fullscreen-map { position: relative; width: 100%; height: 100vh; }
.fs-map { width: 100%; height: 100vh; }
.fs-close {
  position: absolute; top: 80rpx; right: 30rpx; z-index: 10;
  width: 64rpx; height: 64rpx; border-radius: 50%;
  background: rgba(0,0,0,0.55); color: #fff; font-size: 32rpx;
  display: flex; align-items: center; justify-content: center;
}
.fs-nav-btn {
  position: absolute; left: 50%; bottom: 120rpx; transform: translateX(-50%); z-index: 10;
  display: flex; align-items: center; justify-content: center; gap: 10rpx;
  padding: 0 48rpx; height: 80rpx; background: #148653;
  border-radius: 999rpx; color: #fff; font-size: 28rpx; font-weight: 600;
  box-shadow: 0 6rpx 20rpx rgba(20,134,83,0.4);
}
.ph-ico { font-size: 60rpx; }
.ph-text { font-size: 24rpx; color: #94a3b8; }
.coord-bar {
  margin-top: 16rpx; padding: 14rpx 18rpx;
  background: #f8fafc; border-radius: 14rpx;
  display: flex; flex-direction: column; gap: 4rpx;
}
.coord-item { font-size: 22rpx; color: #64748b; font-family: monospace; }

.h-card { margin: 24rpx 32rpx 0; padding: 28rpx; background: #fff; border-radius: 28rpx; box-shadow: 0 4rpx 24rpx rgba(15,23,42,0.05); }
.row1 { display: flex; align-items: center; justify-content: space-between; gap: 18rpx; }
.left-pills { display: flex; align-items: center; gap: 14rpx; flex-wrap: wrap; }
.type-pill {
  padding: 6rpx 20rpx; border-radius: 999rpx; font-size: 22rpx; font-weight: 700; color: #fff;
}
.type-pill.type-dispatch { background: linear-gradient(135deg,#3b82f6,#6366f1); }
.type-pill.type-rush { background: linear-gradient(135deg,#f59e0b,#ef4444); }
.type-pill.type-quote { background: linear-gradient(135deg,#14a66b,#14b8a6); }
.type-pill.type-unknown { background: #94a3b8; }

.price-big { display: flex; align-items: baseline; flex-shrink: 0; }
.price-big .sym { color: #f59e0b; font-size: 28rpx; font-weight: 700; }
.price-big .num { color: #f59e0b; font-size: 48rpx; font-weight: 800; margin: 0 2rpx; }
.price-big .unit { color: #94a3b8; font-size: 20rpx; }

.dispatch-row {
  margin-top: 18rpx; padding: 16rpx 20rpx;
  background: linear-gradient(135deg, #eff6ff 0%, #eef2ff 100%);
  border-radius: 18rpx; color: #1e3a8a; font-size: 24rpx;
  .name { font-weight: 700; color: #1d4ed8; margin: 0 6rpx; }
  .feat-chip { margin-left: 10rpx; padding: 2rpx 12rpx; background: #fff; color: #1d4ed8; border-radius: 999rpx; font-size: 20rpx; }
}

.info-grid {
  margin-top: 22rpx;
  display: grid; grid-template-columns: repeat(2, 1fr); gap: 18rpx;
}
.info-cell {
  padding: 16rpx 18rpx; background: #f8fafc; border-radius: 16rpx;
  display: flex; flex-direction: column; gap: 6rpx;
}
.info-k { font-size: 22rpx; color: #94a3b8; }
.info-v { font-size: 26rpx; color: #334155; font-weight: 600; }
.info-v.strong { color: #0f172a; font-weight: 800; }
.info-v.gray { color: #94a3b8; font-weight: 500; }

.desc-card { margin: 24rpx 32rpx 0; padding: 28rpx; background: #fff; border-radius: 28rpx; box-shadow: 0 4rpx 24rpx rgba(15,23,42,0.05); }
.desc-block + .desc-block { margin-top: 24rpx; }
.desc-head { display: flex; align-items: center; gap: 10rpx; margin-bottom: 12rpx; }
.desc-ico { font-size: 26rpx; }
.desc-title { font-size: 28rpx; font-weight: 700; color: #0f172a; }
.desc-text {
  display: block; padding: 18rpx 22rpx;
  background: #f8fafc; border-radius: 16rpx;
  color: #475569; font-size: 26rpx; line-height: 1.6;
}
.voice-play { display: flex; align-items: center; gap: 12rpx; margin-top: 18rpx; padding: 18rpx 22rpx; border-radius: 14rpx; background: #edf6ef; color: #17603b; font-size: 24rpx; }
.voice-play-icon { width: 36rpx; height: 36rpx; border-radius: 50%; background: #17603b; color: #fff; text-align: center; line-height: 36rpx; font-size: 20rpx; }

.quotes-card { margin: 24rpx 32rpx 0; padding: 28rpx; background: #fff; border-radius: 28rpx; box-shadow: 0 4rpx 24rpx rgba(15,23,42,0.05); }
.qhead { display: flex; align-items: baseline; justify-content: space-between; }
.qtitle { font-size: 30rpx; font-weight: 700; }
.qsub { font-size: 22rpx; color: #94a3b8; }
.qlist { margin-top: 20rpx; display: flex; flex-direction: column; gap: 16rpx; }
.qrow { display: flex; align-items: center; padding: 20rpx; border: 1rpx solid #f1f5f9; border-radius: 20rpx;
  background: linear-gradient(180deg, #ffffff 0%, #f5f9f7 100%);
}
.qmain { flex: 1; min-width: 0; }
.qn { display: flex; align-items: center; gap: 10rpx; flex-wrap: wrap; }
.qname { font-size: 28rpx; font-weight: 600; }
.won-chip { padding: 2rpx 14rpx; background: #dcfce7; color: #166534; border-radius: 8rpx; font-size: 20rpx; font-weight: 700; }
.qmeta { margin-top: 8rpx; display: flex; flex-wrap: wrap; gap: 10rpx; color: #64748b; font-size: 22rpx; }
.qmeta .qm { padding: 2rpx 10rpx; background: #f1f5f9; border-radius: 8rpx; }
.qtags { margin-top: 10rpx; display: flex; gap: 10rpx; flex-wrap: wrap; }
.qtag { padding: 2rpx 12rpx; background: #ecfeff; color: #0e7490; border-radius: 8rpx; font-size: 20rpx; }
.qright { text-align: right; flex-shrink: 0; margin-left: 20rpx; }
.qprice { font-size: 34rpx; font-weight: 800; color: #14a66b;
  .u { font-size: 20rpx; color: #94a3b8; font-weight: 500; margin-left: 2rpx; }
}
.win-btn { margin-top: 12rpx; padding: 10rpx 24rpx; background: linear-gradient(135deg,#14a66b,#148653); color: #fff; border-radius: 999rpx; font-size: 22rpx; font-weight: 700; }
.empty { padding: 40rpx 0 10rpx; }

.report-card {
  margin: 24rpx 32rpx 0; padding: 28rpx;
  background: linear-gradient(180deg, #ecfdf5 0%, #ffffff 100%);
  border-radius: 28rpx; box-shadow: 0 4rpx 24rpx rgba(15,23,42,0.05);
  border: 1rpx solid rgba(16,185,129,0.15);
}
.r-head { display: flex; align-items: center; justify-content: space-between; }
.r-title { font-size: 30rpx; font-weight: 800; color: #064e3b; }
.r-no { font-size: 22rpx; color: #94a3b8; }
.r-grid {
  margin-top: 22rpx;
  display: grid; grid-template-columns: repeat(2, 1fr); gap: 14rpx;
}
.r-g-item {
  padding: 16rpx 18rpx; background: #fff; border-radius: 16rpx;
  border: 1rpx solid #d1fae5;
  .g-k { display: block; color: #94a3b8; font-size: 22rpx; }
  .g-v { display: block; color: #064e3b; font-weight: 700; font-size: 26rpx; margin-top: 6rpx; }
}
.r-timeline { margin-top: 24rpx; }
.step { position: relative; padding-left: 42rpx; padding-bottom: 20rpx; }
.step .dot {
  position: absolute; left: 6rpx; top: 8rpx; width: 18rpx; height: 18rpx; border-radius: 50%;
  background: #14a66b; box-shadow: 0 0 0 6rpx rgba(16,185,129,0.18);
}
.step .line {
  position: absolute; left: 14rpx; top: 26rpx; bottom: 0; width: 2rpx;
  background: rgba(16,185,129,0.25);
}
.s-title { font-size: 26rpx; font-weight: 700; color: #0f172a; }
.s-time { margin-top: 2rpx; font-size: 22rpx; color: #14a66b; }
.s-desc { margin-top: 4rpx; font-size: 22rpx; color: #64748b; }
.r-conclusion {
  margin-top: 22rpx; padding: 16rpx 20rpx; background: #fff; border-radius: 16rpx;
  font-size: 24rpx; line-height: 1.6;
  .k { color: #94a3b8; }
  .v { color: #065f46; font-weight: 600; }
}
.r-actions { margin-top: 22rpx; }
.r-btn {
  height: 80rpx; line-height: 80rpx; text-align: center;
  background: linear-gradient(135deg,#14a66b,#148653); color: #fff;
  border-radius: 40rpx; font-weight: 700; font-size: 26rpx;
}

.reject-card {
  margin: 24rpx 32rpx 0; padding: 24rpx; display: flex; gap: 16rpx;
  background: #fef2f2; border: 1rpx solid #fecaca; border-radius: 20rpx;
}
.reject-card .rej-ico { font-size: 40rpx; flex-shrink: 0; }
.reject-card .rej-body { flex: 1; }
.reject-card .rej-title { display: block; font-size: 28rpx; font-weight: 700; color: #dc2626; }
.reject-card .rej-reason { display: block; margin-top: 8rpx; font-size: 26rpx; color: #991b1b; line-height: 1.5; }

.action-bar {
  position: fixed; left: 0; right: 0; bottom: 130rpx;
  padding: 0 32rpx calc(20rpx + env(safe-area-inset-bottom));
  display: flex; gap: 20rpx; z-index: 90;
}
.btn { flex: 1; height: 92rpx; line-height: 92rpx; text-align: center; border-radius: 46rpx; font-size: 30rpx; font-weight: 700; }
.btn-ghost { background: #fff; color: #ef4444; border: 1rpx solid #fecaca; }
.btn-main {
  background: linear-gradient(135deg,#14a66b,#148653); color: #fff;
  box-shadow: 0 18rpx 40rpx rgba(25,181,107,0.3);
  flex: 2;
}
.btn-done {
  background: #d1d5db; color: #fff;
  flex: 2;
}

.q-mask {
  position: fixed; inset: 0; background: rgba(0,0,0,0.45); z-index: 200;
  display: flex; align-items: flex-end;
}
.q-sheet {
  width: 100%; background: #fff; border-radius: 32rpx 32rpx 0 0;
  padding: 32rpx 32rpx calc(40rpx + env(safe-area-inset-bottom));
}
.q-head { display: flex; justify-content: space-between; align-items: center; }
.q-title { font-size: 32rpx; font-weight: 700; color: #0f172a; }
.q-close { font-size: 32rpx; color: #94a3b8; padding: 0 12rpx; }
.q-sub { margin-top: 8rpx; font-size: 24rpx; color: #64748b; }
.q-field { margin-top: 28rpx; }
.q-label { font-size: 26rpx; color: #475569; margin-bottom: 12rpx; }
.q-input {
  height: 88rpx; padding: 0 24rpx; background: #f8fafc; border-radius: 16rpx;
  font-size: 30rpx; color: #0f172a;
}
.q-actions { display: flex; gap: 20rpx; margin-top: 36rpx; }
.q-btn { flex: 1; height: 88rpx; line-height: 88rpx; text-align: center; border-radius: 44rpx; font-size: 30rpx; font-weight: 700; }
.q-cancel { background: #f1f5f9; color: #64748b; }
.q-ok { background: linear-gradient(135deg,#14a66b,#148653); color: #fff; }
</style>
