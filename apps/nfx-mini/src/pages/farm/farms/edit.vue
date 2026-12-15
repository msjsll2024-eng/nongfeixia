<template>
  <view class="page-root farm-edit-page">
    <view class="form-card">
      <view class="section-heading"><view class="heading-bar" />基本信息</view>

      <view class="field">
        <view class="field-label required">农场名称</view>
        <input v-model="form.name" class="field-input" placeholder="请输入农场名称" maxlength="48" />
      </view>

      <view class="field">
        <view class="field-label required">农场面积（亩）</view>
        <input v-model="form.acreage" class="field-input" type="digit" placeholder="请输入农场总面积" />
      </view>

      <view class="field">
        <view class="field-label required">农场中心坐标</view>
        <view class="coordinate-row" @tap="openMap">
          <text class="coordinate-value">{{ coordinateLabel }}</text>
          <view class="choose-point">地图选点 ›</view>
        </view>
        <view class="field-hint">点击此处打开独立地图页面，点选农场中心位置</view>
      </view>

      <view class="field">
        <view class="field-label">所在地区</view>
        <view class="region-display">{{ regionLabel }}</view>
      </view>

      <view class="field address-field">
        <view class="field-label">详细地址</view>
        <textarea v-model="form.address" class="field-textarea" placeholder="地图定位后自动识别，也可以补充门牌或道路信息" maxlength="200" />
      </view>

      <view class="field">
        <view class="field-label">农场负责人</view>
        <input v-model="form.contact_name" class="field-input" placeholder="请输入负责人姓名" maxlength="32" />
      </view>

      <view class="field">
        <view class="field-label">联系电话</view>
        <input v-model="form.contact_phone" class="field-input" type="number" placeholder="请输入联系电话" maxlength="20" />
      </view>

      <view class="field last-field">
        <view class="field-label">备注</view>
        <textarea v-model="form.remark" class="field-textarea" placeholder="选填" maxlength="200" />
      </view>
    </view>

    <view class="bottom-spacer" />
    <view class="save-bar">
      <view :class="['save-button', saving && 'disabled']" @tap="save">
        {{ saving ? '保存中…' : (isEdit ? '保存修改' : '创建农场') }}
      </view>
      <view v-if="isEdit" class="delete-button" @tap="removeFarm">删除农场</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, ref } from 'vue';
import { onLoad, onShow } from '@dcloudio/uni-app';
import { request } from '@/utils/request';
import { resetLoading } from '@/utils/loading';

interface FarmForm {
  name: string;
  acreage: string;
  province: string;
  city: string;
  district: string;
  town: string;
  village: string;
  address: string;
  location_name: string;
  latitude: number | null;
  longitude: number | null;
  contact_name: string;
  contact_phone: string;
  remark: string;
}

const emptyForm = (): FarmForm => ({
  name: '',
  acreage: '',
  province: '',
  city: '',
  district: '',
  town: '',
  village: '',
  address: '',
  location_name: '',
  latitude: null,
  longitude: null,
  contact_name: '',
  contact_phone: '',
  remark: '',
});

const form = ref<FarmForm>(emptyForm());
const isEdit = ref(false);
const farmId = ref<number | null>(null);
const saving = ref(false);

const coordinateLabel = computed(() => {
  if (form.value.latitude == null || form.value.longitude == null) return '尚未设置，请在地图上选点';
  return `${form.value.latitude.toFixed(6)}, ${form.value.longitude.toFixed(6)}`;
});
const regionLabel = computed(() => {
  const address = [form.value.province, form.value.city, form.value.district, form.value.town, form.value.village].filter(Boolean).join('');
  return address || form.value.location_name || '选点后自动识别';
});

onLoad(async (options: any) => {
  resetLoading();
  if (!options?.id) return;
  isEdit.value = true;
  farmId.value = Number(options.id);
  uni.setNavigationBarTitle({ title: '编辑农场' });
  await loadFarm(farmId.value);
});

onShow(() => {
  const result = uni.getStorageSync('farm_map_result');
  if (!result || result.mode !== 'center') return;
  uni.removeStorageSync('farm_map_result');
  form.value.latitude = Number(result.latitude);
  form.value.longitude = Number(result.longitude);
  form.value.location_name = String(result.location_name || '');
});

async function loadFarm(id: number) {
  try {
    const res = await request<FarmForm>({ url: `/farms/${id}`, method: 'GET', silent: true });
    if (res.code === 0 && res.data) {
      const d: any = res.data;
      form.value = {
        name: d.name || '',
        acreage: String(d.acreage || ''),
        province: d.province || '',
        city: d.city || '',
        district: d.district || '',
        town: d.town || '',
        village: d.village || '',
        address: d.address || '',
        location_name: d.location_name || '',
        latitude: d.latitude == null ? null : Number(d.latitude),
        longitude: d.longitude == null ? null : Number(d.longitude),
        contact_name: d.contact_name || '',
        contact_phone: d.contact_phone || '',
        remark: d.remark || '',
      };
    }
  } catch (error) {
    console.error('[FarmEditPage] load failed', error);
  }
}

function openMap() {
  resetLoading();
  const latitude = form.value.latitude == null ? '' : String(form.value.latitude);
  const longitude = form.value.longitude == null ? '' : String(form.value.longitude);
  const url = `/pages/farm/map-editor/index?mode=center&latitude=${latitude}&longitude=${longitude}`;
  try {
    uni.navigateTo({
      url,
      fail: (err: any) => {
        console.error('[FarmEditPage] openMap failed', err);
        uni.showToast({ title: '地图页打开失败，请重试', icon: 'none' });
      },
    });
  } catch (e) {
    console.error('[FarmEditPage] openMap error', e);
    uni.showToast({ title: '地图页打开失败，请重试', icon: 'none' });
  }
}

async function save() {
  if (saving.value) return;
  const acreage = Number(form.value.acreage);
  if (!form.value.name.trim()) return uni.showToast({ title: '请输入农场名称', icon: 'none' });
  if (!Number.isFinite(acreage) || acreage <= 0) return uni.showToast({ title: '请输入有效的农场面积', icon: 'none' });
  if (form.value.latitude == null || form.value.longitude == null) {
    return uni.showToast({ title: '请先在地图上选择农场中心点', icon: 'none' });
  }
  saving.value = true;
  try {
    const payload = {
      ...form.value,
      name: form.value.name.trim(),
      acreage,
      latitude: Number(form.value.latitude),
      longitude: Number(form.value.longitude),
    };
    const res = isEdit.value
      ? await request({ url: `/farms/${farmId.value}`, method: 'PUT', auth: true, data: payload })
      : await request({ url: '/farms', method: 'POST', auth: true, data: payload });
    if (res.code === 0) {
      uni.showToast({ title: isEdit.value ? '农场已更新' : '农场创建成功', icon: 'success' });
      setTimeout(() => uni.navigateBack({ fail: () => {} }), 700);
    }
  } catch (error) {
    console.error('[FarmEditPage] save failed', error);
  } finally {
    saving.value = false;
  }
}

function removeFarm() {
  uni.showModal({
    title: '删除农场',
    content: '农场下存在地块时不能删除。确认继续？',
    success: async ({ confirm }) => {
      if (!confirm || !farmId.value) return;
      const res = await request({ url: `/farms/${farmId.value}`, method: 'DELETE', auth: true });
      if (res.code === 0) {
        uni.showToast({ title: '农场已删除', icon: 'success' });
        setTimeout(() => uni.navigateBack({ fail: () => {} }), 700);
      }
    },
  });
}
</script>

<style lang="scss">
.farm-edit-page { min-height: 100vh; padding: 24rpx 32rpx 220rpx; background: $nfx-bg; }
.form-card { padding: 30rpx 28rpx 8rpx; border: 1rpx solid #e8eeea; border-radius: 20rpx; background: #fff; box-shadow: $nfx-shadow; }
.section-heading { display: flex; align-items: center; gap: 16rpx; margin-bottom: 14rpx; color: $nfx-text; font-size: 32rpx; font-weight: 750; }
.heading-bar { width: 8rpx; height: 42rpx; border-radius: 4rpx; background: #128653; }
.field { display: flex; flex-wrap: wrap; align-items: center; min-height: 100rpx; padding: 16rpx 0; border-bottom: 1rpx solid #f1f5f2; }
.field-label { width: 220rpx; flex: 0 0 220rpx; color: $nfx-text; font-size: 26rpx; }
.field-label.required::before { content: '*'; margin-right: 8rpx; color: #ef4444; }
.field-input { flex: 1; min-width: 0; height: 72rpx; color: $nfx-text; font-size: 27rpx; }
.field-input::placeholder { color: #a0aaa4; }
.coordinate-row { flex: 1; min-width: 0; min-height: 72rpx; display: flex; align-items: center; justify-content: space-between; gap: 12rpx; }
.coordinate-value { min-width: 0; overflow: hidden; color: $nfx-text-2; font-size: 23rpx; text-overflow: ellipsis; white-space: nowrap; }
.choose-point { flex-shrink: 0; padding: 12rpx 0 12rpx 10rpx; color: #128653; font-size: 24rpx; }
.field-hint { flex-basis: 100%; padding: 8rpx 0 14rpx 220rpx; color: $nfx-text-3; font-size: 21rpx; }
.region-display { flex: 1; color: $nfx-text-2; font-size: 26rpx; }
.address-field { align-items: flex-start; }
.address-field .field-label { padding-top: 20rpx; }
.field-textarea { flex: 1; min-height: 112rpx; padding: 18rpx; border: 1rpx solid #edf0ee; border-radius: 14rpx; color: $nfx-text; font-size: 26rpx; line-height: 1.5; }
.field-textarea::placeholder { color: #a0aaa4; }
.last-field { border-bottom: 0; }
.bottom-spacer { height: 24rpx; }
.save-bar { position: fixed; right: 0; bottom: 0; left: 0; z-index: 5; padding: 18rpx 32rpx calc(26rpx + env(safe-area-inset-bottom)); border-top: 1rpx solid #edf0ee; background: #fff; }
.save-button { height: 88rpx; border-radius: 12rpx; background: #128653; color: #fff; text-align: center; line-height: 88rpx; font-size: 29rpx; font-weight: 700; }
.save-button.disabled { opacity: .55; }
.delete-button { padding-top: 18rpx; color: #dc4444; text-align: center; font-size: 24rpx; }
</style>
