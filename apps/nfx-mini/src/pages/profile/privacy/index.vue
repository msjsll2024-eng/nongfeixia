<template>
  <view class="privacy-page">
    <view class="card">
      <view class="row" @tap="showDoc('user')">
        <text class="row-label">用户服务协议</text>
        <text class="row-arrow">›</text>
      </view>
      <view class="row" @tap="showDoc('privacy')">
        <text class="row-label">隐私政策</text>
        <text class="row-arrow">›</text>
      </view>
      <view class="row" @tap="showDoc('collect')">
        <text class="row-label">个人信息收集与使用说明</text>
        <text class="row-arrow">›</text>
      </view>
    </view>

    <view class="card">
      <view class="row" @tap="onClearCache">
        <text class="row-label">清除缓存</text>
        <view class="row-right">
          <text class="row-value">{{ cacheText }}</text>
          <text class="row-arrow">›</text>
        </view>
      </view>
      <view class="row" @tap="showDoc('about')">
        <text class="row-label">关于我们</text>
        <view class="row-right">
          <text class="row-value">v1.0.0</text>
          <text class="row-arrow">›</text>
        </view>
      </view>
    </view>

    <view class="footer">叫个飞手 · 保护您的个人信息安全</view>
  </view>
</template>

<script setup lang="ts">
import { ref } from 'vue';

const cacheText = ref('');

const DOCS: Record<string, { title: string; content: string }> = {
  user: {
    title: '用户服务协议',
    content: '欢迎使用叫个飞手。使用本服务前，请仔细阅读并同意本协议。您发布作业需求、接单作业等行为均视为对本协议的接受。',
  },
  privacy: {
    title: '隐私政策',
    content: '我们仅收集为您提供服务所必需的信息（如微信昵称、头像、手机号、地理位置）。未经您的同意，不会向第三方提供您的个人信息。',
  },
  collect: {
    title: '个人信息收集与使用说明',
    content: '位置信息用于匹配附近飞手与展示作业地图；手机号用于账号绑定与业务联系；头像昵称用于身份展示。您可随时在「我的」中查看与管理。',
  },
  about: {
    title: '关于我们',
    content: '叫个飞手 —— 面向农业飞防、植保巡检等场景的无人机作业对接平台，让农户快速找到附近飞手，让飞手高效接单。',
  },
};

function showDoc(key: string) {
  const doc = DOCS[key];
  if (!doc) return;
  uni.showModal({ title: doc.title, content: doc.content, showCancel: false, confirmText: '我知道了' });
}

function onClearCache() {
  uni.showModal({
    title: '清除缓存',
    content: '将清除本地临时数据（不影响登录状态），是否继续？',
    success: (r) => {
      if (!r.confirm) return;
      try {
        uni.getStorageInfoSync().keys.forEach((k) => {
          if (k !== 'nfx_mini_token') uni.removeStorageSync(k);
        });
      } catch {}
      cacheText.value = '';
      uni.showToast({ title: '已清除', icon: 'success' });
    },
  });
}
</script>

<style lang="scss">
.privacy-page { min-height: 100vh; background: $nfx-bg; padding: 24rpx 32rpx; box-sizing: border-box; }
.card {
  background: #fff; border-radius: 24rpx; overflow: hidden;
  box-shadow: $nfx-shadow; margin-bottom: 24rpx;
}
.row {
  display: flex; align-items: center; justify-content: space-between;
  padding: 30rpx 28rpx; border-bottom: 1rpx solid #f1f5f2;
}
.row:last-child { border-bottom: 0; }
.row-label { font-size: 28rpx; color: $nfx-text; }
.row-right { display: flex; align-items: center; gap: 10rpx; }
.row-value { font-size: 24rpx; color: $nfx-text-3; }
.row-arrow { font-size: 36rpx; color: #c9d6cf; line-height: 1; }
.footer { margin-top: 48rpx; text-align: center; font-size: 22rpx; color: $nfx-text-3; }
</style>
