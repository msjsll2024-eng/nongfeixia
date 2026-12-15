import Taro from '@tarojs/taro';
import { create } from 'zustand';
import { DemandOrder, PublishForm, QuoteItem as OldQuote } from '@/types';
import {
  OrdersApi,
  QuotesApi,
  HomeApi,
  MiniAuthApi,
  HomeSummary,
  BannerItem,
  ServiceCategory,
  CropCategory,
  PilotItem,
  OrderItem,
  QuoteItem as ApiQuote,
} from '@/api';
import { ensureLogin } from '@/utils/wechat-auth';

function orderFromApi(o: OrderItem): DemandOrder {
  return {
    id: o.id,
    locationId: o.location_id || 'loc-' + o.id,
    locationName: o.location_name || o.location || o.address || '',
    crop: o.crop_name || '',
    acreage: String(o.area ?? o.acreage ?? ''),
    serviceType: o.service_type || '',
    price: o.selected_quote_price ? String(o.selected_quote_price) : (o.price ? String(o.price) : undefined),
    note: o.description || o.note || '',
    createdAt: formatTime(o.created_at),
    updatedAt: formatTime(o.updated_at),
    status: (o.status as any) || 'pending_quote',
    pilotName: o.pilot_name || '',
    selectedQuotePrice: o.selected_quote_price ? String(o.selected_quote_price) : undefined,
    quotesCount: o.quotes_count ?? 0,
    canEdit: !!o.can_edit,
  };
}

function quoteFromApi(q: ApiQuote): OldQuote & { id: string; pilotAvatar?: string; isWon?: boolean; remark?: string } {
  const tags = (q.tags && typeof q.tags === 'string') ? safeParseStrArr(q.tags) : (Array.isArray(q.tags) ? q.tags : []);
  return {
    id: String(q.id),
    pilotName: q.pilot_name,
    pilotAvatar: q.pilot_avatar,
    typeLabel: q.type_label || (q.pilot_type === 'platformPilot' ? '平台飞手' : '社会飞手'),
    distance: q.distance !== undefined ? String(q.distance) + 'km' : '',
    score: q.score !== undefined ? String(q.score) : '',
    price: q.price_per_mu ? String(q.price_per_mu) : String(q.price || 0),
    arrivalHint: q.arrival_hint || '',
    tags,
    isWon: !!q.is_won,
    remark: q.remark,
  };
}

function safeParseStrArr(v: any): string[] { try { const a = JSON.parse(v); return Array.isArray(a) ? a.map(String) : []; } catch { return []; } }
function formatTime(t?: any) { if (!t) return '刚刚'; try { const d = new Date(Number(t)); const n = new Date(); const pad = (x: number) => (x < 10 ? '0' + x : '' + x); const same = d.toDateString() === n.toDateString(); return same ? `${pad(d.getHours())}:${pad(d.getMinutes())}` : `${d.getMonth() + 1}/${d.getDate()} ${pad(d.getHours())}:${pad(d.getMinutes())}`; } catch { return '刚刚'; } }

interface CustomerState {
  ready: boolean;
  me: any;
  orders: DemandOrder[];
  quotesByOrderId: Record<string, (OldQuote & { isWon?: boolean; pilotAvatar?: string; remark?: string })[]>;
  home: HomeSummary | null;
  banners: BannerItem[];
  serviceList: ServiceCategory[];
  cropList: CropCategory[];
  pilots: PilotItem[];
  latestDemands: DemandOrder[];
  activeOrderId: string;

  init: (opts?: { force?: boolean }) => Promise<void>;
  refreshHome: () => Promise<void>;
  refreshOrders: () => Promise<void>;
  refreshQuotes: (orderId: string) => Promise<void>;
  ensureMe: (role?: 'customer' | 'pilot', force?: boolean) => Promise<any>;
  updateProfile: (payload: Partial<{ nickname: string; avatar_url: string; phone: string; region: string; gender: number }>) => Promise<void>;
  bindPhone: (wechatPhoneCode: string) => Promise<string>;
  publishDemand: (payload: PublishForm) => Promise<{ success: boolean; duplicateOrder?: DemandOrder }>;
  updateOrder: (orderId: string, payload: Partial<DemandOrder>) => Promise<void>;
  cancelOrder: (orderId: string) => Promise<void>;
  setActiveOrder: (orderId: string) => void;
  addQuote: (orderId: string, quote: OldQuote, mode: 'quote' | 'direct') => Promise<void>;
  winQuote: (orderId: string, quoteId: string | number) => Promise<void>;
  finishWorking: (orderId: string) => Promise<void>;
  acceptOrder: (orderId: string, pass: boolean, remark?: string) => Promise<void>;
}

export const useCustomerStore = create<CustomerState>()((set, get) => ({
  ready: false,
  me: null,
  orders: [],
  quotesByOrderId: {},
  activeOrderId: '',
  home: null,
  banners: [],
  serviceList: [],
  cropList: [],
  pilots: [],
  latestDemands: [],

  async init(opts) {
    const role: any = 'customer';
    if (!get().me || opts?.force) {
      const me = await ensureLogin(role, { force: Boolean(opts?.force) });
      set({ me });
    }
    try {
      await Promise.all([get().refreshHome(), get().refreshOrders()]);
    } catch {}
    set({ ready: true });
  },

  async refreshHome() {
    const r = await HomeApi.summary();
    const home = r.data as any;
    const latestDemands = (home.featured || []).map(orderFromApi);
    set({ home, banners: home.banners || [], serviceList: home.services || [], cropList: home.crops || [], pilots: home.pilots || [], latestDemands });
  },

  ensureMe: async (role = 'customer', force = false) => {
    const me = await ensureLogin(role, { force });
    set({ me });
    await get().refreshOrders();
    return me;
  },

  async refreshOrders() {
    const r = await OrdersApi.list({ pageSize: 100 });
    const list: OrderItem[] = (r.data as any)?.list || r.data || [];
    const orders = list.map(orderFromApi);
    const byId: Record<string, any[]> = {};
    for (const o of list) {
      if (o.quotes?.length) byId[o.id] = o.quotes.map(quoteFromApi);
    }
    set({ orders, quotesByOrderId: byId, activeOrderId: orders[0]?.id || get().activeOrderId });
  },

  async refreshQuotes(orderId: string) {
    const r = await QuotesApi.byOrder(orderId);
    const quotes = (r.data as any) || [];
    const byId = { ...get().quotesByOrderId, [orderId]: quotes.map(quoteFromApi) };
    set({ quotesByOrderId: byId });
  },

  async updateProfile(payload) {
    await get().ensureMe('customer', false);
    const r = await MiniAuthApi.updateProfile(payload);
    const updated = (r.data as any) || payload;
    set({ me: { ...(get().me || {}), ...updated } });
    Taro.showToast({ title: '保存成功', icon: 'success' });
  },

  async bindPhone(wechatPhoneCode) {
    if (!wechatPhoneCode) {
      Taro.showToast({ title: '请完成微信授权', icon: 'none' });
      throw new Error('empty phone code');
    }
    await get().ensureMe('customer', false);
    try {
      const r = await MiniAuthApi.bindPhone(wechatPhoneCode);
      const phone = String((r.data && (r.data.phone || r.data.purePhoneNumber || r.data.phoneNumber)) || '');
      if (!phone) {
        Taro.showToast({ title: '获取手机号失败', icon: 'none' });
        throw new Error('empty phone');
      }
      const prev = get().me || {};
      set({ me: { ...prev, phone } });
      try { Taro.setStorageSync('ngfx_mini_user', { ...prev, phone }); } catch {}
      Taro.showToast({ title: '手机号绑定成功', icon: 'success' });
      return phone;
    } catch (e: any) {
      const msg = e?.message || '获取手机号失败';
      Taro.showToast({ title: msg.length > 12 ? '手机号授权失败' : msg, icon: 'none' });
      throw e;
    }
  },

  publishDemand: async (payload: PublishForm) => {
    await get().ensureMe('customer', false);
    const dup = get().orders.find(o => o.locationId === payload.locationId && o.status !== 'completed' && o.status !== 'canceled');
    if (dup) return { success: false, duplicateOrder: dup };
    const body: any = {
      location_id: payload.locationId,
      location_name: payload.locationName,
      crop: payload.crop,
      acreage: Number(payload.acreage) || 0,
      service_type: payload.serviceType,
      price: payload.price ? Number(payload.price) : null,
      note: payload.note || '',
      status: payload.price ? 'pending_pickup' : 'pending_quote',
      featured: 1,
    };
    const r = await OrdersApi.create(body);
    const id = (r.data as any)?.id;
    if (!id) throw new Error('发布失败，请重试');
    const detail = await OrdersApi.detail(id);
    const newOrder = orderFromApi(detail.data as any);
    const orders = [newOrder, ...get().orders];
    set({ orders, activeOrderId: newOrder.id });
    return { success: true };
  },

  updateOrder: async (orderId, patch) => {
    const body: any = {};
    if (patch.locationName) body.location_name = patch.locationName;
    if (patch.crop) body.crop = patch.crop;
    if (patch.acreage !== undefined) body.acreage = Number(patch.acreage) || 0;
    if (patch.serviceType) body.service_type = patch.serviceType;
    if (patch.price !== undefined) body.price = patch.price ? Number(patch.price) : null;
    if (patch.note !== undefined) body.note = patch.note;
    if (patch.status) body.status = patch.status;
    if (patch.pilotName) body.pilot_name = patch.pilotName;
    if (patch.selectedQuotePrice !== undefined) body.selected_quote_price = patch.selectedQuotePrice ? Number(patch.selectedQuotePrice) : null;
    if (patch.canEdit !== undefined) body.can_edit = patch.canEdit ? 1 : 0;
    await OrdersApi.update(orderId, body);
    const orders = get().orders.map(o => o.id === orderId ? { ...o, ...patch, updatedAt: '刚刚' } : o);
    set({ orders });
  },

  cancelOrder: async (orderId) => {
    await OrdersApi.remove(orderId);
    const next = get().orders.filter(o => o.id !== orderId);
    set({ orders: next, activeOrderId: next[0]?.id || '' });
  },

  setActiveOrder: (orderId) => set({ activeOrderId: orderId }),

  addQuote: async (orderId, q, mode) => {
    await QuotesApi.create({
      order_id: orderId, pilot_name: q.pilotName, type_label: q.typeLabel, distance: Number(String(q.distance || '').replace(/[^0-9.]/g, '')) || 0,
      score: Number(q.score) || 0, price: Number(q.price) || 0, price_per_mu: Number(q.price) || 0,
      arrival_hint: q.arrivalHint || '', tags: Array.isArray(q.tags) ? q.tags : [],
    });
    await Promise.all([get().refreshOrders(), get().refreshQuotes(orderId)]);
  },

  winQuote: async (orderId, quoteId) => {
    await QuotesApi.win(quoteId);
    await Promise.all([get().refreshOrders(), get().refreshQuotes(orderId)]);
  },

  finishWorking: async (orderId) => {
    await OrdersApi.updateStatus(orderId, 'pending_acceptance');
    await get().refreshOrders();
  },

  acceptOrder: async (orderId, pass, remark) => {
    await OrdersApi.acceptance(orderId, { result: pass ? 'pass' : 'fail', comment: remark || '', operator: 'customer' });
    await get().refreshOrders();
  },
}));
