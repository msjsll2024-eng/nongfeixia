<template>
  <view class="page-root acceptance-page">
    <view class="hero">
      <view class="t">作业验收</view>
      <view class="s">请业主确认作业质量与实际作业面积</view>
    </view>
    <view class="stepper-wrap">
      <NfxStepper :current="order ? statusToStep(order.status) : 3" />
    </view>
    <view v-if="!id" class="wrap"><NfxEmpty icon="✅" text="请选择订单" /></view>
    <template v-else>
      <view v-if="!order" class="loading-wrap">加载中…</view>
      <template v-else>
        <view class="card">
          <view class="row"><text class="k">地点</text><text class="v">{{ order.location_name }}</text></view>
          <view class="row"><text class="k">作物</text><text class="v">{{ order.crop }}</text></view>
          <view class="row"><text class="k">服务</text><text class="v">{{ order.service_type }}</text></view>
          <view class="row"><text class="k">面积</text><text class="v">{{ order.acreage }} 亩</text></view>
          <view class="row"><text class="k">飞手</text><text class="v">{{ order.pilot_name || '未指派' }}</text></view>
          <view class="row"><text class="k">价格</text><text class="v price">¥ {{ finalPrice }} /亩</text></view>
        </view>

        <!-- 飞手视角 -->
        <template v-if="isPilot">
          <!-- 审查中 -->
          <view v-if="order.status === 'pending_acceptance'" class="status-box reviewing">
            <text class="status-ico">⏳</text>
            <text class="status-title">已提交验收</text>
            <text class="status-desc">订单已提交验收，正在进行作业验收审查，请耐心等待</text>
            <view class="btn btn-main" @tap="onBack">返回任务列表</view>
          </view>

          <!-- 验收通过 -->
          <view v-else-if="order.status === 'completed'" class="status-box passed">
            <text class="status-ico">✅</text>
            <text class="status-title">验收通过</text>
            <text class="status-desc">作业已通过验收，已生成作业报告</text>
            <view class="btn btn-main" @tap="goReport">查看作业报告</view>
            <view class="btn btn-ghost" @tap="onBack">返回任务列表</view>
          </view>

          <!-- 验收未通过 -->
          <view v-else-if="failedAcc" class="status-box failed">
            <text class="status-ico">❌</text>
            <text class="status-title">验收未通过</text>
            <view class="fail-reason-box">
              <text class="fail-label">不通过理由：</text>
              <text class="fail-reason">{{ failedAcc.comment || '作业质量未达标，请重新作业后再次提交验收' }}</text>
            </view>
            <view class="btn btn-main" @tap="goPrepare">返回重新准备</view>
          </view>
        </template>

        <!-- 业主视角 -->
        <template v-else>
          <view class="block">
            <view class="block-title">验收结果</view>
            <view class="result-row">
              <view :class="['r-chip', result === 'pass' && 'active-pass']" @tap="result = 'pass'">✅ 通过</view>
              <view :class="['r-chip', result === 'fail' && 'active-fail']" @tap="result = 'fail'">❌ 返工</view>
            </view>
          </view>

          <view class="block">
            <view class="block-title">业主评价 / 备注（可选）</view>
            <textarea
              v-model="comment" class="comment"
              placeholder="对作业质量、飞手服务的评价，选填"
              maxlength="200" auto-height
            />
          </view>

          <view class="block">
            <view class="block-title">现场照片（{{ images.length }}/9）</view>
            <view class="images-row">
              <view v-for="(img, i) in images" :key="i" class="img-box">
                <text class="del" @tap="images.splice(i,1)">✕</text>
                <image class="img" :src="img" mode="aspectFill" />
              </view>
              <view v-if="images.length < 9" class="img-box add" @tap="pickImage">
                <text class="plus">+</text>
                <text class="label">上传</text>
              </view>
            </view>
          </view>

          <view class="actions" v-if="!submitted">
            <view class="btn btn-ghost" @tap="onBack">返回详情</view>
            <view :class="['btn btn-main', !result && 'disabled']" @tap="onSubmit">
              {{ result === 'pass' ? '确认验收通过' : '提交返工' }}
            </view>
          </view>
          <view class="submitted-box" v-else>
            <text class="submitted-icon">✅</text>
            <text class="submitted-text">已提交验收</text>
            <view class="submitted-btn" @tap="onBack">返回详情</view>
          </view>
        </template>
      </template>
    </template>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import NfxEmpty from '@/components/NfxEmpty.vue';
import NfxStepper from '@/components/NfxStepper.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import { useReportsStore } from '@/stores/reports';
import { statusToStep } from '@/types';
import { showLoading, hideLoading } from '@/utils/loading';
import type { OrderItem } from '@/types';

const auth = useAuthStore();
const store = useOrdersStore();
const reports = useReportsStore();

const id = ref('');
const order = ref<OrderItem | null>(null);
const result = ref<'pass' | 'fail' | ''>('');
const comment = ref('');
const images = reactive<string[]>([]);
const submitted = ref(false);

const finalPrice = computed(() => {
  if (!order.value) return 0;
  return order.value.selected_quote_price ?? order.value.price ?? 0;
});

const isPilot = computed(() => auth.isPilot);

const failedAcc = computed(() => {
  const acc: any = (order.value as any)?.acceptance;
  if (acc && acc.result === 'fail') return acc;
  return null;
});

function goReport() {
  uni.navigateTo({ url: `/pages/pilot/report-detail/index?id=${id.value}`, fail: () => {} });
}
function goPrepare() {
  uni.redirectTo({ url: `/pages/pilot/prepare/index?id=${id.value}`, fail: () => {} });
}

onLoad((opts: any) => { id.value = opts?.id || ''; });
onMounted(async () => {
  if (!id.value) return;
  await auth.ensureLogin(true).catch(() => {});
  order.value = await store.loadDetail(id.value, true);
});
async function pickImage() {
  try {
    const r: any = await uni.chooseImage({ count: 9 - images.length, sizeType: ['compressed'] });
    const files = (r?.tempFilePaths || r?.tempFiles?.map?.((f: any) => f.path)) || [];
    files.forEach((p: string) => images.push(p));
  } catch {}
}
function onBack() { uni.navigateBack({ fail: () => uni.navigateTo({ url: `/pages/farm/order-detail/index?id=${id.value}`, fail: () => {}}) }); }
async function onSubmit() {
  if (!result.value) return uni.showToast({ title: '请选择验收结果', icon: 'none' });
  showLoading('提交中…');
  try {
    const ok = await store.acceptanceOrder(id.value, result.value, comment.value, [...images]);
    hideLoading();
    if (ok) {
      reports.invalidate(id.value);
      submitted.value = true;
      uni.showToast({
        title: result.value === 'pass' ? '验收通过，已生成报告' : '已提交返工',
        icon: 'success',
      });
    }
  } catch { hideLoading(); }
}
</script>

<style lang="scss">
.acceptance-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 40rpx; }
.hero { padding: calc(100rpx + env(safe-area-inset-top)) 32rpx 30rpx; background: linear-gradient(180deg,#ecfdf5,$nfx-bg); }
.stepper-wrap { margin: 0 32rpx 24rpx; padding: 24rpx 28rpx; background: #fff; border-radius: 20rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,0.05); }
.hero .t { font-size: 40rpx; font-weight: 800; color: $nfx-text; }
.hero .s { margin-top: 8rpx; color: $nfx-text-2; font-size: 24rpx; }
.wrap { padding: 200rpx 0; }
.card { margin: 24rpx 32rpx; padding: 28rpx; background: #fff; border-radius: 28rpx; box-shadow: $nfx-shadow; }
.row { display: flex; align-items: center; padding: 16rpx 0; border-bottom: 1rpx solid #f3f4f6;
  &:last-child { border-bottom: 0; }
  .k { width: 160rpx; color: $nfx-text-3; font-size: 26rpx; }
  .v { flex: 1; color: $nfx-text; font-size: 28rpx; }
  .v.price { color: $nfx-accent; font-weight: 800; }
}
.block { margin: 24rpx 32rpx 0; padding: 24rpx; background: #fff; border-radius: 24rpx; box-shadow: $nfx-shadow; }
.block-title { font-size: 28rpx; font-weight: 700; }
.result-row { margin-top: 18rpx; display: flex; gap: 20rpx; }
.r-chip {
  flex: 1; height: 100rpx; line-height: 100rpx; text-align: center;
  background: #fff; border: 2rpx solid #e5e7eb; border-radius: 20rpx;
  font-size: 30rpx; font-weight: 700; color: $nfx-text;
}
.r-chip.active-pass { border-color: $nfx-primary; background: #ecfdf5; color: $nfx-primary; }
.r-chip.active-fail { border-color: $nfx-danger; background: #fef2f2; color: $nfx-danger; }
.comment {
  margin-top: 18rpx; width: 100%; min-height: 160rpx; box-sizing: border-box;
  padding: 18rpx 22rpx; background: #f9fafb; border: 1rpx solid #e5e7eb;
  border-radius: 16rpx; font-size: 26rpx; line-height: 1.6;
}
.images-row { margin-top: 18rpx; display: grid; grid-template-columns: repeat(4, 1fr); gap: 14rpx; }
.img-box {
  position: relative; width: 100%; padding-top: 100%;
  border-radius: 16rpx; overflow: hidden;
  background: #f3f4f6;
}
.img-box .img { position: absolute; inset: 0; width: 100%; height: 100%; }
.img-box .del {
  position: absolute; top: 6rpx; right: 6rpx; z-index: 2;
  width: 36rpx; height: 36rpx; line-height: 32rpx; text-align: center;
  background: rgba(239,68,68,0.9); color: #fff; border-radius: 50%; font-size: 22rpx;
}
.img-box.add {
  background: repeating-linear-gradient(135deg, #f3f4f6 0 18rpx, #e5e7eb 18rpx 36rpx);
  display: flex; flex-direction: column; align-items: center; justify-content: center;
  padding: 0; padding-top: 0; height: auto; aspect-ratio: 1/1;
}
.img-box.add .plus { font-size: 60rpx; color: #9ca3af; }
.img-box.add .label { font-size: 22rpx; color: #9ca3af; margin-top: 4rpx; }

.actions { margin: 32rpx; display: flex; gap: 20rpx; }
.btn { height: 92rpx; line-height: 92rpx; text-align: center; border-radius: 46rpx; font-size: 28rpx; font-weight: 700; }
.btn-ghost { flex: 1; background: #fff; color: $nfx-text; border: 1rpx solid #e5e7eb; }
.btn-main { flex: 2; background: linear-gradient(135deg,#14a66b,#148653); color: #fff; }
.btn-main.disabled { opacity: 0.5; }
.submitted-box {
  margin: 32rpx; padding: 48rpx 32rpx;
  background: #fff; border-radius: 28rpx; box-shadow: $nfx-shadow;
  display: flex; flex-direction: column; align-items: center; gap: 16rpx;
}
.submitted-icon { font-size: 72rpx; }
.submitted-text { font-size: 32rpx; font-weight: 700; color: $nfx-primary; }
.submitted-btn {
  margin-top: 16rpx; width: 100%; height: 88rpx; line-height: 88rpx;
  text-align: center; border-radius: 44rpx; background: linear-gradient(135deg,#14a66b,#148653);
  color: #fff; font-size: 28rpx; font-weight: 700;
}
.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }

.status-box {
  margin: 24rpx 32rpx; padding: 48rpx 32rpx;
  background: #fff; border-radius: 28rpx; box-shadow: $nfx-shadow;
  display: flex; flex-direction: column; align-items: center; gap: 16rpx;
}
.status-box .status-ico { font-size: 80rpx; }
.status-box .status-title { font-size: 36rpx; font-weight: 800; }
.status-box .status-desc { font-size: 26rpx; color: $nfx-text-3; text-align: center; line-height: 1.6; margin-bottom: 16rpx; }
.status-box.reviewing .status-title { color: #d97706; }
.status-box.passed .status-title { color: $nfx-primary; }
.status-box.failed .status-title { color: $nfx-danger; }
.status-box .btn { width: 100%; margin-top: 8rpx; }
.fail-reason-box {
  width: 100%; margin: 12rpx 0 16rpx; padding: 24rpx;
  background: #fef2f2; border: 1rpx solid #fecaca; border-radius: 16rpx;
}
.fail-label { font-size: 26rpx; font-weight: 700; color: $nfx-danger; }
.fail-reason { display: block; margin-top: 10rpx; font-size: 26rpx; color: #991b1b; line-height: 1.6; }
</style>
