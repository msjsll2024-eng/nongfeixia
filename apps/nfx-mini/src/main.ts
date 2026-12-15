import { createSSRApp } from 'vue';
import App from './App.vue';
import pinia from './stores';

const HOME_PATH = '/pages/farm/home/index';
const SHARE_TITLE = '叫个飞手 · 农业植保无人机服务';

/** 拼接当前页面路径，分享后可直接回到同一页面 */
function buildSharePath(): string {
  try {
    const pages = getCurrentPages();
    const cur: any = pages[pages.length - 1];
    const route = cur?.route || cur?.__route__ || '';
    if (!route) return HOME_PATH;
    const query = Object.entries(cur?.options || {})
      .map(([k, v]) => `${k}=${v}`)
      .join('&');
    return `/${route}${query ? `?${query}` : ''}`;
  } catch {
    return HOME_PATH;
  }
}

export function createApp() {
  const app = createSSRApp(App);
  app.use(pinia);
  app.mixin({
    onShareAppMessage() {
      return { title: SHARE_TITLE, path: buildSharePath() };
    },
    onShareTimeline() {
      return { title: SHARE_TITLE };
    },
  });
  return { app };
}
