<template>
  <div class="login-page">
    <div class="admin-login-bg"></div>
    <div class="login-wrap">
      <div class="brand">
        <div class="logo">JF</div>
        <div>
          <div class="title">叫个飞手</div>
          <div class="sub">农业无人机服务平台 · 管理后台</div>
        </div>
      </div>
      <div class="login-story">
        <span class="story-kicker">AGRICULTURAL SERVICE PLATFORM</span>
        <h1>连接每一次作业<br />让农业服务更高效</h1>
        <p>从订单调度到团队协作，<br />在一个工作台中，掌握平台运营全貌。</p>
        <div class="story-features"><span>订单调度</span><span>飞手管理</span><span>组织协作</span></div>
        <div class="story-footer">叫个飞手 · 平台运营管理台</div>
      </div>
      <div class="login-card">
        <div class="card-head">
          <div class="t1">欢迎回来</div>
          <div class="t2">请使用管理员账号登录</div>
        </div>
        <el-form :model="form" :rules="rules" ref="formRef" size="large" label-position="top" @submit.prevent="handleSubmit">
          <el-form-item label="账号" prop="username">
            <el-input v-model="form.username" placeholder="请输入管理员账号" :prefix-icon="User"></el-input>
          </el-form-item>
          <el-form-item label="密码" prop="password">
            <el-input v-model="form.password" placeholder="请输入密码" type="password" show-password :prefix-icon="Lock" />
          </el-form-item>
          <el-button type="primary" class="submit-btn" :loading="loading" native-type="submit">立即登录</el-button>
          <div class="tip-row">
            <span class="tip">仅限已授权的平台管理人员使用</span>
          </div>
        </el-form>
      </div>
    </div>
  </div>
</template>
<script setup lang="ts">
import { reactive, ref } from 'vue';
import { useRouter, useRoute } from 'vue-router';
import { ElMessage, FormInstance } from 'element-plus';
import { User, Lock } from '@element-plus/icons-vue';
import { useAuthStore } from '@/stores/auth';

const router = useRouter();
const route = useRoute();
const auth = useAuthStore();
const formRef = ref<FormInstance>();
const loading = ref(false);
const form = reactive({ username: '', password: '' });
const rules = {
  username: [{ required: true, message: '请输入账号', trigger: 'blur' }],
  password: [{ required: true, message: '请输入密码', trigger: 'blur' }],
};
async function handleSubmit() {
  await formRef.value?.validate();
  try {
    loading.value = true;
    await auth.login(form.username, form.password);
    ElMessage.success('登录成功');
    const redirect = (route.query.redirect as string) || '/dashboard';
    router.replace(redirect);
  } finally {
    loading.value = false;
  }
}
</script>
<style lang="scss" scoped>
.login-page { position: relative; width: 100%; min-height: 100%; overflow:auto; }
.login-wrap {
  position: relative; z-index: 1;
  min-height: 100vh; display: flex; align-items: center; justify-content: center; gap:100px;
  padding: 110px 40px 60px;
}
.brand { display:flex; align-items:center; gap:14px; margin-bottom: 24px; color: var(--text-dark);
  position: absolute; top: 28px; left: 36px;
  .logo { width:52px; height:52px; border-radius: 14px;
    background: #117649;
    display:flex; align-items:center; justify-content:center;
    font-size: 21px; font-weight:700; color: #fff; }
  .title { font-size: 22px; font-weight: 800; letter-spacing: 1px; }
  .sub   { font-size: 12px; color: var(--text-mute); margin-top: 2px; }
}
.login-card {
  width: 420px; flex-shrink:0; background: #fff;
  border-radius: 20px; padding: 42px 38px 32px;
  border: 1px solid var(--border-color);
  box-shadow: 0 10px 30px rgba(31, 35, 41, .08);
  .card-head { margin-bottom: 22px;
    .t1 { font-size: 22px; font-weight: 700; color: var(--text-dark); }
    .t2 { font-size: 13px; color: var(--text-sub); margin-top: 4px; }
  }
  :deep(.el-form-item__label) { font-weight: 600; color: var(--text-sub); }
  .submit-btn {
    width: 100%; height: 44px; font-size: 15px; font-weight: 600; margin-top: 8px;
    background: var(--brand-primary); border: none; border-radius: 8px;
  }
  .tip-row { margin-top: 14px; text-align: center;
    .tip { color: var(--text-mute); font-size: 12px; background: var(--bg-soft); padding: 6px 12px; border-radius: 999px; }
  }
}
.login-story { max-width:490px; }.story-kicker { font-size:10px; letter-spacing:3px; color:#559371; }
.login-story h1 { font-size:42px; line-height:1.5; letter-spacing:-1px; font-weight:600; color:#19472d; margin:20px 0; }
.login-story p { font-size:15px; color:#81988a; line-height:2; }.story-features { display:flex; gap:10px; margin-top:30px; }.story-features span { border:1px solid #dce8df; background:#edf5f0; color:#5f8b71; border-radius:6px; padding:8px 16px; font-size:12px; }.story-footer { color:#a1b0a6; font-size:11px; margin-top:60px; }
@media(max-width:1000px) { .login-wrap { gap:40px; }.login-story h1 { font-size:30px; } }
@media(max-width:760px) { .login-story { display:none; }.login-card { width:100%; max-width:420px; }.brand { left:24px; }.login-wrap { padding:120px 20px 40px; } }
</style>
