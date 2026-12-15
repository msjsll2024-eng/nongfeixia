import { defineStore } from 'pinia';
import { request } from '@/utils/request';
import { classifyOrder } from '@/types';
import type { OrderItem, QuoteItem, OrderTabKey } from '@/types';

const ORDER_STATUSES: Record<string, OrderItem['status'][]> = {
  pending: ['pending_review', 'pending_quote', 'pending_pickup', 'platform_guarantee', 'pending_supplement', 'pending_confirm', 'pending_start'],
  working: ['working', 'pending_acceptance'],
  done: ['completed'],
};

const PILOT_TASK_STATUSES = ['pending_supplement', 'pending_confirm', 'pending_start', 'working', 'pending_acceptance', 'acceptance_failed', 'completed'];
const FRESH_MS = 15 * 1000;

export const useOrdersStore = defineStore('nfx-orders', {
  state: () => ({
    list: [] as OrderItem[],
    detail: null as OrderItem | null,
    loadedAt: 0,
    loading: false,
  }),
  getters: {
    byType: (s) => (t: OrderTabKey | 'all' | 'dispatch' | 'rush' | 'quote') => {
      if (t === 'all') return s.list;
      return s.list.filter((o) => classifyOrder(o) === t);
    },
    dispatchOrders: (s) => s.list.filter((o) => classifyOrder(o) === 'dispatch'),
    rushOrders: (s) => s.list.filter((o) => classifyOrder(o) === 'rush'),
    quoteOrders: (s) => s.list.filter((o) => classifyOrder(o) === 'quote'),
    pending: (s) => s.list.filter((o) => ORDER_STATUSES.pending.includes(o.status as any)),
    working: (s) => s.list.filter((o) => ORDER_STATUSES.working.includes(o.status as any)),
    done: (s) => s.list.filter((o) => ORDER_STATUSES.done.includes(o.status as any)),
    pickableForPilot: (s) => s.list.filter((o) =>
      ['pending_quote', 'pending_pickup'].includes(o.status as any),
    ),
    tasks: (s) => s.list.filter((o) =>
      PILOT_TASK_STATUSES.includes(o.status as any),
    ),
  },
  actions: {
    async refresh(silent = true): Promise<OrderItem[]> {
      if (this.loading) return this.list;
      if (this.list.length && Date.now() - this.loadedAt < FRESH_MS) return this.list;
      this.loading = true;
      try {
        const res = await request<any>({ url: '/orders', method: 'GET', auth: true, silent });
        if (res.code === 0) {
          const data: any = res.data;
          this.list = Array.isArray(data) ? data : (data?.list || []);
        } else {
          this.list = [];
        }
        this.loadedAt = Date.now();
        return this.list;
      } finally { this.loading = false; }
    },
    async refreshHall(silent = true): Promise<OrderItem[]> {
      this.loading = true;
      try {
        const res = await request<any>({ url: '/orders?page=1&pageSize=200', method: 'GET', auth: false, silent });
        const data: any = res.data;
        this.list = res.code === 0 ? (Array.isArray(data) ? data : (data?.list || [])) : [];
        this.loadedAt = Date.now();
        return this.list;
      } finally { this.loading = false; }
    },
    async loadDetail(id: string, silent = true): Promise<OrderItem | null> {
      const res = await request<OrderItem>({ url: `/orders/${id}`, method: 'GET', auth: true, silent });
      if (res.code === 0 && res.data) {
        this.detail = res.data;
        const idx = this.list.findIndex((x) => x.id === id);
        if (idx >= 0) this.list[idx] = { ...this.list[idx], ...res.data };
        else this.list = [res.data, ...this.list];
        return this.detail;
      }
      return null;
    },
    async createOrder(payload: Record<string, any>): Promise<string | null> {
      const res = await request<{ id: string }>({ url: '/orders', method: 'POST', auth: true, data: payload });
      if (res.code === 0 && res.data?.id) {
        await this.refresh(true);
        return res.data.id;
      }
      return null;
    },
    async updateStatus(id: string, status: string): Promise<boolean> {
      const res = await request<any>({ url: `/orders/${id}/status`, method: 'PATCH', auth: true, data: { status } });
      if (res.code === 0) {
        await this.loadDetail(id, true);
        return true;
      }
      return false;
    },
    async acceptOrder(id: string): Promise<boolean> {
      const res = await request<any>({ url: `/orders/${id}/accept`, method: 'POST', auth: true, data: {} });
      if (res.code === 0) {
        await this.loadDetail(id, true);
        return true;
      }
      return false;
    },
    async acceptanceOrder(id: string, result: 'pass' | 'fail', comment = '', images: string[] = []): Promise<boolean> {
      const res = await request<any>({
        url: `/orders/${id}/acceptance`, method: 'POST', auth: true,
        data: { result, comment, images },
      });
      if (res.code === 0) {
        await this.loadDetail(id, true);
        return true;
      }
      return false;
    },
    async listPreparations(orderId: string, silent = true): Promise<any[]> {
      const res = await request<any[]>({ url: `/orders/${orderId}/preparations`, method: 'GET', auth: true, silent });
      if (res.code === 0 && Array.isArray(res.data)) return res.data;
      return [];
    },
    async submitCheck(prepId: number, check_type: string, result: any): Promise<boolean> {
      const res = await request<any>({ url: `/orders/preparations/${prepId}/check`, method: 'POST', auth: true, data: { check_type, result } });
      return res.code === 0;
    },
  },
});

export const useQuotesStore = defineStore('nfx-quotes', {
  state: () => ({
    list: [] as QuoteItem[],
    loading: false,
  }),
  actions: {
    async byOrder(orderId: string, silent = true): Promise<QuoteItem[]> {
      this.loading = true;
      try {
        const res = await request<QuoteItem[]>({ url: `/orders/${orderId}/quotes`, method: 'GET', auth: true, silent });
        if (res.code === 0 && Array.isArray(res.data)) {
          this.list = res.data;
        } else {
          this.list = [];
        }
        return this.list;
      } finally { this.loading = false; }
    },
    async submit(payload: { order_id: string; pilot_name: string; pilot_id?: number; price: number; note?: string; arrival_hint?: string; tags?: string[]; score?: string; distance?: string; type_label?: string; }): Promise<number | null> {
      const res = await request<{ id: number }>({ url: `/orders/${payload.order_id}/quotes`, method: 'POST', auth: true, data: payload });
      if (res.code === 0 && res.data) {
        await this.byOrder(payload.order_id, true);
        return res.data.id;
      }
      return null;
    },
    async win(quoteId: number, orderId: string): Promise<boolean> {
      const res = await request<any>({ url: `/orders/${orderId}/quotes/${quoteId}/win`, method: 'POST', auth: true });
      if (res.code === 0) {
        await this.byOrder(orderId, true);
        return true;
      }
      return false;
    },
  },
});
