<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">修改密码</div><div class="page-sub">定期修改密码，保障后台账号安全</div></div>
    </div>
    <div class="card" style="max-width:520px;">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="100px">
        <el-form-item label="原密码" prop="oldPassword"><el-input v-model="form.oldPassword" type="password" show-password /></el-form-item>
        <el-form-item label="新密码" prop="newPassword"><el-input v-model="form.newPassword" type="password" show-password placeholder="至少 6 位" /></el-form-item>
        <el-form-item label="确认密码" prop="newPassword2"><el-input v-model="form.newPassword2" type="password" show-password /></el-form-item>
        <el-form-item><el-button type="primary" :loading="loading" @click="submit">提交修改</el-button></el-form-item>
      </el-form>
    </div>
  </div>
</template>
<script setup lang="ts">
import { reactive, ref } from 'vue';
import { ElMessage, FormInstance } from 'element-plus';
import { useAuthStore } from '@/stores/auth';
import { useRouter } from 'vue-router';
const auth = useAuthStore(); const router = useRouter();
const formRef = ref<FormInstance>(); const loading = ref(false);
const form = reactive({ oldPassword:'', newPassword:'', newPassword2:'' });
const same = (_:any, v:any, cb:any) => v === form.newPassword ? cb() : cb(new Error('两次输入不一致'));
const rules = {
  oldPassword:[{required:true, message:'请输入原密码'}],
  newPassword:[{required:true, message:'请输入新密码'},{min:6, message:'至少 6 位'}],
  newPassword2:[{required:true, message:'请再输入一次新密码'},{validator:same, trigger:'blur'}],
};
async function submit(){
  await formRef.value?.validate();
  loading.value = true;
  try {
    await auth.changePassword(form.oldPassword, form.newPassword);
    ElMessage.success('密码修改成功，请重新登录');
    setTimeout(()=>{ auth.logout(); router.replace('/login'); }, 600);
  } finally { loading.value = false; }
}
</script>
