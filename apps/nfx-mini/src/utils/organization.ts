import { request, type RequestOptions } from './request';

export interface OrganizationMember {
  id: number; name: string; phone?: string; avatar?: string; status: number;
  certified: number; certification_status: string; is_captain?: number;
  experience_years?: number; age?: number; gender?: string;
  certification_region?: string; certification_intro?: string;
  certificates?: string[]; id_card_front?: string; id_card_back?: string;
  order_count?: number; completed_count?: number; completed_acreage?: number;
}
export interface OrganizationOrder {
  id: string; location_name: string; crop: string; service_type: string; acreage: number;
  status: string; pilot_id?: number; pilot_name: string; selected_quote_price?: number; price?: number;
  note?: string; can_dispatch?: boolean; dispatched_to?: string; dispatched_by?: string;
  acceptance?: { result: string; comment: string; created_at: number }[];
  dispatches?: { captain_name: string; pilot_name: string; created_at: number }[];
}
export interface OrganizationMine {
  organization: { id: number; name: string; org_code: string; intro: string; avatar: string; address: string; contact_name: string; contact_phone: string };
  captain: { id: number; name: string };
  permissions: { manage_members: boolean; dispatch: boolean; configure_permissions: boolean };
}
export interface OrganizationDashboard {
  members: { total: number; certified: number; enabled: number };
  states: { status: string; count: number; acreage: number }[];
  amounts: { order_amount: number; accepted_amount: number };
  services: { service_type: string; count: number; acreage: number }[];
  locations: { id: number; name: string; latitude: number; longitude: number }[];
  amount_note: string; location_note: string; updated_at: number;
}
export interface PageResult<T> { list: T[]; total: number; page: number; pageSize: number }
export async function organizationRequest<T>(url: string, options: Partial<RequestOptions> = {}): Promise<T> {
  const res = await request<T>({ ...options, url: `/service-organizations${url}`, auth: true, silent: true, loading: false });
  if (res.code !== 0) {
    const error = new Error(res.msg || '加载失败') as Error & { code: number };
    error.code = res.code;
    throw error;
  }
  return res.data;
}
export const orderStatusLabels: Record<string, string> = {
  pending_quote: '待报价', pending_pickup: '待接单', platform_guarantee: '平台保障',
  pending_supplement: '待补充', pending_confirm: '待确认', pending_start: '待作业',
  working: '作业中', pending_acceptance: '已作业 · 待验收', acceptance_failed: '验收退回',
  completed: '已验收', canceled: '已取消',
};
export const orgMoney = (value: unknown) => Number(value || 0).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
