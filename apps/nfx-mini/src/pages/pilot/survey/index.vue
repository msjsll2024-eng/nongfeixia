<template>
  <view class="page-root survey-page">
    <view class="hero">
      <view class="t">作业前问卷</view>
      <view class="s">提交勘查信息，为精准作业做准备</view>
    </view>
    <view v-if="!id" class="wrap"><NfxEmpty icon="📋" text="请选择订单" /></view>
    <template v-else>
      <view v-for="(q, i) in questions" :key="i" class="q-card">
        <view class="q-title">Q{{ i + 1 }}. {{ q.title }}</view>
        <view class="q-desc" v-if="q.desc">{{ q.desc }}</view>
        <view v-if="q.type === 'single'" class="options">
          <view
            v-for="opt in q.options" :key="opt"
            :class="['opt', answers[i] === opt && 'active']"
            @tap="answers[i] = opt"
          >{{ opt }}</view>
        </view>
        <textarea
          v-else class="input"
          :placeholder="q.placeholder || '请输入'"
          :value="answers[i] || ''"
          @input="(e: any) => answers[i] = e.detail.value"
          auto-height
        />
      </view>
      <view class="actions">
        <view class="btn btn-ghost" @tap="onBack">取消</view>
        <view class="btn btn-main" @tap="onSubmit">提交勘查</view>
      </view>
    </template>
  </view>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { onLoad } from '@dcloudio/uni-app';
import NfxEmpty from '@/components/NfxEmpty.vue';
import { useAuthStore } from '@/stores/auth';
import { useOrdersStore } from '@/stores/orders';
import { showLoading, hideLoading } from '@/utils/loading';

const auth = useAuthStore();
const store = useOrdersStore();
const id = ref('');

const questions = [
  { type: 'single', title: '作物长势', desc: '评估当前作物生长阶段', options: ['幼苗期', '中期生长', '成熟期', '异常（备注说明）'] },
  { type: 'single', title: '地形复杂程度', options: ['平地，无障碍', '少量电线/树', '障碍密集，需绕行', '山区/坡地'] },
  { type: 'single', title: '是否存在相邻敏感区域', options: ['无（农田连片）', '鱼塘/蜂场需避开', '居民居住点', '有学校/医院'] },
  { type: 'text', title: '作业备注（风向、温度、敏感区）', placeholder: '例：南风 2 级，温度 28℃，东向有鱼塘 50 米外' },
  { type: 'text', title: '其他特殊需求', placeholder: '选填' },
];

const answers = reactive<string[]>(questions.map(() => ''));

onLoad((opts: any) => { id.value = opts?.id || ''; });
onMounted(async () => { await auth.ensureLogin(true).catch(() => {}); });

function onBack() { uni.navigateBack({ fail: () => uni.reLaunch({ url: '/pages/pilot/hall/index' }) }); }
async function onSubmit() {
  if (answers.some((a, i) => questions[i].type === 'single' && !a)) {
    return uni.showToast({ title: '请完成单选题', icon: 'none' });
  }
  showLoading('提交中…');
  try {
    const ok = await store.updateStatus(id.value, 'pending_start');
    if (ok) {
      hideLoading();
      uni.showToast({ title: '勘查已提交', icon: 'success' });
      setTimeout(() => uni.navigateTo({ url: `/pages/pilot/prepare/index?id=${id.value}`, fail: () => {} }), 600);
    } else {
      hideLoading();
    }
  } catch { hideLoading(); }
}
</script>

<style lang="scss">
.survey-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 40rpx; }
.hero { padding: calc(100rpx + env(safe-area-inset-top)) 32rpx 30rpx; background: linear-gradient(180deg,#fff7ed,$nfx-bg); }
.hero .t { font-size: 40rpx; font-weight: 800; color: $nfx-text; }
.hero .s { margin-top: 8rpx; color: $nfx-text-2; font-size: 24rpx; }
.wrap { padding: 200rpx 0; }
.q-card { margin: 20rpx 32rpx 0; padding: 26rpx; background: #fff; border-radius: 24rpx; box-shadow: $nfx-shadow; }
.q-title { font-size: 28rpx; font-weight: 700; }
.q-desc { margin-top: 6rpx; color: $nfx-text-2; font-size: 22rpx; }
.options { margin-top: 18rpx; display: grid; grid-template-columns: repeat(2, 1fr); gap: 14rpx; }
.opt {
  padding: 18rpx 20rpx; text-align: center;
  border: 2rpx solid #e5e7eb; border-radius: 18rpx;
  font-size: 26rpx; color: $nfx-text;
  &.active { border-color: $nfx-primary; color: $nfx-primary; background: #ecfdf5; font-weight: 700; }
}
.input {
  margin-top: 18rpx; width: 100%; min-height: 160rpx;
  padding: 18rpx 22rpx; border: 1rpx solid #e5e7eb; border-radius: 16rpx;
  background: #f9fafb; font-size: 26rpx; line-height: 1.6; box-sizing: border-box;
}
.actions { margin: 32rpx; display: flex; gap: 20rpx; }
.btn { height: 92rpx; line-height: 92rpx; text-align: center; border-radius: 46rpx; font-size: 28rpx; font-weight: 700; }
.btn-ghost { flex: 1; background: #fff; color: $nfx-text; border: 1rpx solid #e5e7eb; }
.btn-main { flex: 2; background: linear-gradient(135deg,#14a66b,#148653); color: #fff; }
</style>
