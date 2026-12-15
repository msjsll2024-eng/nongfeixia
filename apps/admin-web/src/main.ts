import { createApp } from 'vue';
import { createPinia } from 'pinia';
import piniaPluginPersistedstate from 'pinia-plugin-persistedstate';
import ElementPlus from 'element-plus';
import zhCn from 'element-plus/es/locale/lang/zh-cn';
import 'element-plus/dist/index.css';
import * as Icons from '@element-plus/icons-vue';
import 'nprogress/nprogress.css';
import App from './App.vue';
import router from './router';
import './styles/global.scss';

const app = createApp(App);
const pinia = createPinia();
pinia.use(piniaPluginPersistedstate);
app.use(pinia);
app.use(router);
app.use(ElementPlus, { locale: zhCn, size: 'default' });
for (const [name, comp] of Object.entries(Icons)) {
  app.component(name, comp as any);
}
app.mount('#app');
