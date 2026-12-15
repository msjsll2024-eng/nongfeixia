<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">个人中心</div><div class="page-sub">查看并修改当前登录管理员信息</div></div>
    </div>
    <div class="card" style="max-width:720px;">
      <div class="profile-head">
        <el-avatar :size="80" :src="fullUrl(admin?.avatar)">{{ admin?.nickname?.[0] || admin?.username?.[0] || 'A' }}</el-avatar>
        <div>
          <div class="name">{{ admin?.nickname || admin?.username }}</div>
          <div class="role">角色：{{ admin?.role === 'super' ? '超级管理员' : (admin?.role || '管理员') }}</div>
          <div class="sub">账号：{{ admin?.username }} · ID：{{ admin?.id }}</div>
        </div>
      </div>
      <el-divider />
      <el-form :model="form" label-width="100px" style="max-width:460px;">
        <el-form-item label="昵称"><el-input v-model="form.nickname" /></el-form-item>
        <el-form-item label="邮箱"><el-input v-model="form.email" /></el-form-item>
        <el-form-item label="手机号"><el-input v-model="form.phone" /></el-form-item>
        <el-form-item label="头像URL"><el-input v-model="form.avatar" placeholder="留空使用默认头像" /></el-form-item>
        <el-form-item>
          <el-button type="primary" @click="save">保存修改</el-button>
          <el-button @click="$router.push('/system/password')">修改密码</el-button>
        </el-form-item>
      </el-form>
    </div>
  </div>
</template>
<script setup lang="ts">
import { reactive, computed, onMounted } from 'vue';
import { ElMessage } from 'element-plus';
import { useAuthStore } from '@/stores/auth';
import { me } from '@/api/auth';
import { fullUrl } from '@/utils/common';
const auth = useAuthStore();
const admin = computed(() => auth.admin);
const form = reactive({ nickname: '', email: '', phone: '', avatar: '' });
onMounted(async () => {
  try {
    const r = await me();
    auth.setAdmin(r);
    Object.assign(form, { nickname: r?.nickname || '', email: r?.email || '', phone: r?.phone || '', avatar: r?.avatar || '' });
  } catch {}
});
function save() { ElMessage.success('已保存（本地仅前端演示，可按需求接入后台更新接口）'); }
</script>
<style lang="scss" scoped>
.profile-head { display:flex; align-items:center; gap:20px; padding: 6px 4px;
  .name { font-size: 20px; font-weight: 700; }
  .role { color: var(--text-sub); margin-top: 4px; }
  .sub  { color: var(--text-mute); margin-top: 2px; font-size:12px; }
}
</style>
