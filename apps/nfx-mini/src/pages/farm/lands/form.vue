<template>
  <view class="page-root land-form-page">
    <view class="farm-context">
      <view class="context-label">所属农场</view>
      <view class="context-name">{{ farmName || '正在读取农场…' }}</view>
      <view class="context-hint">地块会归属到当前农场，可在农场页面查看汇总</view>
    </view>

    <view class="form-card">
      <view class="field">
        <view class="field-label required">地块名称</view>
        <input v-model="form.name" class="field-input" placeholder="如：南滨1号田" maxlength="48" />
      </view>

      <view class="field boundary-field">
        <view class="field-label required">地块边界</view>
        <view class="boundary-box" @tap="openBoundaryMap">
          <view class="boundary-icon">⌖</view>
          <view class="boundary-copy">
            <view class="boundary-title">{{ boundary.length >= 3 ? '已完成地块描绘' : '打开地图绘制边界' }}</view>
            <view class="boundary-desc">
              {{ boundary.length >= 3 ? `${boundary.length} 个边界点` : '在地图上依次点击地块各个拐点' }}
            </view>
          </view>
          <view class="boundary-arrow">›</view>
        </view>
        <view v-if="boundary.length >= 3" class="area-result">
          <text class="area-number">{{ acreage.toFixed(2) }}</text>
          <text class="area-unit">亩</text>
          <text class="area-square">约 {{ squareMeters.toLocaleString('zh-CN') }} 平方米</text>
        </view>
        <view v-else class="field-hint">至少标记3个边界点，系统会自动计算亩数</view>
      </view>

      <view class="field">
        <view class="field-label">种植作物</view>
        <view class="crop-list">
          <view
            v-for="crop in crops"
            :key="crop"
            :class="['crop-chip', form.crop === crop && 'active']"
            @tap="selectCrop(crop)"
          >{{ crop }}</view>
        </view>
        <input v-if="form.crop === '其他'" v-model="customCrop" class="field-input custom-crop" placeholder="填写作物名称" maxlength="32" />
      </view>

      <view class="field">
        <view class="field-label">土壤类型</view>
        <input v-model="form.soil_type" class="field-input" placeholder="如：红壤、沙壤土" maxlength="64" />
      </view>
      <view class="field">
        <view class="field-label">灌溉条件</view>
        <input v-model="form.irrigation" class="field-input" placeholder="如：滴灌、喷灌、水渠" maxlength="64" />
      </view>
      <view class="field">
        <view class="field-label">地形</view>
        <input v-model="form.terrain" class="field-input" placeholder="如：平原、丘陵、山地" maxlength="64" />
      </view>
      <view class="field textarea-field">
        <view class="field-label">障碍物</view>
        <textarea v-model="form.obstacles" class="field-textarea" placeholder="高压线、树木、房屋等，选填" maxlength="200" />
      </view>
      <view class="field textarea-field last-field">
        <view class="field-label">备注</view>
        <textarea v-model="form.remark" class="field-textarea" placeholder="土壤情况、水源等，选填" maxlength="200" />
      </view>
    </view>

    <view class="bottom-spacer" />
    <view class="save-bar">
      <view :class="['save-button', saving && 'disabled']" @tap="save">
        {{ saving ? '保存中…' : (isEdit ? '保存修改' : '确认保存地块') }}
      </view>
      <view v-if="isEdit" class="delete-button" @tap="removeLand">删除地块</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, reactive, ref } from 'vue';
import { onLoad, onShow } from '@dcloudio/uni-app';
import { request } from '@/utils/request';
import { resetLoading } from '@/utils/loading';

interface Point {
  latitude: number;
  longitude: number;
}

interface LandForm {
  name: string;
  crop: string;
  soil_type: string;
  irrigation: string;
  terrain: string;
  obstacles: string;
  remark: string;
}

const crops = ['水稻', '槟榔', '芒果', '玉米', '香蕉', '蔬菜', '其他'];
const form = reactive<LandForm>({
  name: '',
  crop: '',
  soil_type: '',
  irrigation: '',
  terrain: '',
  obstacles: '',
  remark: '',
});
const farmId = ref(0);
const farmName = ref('');
const landId = ref(0);
const boundary = ref<Point[]>([]);
const center = ref<Point | null>(null);
const acreage = ref(0);
const saving = ref(false);
const customCrop = ref('');
const isEdit = computed(() => landId.value > 0);
const squareMeters = computed(() => Math.round(acreage.value * 2000 / 3));

onLoad(async (options: any) => {
  resetLoading();
  farmId.value = Number(options?.farmId || 0);
  landId.value = Number(options?.id || 0);
  if (landId.value) await loadLand(landId.value);
  if (farmId.value) await loadFarm(farmId.value);
  if (!farmId.value) {
    uni.showToast({ title: '缺少所属农场，请从农场进入', icon: 'none' });
    setTimeout(() => uni.navigateBack({ fail: () => uni.redirectTo({ url: '/pages/farm/farms/index' }) }), 500);
  }
});

onShow(() => {
  const result = uni.getStorageSync('farm_map_result');
  if (!result || result.mode !== 'boundary') return;
  uni.removeStorageSync('farm_map_result');
  boundary.value = Array.isArray(result.boundary) ? result.boundary : [];
  center.value = result.center || null;
  acreage.value = Number(result.area_mu || 0);
});

async function loadFarm(id: number) {
  const res = await request<any>({ url: `/farms/${id}`, method: 'GET', silent: true });
  if (res.code === 0) farmName.value = res.data?.name || '';
}

async function loadLand(id: number) {
  const res = await request<any>({ url: `/farm-lands/${id}`, method: 'GET', silent: true });
  if (res.code !== 0 || !res.data) return;
  const item = res.data;
  farmId.value = Number(item.farm_id || farmId.value);
  farmName.value = item.farm_name || '';
  form.name = item.name || '';
  form.crop = item.crop || '';
  form.soil_type = item.soil_type || '';
  form.irrigation = item.irrigation || '';
  form.terrain = item.terrain || '';
  form.obstacles = item.obstacles || '';
  form.remark = item.remark || '';
  boundary.value = Array.isArray(item.boundary) ? item.boundary : [];
  acreage.value = Number(item.area_calc || item.acreage || 0);
  if (item.latitude != null && item.longitude != null) {
    center.value = { latitude: Number(item.latitude), longitude: Number(item.longitude) };
  }
}

function selectCrop(crop: string) {
  form.crop = crop;
  if (crop !== '其他') customCrop.value = '';
}

function openBoundaryMap() {
  resetLoading();
  uni.setStorageSync('farm_map_draft', {
    boundary: boundary.value,
    center: center.value,
  });
  const lat = center.value?.latitude ?? '';
  const lng = center.value?.longitude ?? '';
  const url = `/pages/farm/map-editor/index?mode=boundary&latitude=${lat}&longitude=${lng}`;
  try {
    uni.navigateTo({
      url,
      fail: (err: any) => {
        console.error('[LandFormPage] openBoundaryMap failed', err);
        uni.showToast({ title: '地图页打开失败，请重试', icon: 'none' });
      },
    });
  } catch (e) {
    console.error('[LandFormPage] openBoundaryMap error', e);
    uni.showToast({ title: '地图页打开失败，请重试', icon: 'none' });
  }
}

async function save() {
  if (saving.value) return;
  if (!form.name.trim()) return uni.showToast({ title: '请输入地块名称', icon: 'none' });
  if (boundary.value.length < 3 || acreage.value <= 0) {
    return uni.showToast({ title: '请先打开地图绘制地块边界', icon: 'none' });
  }
  const crop = form.crop === '其他' ? customCrop.value.trim() : form.crop;
  saving.value = true;
  try {
    const payload = {
      farm_id: farmId.value,
      name: form.name.trim(),
      crop: crop || '',
      boundary: boundary.value,
      soil_type: form.soil_type,
      irrigation: form.irrigation,
      terrain: form.terrain,
      obstacles: form.obstacles,
      remark: form.remark,
    };
    const res = isEdit.value
      ? await request({ url: `/farm-lands/${landId.value}`, method: 'PUT', auth: true, data: payload })
      : await request({ url: '/farm-lands', method: 'POST', auth: true, data: payload });
    if (res.code === 0) {
      uni.showToast({ title: isEdit.value ? '地块已更新' : '地块已新增', icon: 'success' });
      setTimeout(() => uni.navigateBack({ fail: () => {} }), 700);
    }
  } catch (error) {
    console.error('[LandFormPage] save failed', error);
  } finally {
    saving.value = false;
  }
}

function removeLand() {
  uni.showModal({
    title: '删除地块',
    content: '删除后无法恢复，确认删除此地块？',
    success: async ({ confirm }) => {
      if (!confirm || !landId.value) return;
      const res = await request({ url: `/farm-lands/${landId.value}`, method: 'DELETE', auth: true });
      if (res.code === 0) {
        uni.showToast({ title: '地块已删除', icon: 'success' });
        setTimeout(() => uni.navigateBack({ fail: () => {} }), 700);
      }
    },
  });
}
</script>

<style lang="scss">
.land-form-page { min-height: 100vh; padding: 24rpx 32rpx 230rpx; background: $nfx-bg; }
.farm-context { margin-bottom: 18rpx; padding: 22rpx 26rpx; border-radius: 18rpx; background: #eaf6ef; }
.context-label { color: #5d806d; font-size: 21rpx; }
.context-name { margin-top: 6rpx; color: #183d2c; font-size: 30rpx; font-weight: 750; }
.context-hint { margin-top: 6rpx; color: #6b7c70; font-size: 21rpx; }
.form-card { padding: 8rpx 26rpx; border: 1rpx solid #e8eeea; border-radius: 20rpx; background: #fff; box-shadow: $nfx-shadow; }
.field { display: flex; align-items: center; min-height: 100rpx; padding: 14rpx 0; border-bottom: 1rpx solid #f1f5f2; }
.field-label { width: 184rpx; flex: 0 0 184rpx; color: $nfx-text; font-size: 26rpx; }
.field-label.required::before { content: '*'; margin-right: 8rpx; color: #ef4444; }
.field-input { flex: 1; min-width: 0; height: 72rpx; color: $nfx-text; font-size: 27rpx; }
.field-input::placeholder { color: #a0aaa4; }
.boundary-field { display: block; padding: 24rpx 0; }
.boundary-field > .field-label { width: auto; margin-bottom: 14rpx; }
.boundary-box { display: flex; align-items: center; gap: 18rpx; padding: 18rpx; border: 1rpx solid #e8eeea; border-radius: 16rpx; background: #fbfdfb; }
.boundary-icon { width: 68rpx; height: 68rpx; flex: 0 0 68rpx; border-radius: 18rpx; background: #eaf6ef; color: #128653; text-align: center; line-height: 64rpx; font-size: 52rpx; }
.boundary-copy { flex: 1; min-width: 0; }
.boundary-title { color: $nfx-text; font-size: 26rpx; font-weight: 650; }
.boundary-desc { margin-top: 6rpx; color: $nfx-text-3; font-size: 21rpx; }
.boundary-arrow { color: $nfx-text-3; font-size: 38rpx; }
.area-result { display: flex; align-items: baseline; gap: 8rpx; margin-top: 16rpx; padding: 4rpx 4rpx 0; }
.area-number { color: #128653; font-size: 40rpx; font-weight: 800; }
.area-unit { color: #128653; font-size: 23rpx; font-weight: 650; }
.area-square { margin-left: auto; color: $nfx-text-3; font-size: 21rpx; }
.field-hint { margin-top: 12rpx; color: $nfx-text-3; font-size: 21rpx; }
.crop-list { flex: 1; display: flex; flex-wrap: wrap; gap: 12rpx; }
.crop-chip { padding: 12rpx 18rpx; border: 1rpx solid #e5e7eb; border-radius: 999rpx; background: #fff; color: $nfx-text-2; font-size: 22rpx; }
.crop-chip.active { border-color: #128653; background: #eaf6ef; color: #128653; }
.custom-crop { margin: 12rpx 0 8rpx 184rpx; padding: 0 12rpx; border: 1rpx solid #e8eeea; border-radius: 10rpx; }
.textarea-field { align-items: flex-start; }
.textarea-field .field-label { padding-top: 18rpx; }
.field-textarea { flex: 1; min-height: 104rpx; padding: 16rpx; border: 1rpx solid #edf0ee; border-radius: 14rpx; color: $nfx-text; font-size: 25rpx; line-height: 1.5; }
.field-textarea::placeholder { color: #a0aaa4; }
.last-field { border-bottom: 0; }
.bottom-spacer { height: 24rpx; }
.save-bar { position: fixed; right: 0; bottom: 0; left: 0; z-index: 5; padding: 18rpx 32rpx calc(26rpx + env(safe-area-inset-bottom)); border-top: 1rpx solid #edf0ee; background: #fff; }
.save-button { height: 88rpx; border-radius: 12rpx; background: #128653; color: #fff; text-align: center; line-height: 88rpx; font-size: 29rpx; font-weight: 700; }
.save-button.disabled { opacity: .55; }
.delete-button { padding-top: 18rpx; color: #dc4444; text-align: center; font-size: 24rpx; }
</style>
