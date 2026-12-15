<template>
  <view :class="['publish-panel-wrap', show && 'open']">
    <view class="mask" @tap="onClose" />
    <view :class="['panel', show && 'panel-open']">
      <view class="panel-header">
        <view class="ph-title">发布作业需求</view>
        <view class="ph-close" @tap="onClose">✕</view>
      </view>
      <scroll-view scroll-y class="panel-body" :show-scrollbar="false">
        <view class="field">
          <view class="f-label">📋 订单类型</view>
          <view class="type-row">
            <view
              v-for="t in TYPES" :key="t.key"
              :class="['type-btn', form.order_type === t.key && 'active', `type-${t.key}`]"
              @tap="form.order_type = t.key"
            >
              <text class="t-ico">{{ t.ico }}</text>
              <text class="t-label">{{ t.label }}</text>
              <text class="t-desc">{{ t.desc }}</text>
            </view>
          </view>
        </view>

        <view v-if="form.order_type === 'dispatch'" class="field">
          <view class="f-label">🎯 定向派单给</view>
          <view v-if="pilots.length" class="pilot-row">
            <view
              v-for="p in pilots.slice(0,8)" :key="p.id"
              :class="['p-pill', form.pilot_id === p.id && 'active']"
              @tap="pickPilot(p)"
            >
              <text class="p-name">{{ p.name }}</text>
              <text class="p-rating" v-if="p.rating">★ {{ p.rating }}</text>
            </view>
          </view>
          <view v-else class="empty-pilots">
            暂无可指派飞手，请先在后台 pilots 字典添加，或改用「一口价/竞价」类型
          </view>
        </view>

        <view class="field">
          <view class="f-label">📍 位置</view>
          <input v-if="form.location_name" class="f-input" v-model="form.location_name" placeholder="请选择位置" />
          <view v-else class="f-btn" @tap="pickLocation">点击选择位置</view>
        </view>

        <view class="field">
          <view class="f-label">🌱 作物</view>
          <NfxPicker v-model="form.crop" :range="crops" range-key="name" />
          <view v-if="!crops.length" class="field-tip">作物字典加载中…</view>
        </view>

        <view class="field">
          <view class="f-label">🛩️ 服务类型</view>
          <NfxPicker v-model="form.service_type" :range="services" range-key="name" />
          <view v-if="!services.length" class="field-tip">服务字典加载中…</view>
        </view>

        <view class="field">
          <view class="f-label">📏 面积 (亩)</view>
          <input class="f-input" type="digit" v-model="form.acreage" placeholder="请输入亩数" />
        </view>

        <view v-if="form.order_type !== 'quote'" class="field">
          <view class="f-label">💰 {{ form.order_type === 'dispatch' ? '派单单价 (元/亩)' : '一口价 (元/亩)' }}</view>
          <input class="f-input" type="digit" v-model="form.price" :placeholder="form.order_type === 'rush' ? '填价格，飞手可直接抢单' : '必填，派单价格'" />
        </view>
        <view v-else class="tip-row">
          <text class="tip ico">💰</text>
          <text class="tip text">竞价订单：留空价格，由飞手自主报价，您确认中标</text>
        </view>

        <view class="field">
          <view class="f-label">📝 备注说明</view>
          <textarea
            class="f-input f-textarea"
            v-model="form.note"
            placeholder="地形/障碍/施药要求等，选填"
            maxlength="200"
            auto-height
          />
        </view>
      </scroll-view>

      <view class="panel-foot">
        <view :class="['submit-btn', submitting && 'disabled']" @tap="onSubmit">
          <text v-if="!submitting">{{ form.order_type === 'dispatch' ? '立即派单' : form.order_type === 'rush' ? '立即发布一口价' : '发布竞价需求' }}</text>
          <text v-else>提交中…</text>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { computed, reactive, watch } from 'vue';
import { useHomeStore } from '@/stores/home';
import { usePilotsStore } from '@/stores/reports';
import { useAuthStore } from '@/stores/auth';
import { request } from '@/utils/request';
import type { PilotItem } from '@/types';

const props = defineProps<{ show: boolean }>();
const emit = defineEmits<{ (e: 'close'): void; (e: 'success', data: any): void }>();

const home = useHomeStore();
const pilotsStore = usePilotsStore();
const auth = useAuthStore();

const TYPES = [
  { key: 'dispatch', ico: '🎯', label: '定向派单', desc: '指定飞手' },
  { key: 'rush', ico: '⚡', label: '一口价', desc: '填价即抢' },
  { key: 'quote', ico: '💬', label: '竞价磋商', desc: '飞手报价' },
] as const;

type OrderTypeKey = typeof TYPES[number]['key'];

const crops = reactive<any[]>([]);
const services = reactive<any[]>([]);
const pilots = computed<PilotItem[]>(() => pilotsStore.list);

async function loadDicts() {
  try {
    const [cropRes, svcRes] = await Promise.all([
      request<any[]>({ url: '/dicts/crop-categories', method: 'GET', silent: true, loading: false }),
      request<any[]>({ url: '/dicts/service-categories', method: 'GET', silent: true, loading: false }),
    ]);
    crops.length = 0;
    crops.push(...(Array.isArray(cropRes.data) ? cropRes.data : (home.crops.length ? home.crops : [])));
    services.length = 0;
    services.push(...(Array.isArray(svcRes.data) ? svcRes.data : (home.services.length ? home.services : [])));
  } catch {
    crops.length = 0; crops.push(...(home.crops.length ? home.crops : []));
    services.length = 0; services.push(...(home.services.length ? home.services : []));
  }
}

watch(() => props.show, (v) => {
  if (v) {
    loadDicts();
    pilotsStore.refresh(true).catch(() => {});
  } else {
    setTimeout(resetForm, 300);
  }
}, { immediate: true });

interface PubForm {
  order_type: OrderTypeKey;
  pilot_id: number | null;
  pilot_name: string;
  location_name: string;
  latitude?: number; longitude?: number;
  crop: string; service_type: string;
  acreage: string; price: string; note: string;
}
const form = reactive<PubForm>({
  order_type: 'rush',
  pilot_id: null, pilot_name: '',
  location_name: '', crop: '', service_type: '', acreage: '', price: '', note: '',
});

let submitting = false;

function onClose() {
  if (submitting) return;
  emit('close');
}
function resetForm() {
  form.order_type = 'rush';
  form.pilot_id = null; form.pilot_name = '';
  form.location_name = ''; form.latitude = undefined; form.longitude = undefined;
  form.crop = ''; form.service_type = ''; form.acreage = ''; form.price = ''; form.note = '';
}
watch(() => props.show, (v) => { if (v === false) setTimeout(resetForm, 300); });

function pickPilot(p: PilotItem) {
  form.pilot_id = p.id;
  form.pilot_name = p.name;
}

async function pickLocation() {
  try {
    const r: any = await uni.chooseLocation({});
    if (r && r.name) {
      form.location_name = `${r.name}（${r.address || ''}）`.replace('（）', '');
      form.latitude = Number(r.latitude);
      form.longitude = Number(r.longitude);
    }
  } catch {
    uni.showToast({ title: '未授权位置，可手动填写', icon: 'none' });
  }
}

async function onSubmit() {
  if (submitting) return;
  if (!form.location_name) return uni.showToast({ title: '请选择位置', icon: 'none' });
  if (!form.crop) return uni.showToast({ title: '请选择作物', icon: 'none' });
  if (!form.service_type) return uni.showToast({ title: '请选择服务类型', icon: 'none' });
  const acreage = Number(form.acreage);
  if (!acreage || acreage <= 0) return uni.showToast({ title: '请输入正确面积', icon: 'none' });
  if (form.order_type === 'dispatch') {
    if (!form.pilot_id || !form.pilot_name) return uni.showToast({ title: '请选择要派单的飞手', icon: 'none' });
    if (!form.price) return uni.showToast({ title: '派单需要填写价格', icon: 'none' });
  }
  submitting = true;
  const payload: Record<string, any> = {
    location_name: form.location_name,
    crop: form.crop, service_type: form.service_type,
    acreage, note: form.note || undefined,
    customer_id: auth.me?.id || undefined,
  };
  if (form.order_type === 'dispatch') {
    payload.pilot_id = form.pilot_id;
    payload.pilot_name = form.pilot_name;
    payload.featured = 1;
    payload.price = Number(form.price);
  } else if (form.order_type === 'rush') {
    if (form.price) payload.price = Number(form.price);
  }
  if (form.latitude && form.longitude) { payload.latitude = form.latitude; payload.longitude = form.longitude; }
  try {
    const res = await request<{ id: string }>({ url: '/orders', method: 'POST', auth: true, data: payload });
    if (res.code === 0) {
      uni.showToast({ title: '发布成功', icon: 'success' });
      emit('success', res.data || {});
      emit('close');
    }
  } finally { submitting = false; }
}
</script>

<style lang="scss">
.publish-panel-wrap { position: fixed; inset: 0; z-index: 999; pointer-events: none; }
.publish-panel-wrap.open { pointer-events: auto; }
.publish-panel-wrap .mask { position: absolute; inset: 0; background: rgba(15,23,42,0.45); opacity: 0; transition: opacity 0.25s; }
.publish-panel-wrap.open .mask { opacity: 1; }
.panel {
  position: absolute; left: 0; right: 0; bottom: 0;
  background: #fff; border-top-left-radius: 32rpx; border-top-right-radius: 32rpx;
  transform: translateY(100%); transition: transform 0.28s ease-out;
  display: flex; flex-direction: column; max-height: 88vh;
}
.panel-open { transform: translateY(0); }
.panel-header { display: flex; align-items: center; justify-content: space-between; padding: 28rpx 32rpx; border-bottom: 1rpx solid #f3f4f6; flex-shrink: 0; }
.ph-title { font-size: 32rpx; font-weight: 700; }
.ph-close { width: 52rpx; height: 52rpx; line-height: 52rpx; text-align: center; color: $nfx-text-3; border-radius: 26rpx; background: #f3f4f6; }
.panel-body { padding: 20rpx 32rpx 16rpx; flex: 1; min-height: 0; overflow-y: auto; }
.field { margin-bottom: 24rpx; }
.field-tip { margin-top: 8rpx; font-size: 22rpx; color: $nfx-text-3; }
.f-label { font-size: 24rpx; color: $nfx-text-2; margin-bottom: 10rpx; padding-left: 2rpx; }
.type-row { display: grid; grid-template-columns: repeat(3, 1fr); gap: 14rpx; }
.type-btn {
  display: flex; flex-direction: column; align-items: center; justify-content: center;
  padding: 22rpx 10rpx; border: 2rpx solid #e5e7eb; border-radius: 20rpx;
  background: #fff;
  .t-ico { font-size: 40rpx; }
  .t-label { margin-top: 8rpx; font-size: 26rpx; font-weight: 700; color: $nfx-text; }
  .t-desc { margin-top: 4rpx; font-size: 20rpx; color: $nfx-text-3; }
}
.type-btn.type-dispatch.active { border-color: #3b82f6; background: #eff6ff; .t-label { color: #1d4ed8; } }
.type-btn.type-rush.active { border-color: #f59e0b; background: #fff7ed; .t-label { color: #92400e; } }
.type-btn.type-quote.active { border-color: #14a66b; background: #ecfdf5; .t-label { color: #096744; } }

.pilot-row { display: flex; flex-wrap: wrap; gap: 12rpx; }
.p-pill {
  padding: 12rpx 20rpx; background: #fff; border: 2rpx solid #e5e7eb; border-radius: 999rpx;
  display: flex; align-items: center; gap: 8rpx;
  .p-name { font-size: 26rpx; color: $nfx-text; font-weight: 600; }
  .p-rating { font-size: 20rpx; color: #f59e0b; }
  &.active { border-color: $nfx-primary; background: #ecfdf5; .p-name { color: $nfx-primary; } }
}
.empty-pilots { padding: 20rpx 22rpx; background: #fff7ed; border: 1rpx dashed #f59e0b; border-radius: 16rpx; color: #92400e; font-size: 24rpx; line-height: 1.6; }

.tip-row { display: flex; align-items: center; gap: 10rpx; padding: 18rpx 22rpx; background: #ecfdf5; border-radius: 16rpx; color: #096744; font-size: 24rpx; margin-bottom: 24rpx; }

.f-input {
  height: 84rpx; background: #fff; border: 1rpx solid #e5e7eb;
  padding: 0 22rpx; border-radius: 16rpx; font-size: 28rpx; color: $nfx-text;
}
.f-textarea { height: auto; min-height: 160rpx; padding: 18rpx 22rpx; line-height: 1.6; }
.f-btn {
  height: 84rpx; line-height: 84rpx; text-align: center;
  background: #fff; border: 1rpx dashed $nfx-primary; color: $nfx-primary;
  border-radius: 16rpx; font-size: 28rpx;
}
.panel-foot {
  padding: 20rpx 32rpx calc(36rpx + env(safe-area-inset-bottom));
  border-top: 1rpx solid #f3f4f6;
  flex-shrink: 0;
  background: #fff;
}
.submit-btn {
  height: 92rpx; line-height: 92rpx; text-align: center;
  background: linear-gradient(135deg,#14a66b,#148653); color: #fff;
  border-radius: 46rpx; font-size: 30rpx; font-weight: 700;
  box-shadow: 0 18rpx 40rpx rgba(25,181,107,0.3);
}
.submit-btn.disabled { opacity: 0.5; }
</style>
