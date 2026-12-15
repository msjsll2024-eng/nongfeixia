import { DemandOrder, OrderStatus } from '@/types';

export const orderStatusLabelMap: Record<OrderStatus, string> = {
  pending_quote: '待报价',
  pending_pickup: '待抢单',
  platform_guarantee: '平台保障中',
  pending_supplement: '待补充作业信息',
  pending_confirm: '待确认作业信息',
  pending_start: '待扫码开工',
  working: '作业中',
  pending_acceptance: '待验收',
  completed: '已完成',
};

export const orderStatusHintMap: Record<OrderStatus, string> = {
  pending_quote: '平台正在推送给附近飞手',
  pending_pickup: '飞手可以按当前价格直接接单',
  platform_guarantee: '平台正在安排自有飞手兜底',
  pending_supplement: '飞手正在电话回访补充作业信息',
  pending_confirm: '请确认飞手补充的作业信息',
  pending_start: '飞手已到场，等待遥控器扫码开工',
  working: '轨迹与视频监管进行中',
  pending_acceptance: '飞手已完成作业，等待验收',
  completed: '当前任务已结束',
};

export type OrderFilterKey = 'all' | 'quote' | 'confirm' | 'start' | 'working' | 'completed';

export const ORDER_FILTER_STORAGE_KEY = 'nongfeixia_customer_order_filter';

export const orderFilterTabs: Array<{ key: OrderFilterKey; label: string }> = [
  { key: 'all', label: '全部' },
  { key: 'quote', label: '待报价' },
  { key: 'confirm', label: '待确认' },
  { key: 'start', label: '待开工' },
  { key: 'working', label: '作业中' },
  { key: 'completed', label: '已完成' },
];

const orderFilterStatusMap: Record<Exclude<OrderFilterKey, 'all'>, OrderStatus[]> = {
  quote: ['pending_quote', 'pending_pickup', 'platform_guarantee'],
  confirm: ['pending_supplement', 'pending_confirm'],
  start: ['pending_start'],
  working: ['working', 'pending_acceptance'],
  completed: ['completed'],
};

export const matchOrderFilter = (order: DemandOrder, filterKey: OrderFilterKey) => {
  if (filterKey === 'all') {
    return true;
  }

  return orderFilterStatusMap[filterKey].includes(order.status);
};
