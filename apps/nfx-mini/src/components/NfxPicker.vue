<template>
  <view class="nfx-picker">
    <picker
      mode="selector"
      :range="safeRange"
      :range-key="rangeKey"
      :value="internalIndex"
      :disabled="disabled || !safeRange.length || isPlaceholder(internalIndex)"
      @change="onChange"
    >
      <slot>
        <view :class="['picker-slot', { placeholder: !displayText }]">
          <text>{{ displayText || '请选择' }}</text>
          <text class="arrow">›</text>
        </view>
      </slot>
    </picker>
  </view>
</template>

<script setup lang="ts">
import { computed, ref, watch } from 'vue';
const PLACEHOLDER = '暂无选项，请后台配置';
const props = withDefaults(defineProps<{
  modelValue?: string | number;
  range?: any[];
  rangeKey?: string;
  label?: string;
  valueKey?: string;
  disabled?: boolean;
  allowEmpty?: boolean;
}>(), { range: () => [], allowEmpty: true, disabled: false });
const emit = defineEmits<{ (e: 'update:modelValue', v: any): void; (e: 'change', item: any): void }>();

const internalIndex = ref<number>(0);
const safeRange = computed<any[]>(() => {
  const list = Array.isArray(props.range) ? props.range.filter((x) => x !== undefined && x !== null) : [];
  if (list.length === 0) return [PLACEHOLDER];
  return props.allowEmpty ? [PLACEHOLDER, ...list] : list;
});

function getValue(x: any): any {
  if (x === PLACEHOLDER) return '';
  if (!props.valueKey) return (typeof x === 'object' ? (props.rangeKey ? (x as any)[props.rangeKey] : x) : x);
  return (x as any)[props.valueKey];
}
function getLabel(x: any): string {
  if (x === PLACEHOLDER) return PLACEHOLDER;
  if (typeof x === 'object' && props.rangeKey) return String((x as any)[props.rangeKey] ?? '');
  return String(x ?? '');
}
function isPlaceholder(i: number) { return safeRange.value[i] === PLACEHOLDER; }

const displayText = computed(() => {
  const cur = safeRange.value[internalIndex.value];
  return cur === PLACEHOLDER ? '' : getLabel(cur);
});

watch(() => [props.modelValue, safeRange.value], () => {
  const list = safeRange.value;
  const v = props.modelValue;
  let idx = list.findIndex((x) => {
    if (x === PLACEHOLDER) return v === undefined || v === '' || v === null;
    return getValue(x) === v;
  });
  if (idx < 0) idx = list.findIndex((x) => x === PLACEHOLDER);
  internalIndex.value = idx >= 0 ? idx : 0;
}, { immediate: true, deep: true });

function onChange(e: any) {
  const idx = Number(e.detail?.value ?? 0);
  const item = safeRange.value[idx];
  if (item === PLACEHOLDER || props.disabled) return;
  internalIndex.value = idx;
  emit('update:modelValue', getValue(item));
  emit('change', item);
}
</script>

<style lang="scss">
.nfx-picker .picker-slot {
  display: flex; align-items: center; justify-content: space-between;
  padding: 18rpx 22rpx;
  background: #fff;
  border-radius: 16rpx;
  min-height: 80rpx;
  color: $nfx-text;
  border: 1rpx solid #e5e7eb;
  &.placeholder { color: $nfx-text-3; }
  .arrow { color: #c0c4cc; transform: rotate(90deg); font-size: 32rpx; line-height: 1; }
}
</style>
