<template>
  <view class="page-root pilot-detail-page">
    <view v-if="loading" class="loading-wrap">加载中…</view>
    <template v-else-if="pilot">
      <view class="hero">
        <view class="ava">
          <image v-if="pilot.avatar" class="img" :src="displayImage(pilot.avatar)" mode="aspectFill" />
          <view v-else class="img default">{{ (pilot.name || '飞').slice(0, 1) }}</view>
        </view>
        <view class="info">
          <view class="name-row">
            <text class="name">{{ pilot.name }}</text>
            <view :class="['type-badge', typeClass]">{{ typeLabel }}</view>
          </view>
          <view class="meta">
            <text class="rating">★ {{ pilot.rating || '4.8' }}</text>
            <text class="sep">·</text>
            <text>从业{{ pilot.experience_years || 0 }}年</text>
            <text class="sep">·</text>
            <text>{{ pilot.age || '--' }}岁</text>
          </view>
          <view class="tags" v-if="pilot.tags && pilot.tags.length">
            <text v-for="(t, i) in pilot.tags" :key="i" class="tag">{{ t }}</text>
          </view>
        </view>
      </view>

      <view class="card">
        <view class="card-title">基本信息</view>
        <view class="info-row"><text class="label">认证状态</text><text :class="['val', pilot.certified ? 'ok' : 'warn']">{{ pilot.certified ? '已认证' : '未认证' }}</text></view>
        <view class="info-row"><text class="label">飞手类型</text><text class="val">{{ typeLabel }}</text></view>
        <view class="info-row"><text class="label">所属组织</text><text class="val">{{ pilot.pilot_organization_name || pilot.organization || '个人飞手' }}</text></view>
        <view class="info-row"><text class="label">联系电话</text><text class="val">{{ pilot.phone || '未填写' }}</text></view>
        <view class="info-row"><text class="label">性别</text><text class="val">{{ genderText }}</text></view>
        <view class="info-row"><text class="label">VIP</text><text :class="['val', pilot.is_vip ? 'ok' : '']">{{ pilot.is_vip ? '是' : '否' }}</text></view>
      </view>

      <view class="card">
        <view class="card-title">所在位置</view>
        <view v-if="pilot.latitude && pilot.longitude" class="map-wrap">
          <map
            class="map"
            :latitude="Number(pilot.latitude)"
            :longitude="Number(pilot.longitude)"
            :markers="mapMarkers"
            :scale="14"
            :enable-satellite="true"
          />
        </view>
        <view class="addr">{{ addressText }}</view>
      </view>

      <view v-if="pilot.subtitle" class="card">
        <view class="card-title">飞手简介</view>
        <view class="desc">{{ pilot.subtitle }}</view>
      </view>

      <view v-if="pilot.certificates && pilot.certificates.length" class="card">
        <view class="card-title">资质证书</view>
        <view class="cert-list">
          <view v-for="(c, i) in pilot.certificates" :key="i" class="cert-item" @tap="previewImage(c.url)">
            <image :src="displayImage(c.url)" mode="aspectFill" class="cert-img" />
            <view class="cert-name">{{ c.name || c.type || '证书' }}</view>
          </view>
        </view>
      </view>

      <view class="bottom-bar">
        <view class="btn-call" @tap="onCall">
          <text class="call-icon">📞</text>
          <text>电话联系</text>
        </view>
        <view class="btn-chat" @tap="onChat">
          <text class="chat-icon">💬</text>
          <text>发送消息</text>
        </view>
      </view>
    </template>
    <view v-else class="empty-wrap">
      <view class="empty-text">飞手信息不存在</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import { request, fullUrl } from '@/utils/request';

const pilot = ref<any>(null);
const loading = ref(true);
const id = ref('');

onLoad((opts: any) => { id.value = opts?.id || ''; });

const typeLabel = computed(() => {
  if (!pilot.value) return '';
  if (pilot.value.pilot_organization_id || pilot.value.pilot_organization_name) return '组织飞手';
  if (pilot.value.type === 'platformPilot') return '平台飞手';
  return '个人飞手';
});
const typeClass = computed(() => {
  if (!pilot.value) return '';
  if (pilot.value.pilot_organization_id || pilot.value.pilot_organization_name) return 'is-org';
  if (pilot.value.type === 'platformPilot') return 'is-platform';
  return 'is-personal';
});
const genderText = computed(() => {
  const g = Number(pilot.value?.gender || 0);
  return g === 1 ? '男' : g === 2 ? '女' : '未填写';
});
const addressText = computed(() => {
  if (!pilot.value) return '';
  const addr = [pilot.value.province, pilot.value.city, pilot.value.district, pilot.value.town, pilot.value.village].filter(Boolean).join('');
  return addr || pilot.value.address || '暂无详细地址';
});
const mapMarkers = computed(() => {
  if (!pilot.value?.latitude || !pilot.value?.longitude) return [];
  return [{
    id: 1,
    latitude: Number(pilot.value.latitude),
    longitude: Number(pilot.value.longitude),
    width: 40,
    height: 40,
    callout: {
      content: pilot.value.name || '飞手',
      display: 'ALWAYS',
      padding: 8,
      borderRadius: 8,
      fontSize: 12,
      color: '#183d2c',
      bgColor: '#fff',
    },
  }];
});

function displayImage(url: string) {
  if (!url) return '';
  if (/^(https?:\/\/|wxfile:\/\/|data:)/.test(url)) return url;
  return fullUrl(url);
}
function previewImage(url: string) {
  const src = displayImage(url);
  if (!src) return;
  uni.previewImage({ urls: [src] });
}
function onCall() {
  if (pilot.value?.phone) {
    uni.makePhoneCall({ phoneNumber: String(pilot.value.phone) }).catch(() => {});
  } else {
    uni.showToast({ title: '该飞手未填写电话', icon: 'none' });
  }
}
function onChat() {
  uni.showToast({ title: '聊天功能开发中', icon: 'none' });
}

async function load() {
  if (!id.value) return;
  loading.value = true;
  try {
    const res = await request<any>({ url: `/pilots/${id.value}`, method: 'GET', silent: true, loading: false });
    if (res?.code === 0 && res.data) {
      const p = res.data;
      p.tags = Array.isArray(p.tags) ? p.tags : (typeof p.tags === 'string' ? JSON.parse(p.tags || '[]') : []);
      p.certificates = Array.isArray(p.certificates) ? p.certificates : (typeof p.certificates === 'string' ? JSON.parse(p.certificates || '[]') : []);
      pilot.value = p;
    }
  } finally {
    loading.value = false;
  }
}
onMounted(load);
</script>

<style lang="scss">
.pilot-detail-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 160rpx; }
.hero {
  background: linear-gradient(135deg, #096744 0%, #0f4d2e 100%);
  padding: calc(40rpx + env(safe-area-inset-top)) 32rpx 48rpx;
  display: flex; gap: 24rpx; align-items: center;
}
.ava {
  width: 128rpx; height: 128rpx; border-radius: 50%; overflow: hidden;
  background: rgba(255,255,255,0.3); border: 4rpx solid rgba(255,255,255,0.9);
  flex-shrink: 0;
}
.ava .img {
  width: 100%; height: 100%; display: flex; align-items: center; justify-content: center;
  color: #fff; font-size: 48rpx; font-weight: 700;
}
.info { flex: 1; min-width: 0; }
.name-row { display: flex; align-items: center; gap: 12rpx; }
.name { font-size: 36rpx; font-weight: 700; color: #fff; }
.type-badge {
  padding: 4rpx 16rpx; border-radius: 999rpx; font-size: 20rpx; font-weight: 600;
}
.type-badge.is-platform { background: rgba(255,255,255,0.25); color: #fff; }
.type-badge.is-org { background: rgba(255,255,255,0.25); color: #fff; }
.type-badge.is-personal { background: rgba(255,255,255,0.25); color: #fff; }
.meta { margin-top: 10rpx; font-size: 24rpx; color: rgba(255,255,255,0.85); display: flex; align-items: center; gap: 8rpx; }
.rating { color: #ffd700; font-weight: 600; }
.sep { color: rgba(255,255,255,0.5); }
.tags { margin-top: 12rpx; display: flex; flex-wrap: wrap; gap: 10rpx; }
.tag {
  padding: 4rpx 14rpx; background: rgba(255,255,255,0.18); color: #fff;
  border-radius: 8rpx; font-size: 20rpx;
}

.card {
  margin: 24rpx 32rpx 0;
  background: #fff; border-radius: 24rpx; padding: 28rpx;
  box-shadow: $nfx-shadow;
}
.card-title { font-size: 30rpx; font-weight: 700; color: $nfx-text; margin-bottom: 20rpx; }
.info-row {
  display: flex; justify-content: space-between; align-items: center;
  padding: 16rpx 0; border-bottom: 1rpx solid #f1f5f2;
}
.info-row:last-child { border-bottom: none; }
.label { font-size: 26rpx; color: $nfx-text-2; }
.val { font-size: 26rpx; color: $nfx-text; font-weight: 600; }
.val.ok { color: #148653; }
.val.warn { color: #f59e0b; }

.map-wrap { border-radius: 16rpx; overflow: hidden; }
.map { width: 100%; height: 320rpx; }
.addr { margin-top: 16rpx; font-size: 24rpx; color: $nfx-text-2; }

.desc { font-size: 26rpx; color: $nfx-text-2; line-height: 1.6; }

.cert-list { display: grid; grid-template-columns: repeat(3, 1fr); gap: 16rpx; }
.cert-item { display: flex; flex-direction: column; align-items: center; }
.cert-img { width: 100%; height: 160rpx; border-radius: 12rpx; background: #f1f5f2; }
.cert-name { margin-top: 8rpx; font-size: 20rpx; color: $nfx-text-2; text-align: center; }

.bottom-bar {
  position: fixed; left: 0; right: 0; bottom: 0;
  background: #fff; padding: 16rpx 32rpx calc(16rpx + env(safe-area-inset-bottom));
  display: flex; gap: 20rpx;
  box-shadow: 0 -4rpx 20rpx rgba(0,0,0,0.06);
}
.btn-call, .btn-chat {
  flex: 1; height: 88rpx; border-radius: 16rpx;
  display: flex; align-items: center; justify-content: center; gap: 10rpx;
  font-size: 28rpx; font-weight: 600;
}
.btn-call { background: #fff; color: #148653; border: 2rpx solid #148653; }
.btn-chat { background: #148653; color: #fff; }
.call-icon, .chat-icon { font-size: 32rpx; }

.loading-wrap { padding: 200rpx 0; text-align: center; color: $nfx-text-3; }
.empty-wrap { padding: 200rpx 0; text-align: center; }
.empty-text { font-size: 28rpx; color: $nfx-text-2; }
</style>
