<template>
  <view class="page-root public-survey">
    <view class="hero">
      <view class="t">满意度问卷</view>
      <view class="s">您的反馈是平台持续优化的动力</view>
    </view>
    <view v-for="(q, i) in questions" :key="i" class="q-card">
      <view class="q-title">Q{{ i + 1 }}. {{ q.title }}</view>
      <view class="stars" v-if="q.type === 'star'">
        <text
          v-for="s in 5" :key="s"
          :class="['star', s <= answers[i] && 'on']"
          @tap="answers[i] = s"
        >★</text>
      </view>
      <view v-if="q.type === 'single'" class="options">
        <view
          v-for="opt in q.options" :key="opt"
          :class="['opt', answers[i] === opt && 'active']"
          @tap="answers[i] = opt"
        >{{ opt }}</view>
      </view>
      <textarea
        v-if="q.type === 'text'"
        :placeholder="q.placeholder || '请输入'"
        :value="answers[i] || ''"
        @input="(e: any) => answers[i] = e.detail.value"
        class="input"
        auto-height
      />
    </view>
    <view class="actions">
      <view class="btn btn-ghost" @tap="onClose">稍后再说</view>
      <view class="btn btn-main" @tap="onSubmit">提交反馈</view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { reactive } from 'vue';
import { showLoading, hideLoading } from '@/utils/loading';

const questions = [
  { type: 'star', title: '本次整体服务满意度' },
  { type: 'single', title: '飞手专业程度', options: ['非常专业', '比较专业', '一般', '有待提升'] },
  { type: 'single', title: '作业质量是否达标', options: ['非常满意', '比较满意', '一般', '不满意'] },
  { type: 'text', title: '建议 / 意见（选填）', placeholder: '欢迎反馈您的真实感受和建议，帮助叫个飞手做得更好' },
];
const answers = reactive<(string | number)[]>([0, '', '', '']);

function onClose() { uni.navigateBack({ fail: () => uni.reLaunch({ url: '/pages/profile/index' }) }); }
function onSubmit() {
  if (Number(answers[0]) <= 0) return uni.showToast({ title: '请填写满意度评分', icon: 'none' });
  showLoading('提交中…');
  setTimeout(() => {
    hideLoading();
    uni.showToast({ title: '感谢您的反馈', icon: 'success' });
    setTimeout(onClose, 700);
  }, 500);
}
</script>

<style lang="scss">
.public-survey { background: $nfx-bg; min-height: 100vh; padding-bottom: 40rpx; }
.hero { padding: calc(100rpx + env(safe-area-inset-top)) 32rpx 30rpx; background: linear-gradient(180deg,#f5f3ff,$nfx-bg); }
.hero .t { font-size: 40rpx; font-weight: 800; color: $nfx-text; }
.hero .s { margin-top: 8rpx; color: $nfx-text-2; font-size: 24rpx; }
.q-card { margin: 20rpx 32rpx 0; padding: 26rpx; background: #fff; border-radius: 24rpx; box-shadow: $nfx-shadow; }
.q-title { font-size: 28rpx; font-weight: 700; }
.stars { margin-top: 18rpx; display: flex; gap: 18rpx; }
.star { font-size: 54rpx; color: #d1d5db;
  &.on { color: #f59e0b; }
}
.options { margin-top: 18rpx; display: grid; grid-template-columns: repeat(2, 1fr); gap: 14rpx; }
.opt {
  padding: 18rpx 20rpx; text-align: center;
  border: 2rpx solid #e5e7eb; border-radius: 18rpx;
  font-size: 26rpx; color: $nfx-text;
  &.active { border-color: $nfx-primary; background: #ecfdf5; color: $nfx-primary; font-weight: 700; }
}
.input {
  margin-top: 18rpx; width: 100%; min-height: 160rpx; box-sizing: border-box;
  padding: 18rpx 22rpx; border: 1rpx solid #e5e7eb; border-radius: 16rpx;
  background: #f9fafb; font-size: 26rpx; line-height: 1.6;
}
.actions { margin: 32rpx; display: flex; gap: 20rpx; }
.btn { height: 92rpx; line-height: 92rpx; text-align: center; border-radius: 46rpx; font-size: 28rpx; font-weight: 700; }
.btn-ghost { flex: 1; background: #fff; color: $nfx-text; border: 1rpx solid #e5e7eb; }
.btn-main { flex: 2; background: linear-gradient(135deg,#8b5cf6,#3b82f6); color: #fff; }
</style>
