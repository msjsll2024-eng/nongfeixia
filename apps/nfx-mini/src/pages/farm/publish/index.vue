<template>
  <view class="publish-page">
    <scroll-view scroll-y class="page-scroll" :show-scrollbar="false">
      <view class="brand-banner">
        <view class="brand-mark">叶</view>
        <view>
          <view class="brand-title">让农田更轻松</view>
          <view class="brand-subtitle">数字化管理 · 助力丰收</view>
        </view>
      </view>

      <view class="type-grid">
        <view
          v-for="item in orderTypes"
          :key="item.key"
          :class="['type-card', orderType === item.key && 'active']"
          @tap="orderType = item.key"
        >
          <view :class="['type-icon', `icon-${item.key}`]">
            <view v-if="item.key === 'dispatch'" class="target-icon"><view class="target-inner" /></view>
            <view v-else-if="item.key === 'rush'" class="bolt-icon">ϟ</view>
            <view v-else class="chat-icon"><view class="chat-dot" /><view class="chat-dot" /><view class="chat-dot" /></view>
          </view>
          <text class="type-title">{{ item.title }}</text>
          <text class="type-subtitle">{{ item.subtitle }}</text>
        </view>
      </view>

      <view class="section">
        <view class="section-title">选择地块 <text>（可多选）</text></view>
        <view v-if="selectedLands.length" class="selected-land-grid">
          <view v-for="land in selectedLands" :key="land.id" class="selected-land">
            <view class="selected-copy">
              <view class="selected-name">{{ land.name }}</view>
              <view class="selected-meta">{{ land.crop || '未指定作物' }} · {{ landArea(land) }}亩</view>
            </view>
            <view class="check-mark">✓</view>
          </view>
        </view>
        <view v-else class="no-land">
          <text>还没有选择地块</text>
          <text class="no-land-link" @tap="openLandPicker">选择地块</text>
        </view>
        <view class="add-land" @tap="openLandPicker"><text>＋</text> 添加地块</view>
        <view class="land-summary">共{{ selectedLands.length }}块地 · 合计{{ totalArea }}亩</view>
      </view>

      <view class="section">
        <view class="section-title">服务类型</view>
        <view class="chip-list">
          <view
            v-for="service in services"
            :key="service.id"
            :class="['chip', serviceType === service.name && 'active']"
            @tap="serviceType = service.name"
          >{{ service.name }}</view>
        </view>
        <view v-if="!services.length" class="subtle-tip">暂无可用服务类型</view>
      </view>

      <view class="section">
        <view class="section-title">作业面积</view>
        <view class="value-field">
          <text class="value-main">{{ totalArea || '选择地块后自动计算' }}</text>
          <text class="value-unit">亩</text>
        </view>
      </view>

      <view v-if="orderType !== 'quote'" class="section">
        <view class="section-title">{{ orderType === 'dispatch' ? '派单单价' : '一口价' }}</view>
        <view class="value-field">
          <input v-model="price" class="value-input" type="digit" placeholder="请输入每亩价格" />
          <text class="value-unit">元/亩</text>
        </view>
        <view v-if="orderType === 'rush'" class="field-help">飞手看到价格后可直接抢单</view>
        <view v-if="orderType === 'dispatch'" class="pilot-select">
          <view class="pilot-title">指定飞手</view>
          <scroll-view scroll-x class="pilot-scroll" :show-scrollbar="false">
            <view class="pilot-list">
              <view
                v-for="pilot in pilots"
                :key="pilot.id"
                :class="['pilot-chip', Number(pilotId) === Number(pilot.id) && 'active']"
                @tap="pilotId = Number(pilot.id)"
              >{{ pilot.name }}</view>
            </view>
          </scroll-view>
          <view v-if="!pilots.length" class="field-help">暂无可选飞手，请改用一口价或竞价</view>
        </view>
      </view>
      <view v-else class="section">
        <view class="section-title">报价方式</view>
        <view class="quote-tip">竞价订单由飞手报价，您确认后再安排作业</view>
      </view>

      <view class="section">
        <view class="section-title">期望作业时间</view>
        <picker mode="date" :value="expectedDate" :start="today" @change="onDateChange">
          <view class="value-field date-field">
            <text :class="expectedDate ? 'date-value' : 'placeholder'">{{ expectedDate || '请选择日期' }}</text>
            <view class="calendar-icon"><view class="calendar-pin left" /><view class="calendar-pin right" /></view>
          </view>
        </picker>
      </view>

      <view class="section requirement-section">
        <view class="section-title">作业要求</view>
        <view class="requirement-box">
          <textarea
            v-model="requirement"
            class="requirement-input"
            placeholder="点击麦克风语音描述要求，或手动输入…"
            maxlength="200"
            :auto-height="false"
          />
          <view class="requirement-foot">
            <text v-if="voiceUrl" class="voice-saved">录音已保存</text>
            <text>{{ requirement.length }}/200</text>
          </view>
          <view :class="['mic-button', recording && 'recording', transcribing && 'busy']" @tap="toggleRecording">
            <view v-if="transcribing" class="busy-mark" />
            <view v-else class="mic-shape"><view class="mic-stem" /><view class="mic-base" /></view>
          </view>
        </view>
        <view class="field-help">{{ recording ? '正在录音，再点一次结束' : transcribing ? '正在上传并识别语音…' : '录音最长60秒，识别文字可继续编辑' }}</view>
      </view>
      <view class="scroll-bottom-space" />
    </scroll-view>

    <view class="bottom-bar">
      <view class="draft-button" @tap="saveDraft">草稿</view>
      <view :class="['submit-button', submitting && 'disabled']" @tap="submit">
        {{ submitting ? '发布中…' : submitLabel }}
      </view>
    </view>

    <view v-if="landPickerOpen" class="picker-overlay" @tap="closeLandPicker">
      <view class="land-sheet" @tap.stop>
        <view class="sheet-grabber" />
        <view class="sheet-heading">
          <view>
            <view class="sheet-title">选择地块</view>
            <view class="sheet-subtitle">已选{{ selectedIds.length }}块 · 合计{{ totalArea }}亩</view>
          </view>
          <view class="sheet-close" @tap="closeLandPicker">×</view>
        </view>
        <view class="search-box">
          <view class="search-icon" />
          <input v-model="landKeyword" placeholder="搜索地块" confirm-type="search" />
        </view>
        <scroll-view scroll-y class="land-options" :show-scrollbar="false">
          <view v-if="loadingLands" class="sheet-empty">正在读取地块…</view>
          <view v-else-if="!filteredLands.length" class="sheet-empty">
            暂无匹配地块
            <view class="manage-lands" @tap="manageLands">前往我的农场添加</view>
          </view>
          <view
            v-for="land in filteredLands"
            :key="land.id"
            class="land-option"
            @tap="toggleLand(land.id)"
          >
            <view :class="['option-check', selectedIds.includes(land.id) && 'checked']">
              <text v-if="selectedIds.includes(land.id)">✓</text>
            </view>
            <view class="option-copy">
              <view class="option-name">{{ land.name }}</view>
              <view class="option-meta">{{ land.farm_name || landLocation(land) }} · {{ land.crop || '未指定作物' }} · {{ landArea(land) }}亩</view>
            </view>
            <view class="option-thumb">
              <image v-if="land.images?.length" class="land-image" :src="fullUrl(land.images[0])" mode="aspectFill" />
              <view v-else class="field-lines"><view /><view /><view /></view>
            </view>
          </view>
        </scroll-view>
        <view class="sheet-footer">
          <view class="confirm-lands" @tap="closeLandPicker">确认选择（{{ selectedIds.length }}）</view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import { request, API_BASE, getToken, fullUrl } from '@/utils/request';
import { useAuthStore } from '@/stores/auth';
import { usePilotsStore } from '@/stores/reports';
import type { CropCategory, ServiceCategory } from '@/types';

interface LandItem {
  id: number;
  farm_id: number;
  farm_name?: string;
  name: string;
  crop?: string;
  acreage: number;
  area_calc?: number;
  province?: string;
  city?: string;
  district?: string;
  town?: string;
  village?: string;
  address?: string;
  location_name?: string;
  latitude?: number | null;
  longitude?: number | null;
  images?: string[];
  boundary?: { latitude: number; longitude: number }[];
}

type OrderType = 'dispatch' | 'rush' | 'quote';
const DRAFT_KEY = 'farm_publish_draft';
const orderTypes: { key: OrderType; title: string; subtitle: string }[] = [
  { key: 'dispatch', title: '定向派单', subtitle: '指定飞手' },
  { key: 'rush', title: '一口价', subtitle: '填价即抢' },
  { key: 'quote', title: '竞价磋商', subtitle: '飞手报价' },
];
const auth = useAuthStore();
const pilotsStore = usePilotsStore();
const orderType = ref<OrderType>('rush');
const lands = ref<LandItem[]>([]);
const services = ref<ServiceCategory[]>([]);
const crops = ref<CropCategory[]>([]);
const selectedIds = ref<number[]>([]);
const serviceType = ref('');
const price = ref('');
const expectedDate = ref('');
const requirement = ref('');
const voiceUrl = ref('');
const pilotId = ref<number | null>(null);
const landKeyword = ref('');
const landPickerOpen = ref(false);
const loadingLands = ref(false);
const submitting = ref(false);
const recording = ref(false);
const transcribing = ref(false);
const today = new Date().toISOString().slice(0, 10);
let recorder: any = null;

const pilots = computed(() => pilotsStore.list);
const selectedLands = computed(() => lands.value.filter((land) => selectedIds.value.includes(land.id)));
const totalArea = computed(() => selectedLands.value.reduce((sum, land) => sum + landArea(land), 0).toFixed(2).replace(/\.00$/, ''));
const filteredLands = computed(() => {
  const keyword = landKeyword.value.trim().toLowerCase();
  return keyword
    ? lands.value.filter((land) => `${land.name} ${land.crop || ''} ${land.location_name || ''}`.toLowerCase().includes(keyword))
    : lands.value;
});
const submitLabel = computed(() => orderType.value === 'dispatch' ? '立即定向派单' : orderType.value === 'quote' ? '立即发布竞价' : '立即发布一口价');

onLoad(() => {
  auth.restoreFromStorage();
  const draft = uni.getStorageSync(DRAFT_KEY);
  if (draft && typeof draft === 'object') {
    orderType.value = draft.orderType || 'rush';
    selectedIds.value = Array.isArray(draft.selectedIds) ? draft.selectedIds.map(Number) : [];
    serviceType.value = draft.serviceType || '';
    price.value = draft.price || '';
    expectedDate.value = draft.expectedDate || '';
    requirement.value = draft.requirement || '';
    voiceUrl.value = draft.voiceUrl || '';
    pilotId.value = draft.pilotId ? Number(draft.pilotId) : null;
  }
});

onMounted(async () => {
  auth.restoreFromStorage();
  if (auth.isLoggedIn && auth.isPilot) {
    uni.showToast({ title: '请切换到农场主身份发布', icon: 'none' });
    setTimeout(() => uni.navigateBack({ fail: () => uni.reLaunch({ url: '/pages/farm/home/index' }) }), 500);
    return;
  }
  // 新用户默认以农户身份进入，可直接发单
  if (!auth.isLoggedIn || !auth.isCustomer) {
    const ok = await auth.ensureCustomer();
    if (!ok) { uni.showToast({ title: '登录失败，请检查网络后重试', icon: 'none' }); return; }
  }
  await Promise.all([loadLands(), loadDictionaries(), pilotsStore.refresh(true)]);
});

async function loadLands() {
  loadingLands.value = true;
  try {
    const landResult = await request<{ list: LandItem[] }>({
      url: '/farm-lands', method: 'GET', silent: true, loading: false,
    });
    lands.value = landResult.code === 0
      ? (landResult.data?.list || []).map((land) => ({
          ...land,
          farm_name: land.farm_name || '',
        }))
      : [];
    selectedIds.value = selectedIds.value.filter((id) => lands.value.some((land) => land.id === id));
  } catch (error) {
    console.error('[PublishPage] load lands failed', error);
  } finally {
    loadingLands.value = false;
  }
}

async function loadDictionaries() {
  try {
    const [cropResult, serviceResult] = await Promise.all([
      request<CropCategory[]>({ url: '/dicts/crop-categories', method: 'GET', silent: true, loading: false }),
      request<ServiceCategory[]>({ url: '/dicts/service-categories', method: 'GET', silent: true, loading: false }),
    ]);
    if (cropResult.code === 0) crops.value = cropResult.data || [];
    if (serviceResult.code === 0) services.value = serviceResult.data || [];
    if (!serviceType.value && services.value.length) serviceType.value = services.value[0].name;
  } catch (error) {
    console.error('[PublishPage] load dictionaries failed', error);
  }
}

function landArea(land: LandItem): number {
  return Number(land.area_calc || land.acreage || 0);
}
function landLocation(land: LandItem): string {
  const place = [land.province, land.city, land.district, land.town, land.village].filter(Boolean).join('');
  return place || land.address || land.location_name || '位置待补充';
}
function openLandPicker() { landPickerOpen.value = true; }
function closeLandPicker() { landPickerOpen.value = false; }
function toggleLand(id: number) {
  selectedIds.value = selectedIds.value.includes(id)
    ? selectedIds.value.filter((item) => item !== id)
    : [...selectedIds.value, id];
}
function manageLands() {
  closeLandPicker();
  uni.navigateTo({ url: '/pages/farm/farms/index' });
}
function onDateChange(event: any) { expectedDate.value = event.detail.value || ''; }

function saveDraft() {
  uni.setStorageSync(DRAFT_KEY, {
    orderType: orderType.value,
    selectedIds: selectedIds.value,
    serviceType: serviceType.value,
    price: price.value,
    expectedDate: expectedDate.value,
    requirement: requirement.value,
    voiceUrl: voiceUrl.value,
    pilotId: pilotId.value,
  });
  uni.showToast({ title: '草稿已保存', icon: 'success' });
}

function toggleRecording() {
  if (transcribing.value) return;
  if (recording.value) {
    recording.value = false;
    recorder?.stop();
    return;
  }
  try {
    if (!recorder) {
      recorder = uni.getRecorderManager();
      recorder.onStop((result: any) => { void onRecordingStopped(result); });
      recorder.onError((error: any) => {
        recording.value = false;
        uni.showToast({ title: '录音失败，请检查麦克风权限', icon: 'none' });
        console.error('[PublishPage] recorder failed', error);
      });
    }
    recorder.start({ duration: 60000, sampleRate: 16000, numberOfChannels: 1, encodeBitRate: 48000, format: 'mp3' });
    recording.value = true;
    uni.showToast({ title: '开始录音，再点一次结束', icon: 'none', duration: 1800 });
  } catch (error) {
    console.error('[PublishPage] recorder start failed', error);
    uni.showToast({ title: '无法开始录音，请稍后重试', icon: 'none' });
  }
}

async function onRecordingStopped(result: any) {
  recording.value = false;
  if (!result?.tempFilePath) return;
  transcribing.value = true;
  try {
    const uploaded = await uploadRecording(result.tempFilePath);
    voiceUrl.value = uploaded;
    const recognized = await request<{ text: string }>({
      url: '/speech/transcribe',
      method: 'POST',
      data: { audio_url: uploaded },
      auth: true,
      silent: true,
      loading: false,
    });
    if (recognized.code === 0 && recognized.data?.text) {
      requirement.value = `${requirement.value}${requirement.value ? ' ' : ''}${recognized.data.text}`.slice(0, 200);
      uni.showToast({ title: '语音已转成文字并保存', icon: 'success' });
    } else {
      uni.showToast({ title: recognized.msg || '录音已保存，可手动填写要求', icon: 'none' });
    }
  } catch (error: any) {
    console.error('[PublishPage] voice upload/transcription failed', error);
    uni.showToast({ title: error?.message || '录音已保存失败，请重试', icon: 'none' });
  } finally {
    transcribing.value = false;
  }
}

function uploadRecording(filePath: string): Promise<string> {
  return new Promise((resolve, reject) => {
    uni.uploadFile({
      url: `${API_BASE}/api/upload/mini?folder=orders`,
      filePath,
      name: 'file',
      header: { Authorization: `Bearer ${getToken()}` },
      success: (response) => {
        try {
          const body = JSON.parse(response.data);
          if (response.statusCode >= 200 && response.statusCode < 300 && body.code === 0 && body.data?.url) {
            resolve(body.data.url);
          } else {
            reject(new Error(body.msg || '录音上传失败'));
          }
        } catch (error) {
          reject(error);
        }
      },
      fail: reject,
    });
  });
}

async function submit() {
  if (submitting.value) return;
  if (!selectedIds.value.length) return uni.showToast({ title: '请至少选择一个作业地块', icon: 'none' });
  if (!serviceType.value) return uni.showToast({ title: '请选择服务类型', icon: 'none' });
  if (orderType.value !== 'quote' && (!Number(price.value) || Number(price.value) <= 0)) {
    return uni.showToast({ title: '请输入有效的每亩价格', icon: 'none' });
  }
  if (orderType.value === 'dispatch' && !pilotId.value) return uni.showToast({ title: '请选择指定飞手', icon: 'none' });
  submitting.value = true;
  try {
    const uniqueCrops = Array.from(new Set(selectedLands.value.map((land) => land.crop).filter(Boolean)));
    const payload: Record<string, any> = {
      order_type: orderType.value,
      farm_land_ids: selectedIds.value,
      crop: uniqueCrops.length ? uniqueCrops.join('/') : (crops.value[0]?.name || '其他'),
      service_type: serviceType.value,
      acreage: Number(totalArea.value),
      price: orderType.value === 'quote' ? null : Number(price.value),
      expected_work_date: expectedDate.value || null,
      customer_requirement: requirement.value.trim(),
      voice_url: voiceUrl.value || null,
    };
    if (orderType.value === 'dispatch') {
      const pilot = pilots.value.find((item) => Number(item.id) === Number(pilotId.value));
      payload.pilot_id = pilot?.id;
      payload.pilot_name = pilot?.name;
      payload.featured = 1;
    }
    const result = await request<{ id: string }>({ url: '/orders', method: 'POST', auth: true, data: payload });
    if (result.code !== 0 || !result.data?.id) return;
    uni.removeStorageSync(DRAFT_KEY);
    uni.showToast({ title: '作业需求已发布', icon: 'success' });
    setTimeout(() => {
      uni.switchTab({ url: '/pages/farm/orders/index', fail: () => uni.reLaunch({ url: '/pages/farm/orders/index' }) });
    }, 500);
  } catch (error) {
    console.error('[PublishPage] publish failed', error);
  } finally {
    submitting.value = false;
  }
}
</script>

<style lang="scss">
.publish-page { height: 100vh; background: #f7f8f5; color: #183d2c; }
.page-scroll { height: 100%; }
.brand-banner {
  display: flex; align-items: center; gap: 16rpx; margin: 24rpx 32rpx 28rpx; padding: 22rpx 24rpx;
  min-height: 102rpx; border-radius: 18rpx; background: #eaf5e8;
}
.brand-mark { width: 56rpx; height: 56rpx; border-radius: 50%; background: #d8edcf; color: #398345; text-align: center; line-height: 56rpx; font-size: 34rpx; font-weight: 700; }
.brand-title { color: #1b5735; font-family: serif; font-size: 34rpx; font-weight: 700; }
.brand-subtitle { margin-top: 4rpx; color: #739275; font-size: 21rpx; }
.type-grid { display: flex; gap: 20rpx; margin: 0 32rpx 32rpx; }
.type-card {
  flex: 1; min-width: 0; height: 186rpx; border: 2rpx solid #e5e7e3; border-radius: 24rpx; background: #fff;
  display: flex; flex-direction: column; align-items: center; justify-content: center;
}
.type-card.active { border-color: #1e5637; background: #f2f8f1; box-shadow: 0 12rpx 26rpx rgba(25, 82, 50, .13); }
.type-icon { height: 54rpx; display: flex; align-items: center; justify-content: center; color: #7e827e; }
.type-card.active .type-icon { color: #1a5937; }
.type-title { margin-top: 7rpx; color: #222; font-size: 27rpx; font-weight: 700; white-space: nowrap; }
.type-subtitle { margin-top: 4rpx; color: #818581; font-size: 21rpx; }
.target-icon { position: relative; width: 36rpx; height: 36rpx; border: 5rpx solid currentColor; border-radius: 50%; }
.target-icon::before, .target-icon::after { content: ''; position: absolute; background: currentColor; }
.target-icon::before { width: 54rpx; height: 4rpx; top: 12rpx; left: -14rpx; }
.target-icon::after { width: 4rpx; height: 54rpx; top: -14rpx; left: 12rpx; }
.target-inner { position: absolute; z-index: 1; inset: 9rpx; border: 3rpx solid #f2f8f1; border-radius: 50%; background: currentColor; }
.icon-rush .bolt-icon { font-size: 68rpx; line-height: 1; font-weight: 800; transform: skew(-12deg); }
.chat-icon { display: flex; gap: 5rpx; align-items: center; justify-content: center; width: 48rpx; height: 34rpx; border: 4rpx solid currentColor; border-radius: 8rpx; position: relative; }
.chat-icon::after { content: ''; position: absolute; bottom: -9rpx; left: 8rpx; width: 12rpx; height: 12rpx; border-left: 4rpx solid currentColor; transform: skewY(-35deg); background: #fff; }
.chat-dot { width: 5rpx; height: 5rpx; border-radius: 50%; background: currentColor; }
.section { margin: 0 48rpx 28rpx; }
.section-title { margin-bottom: 16rpx; color: #606560; font-size: 26rpx; }
.section-title text { color: #878b87; }
.selected-land-grid { display: grid; grid-template-columns: repeat(2, minmax(0, 1fr)); gap: 16rpx; }
.selected-land { min-width: 0; min-height: 108rpx; padding: 16rpx 18rpx; border: 1rpx solid #e6e8e4; border-radius: 20rpx; background: #fff; display: flex; align-items: center; justify-content: space-between; gap: 8rpx; }
.selected-copy { min-width: 0; }
.selected-name { overflow: hidden; color: #2a302b; font-size: 25rpx; font-weight: 700; text-overflow: ellipsis; white-space: nowrap; }
.selected-meta { overflow: hidden; margin-top: 8rpx; color: #858985; font-size: 20rpx; text-overflow: ellipsis; white-space: nowrap; }
.check-mark { flex-shrink: 0; width: 34rpx; height: 34rpx; border-radius: 50%; background: #1d5437; color: #fff; text-align: center; line-height: 34rpx; font-size: 23rpx; font-weight: 700; }
.no-land { display: flex; align-items: center; justify-content: space-between; padding: 26rpx; border: 1rpx dashed #ccd3cd; border-radius: 18rpx; color: #8a908b; font-size: 24rpx; }
.no-land-link { color: #128653; }
.add-land { height: 62rpx; margin-top: 16rpx; border: 1rpx dashed #cfd5cf; border-radius: 18rpx; color: #727772; text-align: center; line-height: 62rpx; font-size: 24rpx; }
.add-land text { margin-right: 8rpx; font-size: 34rpx; vertical-align: -2rpx; }
.land-summary { margin-top: 16rpx; color: #757a75; font-size: 23rpx; }
.chip-list { display: flex; flex-wrap: wrap; gap: 12rpx; }
.chip { padding: 13rpx 24rpx; border: 1rpx solid #d9ddd8; border-radius: 999rpx; background: #fff; color: #5d625d; font-size: 23rpx; }
.chip.active { border-color: #1a5135; background: #1a5135; color: #fff; }
.subtle-tip, .field-help { margin-top: 10rpx; color: #8c918d; font-size: 20rpx; }
.value-field { height: 76rpx; padding: 0 22rpx; border: 1rpx solid #dedfdd; border-radius: 18rpx; background: #fff; display: flex; align-items: center; justify-content: space-between; }
.value-main { min-width: 0; overflow: hidden; color: #222722; font-size: 27rpx; text-overflow: ellipsis; white-space: nowrap; }
.value-input { flex: 1; min-width: 0; height: 76rpx; color: #222722; font-size: 27rpx; }
.value-unit { flex-shrink: 0; color: #848984; font-size: 25rpx; }
.pilot-select { margin-top: 20rpx; }
.pilot-title { margin-bottom: 12rpx; color: #626762; font-size: 23rpx; }
.pilot-scroll { white-space: nowrap; }
.pilot-list { display: inline-flex; gap: 12rpx; }
.pilot-chip { display: inline-block; padding: 12rpx 22rpx; border: 1rpx solid #dfe3df; border-radius: 999rpx; background: #fff; color: #626762; font-size: 22rpx; }
.pilot-chip.active { border-color: #148653; color: #148653; background: #eef7f0; }
.quote-tip { padding: 18rpx 20rpx; border-radius: 14rpx; background: #f0f7f0; color: #4c7658; font-size: 22rpx; }
.date-field { box-sizing: border-box; }
.date-value { color: #252a25; font-size: 25rpx; }
.placeholder { color: #a2a6a2; font-size: 25rpx; }
.calendar-icon { position: relative; width: 30rpx; height: 29rpx; border: 3rpx solid #878b87; border-radius: 5rpx; }
.calendar-icon::before { content: ''; position: absolute; top: 6rpx; left: 0; right: 0; border-top: 3rpx solid #878b87; }
.calendar-pin { position: absolute; top: -7rpx; width: 4rpx; height: 10rpx; background: #878b87; border-radius: 3rpx; }
.calendar-pin.left { left: 7rpx; }.calendar-pin.right { right: 7rpx; }
.requirement-section { margin-bottom: 20rpx; }
.requirement-box { position: relative; min-height: 228rpx; padding: 18rpx 20rpx 56rpx; border: 1rpx solid #dedfdd; border-radius: 20rpx; background: #fff; }
.requirement-input { width: 100%; height: 145rpx; color: #282d29; font-size: 25rpx; line-height: 1.55; }
.requirement-input::placeholder { color: #a2a6a2; }
.requirement-foot { position: absolute; right: 20rpx; bottom: 18rpx; left: 20rpx; display: flex; justify-content: space-between; color: #969a96; font-size: 20rpx; }
.voice-saved { color: #148653; }
.mic-button { position: absolute; right: 16rpx; bottom: -24rpx; width: 74rpx; height: 74rpx; border-radius: 50%; background: #1a5638; display: flex; align-items: center; justify-content: center; box-shadow: 0 6rpx 14rpx rgba(22,75,47,.2); }
.mic-button.recording { background: #d43b32; }
.mic-button.busy { opacity: .7; }
.mic-shape { position: relative; width: 20rpx; height: 31rpx; border: 4rpx solid #fff; border-radius: 12rpx; }
.mic-shape::before, .mic-shape::after { content: ''; position: absolute; bottom: -9rpx; width: 4rpx; height: 9rpx; background: #fff; }
.mic-shape::before { left: 2rpx; transform: rotate(-25deg); }.mic-shape::after { right: 2rpx; transform: rotate(25deg); }
.mic-stem { position: absolute; left: 6rpx; bottom: -16rpx; width: 4rpx; height: 10rpx; background: #fff; }
.mic-base { position: absolute; left: 1rpx; bottom: -20rpx; width: 15rpx; height: 7rpx; border: 3rpx solid #fff; border-top: 0; border-radius: 0 0 10rpx 10rpx; }
.busy-mark { width: 30rpx; height: 30rpx; border: 4rpx solid rgba(255,255,255,.4); border-top-color: #fff; border-radius: 50%; animation: spin .8s linear infinite; }
@keyframes spin { to { transform: rotate(360deg); } }
.scroll-bottom-space { height: 240rpx; }
.bottom-bar { position: fixed; right: 0; bottom: 0; left: 0; z-index: 5; display: flex; align-items: center; gap: 14rpx; padding: 18rpx 32rpx calc(22rpx + env(safe-area-inset-bottom)); background: rgba(248,249,247,.97); }
.draft-button { flex: 0 0 106rpx; height: 88rpx; border: 1rpx solid #dfe3df; border-radius: 44rpx; background: #fff; color: #59615b; text-align: center; line-height: 88rpx; font-size: 24rpx; }
.submit-button { flex: 1; height: 88rpx; border-radius: 44rpx; background: #18553a; color: #fff; text-align: center; line-height: 88rpx; font-size: 28rpx; font-weight: 700; }
.submit-button.disabled { opacity: .55; }
.picker-overlay { position: fixed; inset: 0; z-index: 20; display: flex; align-items: flex-end; background: rgba(0,0,0,.55); }
.land-sheet { width: 100%; height: 78vh; padding-top: 12rpx; border-radius: 30rpx 30rpx 0 0; background: #fff; display: flex; flex-direction: column; }
.sheet-grabber { flex: 0 0 8rpx; width: 68rpx; margin: 0 auto 20rpx; border-radius: 8rpx; background: #d6d8d6; }
.sheet-heading { display: flex; align-items: center; justify-content: space-between; padding: 0 40rpx 18rpx; }
.sheet-title { color: #1f2420; font-size: 34rpx; font-weight: 750; }
.sheet-subtitle { margin-top: 5rpx; color: #898e89; font-size: 22rpx; }
.sheet-close { width: 54rpx; height: 54rpx; color: #8c918d; text-align: center; line-height: 48rpx; font-size: 48rpx; }
.search-box { display: flex; align-items: center; gap: 16rpx; height: 70rpx; margin: 0 40rpx 12rpx; padding: 0 20rpx; border: 1rpx solid #e0e3e0; border-radius: 14rpx; }
.search-icon { width: 23rpx; height: 23rpx; border: 3rpx solid #929792; border-radius: 50%; position: relative; }
.search-icon::after { content: ''; position: absolute; right: -9rpx; bottom: -6rpx; width: 11rpx; height: 3rpx; background: #929792; transform: rotate(45deg); }
.search-box input { flex: 1; font-size: 23rpx; color: #333; }
.land-options { flex: 1; min-height: 0; padding: 0 40rpx; }
.land-option { min-height: 112rpx; display: flex; align-items: center; gap: 20rpx; border-bottom: 1rpx solid #f0f1ef; }
.option-check { flex: 0 0 34rpx; width: 34rpx; height: 34rpx; border: 2rpx solid #d9ddda; border-radius: 50%; color: #fff; text-align: center; line-height: 32rpx; font-size: 22rpx; }
.option-check.checked { border-color: #1b5a3c; background: #1b5a3c; }
.option-copy { flex: 1; min-width: 0; }
.option-name { overflow: hidden; color: #2b302c; font-size: 26rpx; font-weight: 700; text-overflow: ellipsis; white-space: nowrap; }
.option-meta { overflow: hidden; margin-top: 7rpx; color: #858a85; font-size: 20rpx; text-overflow: ellipsis; white-space: nowrap; }
.option-thumb { flex: 0 0 128rpx; height: 74rpx; overflow: hidden; border-radius: 12rpx; background: #e7f0dc; }
.land-image { width: 100%; height: 100%; }
.field-lines { height: 100%; display: flex; align-items: center; justify-content: center; gap: 5rpx; transform: rotate(-12deg); }
.field-lines view { width: 25rpx; height: 90rpx; border: 2rpx solid rgba(64,119,71,.28); border-radius: 50%; }
.sheet-empty { padding: 70rpx 0; color: #939893; text-align: center; font-size: 24rpx; }
.manage-lands { margin-top: 18rpx; color: #148653; }
.sheet-footer { flex-shrink: 0; padding: 18rpx 40rpx calc(28rpx + env(safe-area-inset-bottom)); border-top: 1rpx solid #f0f1ef; }
.confirm-lands { height: 82rpx; border-radius: 42rpx; background: #18553a; color: #fff; text-align: center; line-height: 82rpx; font-size: 27rpx; font-weight: 700; }
</style>
