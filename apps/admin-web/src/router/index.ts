import { createRouter, createWebHashHistory, RouteRecordRaw } from 'vue-router';
import { useAuthStore } from '@/stores/auth';
import { APP_TITLE } from '@/config';

const routes: RouteRecordRaw[] = [
  {
    path: '/login',
    name: 'Login',
    component: () => import('@/views/Login.vue'),
    meta: { title: '登录', guest: true },
  },
  {
    path: '/',
    component: () => import('@/layouts/AdminLayout.vue'),
    redirect: '/dashboard',
    children: [
      { path: 'dashboard', name: 'Dashboard', component: () => import('@/views/Dashboard.vue'), meta: { title: '仪表盘', icon: 'Odometer' } },
      { path: 'orders', name: 'Orders', component: () => import('@/views/Orders.vue'), meta: { title: '任务管理', icon: 'List' } },
      { path: 'pilots', name: 'Pilots', component: () => import('@/views/Pilots.vue'), meta: { title: '飞手管理', icon: 'UserFilled' } },
      { path: 'pilot-organizations', name: 'PilotOrganizations', component: () => import('@/views/PilotOrganizations.vue'), meta: { title: '飞手组织管理', icon: 'OfficeBuilding' } },
      { path: 'customers', name: 'Customers', component: () => import('@/views/Customers.vue'), meta: { title: '需求方用户', icon: 'Avatar' } },
      { path: 'quotes', name: 'Quotes', component: () => import('@/views/Quotes.vue'), meta: { title: '报价管理', icon: 'Money' } },
      { path: 'reports', name: 'Reports', component: () => import('@/views/Reports.vue'), meta: { title: '作业报告', icon: 'Document' } },
      { path: 'banners', name: 'Banners', component: () => import('@/views/Banners.vue'), meta: { title: '轮播管理', icon: 'PictureFilled' } },
      { path: 'platform-operations', name: 'PlatformOperations', component: () => import('@/views/PlatformOperations.vue'), meta: { title: '平台运营', icon: 'DataAnalysis' } },
      { path: 'dicts/services', name: 'DictsServices', component: () => import('@/views/DictServices.vue'), meta: { title: '服务类型', icon: 'Tickets' } },
      { path: 'dicts/crops', name: 'DictsCrops', component: () => import('@/views/DictCrops.vue'), meta: { title: '作物类型', icon: 'Cpu' } },
      { path: 'prep-templates', name: 'PrepTemplates', component: () => import('@/views/PrepTemplates.vue'), meta: { title: '作业准备配置', icon: 'SetUp' } },
      { path: 'system/profile', name: 'Profile', component: () => import('@/views/Profile.vue'), meta: { title: '个人中心', icon: 'User', group: 'system' } },
      { path: 'system/password', name: 'Password', component: () => import('@/views/Password.vue'), meta: { title: '修改密码', icon: 'Lock', group: 'system' } },
      { path: 'system/wx-logs', name: 'WxLoginLogs', component: () => import('@/views/WxLoginLogs.vue'), meta: { title: '登录流水', icon: 'Tickets', group: 'system' } },
      { path: 'system/wx-stats', name: 'WxLoginStats', component: () => import('@/views/WxLoginStats.vue'), meta: { title: '登录统计', icon: 'DataLine', group: 'system' } },
    ],
  },
  { path: '/:pathMatch(.*)*', redirect: '/dashboard' },
];

const router = createRouter({
  history: createWebHashHistory(),
  routes,
  scrollBehavior() { return { top: 0 }; },
});

router.beforeEach((to, _from, next) => {
  const auth = useAuthStore();
  const title = to.meta?.title ? `${to.meta.title} · ${APP_TITLE}` : APP_TITLE;
  document.title = title;
  if (to.meta.guest) return next();
  if (!auth.isLoggedIn) return next({ path: '/login', query: { redirect: to.fullPath } });
  next();
});

export default router;
