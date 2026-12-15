import request from '@/utils/request';

export interface ListQuery { page?: number; pageSize?: number; keyword?: string; status?: number | string; [k: string]: any; }

export const OrdersApi = {
  list: (q: ListQuery) => request<any>({ url: '/orders', params: q }).then((r: any) => r.data),
  detail: (id: string) => request<any>({ url: `/orders/${id}` }).then((r: any) => r.data),
  create: (data: any) => request<any>({ url: '/orders', method: 'POST', data }).then((r: any) => r.data),
  update: (id: string, data: any) => request<any>({ url: `/orders/${id}`, method: 'PUT', data }).then((r: any) => r.data),
  updateStatus: (id: string, status: string) => request<any>({ url: `/orders/${id}/status`, method: 'PATCH', data: { status } }).then((r: any) => r.data),
  remove: (id: string) => request<any>({ url: `/orders/${id}`, method: 'DELETE' }).then((r: any) => r.data),
  acceptance: (id: string, data: any) => request<any>({ url: `/orders/${id}/acceptance`, method: 'POST', data: { result: data.result, comment: data.remark || '', images: data.images || [] } }).then((r: any) => r.data),
  listPreparations: (id: string) => request<any>({ url: `/orders/${id}/preparations` }).then((r: any) => r.data),
  addPreparation: (id: string, data: any) => request<any>({ url: `/orders/${id}/preparations`, method: 'POST', data }).then((r: any) => r.data),
  updatePreparation: (pid: number, data: any) => request<any>({ url: `/orders/preparations/${pid}`, method: 'PUT', data }).then((r: any) => r.data),
  removePreparation: (pid: number) => request<any>({ url: `/orders/preparations/${pid}`, method: 'DELETE' }).then((r: any) => r.data),
  listWorkData: (id: string, q: ListQuery = {}) => request<any>({ url: `/orders/${id}/work-data`, params: q }).then((r: any) => r.data),
  addWorkData: (id: string, data: any) => request<any>({ url: `/orders/${id}/work-data`, method: 'POST', data }).then((r: any) => r.data),
  updateWorkData: (wid: number, data: any) => request<any>({ url: `/orders/work-data/${wid}`, method: 'PUT', data }).then((r: any) => r.data),
  removeWorkData: (wid: number) => request<any>({ url: `/orders/work-data/${wid}`, method: 'DELETE' }).then((r: any) => r.data),
  listFlightTracks: (id: string, q: ListQuery = {}) => request<any>({ url: `/orders/${id}/flight-tracks`, params: q }).then((r: any) => r.data),
  batchFlightTracks: (id: string, rows: any[]) => request<any>({ url: `/orders/${id}/flight-tracks/batch`, method: 'POST', data: { rows } }).then((r: any) => r.data),
  removeFlightTrack: (tid: number) => request<any>({ url: `/orders/flight-tracks/${tid}`, method: 'DELETE' }).then((r: any) => r.data),
  clearFlightTracks: (id: string) => request<any>({ url: `/orders/${id}/flight-tracks`, method: 'DELETE' }).then((r: any) => r.data),
};

export const PrepApi = {
  listTemplates: () => request<any>({ url: '/preparations/templates' }).then((r: any) => r.data),
  createTemplate: (data: any) => request<any>({ url: '/preparations/templates', method: 'POST', data }).then((r: any) => r.data),
  updateTemplate: (id: number, data: any) => request<any>({ url: `/preparations/templates/${id}`, method: 'PUT', data }).then((r: any) => r.data),
  removeTemplate: (id: number) => request<any>({ url: `/preparations/templates/${id}`, method: 'DELETE' }).then((r: any) => r.data),
};

export const PilotsApi = {
  list: (q: ListQuery) => request<any>({ url: '/pilots', params: q }).then((r: any) => r.data),
  detail: (id: number | string) => request<any>({ url: `/pilots/${id}` }).then((r: any) => r.data),
  create: (data: any) => request<any>({ url: '/pilots', method: 'POST', data }).then((r: any) => r.data),
  update: (id: number | string, data: any) => request<any>({ url: `/pilots/${id}`, method: 'PUT', data }).then((r: any) => r.data),
  remove: (id: number | string) => request<any>({ url: `/pilots/${id}`, method: 'DELETE' }).then((r: any) => r.data),
};

export const PilotOrganizationsApi = {
  captains: (id: number | string) => request<any>({ url: `/pilot-organizations/${id}/captains` }).then((r: any) => r.data),
  setCaptain: (id: number | string, pilotId: number, data: { is_captain: boolean; can_manage_members: boolean; can_dispatch: boolean }) =>
    request<any>({ url: `/pilot-organizations/${id}/captains/${pilotId}`, method: 'PUT', data }).then((r: any) => r.data),
  list: (q: ListQuery) => request<any>({ url: '/pilot-organizations', params: q }).then((r: any) => r.data),
  all: () => request<any>({ url: '/pilot-organizations/all' }).then((r: any) => r.data),
  detail: (id: number | string) => request<any>({ url: `/pilot-organizations/${id}` }).then((r: any) => r.data),
  create: (data: any) => request<any>({ url: '/pilot-organizations', method: 'POST', data }).then((r: any) => r.data),
  update: (id: number | string, data: any) => request<any>({ url: `/pilot-organizations/${id}`, method: 'PUT', data }).then((r: any) => r.data),
  remove: (id: number | string) => request<any>({ url: `/pilot-organizations/${id}`, method: 'DELETE' }).then((r: any) => r.data),
};

export const CustomersApi = {
  list: (q: ListQuery) => request<any>({ url: '/customers', params: q }).then((r: any) => r.data),
  detail: (id: number | string) => request<any>({ url: `/customers/${id}` }).then((r: any) => r.data),
  create: (data: any) => request<any>({ url: '/customers', method: 'POST', data }).then((r: any) => r.data),
  update: (id: number | string, data: any) => request<any>({ url: `/customers/${id}`, method: 'PUT', data }).then((r: any) => r.data),
  remove: (id: number | string) => request<any>({ url: `/customers/${id}`, method: 'DELETE' }).then((r: any) => r.data),
};

export const QuotesApi = {
  list: (q: ListQuery) => request<any>({ url: '/quotes', params: q }).then((r: any) => r.data),
  byOrder: (orderId: string) => request<any>({ url: `/quotes/orders/${orderId}/quotes` }).then((r: any) => r.data),
  create: (data: any) => request<any>({ url: '/quotes', method: 'POST', data }).then((r: any) => r.data),
  win: (id: number | string) => request<any>({ url: `/quotes/${id}/win`, method: 'POST' }).then((r: any) => r.data),
  update: (id: number | string, data: any) => request<any>({ url: `/quotes/${id}`, method: 'PUT', data }).then((r: any) => r.data),
  remove: (id: number | string) => request<any>({ url: `/quotes/${id}`, method: 'DELETE' }).then((r: any) => r.data),
};

export const ReportsApi = {
  list: (q: ListQuery) => request<any>({ url: '/reports', params: q }).then((r: any) => r.data),
  byOrder: (orderId: string) => request<any>({ url: `/reports/orders/${orderId}/report` }).then((r: any) => r.data),
  detail: (id: number | string) => request<any>({ url: `/reports/${id}` }).then((r: any) => r.data),
  create: (data: any) => request<any>({ url: '/reports', method: 'POST', data }).then((r: any) => r.data),
  update: (id: number | string, data: any) => request<any>({ url: `/reports/${id}`, method: 'PUT', data }).then((r: any) => r.data),
  remove: (id: number | string) => request<any>({ url: `/reports/${id}`, method: 'DELETE' }).then((r: any) => r.data),
};

export const BannersApi = {
  list: (q: ListQuery) => request<any>({ url: '/banners', params: q }).then((r: any) => r.data),
  detail: (id: number | string) => request<any>({ url: `/banners/${id}` }).then((r: any) => r.data),
  create: (data: any) => request<any>({ url: '/banners', method: 'POST', data }).then((r: any) => r.data),
  update: (id: number | string, data: any) => request<any>({ url: `/banners/${id}`, method: 'PUT', data }).then((r: any) => r.data),
  remove: (id: number | string) => request<any>({ url: `/banners/${id}`, method: 'DELETE' }).then((r: any) => r.data),
};

export const DictsApi = {
  services: (q: ListQuery) => request<any>({ url: '/dicts/service-categories', params: q }).then((r: any) => r.data),
  serviceUpsert: (data: any, id?: number | string) =>
    request<any>({ url: id ? `/dicts/services/${id}` : '/dicts/services', method: id ? 'PUT' : 'POST', data }).then((r: any) => r.data),
  serviceRemove: (id: number | string) => request<any>({ url: `/dicts/services/${id}`, method: 'DELETE' }).then((r: any) => r.data),
  crops: (q: ListQuery) => request<any>({ url: '/dicts/crop-categories', params: q }).then((r: any) => r.data),
  cropUpsert: (data: any, id?: number | string) =>
    request<any>({ url: id ? `/dicts/crops/${id}` : '/dicts/crops', method: id ? 'PUT' : 'POST', data }).then((r: any) => r.data),
  cropRemove: (id: number | string) => request<any>({ url: `/dicts/crops/${id}`, method: 'DELETE' }).then((r: any) => r.data),
};

export const UploadApi = {
  upload: (file: File, folder: string = 'general', onProgress?: (p: number) => void) => {
    const form = new FormData();
    form.append('file', file);
    return request<any>({
      url: '/upload',
      method: 'POST',
      params: { folder },
      data: form,
      headers: { 'Content-Type': 'multipart/form-data' },
      onUploadProgress: (ev: any) => {
        if (onProgress && ev.total) onProgress(Math.round((ev.loaded * 100) / ev.total));
      },
    }).then((r: any) => r.data);
  },
};

export const WxApi = {
  loginLogs: (q: ListQuery) => request<any>({ url: '/stats/wx-login-logs', params: q }).then((r: any) => r.data),
};

export const PlatformOperationsApi = {
  current: () => request<any>({ url: '/platform-operations' }).then((r: any) => r.data),
  update: (data: { pilot_settled_count: number; operation_manager_openids?: string[] }) =>
    request<any>({ url: '/platform-operations', method: 'PUT', data }).then((r: any) => r.data),
  users: () => request<any>({ url: '/platform-operations/users' }).then((r: any) => r.data),
};
