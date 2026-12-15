<template>
  <view class="invoice-page">
    <view v-if="list.length" class="list">
      <view v-for="inv in list" :key="inv.id" class="inv-card">
        <view class="inv-head">
          <text class="inv-title">{{ inv.title }}</text>
          <view :class="['tag', inv.type]">{{ inv.type === 'company' ? '企业' : '个人' }}</view>
        </view>
        <view v-if="inv.tax_no" class="inv-line">税号：{{ inv.tax_no }}</view>
        <view v-if="inv.email" class="inv-line">邮箱：{{ inv.email }}</view>
        <view v-if="inv.phone" class="inv-line">电话：{{ inv.phone }}</view>
        <view class="inv-foot">
          <text class="del" @tap="onDelete(inv)">删除</text>
        </view>
      </view>
    </view>
    <view v-else-if="!loading" class="empty">
      <text class="empty-text">暂无发票抬头</text>
    </view>

    <view class="add-bar">
      <view class="add-btn" @tap="openForm">+ 新增发票</view>
    </view>

    <view v-if="formVisible" class="modal-mask" @tap="closeForm">
      <view class="modal-box" @tap.stop>
        <view class="modal-title">新增发票抬头</view>
        <view class="type-switch">
          <view :class="['ts-item', { active: form.type === 'personal' }]" @tap="form.type = 'personal'">个人</view>
          <view :class="['ts-item', { active: form.type === 'company' }]" @tap="form.type = 'company'">企业</view>
        </view>
        <view class="field">
          <text class="field-label">发票抬头</text>
          <input class="field-input" :value="form.title" placeholder="请输入发票抬头" @input="(e:any) => form.title = e.detail.value" />
        </view>
        <view v-if="form.type === 'company'" class="field">
          <text class="field-label">税号</text>
          <input class="field-input" :value="form.tax_no" placeholder="请输入纳税人识别号" @input="(e:any) => form.tax_no = e.detail.value" />
        </view>
        <view class="field">
          <text class="field-label">接收邮箱</text>
          <input class="field-input" :value="form.email" placeholder="用于接收电子发票" @input="(e:any) => form.email = e.detail.value" />
        </view>
        <view class="field">
          <text class="field-label">联系电话</text>
          <input class="field-input" type="number" :value="form.phone" placeholder="选填" @input="(e:any) => form.phone = e.detail.value" />
        </view>
        <view class="modal-actions">
          <view class="btn-cancel" @tap="closeForm">取消</view>
          <view class="btn-save" @tap="onSubmit">保存</view>
        </view>
      </view>
    </view>
  </view>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { request } from '@/utils/request';

const list = ref<any[]>([]);
const loading = ref(true);
const formVisible = ref(false);
const form = reactive({ type: 'personal', title: '', tax_no: '', email: '', phone: '' });

async function load() {
  loading.value = true;
  try {
    const res = await request<any>({ url: '/invoices', method: 'GET', silent: true, loading: false });
    if (res.code === 0 && Array.isArray(res.data?.list)) list.value = res.data.list;
  } finally {
    loading.value = false;
  }
}

function openForm() {
  form.type = 'personal';
  form.title = '';
  form.tax_no = '';
  form.email = '';
  form.phone = '';
  formVisible.value = true;
}
function closeForm() { formVisible.value = false; }

async function onSubmit() {
  if (!form.title.trim()) return uni.showToast({ title: '请填写发票抬头', icon: 'none' });
  if (form.type === 'company' && !form.tax_no.trim()) return uni.showToast({ title: '请填写税号', icon: 'none' });
  const res = await request<any>({
    url: '/invoices',
    method: 'POST',
    data: {
      type: form.type,
      title: form.title.trim(),
      tax_no: form.tax_no.trim(),
      email: form.email.trim(),
      phone: form.phone.trim(),
    },
  });
  if (res.code === 0) {
    uni.showToast({ title: '已保存', icon: 'success' });
    formVisible.value = false;
    load();
  }
}

function onDelete(inv: any) {
  uni.showModal({
    title: '删除发票',
    content: `确认删除「${inv.title}」？`,
    success: async (r) => {
      if (!r.confirm) return;
      const res = await request<any>({ url: `/invoices/${inv.id}`, method: 'DELETE' });
      if (res.code === 0) {
        uni.showToast({ title: '已删除', icon: 'success' });
        load();
      }
    },
  });
}

onMounted(load);
</script>

<style lang="scss">
.invoice-page { min-height: 100vh; background: $nfx-bg; padding: 24rpx 32rpx 200rpx; box-sizing: border-box; }
.list { display: flex; flex-direction: column; gap: 20rpx; }
.inv-card { background: #fff; border-radius: 24rpx; padding: 28rpx; box-shadow: $nfx-shadow; }
.inv-head { display: flex; align-items: center; justify-content: space-between; gap: 16rpx; }
.inv-title { font-size: 30rpx; font-weight: 700; color: $nfx-text; flex: 1; min-width: 0; }
.tag { padding: 4rpx 16rpx; border-radius: 999rpx; font-size: 20rpx; font-weight: 600; flex-shrink: 0; }
.tag.personal { background: #eaf6ef; color: #148653; }
.tag.company { background: #e8f1fe; color: #3b82f6; }
.inv-line { margin-top: 12rpx; font-size: 24rpx; color: $nfx-text-2; }
.inv-foot { margin-top: 16rpx; padding-top: 16rpx; border-top: 1rpx solid #f1f5f2; display: flex; justify-content: flex-end; }
.del { font-size: 24rpx; color: #ef4444; }

.empty { padding: 200rpx 0; text-align: center; }
.empty-text { font-size: 28rpx; color: $nfx-text-3; }

.add-bar { position: fixed; left: 32rpx; right: 32rpx; bottom: calc(40rpx + env(safe-area-inset-bottom)); }
.add-btn {
  height: 92rpx; border-radius: 16rpx; background: #148653; color: #fff;
  font-size: 30rpx; font-weight: 700; display: flex; align-items: center; justify-content: center;
}

.modal-mask {
  position: fixed; inset: 0; background: rgba(0,0,0,0.5); z-index: 9999;
  display: flex; align-items: center; justify-content: center; padding: 0 60rpx;
}
.modal-box { width: 100%; background: #fff; border-radius: 28rpx; padding: 40rpx 36rpx 32rpx; }
.modal-title { font-size: 32rpx; font-weight: 800; color: $nfx-text; text-align: center; margin-bottom: 28rpx; }
.type-switch {
  display: flex; background: #f3f4f6; border-radius: 14rpx; padding: 6rpx; margin-bottom: 24rpx;
}
.ts-item {
  flex: 1; height: 68rpx; display: flex; align-items: center; justify-content: center;
  border-radius: 10rpx; font-size: 28rpx; color: $nfx-text-2;
}
.ts-item.active { background: #fff; color: #148653; font-weight: 700; box-shadow: 0 2rpx 8rpx rgba(0,0,0,0.06); }
.field { margin-bottom: 20rpx; }
.field-label { font-size: 24rpx; color: $nfx-text-2; }
.field-input {
  margin-top: 10rpx; width: 100%; height: 80rpx; background: #f5f7fa; border-radius: 14rpx;
  padding: 0 24rpx; font-size: 28rpx; color: $nfx-text; box-sizing: border-box;
}
.modal-actions { display: flex; gap: 20rpx; margin-top: 28rpx; }
.btn-cancel, .btn-save {
  flex: 1; height: 84rpx; display: flex; align-items: center; justify-content: center;
  border-radius: 14rpx; font-size: 28rpx; font-weight: 600;
}
.btn-cancel { background: #f3f4f6; color: $nfx-text-2; }
.btn-save { background: #148653; color: #fff; }
</style>
