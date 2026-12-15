<template>
  <view class="detail-page">
    <view class="nav-bar" :style="{ paddingTop: statusBarHeight + 'px' }">
      <view class="nav-inner">
        <view class="nav-back" @tap="goBack">
          <text class="back-icon">‹</text>
        </view>
        <view class="nav-title">飞手详情</view>
        <view class="nav-right"></view>
      </view>
    </view>

    <scroll-view scroll-y class="content">
      <view v-if="loading" class="loading">加载中...</view>
      <view v-else-if="!data" class="empty">
        <view class="empty-icon">😕</view>
        <view class="empty-text">{{ errorMsg || '加载失败' }}</view>
      </view>
      <view v-else class="detail">
        <view class="header-card">
          <image v-if="data.avatar" :src="fullUrl(data.avatar)" class="avatar" mode="aspectFill" />
          <view v-else class="avatar avatar-default">{{ avatarText }}</view>
          <view class="header-info">
            <view class="name-row">
              <text class="name">{{ data.name }}</text>
              <text :class="['badge', badgeClass]">{{ badgeText }}</text>
            </view>
            <view class="phone-row" v-if="data.phone" @tap="callPhone">
              <text class="phone-icon">📞</text>
              <text class="phone-link">{{ data.phone }}</text>
            </view>
            <view class="phone-row" v-else>
              <text class="phone-empty">未绑定手机号</text>
            </view>
          </view>
        </view>

        <view class="stats-row">
          <view class="stat-item">
            <view class="stat-num">{{ data.completed_count }}</view>
            <view class="stat-label">完成订单</view>
          </view>
          <view class="stat-item">
            <view class="stat-num">{{ data.rating }}</view>
            <view class="stat-label">服务评分</view>
          </view>
          <view class="stat-item">
            <view class="stat-num">{{ data.order_count }}</view>
            <view class="stat-label">总订单</view>
          </view>
        </view>

        <view class="section">
          <view class="section-title">基础信息</view>
          <view class="info-grid">
            <view class="info-item">
              <view class="info-label">年龄</view>
              <view class="info-value">{{ data.age || '-' }}</view>
            </view>
            <view class="info-item">
              <view class="info-label">性别</view>
              <view class="info-value">{{ genderText || '-' }}</view>
            </view>
            <view class="info-item">
              <view class="info-label">经验年限</view>
              <view class="info-value">{{ data.experience_years != null ? data.experience_years + ' 年' : '-' }}</view>
            </view>
            <view class="info-item">
              <view class="info-label">所属组织</view>
              <view class="info-value">{{ data.organization || '-' }}</view>
            </view>
            <view class="info-item info-item-full">
              <view class="info-label">服务区域</view>
              <view class="info-value">{{ data.certification_region || '-' }}</view>
            </view>
          </view>
        </view>

        <view class="section" v-if="hasCertInfo">
          <view class="section-title">认证资料</view>

          <view class="field-block" v-if="data.certification_intro">
            <view class="field-label">个人说明</view>
            <view class="field-value text-block">{{ data.certification_intro }}</view>
          </view>

          <view class="field-block">
            <view class="field-label">身份证照片</view>
            <view class="img-row">
              <view class="img-box" v-if="data.id_card_front" @tap="preview([fullUrl(data.id_card_front), fullUrl(data.id_card_back)].filter(Boolean), 0)">
                <image :src="fullUrl(data.id_card_front)" mode="aspectFill" class="cert-img" />
                <view class="img-tag">人像面</view>
              </view>
              <view class="img-box" v-if="data.id_card_back" @tap="preview([fullUrl(data.id_card_front), fullUrl(data.id_card_back)].filter(Boolean), 1)">
                <image :src="fullUrl(data.id_card_back)" mode="aspectFill" class="cert-img" />
                <view class="img-tag">国徽面</view>
              </view>
              <view v-if="!data.id_card_front && !data.id_card_back" class="no-img">未上传</view>
            </view>
          </view>

          <view class="field-block">
            <view class="field-label">飞手证照片</view>
            <view class="img-row" v-if="data.certificates && data.certificates.length">
              <view class="img-box" v-for="(url, i) in data.certificates" :key="i" @tap="preview(certUrls, i)">
                <image :src="fullUrl(url)" mode="aspectFill" class="cert-img" />
              </view>
            </view>
            <view v-else class="no-img">未上传</view>
          </view>

          <view class="field-block" v-if="data.certification_note">
            <view class="field-label">审核备注</view>
            <view class="field-value text-block">{{ data.certification_note }}</view>
          </view>
        </view>

        <view class="section" v-else>
          <view class="section-title">认证资料</view>
          <view class="no-cert">该飞手暂未提交认证资料</view>
        </view>

        <view class="section">
          <view class="section-title">账户信息</view>
          <view class="info-grid">
            <view class="info-item">
              <view class="info-label">账户状态</view>
              <view class="info-value">{{ data.status === 1 ? '正常' : '已停用' }}</view>
            </view>
            <view class="info-item">
              <view class="info-label">注册时间</view>
              <view class="info-value">{{ formatDate(data.created_at) }}</view>
            </view>
            <view class="info-item" v-if="data.certification_submitted_at">
              <view class="info-label">提交认证</view>
              <view class="info-value">{{ formatDate(data.certification_submitted_at) }}</view>
            </view>
            <view class="info-item" v-if="data.certification_reviewed_at">
              <view class="info-label">审核时间</view>
              <view class="info-value">{{ formatDate(data.certification_reviewed_at) }}</view>
            </view>
          </view>
        </view>
      </view>
    </scroll-view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import { useAuthStore } from '@/stores/auth';
import { fullUrl, request } from '@/utils/request';

const auth = useAuthStore();
const statusBarHeight = ref(44);
const loading = ref(true);
const errorMsg = ref('');
const data = ref<any>(null);
let pilotId = 0;

try {
  const sys = uni.getSystemInfoSync();
  statusBarHeight.value = Number(sys.statusBarHeight || 44);
} catch {}

onLoad((q: any) => {
  pilotId = Number(q?.id || 0);
});

onMounted(() => {
  load();
});

const avatarText = computed(() => {
  const n = data.value?.name || '';
  return n ? n.charAt(0) : '飞';
});

const genderText = computed(() => {
  const g = data.value?.gender;
  if (g === 'male' || g === '1' || g === 1) return '男';
  if (g === 'female' || g === '2' || g === 2) return '女';
  return g || '';
});

const badgeText = computed(() => {
  const s = data.value?.certification_status;
  if (s === 'pending') return '待审核';
  if (s === 'approved' || data.value?.certified) return '已认证';
  if (s === 'rejected') return '已驳回';
  return '未认证';
});

const badgeClass = computed(() => {
  const s = data.value?.certification_status;
  if (s === 'pending') return 'badge-pending';
  if (s === 'approved' || data.value?.certified) return 'badge-approved';
  if (s === 'rejected') return 'badge-rejected';
  return 'badge-none';
});

const hasCertInfo = computed(() => {
  const d = data.value;
  if (!d) return false;
  return !!(d.certification_intro || d.id_card_front || d.id_card_back || (d.certificates && d.certificates.length));
});

const certUrls = computed(() => {
  return (data.value?.certificates || []).map((u: string) => fullUrl(u));
});

async function load() {
  if (!pilotId) {
    errorMsg.value = '飞手ID缺失';
    loading.value = false;
    return;
  }
  loading.value = true;
  errorMsg.value = '';
  try {
    await auth.checkManager();
    if (!auth.isManager) {
      errorMsg.value = '无管理员权限';
      return;
    }
    const res = await request<any>({
      url: `/platform-operations/mini/pilots/${pilotId}`,
      method: 'GET',
      auth: true,
      silent: true,
    });
    if (res.code === 0 && res.data) {
      data.value = res.data;
    } else {
      errorMsg.value = res.msg || '加载失败';
    }
  } catch (e: any) {
    errorMsg.value = e?.message || '网络错误';
  } finally {
    loading.value = false;
  }
}

function callPhone() {
  if (!data.value?.phone) return;
  uni.makePhoneCall({ phoneNumber: data.value.phone, fail: () => {} });
}

function preview(urls: string[], current: number) {
  const list = urls.filter(Boolean);
  if (!list.length) return;
  uni.previewImage({ urls: list, current: list[current] || list[0] });
}

function goBack() {
  uni.navigateBack();
}

function formatDate(ts: number) {
  if (!ts) return '-';
  const d = new Date(ts);
  const pad = (n: number) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())} ${pad(d.getHours())}:${pad(d.getMinutes())}`;
}
</script>

<style scoped>
.detail-page { min-height: 100vh; background: $nfx-bg; display: flex; flex-direction: column; }
.nav-bar { background: #fff; }
.nav-inner { height: 88rpx; display: flex; align-items: center; padding: 0 24rpx; }
.nav-back { width: 60rpx; height: 60rpx; display: flex; align-items: center; justify-content: center; }
.back-icon { font-size: 48rpx; color: #111827; line-height: 1; }
.nav-title { flex: 1; text-align: center; font-size: 32rpx; font-weight: 600; color: #111827; }
.nav-right { width: 60rpx; }

.content { flex: 1; padding: 24rpx; box-sizing: border-box; }

.loading, .empty { text-align: center; padding: 120rpx 0; color: #9ca3af; font-size: 28rpx; }
.empty-icon { font-size: 80rpx; margin-bottom: 16rpx; }

.detail { padding-bottom: 48rpx; }

.header-card { background: #fff; border-radius: 20rpx; padding: 32rpx; display: flex; align-items: center; box-shadow: 0 2rpx 12rpx rgba(0,0,0,0.04); }
.avatar { width: 120rpx; height: 120rpx; border-radius: 50%; background: #e0f2f1; }
.avatar-default { display: flex; align-items: center; justify-content: center; font-size: 48rpx; color: #14a66b; }
.header-info { flex: 1; margin-left: 24rpx; min-width: 0; }
.name-row { display: flex; align-items: center; flex-wrap: wrap; }
.name { font-size: 36rpx; font-weight: 700; color: #111827; margin-right: 16rpx; }
.phone-row { display: flex; align-items: center; margin-top: 12rpx; }
.phone-icon { font-size: 26rpx; margin-right: 8rpx; }
.phone-link { font-size: 28rpx; color: #3b82f6; text-decoration: underline; }
.phone-empty { font-size: 26rpx; color: #9ca3af; }

.badge { font-size: 22rpx; padding: 4rpx 14rpx; border-radius: 8rpx; }
.badge-pending { background: #fef3c7; color: #b45309; }
.badge-approved { background: #d1fae5; color: #096744; }
.badge-rejected { background: #fee2e2; color: #b91c1c; }
.badge-none { background: #e5e7eb; color: #6b7280; }

.stats-row { display: flex; background: #fff; border-radius: 20rpx; margin-top: 20rpx; padding: 28rpx 0; box-shadow: 0 2rpx 12rpx rgba(0,0,0,0.04); }
.stat-item { flex: 1; text-align: center; border-right: 1rpx solid #f0f0f0; }
.stat-item:last-child { border-right: none; }
.stat-num { font-size: 36rpx; font-weight: 700; color: #111827; }
.stat-label { font-size: 24rpx; color: #9ca3af; margin-top: 8rpx; }

.section { background: #fff; border-radius: 20rpx; margin-top: 20rpx; padding: 28rpx; box-shadow: 0 2rpx 12rpx rgba(0,0,0,0.04); }
.section-title { font-size: 30rpx; font-weight: 600; color: #111827; margin-bottom: 24rpx; }

.info-grid { display: flex; flex-wrap: wrap; }
.info-item { width: 50%; padding: 12rpx 0; box-sizing: border-box; }
.info-item-full { width: 100%; }
.info-label { font-size: 24rpx; color: #9ca3af; }
.info-value { font-size: 28rpx; color: #111827; margin-top: 6rpx; }

.field-block { margin-bottom: 28rpx; }
.field-block:last-child { margin-bottom: 0; }
.field-label { font-size: 26rpx; color: #6b7280; margin-bottom: 12rpx; }
.field-value { font-size: 28rpx; color: #111827; }
.text-block { background: #f9fafb; border-radius: 12rpx; padding: 16rpx; line-height: 1.6; }

.img-row { display: flex; flex-wrap: wrap; gap: 16rpx; }
.img-box { position: relative; width: 200rpx; height: 200rpx; border-radius: 12rpx; overflow: hidden; background: #f3f4f6; }
.cert-img { width: 100%; height: 100%; }
.img-tag { position: absolute; bottom: 0; left: 0; right: 0; background: rgba(0,0,0,0.6); color: #fff; font-size: 20rpx; text-align: center; padding: 4rpx 0; }
.no-img { font-size: 26rpx; color: #9ca3af; padding: 16rpx 0; }
.no-cert { font-size: 26rpx; color: #9ca3af; padding: 16rpx 0; text-align: center; }
</style>
