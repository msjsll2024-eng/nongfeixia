<template>
  <view :class="['status-pill', `is-${status}`]">{{ label }}</view>
</template>
<script setup lang="ts">
import { computed } from 'vue';
const MAP: Record<string, string> = {
  pending_review: '待审核',
  pending_quote: '待报价',
  pending_pickup: '待接单',
  platform_guarantee: '平台担保',
  pending_supplement: '待补充',
  pending_confirm: '待确认',
  pending_start: '待开始',
  working: '作业中',
  pending_acceptance: '待验收',
  acceptance_failed: '验收失败',
  completed: '已完成',
  canceled: '已取消',
};
const props = defineProps<{ status: string }>();
const label = computed(() => MAP[props.status] || '处理中');
</script>
<style lang="scss">
.status-pill {
  display: inline-flex; align-items: center; padding: 6rpx 20rpx; border-radius: 999rpx;
  font-size: 22rpx; color: #0f766e; background: #d1fae5;
}
.status-pill.is-pending_review { color: #b45309; background: #fef3c7; }
.status-pill.is-pending_quote { color: #92400e; background: #fef3c7; }
.status-pill.is-pending_pickup { color: #1d4ed8; background: #dbeafe; }
.status-pill.is-platform_guarantee { color: #5b21b6; background: #ede9fe; }
.status-pill.is-pending_supplement { color: #b45309; background: #fef9c3; }
.status-pill.is-pending_confirm { color: #166534; background: #dcfce7; }
.status-pill.is-pending_start { color: #0e7490; background: #cffafe; }
.status-pill.is-working { color: #7c2d12; background: #ffedd5; }
.status-pill.is-pending_acceptance { color: #9a3412; background: #ffedd5; }
.status-pill.is-acceptance_failed { color: #991b1b; background: #fee2e2; }
.status-pill.is-completed { color: #166534; background: #bbf7d0; }
.status-pill.is-canceled { color: #6b7280; background: #e5e7eb; }
</style>
