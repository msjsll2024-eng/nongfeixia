import { request } from './request';
import { classifyOrder } from '@/types';
import { useAuthStore } from '@/stores/auth';

export interface OrderNotice {
  text: string;
  type: 'default' | 'dispatch';
}

const HALL_ROUTE = 'pages/pilot/hall/index';
const NOTICE_DURATION = 5000;
const ORDER_VOICE_SRC = '/static/ordershow_voice.mp3';

let knownIds: Set<string> | null = null;
let timer: any = null;
let audioCtx: any = null;

function currentRoute(): string {
  try {
    const pages = getCurrentPages() as any[];
    const cur = pages[pages.length - 1];
    return (cur && (cur.route || cur.__route__)) || '';
  } catch {
    return '';
  }
}

function playOrderVoice() {
  try {
    if (!audioCtx) {
      audioCtx = uni.createInnerAudioContext();
      audioCtx.src = ORDER_VOICE_SRC;
      audioCtx.obeyMuteSwitch = false;
    }
    audioCtx.stop();
    audioCtx.play();
  } catch {}
}

function buildNotice(orders: any[]): OrderNotice | null {
  const auth = useAuthStore();
  const myId = Number(auth.me?.id || 0);
  const myName = String(auth.me?.nickname || '');
  const directed = orders.find((o) => {
    if (classifyOrder(o) !== 'dispatch') return false;
    const pid = Number(o?.pilot_id || 0);
    if (myId > 0 && pid === myId) return true;
    return !!myName && String(o?.pilot_name || '') === myName;
  });
  if (directed) return { text: '有新的定向订单发布给您，请注意接收', type: 'dispatch' };
  const hasDispatch = orders.some((o) => classifyOrder(o) === 'dispatch');
  const hasRush = orders.some((o) => classifyOrder(o) === 'rush');
  const hasQuote = orders.some((o) => classifyOrder(o) === 'quote');
  if (hasDispatch && hasRush && hasQuote) return { text: '有新的竞价/一口价/定向订单发布啦，快去接单吧', type: 'default' };
  if (hasDispatch) return { text: '有新的定向订单发布啦，快去接单吧', type: 'default' };
  if (hasRush && hasQuote) return { text: '有新的一口价/竞价订单发布啦，快去接单吧', type: 'default' };
  if (hasRush) return { text: '有新的一口价订单发布啦，快去接单吧', type: 'default' };
  if (hasQuote) return { text: '有新的竞价订单发布啦，快去接单吧', type: 'default' };
  return null;
}

export function resetOrderNotify() {
  knownIds = null;
}

async function poll() {
  const auth = useAuthStore();
  auth.restoreFromStorage();
  if (!auth.isPilot) {
    knownIds = null;
    return;
  }
  const res = await request<any>({ url: '/orders?page=1&pageSize=200', method: 'GET', auth: false, silent: true });
  if (res.code !== 0) return;
  const data: any = res.data;
  const list: any[] = Array.isArray(data) ? data : (data?.list || []);
  // 抢单大厅订阅该事件实时刷新列表，无需再自行轮询
  uni.$emit('nfx:orders-synced', list);
  const nextIds = new Set<string>(list.map((o: any) => String(o.id)));
  const prevIds = knownIds;
  knownIds = nextIds;
  if (!prevIds) return;
  const newOrders = list.filter((o: any) => !prevIds.has(String(o.id)));
  if (!newOrders.length) return;
  const notice = buildNotice(newOrders);
  if (!notice) return;
  playOrderVoice();
  // 抢单大厅页用页面内通知条展示，其它页面统一用全局提示（5 秒后自动消失）
  if (currentRoute() === HALL_ROUTE) {
    uni.$emit('nfx:new-order-notice', notice);
    return;
  }
  uni.showToast({ title: notice.text, icon: 'none', duration: NOTICE_DURATION });
}

export function startOrderNotifyPolling(intervalMs = NOTICE_DURATION) {
  if (timer) return;
  poll().catch(() => null);
  timer = setInterval(() => {
    poll().catch(() => null);
  }, intervalMs);
}

export function stopOrderNotifyPolling() {
  if (!timer) return;
  clearInterval(timer);
  timer = null;
}
