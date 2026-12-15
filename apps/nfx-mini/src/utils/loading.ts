// 全局 loading：基于原生 uni.showLoading / uni.hideLoading 封装。
// 用计数器管理并发，避免多个接口同时请求时提前关闭。
// 微信真机上 hideLoading 在极短时序下可能返回"toast can't be found"，这里统一吞掉。
let count = 0;
let autoHideTimer: any = null;
const AUTO_HIDE_MS = 15000;

function swallow(p: any) {
  if (p && typeof p.catch === 'function') {
    p.catch(() => {});
  }
}

function safeShowLoading(text: string) {
  try {
    swallow(uni.showLoading({ title: text, mask: true } as any));
  } catch {}
}

function safeHideLoading() {
  try {
    swallow(uni.hideLoading());
  } catch {}
}

function clearAutoHide() {
  if (autoHideTimer) {
    clearTimeout(autoHideTimer);
    autoHideTimer = null;
  }
}

function scheduleAutoHide() {
  clearAutoHide();
  autoHideTimer = setTimeout(() => {
    if (count > 0) {
      count = 0;
      safeHideLoading();
    }
  }, AUTO_HIDE_MS);
}

export function showLoading(text = '加载中…') {
  count += 1;
  if (count === 1) {
    safeShowLoading(text);
    scheduleAutoHide();
  }
}

export function hideLoading() {
  if (count === 0) return;
  count -= 1;
  if (count === 0) {
    clearAutoHide();
    safeHideLoading();
  }
}

export function resetLoading() {
  if (count > 0) {
    count = 0;
    clearAutoHide();
    safeHideLoading();
  }
}
