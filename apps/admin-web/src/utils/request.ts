import axios, { AxiosInstance, AxiosRequestConfig, AxiosResponse, InternalAxiosRequestConfig } from 'axios';
import { ElMessage, ElMessageBox } from 'element-plus';
import router from '@/router';
import { useAuthStore } from '@/stores/auth';
import { API_BASE_URL } from '@/config';

const instance: AxiosInstance = axios.create({
  baseURL: API_BASE_URL,
  timeout: 20000,
  headers: { 'Content-Type': 'application/json' },
});

instance.interceptors.request.use((config: InternalAxiosRequestConfig) => {
  const auth = useAuthStore();
  if (auth.token) {
    config.headers.Authorization = `Bearer ${auth.token}`;
  }
  return config;
}, (err) => Promise.reject(err));

instance.interceptors.response.use((response: AxiosResponse) => {
  const r = response.data || {};
  if (r.code === 0) return r;
  if (r.code === 40100 || r.code === 401) {
    handleUnauthorized();
    return Promise.reject(new Error(r.msg || '未授权'));
  }
  if (r.code === 403 || r.code === 40300) {
    ElMessage.error(r.msg || '无权限');
    return Promise.reject(new Error(r.msg || '无权限'));
  }
  ElMessage.error(r.msg || '请求失败');
  return Promise.reject(new Error(r.msg || '请求失败'));
}, (err) => {
  const status = err?.response?.status;
  const data = err?.response?.data || {};
  if (status === 401 || data.code === 40100 || data.code === 401) {
    handleUnauthorized();
    return Promise.reject(err);
  }
  const msg = data.msg || err?.message || '网络异常';
  ElMessage.error(msg);
  return Promise.reject(err);
});

function handleUnauthorized() {
  const auth = useAuthStore();
  auth.logout();
  ElMessageBox.alert('登录已过期，请重新登录', '提示', {
    confirmButtonText: '去登录',
    type: 'warning',
    callback: () => router.replace('/login'),
  });
}

export interface ResponseWrapper<T = any> {
  code: number;
  msg: string;
  data: T;
}

export function request<T = any>(config: AxiosRequestConfig): Promise<ResponseWrapper<T>> {
  return instance.request<any, ResponseWrapper<T>>(config);
}

export { instance as axios };
export default request;
