<template>
  <view class="page-root prepare-page">
    <view v-if="!id" class="wrap"><NfxEmpty icon="🛠️" text="请选择订单进行作业准备" /></view>
    <template v-else>
      <view class="hero">
        <view class="t">作业准备</view>
        <view class="s">{{ order?.location_name || '订单 ' + id.slice(0,8) }}</view>
      </view>
      <view class="stepper-wrap">
        <NfxStepper :current="1" />
      </view>
      <view v-if="!order" class="loading-wrap">加载中…</view>
      <template v-else>
        <view class="card">
          <view class="row"><text class="k">订单类型</text><text class="v">{{ orderTypeLabel(classifyOrder(order)) }}</text></view>
          <view class="row"><text class="k">地块</text><text class="v">{{ order.location_name }}</text></view>
          <view class="row"><text class="k">作物</text><text class="v">{{ order.crop }}</text></view>
          <view class="row"><text class="k">服务</text><text class="v">{{ order.service_type }}</text></view>
          <view class="row"><text class="k">面积</text><text class="v">{{ order.acreage }} 亩</text></view>
          <view class="row"><text class="k">价格</text><text class="v price">{{ classifyOrder(order) === 'rush' ? '¥' + finalPrice : '¥' + finalPrice + ' /亩' }}</text></view>
          <view class="row"><text class="k">状态</text><text class="v status">{{ statusLabel(order.status) }}</text></view>
          <view v-if="order.note || order.customer_requirement" class="row">
            <text class="k">备注</text>
            <text class="v">{{ order.note || order.customer_requirement }}</text>
          </view>
        </view>

        <view v-if="preparations.length === 0" class="empty-tip">
          该订单暂未配置作业准备项，请联系后台管理员配置。
        </view>

        <view v-for="(p, pi) in preparations" :key="p.id" class="prep-card">
          <view class="prep-head">
            <view class="prep-idx">{{ pi + 1 }}</view>
            <view class="prep-title">{{ p.title }}</view>
            <view v-if="p.status === 1" class="prep-done">✓ 已完成</view>
          </view>

          <view class="check-list">
            <view v-for="ct in p.check_types" :key="ct" class="check-item">
              <view class="check-top" @tap.stop="onCheckTap(p, ct)">
                <view :class="['box', isDone(p, ct) && 'done']">{{ isDone(p, ct) ? '✓' : '' }}</view>
                <text class="check-label">{{ CHECK_LABELS[ct] }}</text>
                <view class="check-action">{{ getActionText(p, ct) }}</view>
              </view>
              <view class="check-result" v-if="getResult(p, ct)">
                <block v-if="ct === 'location'">
                  <text class="result-text">📍 {{ getResult(p, ct).address || '已定位' }}</text>
                  <text class="result-sub" v-if="getResult(p, ct).latitude">
                    经度 {{ getResult(p, ct).longitude }}，纬度 {{ getResult(p, ct).latitude }}
                  </text>
                </block>
                <block v-else-if="ct === 'photo' || ct === 'camera' || ct === 'watermark_camera'">
                  <image :src="fullUrl(getResult(p, ct).url)" mode="aspectFill" class="result-img" />
                  <text v-if="ct === 'watermark_camera'" class="result-sub">已添加水印</text>
                </block>
                <block v-else-if="ct === 'video' || ct === 'record_video'">
                  <video :src="fullUrl(getResult(p, ct).url)" class="result-video" controls />
                </block>
                <block v-else-if="ct === 'voice'">
                  <view class="voice-player">
                    <text class="voice-icon">🎵</text>
                    <text class="voice-name">语音消息</text>
                    <audio :src="fullUrl(getResult(p, ct).url)" controls class="voice-audio" />
                  </view>
                </block>
                <block v-else-if="ct === 'text'">
                  <text class="result-text">{{ getResult(p, ct).text }}</text>
                </block>
                <block v-else-if="ct === 'notify'">
                  <text class="result-text">📢 已通知：{{ getResult(p, ct).targets }}</text>
                </block>
                <block v-else-if="ct === 'confirm'">
                  <text class="result-text">✅ {{ getResult(p, ct).confirmed ? '业主/平台已确认' : '已发送确认请求' }}</text>
                </block>
              </view>
            </view>
          </view>
        </view>

        <view class="actions">
          <view class="btn btn-ghost" @tap="goBack">返回</view>
          <view :class="['btn btn-main', !allPrepsDone && 'disabled']" @tap="onConfirm">确认开始作业</view>
        </view>
      </template>
    </template>

    <view v-if="notifyOpen" class="modal-mask" @tap="notifyOpen = false">
      <view class="modal-sheet" @tap.stop>
        <view class="modal-title">选择通知对象</view>
        <view class="notify-options">
          <view v-for="o in notifyOptions" :key="o.value" class="notify-opt" @tap="onNotifySelect(o.value)">
            <text>{{ o.label }}</text>
          </view>
        </view>
        <view class="modal-cancel" @tap="notifyOpen = false">取消</view>
      </view>
    </view>

    <canvas canvas-id="watermarkCanvas" class="watermark-canvas" />
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, onUnmounted, reactive, ref } from 'vue';
import { onLoad, onShow } from '@dcloudio/uni-app';
import NfxEmpty from '@/components/NfxEmpty.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import { classifyOrder, orderTypeLabel } from '@/types';
import NfxStepper from '@/components/NfxStepper.vue';
import { API_BASE, fullUrl } from '@/utils/request';
import { showLoading, hideLoading } from '@/utils/loading';
import type { OrderItem } from '@/types';

const auth = useAuthStore();
const store = useOrdersStore();
const id = ref('');
const order = ref<OrderItem | null>(null);
const preparations = ref<any[]>([]);
let pollTimer: any = null;

const CHECK_LABELS: Record<string, string> = {
  location: '定位',
  photo: '照片',
  camera: '拍照',
  watermark_camera: '水印拍照',
  video: '视频',
  record_video: '录制视频',
  voice: '语音',
  text: '文本文字',
  notify: '通知',
  confirm: '业主平台确认',
};

const notifyOpen = ref(false);
const notifyContext = ref<{ prep: any; ct: string } | null>(null);
const notifyOptions = [
  { label: '业主方', value: 'owner' },
  { label: '平台方', value: 'platform' },
  { label: '紧急联系人', value: 'emergency' },
];

const finalPrice = computed(() => {
  if (!order.value) return 0;
  return order.value.selected_quote_price ?? order.value.price ?? 0;
});

const allPrepsDone = computed(() =>
  preparations.value.length > 0 && preparations.value.every((p) => p.status === 1),
);

function statusLabel(s: string) {
  const map: Record<string, string> = {
    pending_quote: '竞价中',
    pending_pickup: '待接单',
    pending_supplement: '待补充',
    pending_confirm: '待确认',
    pending_start: '待开始',
    working: '作业中',
    pending_acceptance: '待验收',
    acceptance_failed: '验收失败',
    completed: '已完成',
    canceled: '已取消',
  };
  return map[s] || '处理中';
}

function isDone(p: any, ct: string) {
  const recs = p.records || [];
  return recs.some((r: any) => r.check_type === ct && r.status === 1);
}

function getResult(p: any, ct: string) {
  const recs = p.records || [];
  const r = recs.find((x: any) => x.check_type === ct && x.status === 1);
  return r ? r.result : null;
}

function getActionText(p: any, ct: string) {
  if (isDone(p, ct)) return '已完成';
  const map: Record<string, string> = {
    location: '获取定位',
    photo: '选择照片',
    camera: '拍照',
    watermark_camera: '水印拍照',
    video: '选择视频',
    record_video: '录制视频',
    voice: '录音',
    text: '输入文字',
    notify: '发送通知',
    confirm: '发送确认',
  };
  return map[ct] || '执行';
}

async function uploadFile(filePath: string, folder = 'prep'): Promise<string> {
  return new Promise((resolve, reject) => {
    uni.uploadFile({
      url: `${API_BASE}/api/upload/mini?folder=${folder}`,
      filePath,
      name: 'file',
      header: { Authorization: `Bearer ${auth.token}` },
      success: (res) => {
        try {
          const d = JSON.parse(res.data);
          if (d.code === 0) resolve(d.data.url);
          else reject(new Error(d.msg || '上传失败'));
        } catch { reject(new Error('上传失败')); }
      },
      fail: reject,
    });
  });
}

async function submitCheck(p: any, ct: string, result: any) {
  const ok = await store.submitCheck(p.id, ct, result);
  if (ok) {
    uni.showToast({ title: '已提交', icon: 'success' });
    loadPreparations();
  } else {
    uni.showToast({ title: '提交失败', icon: 'none' });
  }
  return ok;
}

async function loadPreparations() {
  if (!id.value) return;
  preparations.value = await store.listPreparations(id.value, true);
}

function onCheckTap(p: any, ct: string) {
  if (isDone(p, ct)) return;
  switch (ct) {
    case 'location': doLocation(p); break;
    case 'photo': doPhoto(p, 'album'); break;
    case 'camera': doPhoto(p, 'camera'); break;
    case 'watermark_camera': doWatermarkPhoto(p); break;
    case 'video': doVideo(p, 'album'); break;
    case 'record_video': doVideo(p, 'camera'); break;
    case 'voice': doVoice(p); break;
    case 'text': doText(p); break;
    case 'notify': doNotify(p); break;
    case 'confirm': doConfirm(p); break;
  }
}

function doLocation(p: any) {
  showLoading('定位中…');
  uni.getLocation({
    type: 'gcj02',
    success: async (loc) => {
      hideLoading();
      let address = '';
      try {
        const r: any = await new Promise((resolve) => {
          uni.request({
            url: `https://apis.map.qq.com/ws/geocoder/v1/?location=${loc.latitude},${loc.longitude}&key=OB4BZ-D4W3U-B7VVO-4PJWW-6TKDJ-WPB77`,
            success: (res: any) => resolve(res),
            fail: () => resolve(null),
          });
        });
        if (r?.data?.result?.address) address = r.data.result.address;
      } catch { /* ignore */ }
      const result = { latitude: loc.latitude, longitude: loc.longitude, address: address || `经纬度 ${loc.longitude},${loc.latitude}` };
      submitCheck(p, 'location', result);
    },
    fail: () => {
      hideLoading();
      uni.showToast({ title: '定位失败，请检查权限', icon: 'none' });
    },
  });
}

function doPhoto(p: any, source: 'album' | 'camera') {
  uni.chooseImage({
    count: 1,
    sourceType: [source],
    success: async (res) => {
      const path = res.tempFilePaths[0];
      showLoading('上传中…');
      try {
        const url = await uploadFile(path, 'prep');
        hideLoading();
        submitCheck(p, source === 'album' ? 'photo' : 'camera', { url });
      } catch {
        hideLoading();
        uni.showToast({ title: '上传失败', icon: 'none' });
      }
    },
  });
}

function doWatermarkPhoto(p: any) {
  uni.chooseImage({
    count: 1,
    sourceType: ['camera'],
    success: async (res) => {
      const path = res.tempFilePaths[0];
      showLoading('处理中…');
      try {
        const wmPath = await addWatermark(path);
        const url = await uploadFile(wmPath, 'prep');
        hideLoading();
        submitCheck(p, 'watermark_camera', { url });
      } catch {
        hideLoading();
        uni.showToast({ title: '处理失败', icon: 'none' });
      }
    },
  });
}

function addWatermark(srcPath: string): Promise<string> {
  return new Promise((resolve) => {
    const ctx = uni.createCanvasContext('watermarkCanvas');
    uni.getImageInfo({
      src: srcPath,
      success: (img) => {
        const w = 750;
        const h = Math.round((w * img.height) / img.width);
        ctx.drawImage(srcPath, 0, 0, w, h);
        ctx.setFillStyle('rgba(0,0,0,0.5)');
        ctx.fillRect(0, h - 140, w, 140);
        ctx.setFillStyle('#ffffff');
        ctx.setFontSize(22);
        const now = new Date();
        const timeStr = `${now.getFullYear()}-${String(now.getMonth()+1).padStart(2,'0')}-${String(now.getDate()).padStart(2,'0')} ${String(now.getHours()).padStart(2,'0')}:${String(now.getMinutes()).padStart(2,'0')}`;
        ctx.fillText(`时间：${timeStr}`, 20, h - 100);
        ctx.fillText(`地点：${order.value?.location_name || ''}`, 20, h - 68);
        ctx.fillText(`作业：${order.value?.service_type || ''} ${order.value?.crop || ''}`, 20, h - 36);
        ctx.draw(false, () => {
          setTimeout(() => {
            uni.canvasToTempFilePath({
              canvasId: 'watermarkCanvas',
              x: 0, y: 0, width: w, height: h,
              destWidth: w, destHeight: h,
              success: (r) => resolve(r.tempFilePath),
              fail: () => resolve(srcPath),
            });
          }, 200);
        });
      },
      fail: () => resolve(srcPath),
    });
  });
}

function doVideo(p: any, source: 'album' | 'camera') {
  uni.chooseVideo({
    sourceType: [source],
    maxDuration: 60,
    success: async (res) => {
      showLoading('上传中…');
      try {
        const url = await uploadFile(res.tempFilePath, 'prep');
        hideLoading();
        submitCheck(p, source === 'album' ? 'video' : 'record_video', { url, duration: res.duration });
      } catch {
        hideLoading();
        uni.showToast({ title: '上传失败', icon: 'none' });
      }
    },
  });
}

function doVoice(p: any) {
  const recorder = uni.getRecorderManager();
  let recording = false;
  const start = () => {
    recorder.start({ duration: 60000, format: 'mp3' });
    recording = true;
    uni.showToast({ title: '正在录音…点击停止', icon: 'none', duration: 60000 });
  };
  const stop = async () => {
    if (!recording) return;
    recorder.stop();
    recording = false;
  };
  recorder.onStop(async (res) => {
    uni.hideToast();
    showLoading('上传中…');
    try {
      const url = await uploadFile(res.tempFilePath, 'prep');
      hideLoading();
      submitCheck(p, 'voice', { url, duration: res.duration });
    } catch {
      hideLoading();
      uni.showToast({ title: '上传失败', icon: 'none' });
    }
  });
  recorder.onError(() => {
    uni.hideToast();
    uni.showToast({ title: '录音失败', icon: 'none' });
  });
  if (!recording) start();
  else stop();
  setTimeout(() => { if (recording) stop(); }, 60000);
}

function doText(p: any) {
  uni.showModal({
    title: '输入文字',
    editable: true,
    placeholderText: '请输入备注内容',
    success: (res) => {
      if (res.confirm && res.content) {
        submitCheck(p, 'text', { text: res.content });
      }
    },
  });
}

function doNotify(p: any) {
  notifyContext.value = { prep: p, ct: 'notify' };
  notifyOpen.value = true;
}

function onNotifySelect(value: string) {
  const ctx = notifyContext.value;
  notifyOpen.value = false;
  if (!ctx) return;
  const label = notifyOptions.find((o) => o.value === value)?.label || value;
  const msg = `本订单在作业准备中，特此报告！`;
  submitCheck(ctx.prep, 'notify', { targets: label, message: msg, sent: true });
}

function doConfirm(p: any) {
  uni.showModal({
    title: '业主平台确认',
    content: '确认发送确认请求给业主/平台？',
    success: (res) => {
      if (res.confirm) {
        submitCheck(p, 'confirm', { confirmed: false, sent: true });
      }
    },
  });
}

onLoad((opts: any) => { id.value = opts?.id || ''; });
onMounted(async () => {
  if (!id.value) return;
  await auth.ensureLogin(true).catch(() => {});
  order.value = await store.loadDetail(id.value, true);
  if (order.value && order.value.status === 'pending_confirm') {
    await store.updateStatus(id.value, 'pending_start');
    order.value = await store.loadDetail(id.value, true);
  }
  loadPreparations();
});
onShow(() => {
  if (id.value) loadPreparations();
  if (!pollTimer) pollTimer = setInterval(() => { if (id.value) loadPreparations(); }, 5000);
});
onUnmounted(() => {
  if (pollTimer) { clearInterval(pollTimer); pollTimer = null; }
});

async function onConfirm() {
  if (!allPrepsDone.value) return uni.showToast({ title: '请先完成所有作业准备', icon: 'none' });
  const ok = await store.updateStatus(id.value, 'working');
  if (ok) {
    uni.showToast({ title: '已进入作业中', icon: 'success' });
    setTimeout(() => uni.redirectTo({ url: `/pages/farm/monitor-detail/index?id=${id.value}` }), 600);
  }
}
function goBack() { uni.navigateBack({ fail: () => uni.reLaunch({ url: '/pages/pilot/hall/index' }) }); }
</script>

<style lang="scss">
.prepare-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 40rpx; }
.wrap { padding: 200rpx 0; }
.hero { padding: calc(80rpx + env(safe-area-inset-top)) 32rpx 30rpx; background: linear-gradient(180deg,#eff6ff,$nfx-bg); }
.hero .t { font-size: 40rpx; font-weight: 800; color: $nfx-text; }
.hero .s { margin-top: 8rpx; color: $nfx-text-2; font-size: 24rpx; }
.stepper-wrap { margin: 0 32rpx 24rpx; padding: 24rpx 28rpx; background: #fff; border-radius: 20rpx; box-shadow: $nfx-shadow; }
.card { margin: 24rpx 32rpx; padding: 28rpx; background: #fff; border-radius: 28rpx; box-shadow: $nfx-shadow; }
.row { display: flex; align-items: center; padding: 16rpx 0; border-bottom: 1rpx solid #f3f4f6;
  &:last-child { border-bottom: 0; }
  .k { width: 160rpx; color: $nfx-text-3; font-size: 26rpx; }
  .v { flex: 1; color: $nfx-text; font-size: 28rpx; }
  .v.price { color: $nfx-accent; font-weight: 800; }
  .v.status { color: #16a34a; font-weight: 700; }
}
.empty-tip { margin: 24rpx 32rpx; padding: 40rpx; background: #fff; border-radius: 24rpx; text-align: center; color: $nfx-text-3; font-size: 26rpx; }
.prep-card { margin: 24rpx 32rpx; background: #fff; border-radius: 24rpx; overflow: hidden; box-shadow: $nfx-shadow; }
.prep-head { display: flex; align-items: center; gap: 16rpx; padding: 24rpx 24rpx 16rpx; }
.prep-idx { width: 48rpx; height: 48rpx; line-height: 48rpx; text-align: center; border-radius: 50%; background: $nfx-primary; color: #fff; font-size: 26rpx; font-weight: 700; }
.prep-title { flex: 1; font-size: 30rpx; font-weight: 700; color: $nfx-text; }
.prep-done { color: #14a66b; font-size: 24rpx; font-weight: 600; }
.check-list { padding: 0 24rpx 24rpx; }
.check-item { padding: 16rpx 0; border-bottom: 1rpx solid #f3f4f6;
  &:last-child { border-bottom: 0; }
}
.check-top { display: flex; align-items: center; gap: 16rpx; }
.box {
  width: 40rpx; height: 40rpx; line-height: 36rpx; text-align: center;
  border: 2rpx solid #d1d5db; border-radius: 10rpx; color: transparent; font-weight: 900; font-size: 24rpx;
  &.done { background: $nfx-primary; color: #fff; border-color: $nfx-primary; }
}
.check-label { flex: 1; font-size: 28rpx; color: $nfx-text; }
.check-action { color: $nfx-primary; font-size: 24rpx; font-weight: 600; }
.check-result { margin-top: 16rpx; margin-left: 56rpx; padding: 16rpx; background: #f9fafb; border-radius: 12rpx; }
.result-text { font-size: 26rpx; color: $nfx-text; display: block; }
.result-sub { font-size: 22rpx; color: $nfx-text-3; display: block; margin-top: 6rpx; }
.result-img { width: 200rpx; height: 200rpx; border-radius: 12rpx; }
.result-video { width: 100%; height: 360rpx; border-radius: 12rpx; }
.voice-player { display: flex; align-items: center; gap: 12rpx; }
.voice-icon { font-size: 32rpx; }
.voice-name { font-size: 26rpx; color: $nfx-text; }
.voice-audio { flex: 1; height: 60rpx; }
.actions { margin: 32rpx; display: flex; gap: 20rpx; }
.btn { height: 92rpx; line-height: 92rpx; text-align: center; border-radius: 46rpx; font-size: 28rpx; font-weight: 700; }
.btn-ghost { flex: 1; background: #fff; color: $nfx-text; border: 1rpx solid #e5e7eb; }
.btn-main { flex: 2; background: linear-gradient(135deg,#14a66b,#148653); color: #fff; }
.btn-main.disabled { opacity: 0.5; }
.loading-wrap { padding: 120rpx 0; text-align: center; color: $nfx-text-3; }
.modal-mask { position: fixed; inset: 0; background: rgba(0,0,0,0.5); z-index: 999; display: flex; align-items: flex-end; }
.modal-sheet { width: 100%; background: #fff; border-radius: 24rpx 24rpx 0 0; padding: 32rpx; }
.modal-title { font-size: 32rpx; font-weight: 700; text-align: center; margin-bottom: 24rpx; }
.notify-options { display: flex; flex-direction: column; gap: 16rpx; }
.notify-opt { padding: 24rpx; background: $nfx-bg; border-radius: 12rpx; text-align: center; font-size: 30rpx; }
.modal-cancel { margin-top: 24rpx; padding: 24rpx; text-align: center; color: #ef4444; font-size: 30rpx; border-top: 1rpx solid #f3f4f6; }
.watermark-canvas { position: fixed; left: -9999px; top: -9999px; width: 750px; height: 1000px; }
</style>
