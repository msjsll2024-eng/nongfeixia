export type UserRole = 'customer' | 'pilot';
export type OrderType = 'dispatch' | 'rush' | 'quote' | 'unknown';

export interface BannerItem {
  id: number; title: string; sub_title?: string; subtitle?: string;
  image_url: string; sort: number; link_type?: 'none' | 'order' | 'page'; target_id?: string; tone?: string;
  target_type?: string;
}

export interface ServiceCategory { id: number; name: string; code: string; icon_name?: string; icon_color?: string; sort: number; status: number; }
export interface CropCategory { id: number; name: string; sort: number; status: number; }
export interface PilotItem {
  id: number; type: 'platformPilot' | 'socialPilot'; name: string; organization?: string; subtitle?: string;
  certified: number; age?: number; experience_years?: number;
  rating?: string; status: number; is_vip: number; tags: string[]; avatar?: string;
  latitude?: number; longitude?: number; distance?: number;
  external_id?: string; phone?: string;
}
export interface CustomerItem {
  id: number; external_id?: string; nickname: string; phone?: string;
  avatar?: string; location?: string; certified?: number; status?: number;
  wechat_openid?: string; created_at?: number;
}

export type OrderStatus =
  | 'pending_review'
  | 'pending_quote' | 'pending_pickup' | 'platform_guarantee'
  | 'pending_supplement' | 'pending_confirm' | 'pending_start'
  | 'working' | 'pending_acceptance' | 'acceptance_failed' | 'completed' | 'canceled';

export interface OrderItem {
  id: string; customer_id?: number; location_id?: string; location_name: string;
  crop: string; acreage?: number; service_type: string;
  price?: number | null; note?: string; status: OrderStatus | string;
  pilot_name?: string; pilot_id?: number | null; selected_quote_price?: number | null;
  quotes_count?: number; can_edit?: number;
  featured?: number; created_at?: number; updated_at?: number;
  latitude?: number; longitude?: number;
  customer_requirement?: string;
  order_type?: OrderType;
  expected_work_date?: string;
  voice_url?: string;
  location_latitude?: number | null;
  location_longitude?: number | null;
  farm_land_ids?: number[] | string;
  farm_land_data?: {
    id: number; farm_id: number; farm_name: string; name: string; crop: string;
    acreage: number; latitude: number | null; longitude: number | null;
    location_name: string; address: string; boundary: GeoPoint[];
  }[] | string;
  location_markers?: string | { lng: number; lat: number; name?: string }[];
  location_polygons?: string | { lng: number; lat: number }[][];
  location_polygon?: string | { lng: number; lat: number }[];
  location_lng?: number; location_lat?: number;
  quotes?: QuoteItem[];
}

export interface QuoteItem {
  id: number; order_id: string; pilot_id?: number; pilot_name: string; type_label?: string;
  distance?: string; score?: string; price: number; arrival_hint?: string; tags?: string[];
  is_won?: number; created_at?: number; note?: string;
}

export interface ReportItem {
  id: number; order_id: string; pilot_id?: number; report_no: string;
  location: string; acreage?: number; weather?: string; rating?: string;
  tags: string[];
  timeline: { title: string; time: string; desc: string }[];
  trace_grid: Record<string, string>;
  attachments: { title: string; url: string; type: string }[];
  conclusion?: string;
  customer_sig_url?: string; pilot_sig_url?: string;
  created_at?: number;
}

export interface HomeSummary {
  banners: BannerItem[]; services: ServiceCategory[];
  featured: OrderItem[]; crops: CropCategory[]; pilots: PilotItem[];
}

export interface GeoPoint { lng: number; lat: number; name?: string }

function parseGeoRaw(v: any): any {
  if (!v) return null;
  if (typeof v === 'string') {
    try { return JSON.parse(v); } catch { return null; }
  }
  return v;
}

function toGeoPoint(v: any): GeoPoint | null {
  if (!v) return null;
  // 兼容后台两种写法：[lng, lat] 数字对 与 { lng, lat } 对象
  if (Array.isArray(v)) {
    const lng = Number(v[0]);
    const lat = Number(v[1]);
    return Number.isFinite(lng) && Number.isFinite(lat) ? { lng, lat } : null;
  }
  const lng = Number(v.lng ?? v.longitude);
  const lat = Number(v.lat ?? v.latitude);
  if (!Number.isFinite(lng) || !Number.isFinite(lat)) return null;
  return { lng, lat, name: typeof v.name === 'string' ? v.name : undefined };
}

export function normalizeMarkers(v: any): GeoPoint[] {
  const arr = parseGeoRaw(v);
  if (!Array.isArray(arr)) return [];
  return arr.map(toGeoPoint).filter((p): p is GeoPoint => !!p);
}

export function normalizePolygons(v: any): GeoPoint[][] {
  const arr = parseGeoRaw(v);
  if (!Array.isArray(arr)) return [];
  return arr
    .map((ring) => (Array.isArray(ring) ? ring.map(toGeoPoint).filter((p): p is GeoPoint => !!p) : []))
    .filter((ring) => ring.length >= 3);
}

export function classifyOrder(o: OrderItem): OrderType {
  if ((o.pilot_id || (o.pilot_name && String(o.pilot_name).trim())) && Number(o.featured || 0) === 1) return 'dispatch';
  if (typeof o.price === 'number' && o.price > 0) return 'rush';
  if (!o.price) return 'quote';
  return 'unknown';
}

export function orderTypeLabel(t: OrderType): string {
  if (t === 'dispatch') return '定向订单';
  if (t === 'rush') return '一口价订单';
  if (t === 'quote') return '竞价订单';
  return '订单';
}

export function statusToStep(status: string): number {
  if (status === 'working') return 2;
  if (status === 'pending_acceptance') return 3;
  if (status === 'completed') return 4;
  return 1;
}

export const ORDER_TYPE_TABS = [
  { key: 'all', label: '全部' },
  { key: 'dispatch', label: '定向订单' },
  { key: 'rush', label: '一口价订单' },
  { key: 'quote', label: '竞价订单' },
] as const;

export type OrderTabKey = typeof ORDER_TYPE_TABS[number]['key'];
