import request from '@/utils/request';

export function login(username: string, password: string) {
  return request<{ token: string; admin: { id: number; username: string; nickname: string; avatar: string; role: string } }>({
    url: '/auth/login',
    method: 'POST',
    data: { username, password },
  }).then((r: any) => r.data);
}

export function me() {
  return request<any>({ url: '/auth/me', method: 'GET' }).then((r: any) => r.data);
}

export function changePassword(oldPassword: string, newPassword: string) {
  return request<any>({
    url: '/auth/password',
    method: 'POST',
    data: { oldPassword, newPassword },
  }).then((r: any) => r.data);
}
