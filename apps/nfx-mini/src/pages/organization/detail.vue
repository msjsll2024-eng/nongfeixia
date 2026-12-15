<template>
  <view class="org-detail">
    <view v-if="error" class="detail-error" @tap="load">{{ error }} · 点击重试</view>
    <view v-if="loading" class="detail-hint">正在加载...</view>
    <template v-if="member">
      <view class="detail-card">
        <view class="detail-heading"><image v-if="member.avatar" :src="fullUrl(member.avatar)" class="detail-avatar" mode="aspectFill" @tap="preview([member.avatar])" /><text>{{ member.name }}</text></view>
        <view class="detail-line" @tap="call(member.phone)"><text>联系电话</text><text>{{ member.phone || '未填写' }}</text></view>
        <view class="detail-line"><text>年龄 / 经验</text><text>{{ member.age || '未填写' }} 岁 / {{ member.experience_years ?? 0 }} 年</text></view>
        <view class="detail-line"><text>认证状态</text><text>{{ Number(member.certified) === 1 || member.certification_status === 'approved' ? '已认证' : '未认证' }}</text></view>
        <view class="detail-line"><text>服务区域</text><text>{{ member.certification_region || '未填写' }}</text></view>
        <view class="detail-hint">{{ member.certification_intro || '暂未填写个人说明' }}</view>
      </view>
      <view class="detail-card">
        <view class="detail-title">作业数据</view>
        <view class="detail-line"><text>组织内订单</text><text>{{ member.order_count || 0 }} 单</text></view>
        <view class="detail-line"><text>已验收订单</text><text>{{ member.completed_count || 0 }} 单</text></view>
        <view class="detail-line"><text>已验收面积</text><text>{{ Number(member.completed_acreage || 0).toFixed(0) }} 亩</text></view>
      </view>
      <view class="detail-card">
        <view class="detail-title">资质材料</view>
        <view class="detail-hint">仅用于组织成员管理，请妥善保护个人信息。</view>
        <view class="detail-label">身份证照片</view>
        <view class="detail-images"><view v-for="(photo, index) in idPhotos" :key="photo" @tap="preview(idPhotos, index)"><image :src="fullUrl(photo)" mode="aspectFill" @error="imageError" /><text>点击查看</text></view></view>
        <view v-if="!idPhotos.length" class="detail-hint">未上传</view>
        <view class="detail-label">飞手证照片</view>
        <view class="detail-images"><view v-for="(photo, index) in member.certificates" :key="photo" @tap="preview(member.certificates || [], index)"><image :src="fullUrl(photo)" mode="aspectFill" @error="imageError" /><text>点击查看</text></view></view>
        <view v-if="!member.certificates?.length" class="detail-hint">未上传</view>
        <view v-if="imageFailed" class="detail-error">部分图片加载失败，请确认服务器图片可访问后重试。</view>
      </view>
    </template>
    <template v-if="order">
      <view class="detail-card">
        <view class="detail-title">{{ order.location_name }}</view>
        <view class="detail-hint">{{ order.id }}</view>
        <view class="detail-line"><text>订单状态</text><text>{{ orderStatusLabels[order.status] || '处理中' }}</text></view>
        <view class="detail-line"><text>作物 / 服务</text><text>{{ order.crop }} / {{ order.service_type }}</text></view>
        <view class="detail-line"><text>作业面积</text><text>{{ order.acreage }} 亩</text></view>
        <view class="detail-line"><text>订单金额</text><text>¥{{ orgMoney(order.selected_quote_price ?? order.price) }}</text></view>
        <view class="detail-line"><text>执行飞手</text><text>{{ order.pilot_name || '未指定' }}</text></view>
        <view class="detail-hint">{{ order.note || '暂无订单备注' }}</view>
      </view>
      <view class="detail-card">
        <view class="detail-title">分派记录</view>
        <view v-for="log in order.dispatches" :key="log.created_at" class="detail-event"><text>{{ log.captain_name }} 分派给 {{ log.pilot_name }}</text><view class="detail-hint">{{ formatDate(log.created_at) }}</view></view>
        <view v-if="!order.dispatches?.length" class="detail-hint">尚无组织分派记录</view>
      </view>
      <view class="detail-card">
        <view class="detail-title">验收记录</view>
        <view v-for="record in order.acceptance" :key="record.created_at" class="detail-event"><text>{{ record.result === 'pass' ? '验收通过' : '验收退回' }}</text><view class="detail-hint">{{ record.comment || '无备注' }} · {{ formatDate(record.created_at) }}</view></view>
        <view v-if="!order.acceptance?.length" class="detail-hint">尚无验收记录</view>
      </view>
      <button v-if="Number(order.pilot_id) === Number(auth.me?.id)" class="detail-button" @tap="openWork">进入我的作业任务</button>
    </template>
  </view>
</template>
<script setup lang="ts">
import { computed, ref } from 'vue';
import { onLoad, onShow } from '@dcloudio/uni-app';
import { useAuthStore } from '@/stores/auth';
import { fullUrl } from '@/utils/request';
import { organizationRequest, orgMoney, orderStatusLabels, type OrganizationMember, type OrganizationOrder } from '@/utils/organization';
const auth = useAuthStore();
const id = ref(''), type = ref('member'), error = ref(''), loading = ref(false), imageFailed = ref(false);
const member = ref<OrganizationMember | null>(null), order = ref<OrganizationOrder | null>(null);
const idPhotos = computed(() => [member.value?.id_card_front, member.value?.id_card_back].filter((v): v is string => !!v));
onLoad(query => { id.value = query?.id || ''; type.value = query?.type === 'order' ? 'order' : 'member'; uni.setNavigationBarTitle({ title: type.value === 'order' ? '组织订单详情' : '组织飞手档案' }); });
onShow(load);
async function load() {
  if (!id.value || loading.value) return;
  loading.value = true; error.value = ''; imageFailed.value = false;
  member.value = null; order.value = null;
  try {
    if (type.value === 'member') member.value = await organizationRequest<OrganizationMember>('/members/' + encodeURIComponent(id.value));
    else order.value = await organizationRequest<OrganizationOrder>('/orders/' + encodeURIComponent(id.value));
  } catch (e) { error.value = (e as Error).message || '加载失败'; }
  finally { loading.value = false; }
}
function preview(urls: string[], index = 0) { uni.previewImage({ urls: urls.map(fullUrl), current: index }); }
function call(phone?: string) { if (phone) uni.makePhoneCall({ phoneNumber: phone }); }
function imageError() { imageFailed.value = true; }
function formatDate(value: number) { const date = new Date(Number(value)); return `${date.getFullYear()}-${date.getMonth() + 1}-${date.getDate()} ${String(date.getHours()).padStart(2, '0')}:${String(date.getMinutes()).padStart(2, '0')}`; }
function openWork() { uni.navigateTo({ url: '/pages/pilot/work/index' }); }
</script>
<style scoped>
.org-detail { min-height:100vh; background:#f3f7f4; padding:24rpx 24rpx 80rpx; color:#234333; }
.detail-card { background:white; border:1rpx solid #e5ede8; border-radius:24rpx; padding:28rpx; margin-bottom:24rpx; }
.detail-heading { display:flex; align-items:center; gap:24rpx; font-size:36rpx; font-weight:600; }.detail-avatar { width:100rpx; height:100rpx; border-radius:50%; }
.detail-title { font-size:30rpx; font-weight:600; margin-bottom:20rpx; }.detail-label { font-size:26rpx; margin:24rpx 0 14rpx; }
.detail-line { display:flex; justify-content:space-between; gap:24rpx; padding:22rpx 0; border-bottom:1rpx solid #f0f4f1; font-size:26rpx; }.detail-line > text:first-child { flex-shrink:0; color:#7c9285; }.detail-line > text:last-child { text-align:right; word-break:break-all; }
.detail-hint { font-size:24rpx; color:#88998f; line-height:1.8; margin-top:12rpx; word-break:break-all; }
.detail-images { display:flex; flex-wrap:wrap; gap:20rpx; }.detail-images > view { width:calc(50% - 10rpx); }.detail-images image { width:100%; height:200rpx; border-radius:12rpx; background:#eff4f0; }.detail-images text { display:block; font-size:22rpx; color:#829b8c; text-align:center; margin-top:8rpx; }
.detail-event { padding:20rpx 0; border-bottom:1rpx solid #eef3f0; font-size:26rpx; }
.detail-error { padding:24rpx; color:#9d5b3d; background:#fff0e8; border-radius:16rpx; font-size:24rpx; }
.detail-button { background:#138453; color:white; font-size:28rpx; border-radius:16rpx; }
</style>
