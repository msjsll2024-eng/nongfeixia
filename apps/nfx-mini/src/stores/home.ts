import { defineStore } from 'pinia';
import { request } from '@/utils/request';
import type { BannerItem, ServiceCategory, CropCategory, PilotItem, OrderItem, HomeSummary } from '@/types';

export { };

export const useHomeStore = defineStore('nfx-home', {
  state: () => ({
    banners: [] as BannerItem[],
    services: [] as ServiceCategory[],
    crops: [] as CropCategory[],
    pilots: [] as PilotItem[],
    featured: [] as OrderItem[],
    latestDemands: [] as OrderItem[],
    loaded: 0,
  }),
  getters: {
    hasData: (s) => s.banners.length + s.services.length + s.featured.length + s.pilots.length + s.crops.length > 0,
  },
  actions: {
    async refreshHome(silent = false): Promise<HomeSummary | null> {
      const res = await request<HomeSummary>({ url: '/home/summary', method: 'GET', auth: false, silent });
      if (res.code !== 0 || !res.data) {
        this.banners = [];
        this.services = [];
        this.crops = [];
        this.pilots = [];
        this.featured = [];
        this.latestDemands = [];
        return null;
      }
      const d = res.data;
      this.banners = d.banners || [];
      this.services = d.services || [];
      this.crops = d.crops || [];
      this.pilots = d.pilots || [];
      this.featured = d.featured || [];
      this.loaded = Date.now();
      return d;
    },
    async refreshLatest(silent = true) {
      const res = await request<OrderItem[]>({ url: '/orders/home', method: 'GET', auth: false, silent });
      if (res.code === 0) this.latestDemands = res.data || [];
    },
  },
});
