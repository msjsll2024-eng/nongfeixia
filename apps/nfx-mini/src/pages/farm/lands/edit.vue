<template>
  <view class="legacy-redirect">正在打开新版地块管理…</view>
</template>

<script setup lang="ts">
import { onLoad } from '@dcloudio/uni-app';
import { request } from '@/utils/request';

onLoad(async (options: any) => {
  let farmId = options?.farmId ? String(options.farmId) : '';
  if (options?.id && !farmId) {
    const detail = await request<any>({
      url: `/farm-lands/${encodeURIComponent(String(options.id))}`,
      method: 'GET',
      silent: true,
    }).catch(() => null);
    if (detail?.code === 0 && detail.data?.farm_id) farmId = String(detail.data.farm_id);
  }
  const params: string[] = [];
  if (options?.id) params.push(`id=${encodeURIComponent(String(options.id))}`);
  if (farmId) params.push(`farmId=${encodeURIComponent(farmId)}`);
  if (!farmId) {
    uni.showToast({ title: '请先选择所属农场', icon: 'none' });
    uni.redirectTo({ url: '/pages/farm/farms/index' });
    return;
  }
  uni.redirectTo({ url: `/pages/farm/lands/form?${params.join('&')}` });
});

</script>

<style lang="scss">
.legacy-redirect { padding: 48rpx; color: $nfx-text-2; text-align: center; font-size: 26rpx; }
</style>
