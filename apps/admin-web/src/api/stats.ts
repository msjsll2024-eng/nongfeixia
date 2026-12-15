import request from '@/utils/request';

export function dashboard() {
  return request<any>({ url: '/stats/dashboard', method: 'GET' }).then((r: any) => r.data);
}
export function miniLoginStats() {
  return request<any>({ url: '/stats/mini-login-stats', method: 'GET' }).then((r: any) => r.data);
}
