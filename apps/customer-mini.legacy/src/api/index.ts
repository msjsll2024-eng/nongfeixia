import { request } from '@/utils/request';
import type { ApiResult } from '@/utils/request';

export interface BannerItem {
  id: number;
  title: string;
  sub_title: string;
  image_url: string;
  sort: number;
  link_type: 'none' | 'order' | 'page';
  target_id?: string;
  tone?: string;
}

export interface ServiceCategory {
  id: number;
  name: string;
  code: string;
  category: string;
  icon?: string;
  unit?: string;
  default_price?: number;
  description?: string;
  sort: number;
  status: number;
}

export interface CropCategory {
  id: number;
  name: string;
  code: string;
  icon?: string;
  season?: string;
  region?: string;
  reference_price?: number;
  sort: number;
  status: number;
}

export interface PilotItem {
  id: number;
  type: 'platformPilot' | 'socialPilot';
  name: string;
  organization?: string;
  subtitle?: string;
  certified: number | boolean;
  age?: number;
  experience_years?: number;
  rating?: string | number;
  status: number;
  is_vip: number | boolean;
  tags: string | string[];
  avatar?: string;
  order_count?: number;
  latitude?: number;
  longitude?: number;
  distance?: number;
  created_at?: number;
}

export interface OrderItem {
  id: string;
  order_no: string;
  customer_id: number;
  customer_name?: string;
  customer_avatar?: string;
  pilot_id?: number | null;
  pilot_name?: string;
  pilot_avatar?: string;
  service_type?: string;
  crop_name?: string;
  location?: string;
  address?: string;
  area?: number;
  acreage?: number;
  location_id?: string;
  location_name?: string;
  price?: number;
  selected_quote_price?: number;
  quotes_count?: number;
  featured?: number | boolean;
  featured_at?: number;
  can_edit?: number | boolean;
  description?: string;
  note?: string;
  attachments?: string[];
  status: string;
  updated_at?: number;
  created_at?: number;
  quotes?: QuoteItem[];
}

export interface QuoteItem {
  id: number | string;
  quote_no?: string;
  order_id: string;
  pilot_id?: number;
  pilot_name: string;
  pilot_type?: 'platformPilot' | 'socialPilot';
  pilot_avatar?: string;
  type_label?: string;
  distance?: number;
  score?: number;
  tags?: string | string[];
  price_per_mu?: number;
  price: number;
  arrival_hint?: string;
  remark?: string;
  is_won?: number | boolean;
  created_at?: number;
}

export interface ReportItem {
  id: number | string;
  report_no: string;
  order_id: string;
  pilot_id?: number;
  pilot_name: string;
  service_type?: string;
  crop_name?: string;
  report_type: 'spray' | 'seed' | 'lift' | 'survey';
  area?: number;
  medicine_used?: number;
  location?: string;
  summary?: string;
  timeline?: any[];
  trace_grid?: any[];
  attachments?: string[];
  created_at?: number;
}

export interface HomeSummary {
  banners: BannerItem[];
  services: ServiceCategory[];
  featured: OrderItem[];
  crops: CropCategory[];
  pilots: PilotItem[];
}

export const HomeApi = {
  summary: (): Promise<ApiResult<HomeSummary>> => request<HomeSummary>({ url: '/home/summary', method: 'GET', auth: false }),
};

export const MiniAuthApi = {
  wechatLogin: (data: { app_id?: string; appId?: string; code: string; role: string; bind_user_id?: string | number; bindUserId?: string | number; nickname?: string; avatar_url?: string; phone?: string; region?: string; gender?: number; raw?: any }): Promise<ApiResult<any>> =>
    request<any>({ url: '/mini/auth/wechat', method: 'POST', auth: false, data }),
  me: (): Promise<ApiResult<any>> => request<any>({ url: '/mini/auth/me', method: 'GET', auth: true }),
  updateProfile: (data: Partial<{ nickname: string; avatar_url: string; phone: string; region: string; gender: number }>): Promise<ApiResult<any>> =>
    request<any>({ url: '/mini/auth/profile', method: 'PUT', auth: true, data }),
  bindPhone: (code: string): Promise<ApiResult<any>> =>
    request<any>({ url: '/mini/auth/phone', method: 'POST', auth: true, data: { code } }),
  logout: (): Promise<ApiResult<any>> => request<any>({ url: '/mini/auth/logout', method: 'POST', auth: false }),
};

export const BannersApi = {
  list: (): Promise<ApiResult<BannerItem[]>> => request<BannerItem[]>({ url: '/banners', method: 'GET', auth: false }),
};

export const DictsApi = {
  services: (): Promise<ApiResult<ServiceCategory[]>> => request<ServiceCategory[]>({ url: '/dicts/service-categories', method: 'GET', auth: false }),
  crops: (): Promise<ApiResult<CropCategory[]>> => request<CropCategory[]>({ url: '/dicts/crop-categories', method: 'GET', auth: false }),
};

export const PilotsApi = {
  list: (params?: any): Promise<ApiResult<any>> => request<any>({ url: '/pilots', method: 'GET', auth: false, data: params }),
  detail: (id: string | number): Promise<ApiResult<PilotItem>> => request<PilotItem>({ url: `/pilots/${id}`, auth: false }),
};

export const OrdersApi = {
  list: (params?: any): Promise<ApiResult<any>> => request<any>({ url: '/orders', method: 'GET', data: params }),
  detail: (id: string): Promise<ApiResult<OrderItem>> => request<OrderItem>({ url: `/orders/${id}`, method: 'GET' }),
  home: (): Promise<ApiResult<any>> => request<any>({ url: '/orders/home', method: 'GET', auth: false }),
  create: (data: any): Promise<ApiResult<any>> => request<any>({ url: '/orders', method: 'POST', data }),
  update: (id: string, data: any): Promise<ApiResult<any>> => request<any>({ url: `/orders/${id}`, method: 'PUT', data }),
  updateStatus: (id: string, status: string): Promise<ApiResult<any>> => request<any>({ url: `/orders/${id}/status`, method: 'PATCH', data: { status } }),
  remove: (id: string): Promise<ApiResult<any>> => request<any>({ url: `/orders/${id}`, method: 'DELETE' }),
  acceptance: (id: string, data: any): Promise<ApiResult<any>> => request<any>({ url: `/orders/${id}/acceptance`, method: 'POST', data }),
};

export const QuotesApi = {
  byOrder: (orderId: string): Promise<ApiResult<QuoteItem[]>> => request<QuoteItem[]>({ url: `/orders/${orderId}/quotes`, method: 'GET' }),
  create: (data: any): Promise<ApiResult<any>> => request<any>({ url: '/quotes', method: 'POST', data }),
  win: (id: number | string): Promise<ApiResult<any>> => request<any>({ url: `/quotes/${id}/win`, method: 'POST' }),
};

export const ReportsApi = {
  byOrder: (orderId: string): Promise<ApiResult<ReportItem>> => request<ReportItem>({ url: `/orders/${orderId}/report`, method: 'GET', auth: false }),
};
