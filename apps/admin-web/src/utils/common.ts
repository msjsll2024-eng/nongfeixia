import { ASSET_BASE_URL } from '@/config';

export const STATUS_OPTIONS: { label: string; value: string; type: any }[] = [
  { label: '待审核', value: 'pending_review', type: 'danger' },
  { label: '等待报价', value: 'pending_quote', type: 'warning' },
  { label: '待接单', value: 'pending_pickup', type: 'warning' },
  { label: '平台保障', value: 'platform_guarantee', type: 'info' },
  { label: '飞手接单', value: 'pending_supplement', type: 'primary' },
  { label: '待确认', value: 'pending_confirm', type: 'warning' },
  { label: '待开始', value: 'pending_start', type: 'warning' },
  { label: '作业中', value: 'working', type: 'success' },
  { label: '待验收', value: 'pending_acceptance', type: 'warning' },
  { label: '验收失败', value: 'acceptance_failed', type: 'danger' },
  { label: '已完成', value: 'completed', type: 'success' },
  { label: '已取消', value: 'canceled', type: 'info' },
];

export function findStatus(value?: string) {
  return STATUS_OPTIONS.find(s => s.value === value) || { label: value || '—', type: 'info' };
}

export const PILOT_TYPE_OPTIONS = [
  { label: '平台飞手', value: 'platformPilot', type: 'success' },
  { label: '社会飞手', value: 'socialPilot', type: 'primary' },
];
export function findPilotType(v?: string) {
  return PILOT_TYPE_OPTIONS.find(o => o.value === v) || { label: '社会飞手', type: 'primary' };
}

export const SERVICE_TYPES = ['水稻植保', '小麦植保', '果树飞防', '农业吊运', '玉米植保', '茶树植保'];
export const CROP_TYPES = ['水稻', '小麦', '玉米', '大豆', '柑橘', '茶树'];

export function formatMoney(v?: number | string) {
  if (v === undefined || v === null || v === '') return '-';
  const n = Number(v);
  if (isNaN(n)) return String(v);
  return '¥' + n.toFixed(n % 1 === 0 ? 0 : 2);
}

export function formatDate(t?: number | string, fmt = 'YYYY-MM-DD HH:mm') {
  if (!t) return '-';
  const n = Number(t);
  if (isNaN(n)) return String(t);
  const d = new Date(n);
  const pad = (x: number) => (x < 10 ? '0' + x : '' + x);
  const obj: any = {
    YYYY: d.getFullYear(), MM: pad(d.getMonth() + 1), DD: pad(d.getDate()),
    HH: pad(d.getHours()), mm: pad(d.getMinutes()), ss: pad(d.getSeconds()),
  };
  return fmt.replace(/YYYY|MM|DD|HH|mm|ss/g, (k) => obj[k]);
}

const API_BASE = ASSET_BASE_URL;
export function fullUrl(url?: string): string {
  if (!url) return '';
  let u = String(url);
  if (u.startsWith('{')) {
    try {
      const obj = JSON.parse(u);
      if (obj.url) u = obj.url;
    } catch { /* ignore */ }
  }
  if (u.startsWith('http://') || u.startsWith('https://')) return u;
  const path = u.startsWith('/') ? u : '/' + u;
  if (API_BASE) return API_BASE + path;
  return path;
}

export function resolveUrl(value?: string): string {
  if (!value) return '';
  const v = String(value);
  if (v.startsWith('{')) {
    try {
      const obj = JSON.parse(v);
      if (obj.url) return obj.url;
    } catch { /* ignore */ }
  }
  return v;
}
