import { defineStore } from 'pinia';
import { request } from '@/utils/request';
import type { ReportItem, PilotItem, CustomerItem } from '@/types';

export const useReportsStore = defineStore('nfx-reports', {
  state: () => ({
    byOrder: new Map<string, ReportItem | null>(),
    list: [] as ReportItem[],
    loading: false,
  }),
  actions: {
    async getByOrder(orderId: string, silent = true): Promise<ReportItem | null> {
      if (this.byOrder.has(orderId)) return this.byOrder.get(orderId) || null;
      this.loading = true;
      try {
        const res = await request<ReportItem>({ url: `/orders/${orderId}/report`, method: 'GET', auth: true, silent });
        const data = res.code === 0 ? res.data || null : null;
        this.byOrder.set(orderId, data);
        if (data) {
          const idx = this.list.findIndex((x) => x.order_id === orderId);
          if (idx >= 0) this.list[idx] = data;
          else this.list.unshift(data);
        }
        return data;
      } finally { this.loading = false; }
    },
    invalidate(orderId?: string) {
      if (orderId) this.byOrder.delete(orderId);
      else { this.byOrder.clear(); this.list = []; }
    },
  },
});

export const usePilotsStore = defineStore('nfx-pilots', {
  state: () => ({
    list: [] as PilotItem[],
    loading: false,
  }),
  actions: {
    async refresh(silent = true): Promise<PilotItem[]> {
      this.loading = true;
      try {
        const res = await request<PilotItem[]>({ url: '/pilots', method: 'GET', auth: false, silent });
        this.list = (res.code === 0 && Array.isArray(res.data)) ? res.data : [];
        return this.list;
      } finally { this.loading = false; }
    },
  },
});

export const useCustomersStore = defineStore('nfx-customers', {
  state: () => ({ list: [] as CustomerItem[] }),
  actions: {
    async refresh(silent = true): Promise<CustomerItem[]> {
      const res = await request<CustomerItem[]>({ url: '/customers', method: 'GET', auth: false, silent });
      this.list = (res.code === 0 && Array.isArray(res.data)) ? res.data : [];
      return this.list;
    },
  },
});

export const useStatsStore = defineStore('nfx-stats', {
  state: () => ({
    totalDone: 0,
    totalOngoing: 0,
    totalQuote: 0,
    totalReport: 0,
  }),
  getters: {
    ready: (s) => s.totalDone + s.totalOngoing + s.totalQuote + s.totalReport > 0,
  },
  actions: {
    async recompute(list: any[] = []) {
      const orders = Array.isArray(list) && list.length ? list : undefined;
      let src = orders as any[] | undefined;
      if (!src) {
        const res = await request<any[]>({ url: '/orders', method: 'GET', auth: true, silent: true });
        src = (res.code === 0 && Array.isArray(res.data)) ? res.data : [];
      }
      this.totalQuote = src.filter((o) => ['pending_quote'].includes(o.status)).length;
      this.totalOngoing = src.filter((o) => ['pending_pickup','platform_guarantee','pending_supplement','pending_confirm','pending_start','working','pending_acceptance'].includes(o.status)).length;
      this.totalDone = src.filter((o) => o.status === 'completed').length;
      this.totalReport = src.filter((o) => o.status === 'completed').length;
    },
  },
});
