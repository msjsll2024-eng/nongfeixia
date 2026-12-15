<template>
  <div class="layout">
    <aside class="sidebar">
      <div class="sidebar-brand">
        <div class="logo">JF</div>
        <div class="text">
          <div class="t1">叫个飞手</div>
          <div class="t2">ADMIN CONSOLE</div>
        </div>
      </div>
      <el-menu :default-active="route.path" class="side-menu" router unique-opened :collapse="false">
        <el-menu-item-group v-for="group in menuGroups" :key="group.title" :title="group.title">
            <el-menu-item :index="item.path" v-for="item in group.items" :key="item.path" :route="item.path">
              <el-icon><component :is="item.icon" /></el-icon>
              <span>{{ item.title }}</span>
            </el-menu-item>
        </el-menu-item-group>
      </el-menu>
      <div class="sidebar-foot">
        <div class="d1"><span class="brand-dot" /> 叫个飞手 · 运营管理台</div>
        <div class="d2">农业服务，让协作更高效</div>
      </div>
    </aside>

    <div class="main">
      <header class="topbar">
        <div class="topbar-left">
          <div class="topbar-title"><span>叫个飞手</span><span class="breadcrumb-slash">/</span>{{ currentTitle }}</div>
        </div>
        <div class="tools">
          <el-tooltip content="刷新当前页面数据">
            <el-button class="tool-btn" @click="reload"><el-icon><Refresh /></el-icon><span>刷新</span></el-button>
          </el-tooltip>
          <span class="console-label">平台管理</span>
          <div class="user-box">
            <el-avatar :size="34" :src="fullUrl(auth.avatar)">{{ auth.nickname?.[0] || 'A' }}</el-avatar>
            <div class="u">
              <div class="name">{{ auth.nickname }}</div>
              <div class="role">{{ auth.admin?.role === 'super' ? '超级管理员' : '平台管理员' }}</div>
            </div>
            <el-dropdown trigger="click" @command="onUserCmd">
              <div class="more-action">
                <el-icon><CaretBottom /></el-icon>
              </div>
              <template #dropdown>
                <el-dropdown-menu>
                  <el-dropdown-item command="profile"><el-icon><User /></el-icon>个人中心</el-dropdown-item>
                  <el-dropdown-item command="password"><el-icon><Lock /></el-icon>修改密码</el-dropdown-item>
                  <el-dropdown-item divided command="logout"><el-icon><SwitchButton /></el-icon>退出登录</el-dropdown-item>
                </el-dropdown-menu>
              </template>
            </el-dropdown>
          </div>
        </div>
      </header>
      <main class="content">
        <router-view v-slot="{ Component }">
          <transition name="p" mode="out-in">
            <component :is="Component" />
          </transition>
        </router-view>
      </main>
    </div>
  </div>
</template>
<script setup lang="ts">
import { computed } from 'vue';
import { useRoute, useRouter } from 'vue-router';
import { ElMessageBox } from 'element-plus';
import { useAuthStore } from '@/stores/auth';
import { fullUrl } from '@/utils/common';
import {
  Refresh, CaretBottom, User, Lock, SwitchButton,
} from '@element-plus/icons-vue';

const route = useRoute();
const router = useRouter();
const auth = useAuthStore();

const menuGroups = [
  { title: '运营', items: [
    { path: '/dashboard', title: '运营驾驶舱', icon: 'Odometer' },
    { path: '/platform-operations', title: '平台运营', icon: 'DataAnalysis' },
  ] },
  { title: '业务', items: [
    { path: '/orders', title: '订单调度', icon: 'List' },
    { path: '/quotes', title: '报价管理', icon: 'Money' },
    { path: '/reports', title: '作业报告', icon: 'Document' },
  ] },
  { title: '资源', items: [
    { path: '/pilots', title: '飞手库', icon: 'UserFilled' },
    { path: '/pilot-organizations', title: '服务组织', icon: 'OfficeBuilding' },
    { path: '/customers', title: '需求方用户', icon: 'Avatar' },
  ] },
  { title: '平台能力', items: [
    { path: '/dicts/services', title: '服务目录', icon: 'Tickets' },
    { path: '/dicts/crops', title: '作物类型', icon: 'Cpu' },
    { path: '/prep-templates', title: '作业准备配置', icon: 'SetUp' },
    { path: '/banners', title: '轮播管理', icon: 'PictureFilled' },
  ] },
  { title: '系统', items: [
    { path: '/system/wx-logs', title: '登录流水', icon: 'Tickets' },
    { path: '/system/wx-stats', title: '登录统计', icon: 'DataLine' },
    { path: '/system/profile', title: '个人中心', icon: 'User' },
    { path: '/system/password', title: '修改密码', icon: 'Lock' },
  ] },
];

const currentTitle = computed(() => menuGroups.flatMap(group => group.items).find(item => item.path === route.path)?.title || route.meta.title || '');

function reload() { window.location.reload(); }
function onUserCmd(cmd: string) {
  if (cmd === 'logout') {
    ElMessageBox.confirm('确认退出登录？', '提示', { type: 'warning' })
      .then(() => { auth.logout(); router.replace('/login'); })
      .catch(() => {});
  } else if (cmd === 'profile') router.push('/system/profile');
  else if (cmd === 'password') router.push('/system/password');
}
</script>
<style lang="scss" scoped>
.layout { display:flex; height:100vh; overflow:hidden; background: var(--bg-page); }
.sidebar {
  width: var(--sidebar-w); flex-shrink: 0; display:flex; flex-direction:column;
  background: #fff; color: var(--text-dark); position: relative;
  border-right: 1px solid var(--border-color);
}
.sidebar-brand { padding: 28px 22px; display:flex; align-items:center; gap:12px;
  border-bottom: 1px solid var(--border-color);
  .logo { width:40px; height:40px; border-radius: 12px;
    background: #117346;
    display:flex; align-items:center; justify-content:center;
    font-size: 15px; color:#fff; font-weight: 800; letter-spacing: 1px; }
  .text { .t1 { font-size:16px; font-weight:700; color: var(--text-dark); }
    .t2 { margin-top: 5px; font-size:9px; letter-spacing:2px; color: var(--text-mute); } }
}
.side-menu { flex:1; overflow-y:auto; border:0 !important; background: transparent !important; padding: 6px 12px 20px;
  :deep(.el-menu-item-group__title) { padding:18px 14px 8px; color:#94a89a; font-size:10px; letter-spacing:2px; }
  :deep(.el-menu-item) {
    height: 40px; line-height:40px; margin: 3px 0; border-radius: 8px; color: var(--text-sub) !important; font-size:13px;
    &:hover { background: var(--bg-soft) !important; color: var(--text-dark) !important; }
  }
  :deep(.el-menu-item.is-active) {
    background: #e7f3eb !important;
    color: var(--brand-primary) !important;
    font-weight: 600;
  }
  :deep(.el-sub-menu__title) { height: 42px; color: var(--text-sub) !important; border-radius: 8px;
    &:hover { background: var(--bg-soft) !important; color: var(--text-dark) !important; }
  }
  :deep(.el-sub-menu .el-menu) { background: transparent !important; }
  :deep(.el-menu .el-menu-item) { background: transparent !important; color: var(--text-sub) !important; margin: 2px 0; }
  :deep(.el-icon) { color: currentColor; }
}
.sidebar-foot { padding: 14px 18px 20px; font-size:12px; color: var(--text-mute); line-height: 1.7;
  border-top: 1px solid var(--border-color); }
.sidebar-foot .d2 { font-size:10px; margin-top:5px; color:#a0afa6; }
.brand-dot { display:inline-block; width:6px; height:6px; background:#1ca965; border-radius:50%; margin-right:5px; }

.main { flex:1; display:flex; flex-direction:column; min-width:0; }
.topbar {
  height: 64px; flex-shrink:0; display:flex; align-items:center; justify-content: space-between;
  padding: 0 32px; background: rgba(255,255,255,.95); border-bottom: 1px solid var(--border-color);
}
.topbar-left {
  min-width: 0;
  .topbar-title { font-size: 13px; font-weight:500; color: var(--text-dark); }
  .topbar-title > span { color:#93a497; font-weight:400; }
  .breadcrumb-slash { margin:0 14px; color:#c3cdc5; }
  .topbar-sub { margin-top: 4px; font-size: 12px; color: var(--text-mute); }
}
.tools { display:flex; align-items:center; gap: 12px; }
.console-label { color:#8a9f90; font-size:11px; padding:0 12px; border-right:1px solid #e3ebe5; }
.tool-btn {
  height: 36px;
  padding: 0 14px;
  border-radius: 8px;
  border-color: var(--border-color);
}
.top-divider {
  width: 1px;
  height: 24px;
  background: var(--border-color);
}
.user-box {
  display:flex; align-items:center; gap: 10px; padding: 6px 6px 6px 10px;
  border-radius: 10px; background: #fff;
  .u { .name { font-size: 13px; font-weight: 600; color: var(--text-dark); }
      .role { font-size: 11px; color: var(--text-mute); margin-top: 2px; } }
}
.more-action {
  display:flex; align-items:center; justify-content:center;
  width: 28px; height: 28px; border-radius: 8px; cursor:pointer; color: var(--text-sub);
  &:hover { background: var(--bg-soft); }
}
.content { flex:1; overflow:auto; background: var(--bg-page); }

.p-enter-active, .p-leave-active { transition: opacity .2s ease, transform .2s ease; }
.p-enter-from { opacity: 0; transform: translateY(6px); }
.p-leave-to   { opacity: 0; transform: translateY(-4px); }
@media (max-width: 1000px) { .sidebar { width:190px; }.topbar { padding:0 20px; }.console-label { display:none; } }
@media (max-width: 720px) { .sidebar { width:64px; }.sidebar-brand { padding:20px 10px; }.sidebar-brand .text,.sidebar-foot,.side-menu :deep(.el-menu-item-group__title),.side-menu :deep(.el-menu-item span) { display:none; }.side-menu { padding:10px 4px; }.side-menu :deep(.el-menu-item) { padding:0 14px !important; }.topbar { padding:0 12px; }.topbar-title > span,.user-box .u,.tool-btn span { display:none; } }
</style>
