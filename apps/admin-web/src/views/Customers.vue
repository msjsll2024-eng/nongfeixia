<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div>
        <div class="page-title">需求方用户</div>
        <div class="page-sub">管理平台需求方账号、查看用户画像与操作数据</div>
      </div>
      <el-button type="primary" :icon="Plus" @click="openForm()">新增用户</el-button>
    </div>
    <div class="card mb-20">
      <el-form :inline="true" :model="query">
        <el-form-item label="关键字">
          <el-input v-model="query.keyword" placeholder="昵称/手机号/位置" clearable style="width:240px" @keyup.enter="load(1)" />
        </el-form-item>
        <el-form-item label="认证">
          <el-select v-model="query.certified" clearable placeholder="全部" style="width:130px" @change="load(1)">
            <el-option label="已认证" :value="1" /><el-option label="未认证" :value="0" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.status" clearable placeholder="全部" style="width:130px" @change="load(1)">
            <el-option label="启用" :value="1" /><el-option label="停用" :value="0" />
          </el-select>
        </el-form-item>
        <el-form-item><el-button type="primary" @click="load(1)">查询</el-button><el-button @click="reset">重置</el-button></el-form-item>
      </el-form>
    </div>
    <div class="card">
      <el-table :data="list" style="width:100%" :loading="loading">
        <el-table-column label="头像" width="70"><template #default="{row}"><el-avatar :size="40" :src="fullUrl(row.avatar)">{{ row.nickname?.[0] }}</el-avatar></template></el-table-column>
        <el-table-column prop="nickname" label="昵称" width="160" />
        <el-table-column prop="phone" label="手机号" width="150" />
        <el-table-column label="认证" width="90"><template #default="{row}"><el-tag v-if="row.certified" type="success" size="small">已认证</el-tag><el-tag v-else size="small" type="info">未认证</el-tag></template></el-table-column>
        <el-table-column prop="location" label="地区" min-width="160" show-overflow-tooltip />
        <el-table-column label="登录次数" prop="login_count" width="100" align="right" />
        <el-table-column label="订单数" width="90" align="right"><template #default="{row}">{{ row.order_count || 0 }}</template></el-table-column>
        <el-table-column label="OpenID" width="180"><template #default="{row}"><span class="mono">{{ row.wechat_openid || '-' }}</span></template></el-table-column>
        <el-table-column label="状态" width="80"><template #default="{row}"><el-tag :type="row.status===1?'success':'info'" size="small">{{ row.status===1?'启用':'停用' }}</el-tag></template></el-table-column>
        <el-table-column label="注册时间" width="160"><template #default="{row}">{{ fmt(row.created_at) }}</template></el-table-column>
        <el-table-column label="操作" width="180" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" size="small" @click="openForm(row)">编辑</el-button>
            <el-popconfirm title="确认停用？" @confirm="remove(row)"><template #reference><el-button link type="danger" size="small">停用</el-button></template></el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
      <div class="pager">
        <el-pagination layout="total, sizes, prev, pager, next, jumper" background :current-page="query.page" :page-size="query.pageSize" :total="total" @current-change="load" @size-change="(s)=>{query.pageSize=s; load(1);}" />
      </div>
    </div>

    <el-drawer v-model="formOpen" direction="rtl" size="600px" :title="(editId?'编辑':'新增')+'需求方用户'">
      <el-form :model="form" :rules="rules" ref="formRef" label-position="top" class="drawer-form">
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">基础信息</div><div class="drawer-section-sub">头像、昵称与联系方式</div></div>
          <div class="drawer-grid drawer-grid-2">
            <el-form-item label="头像">
              <el-upload :http-request="uploadAvatar" :show-file-list="false" accept="image/*">
                <el-avatar :size="80" :src="fullUrl(form.avatar)"><Plus style="font-size:20px" /></el-avatar>
              </el-upload>
            </el-form-item>
            <el-form-item label="昵称" prop="nickname"><el-input v-model="form.nickname" placeholder="请输入昵称" /></el-form-item>
            <el-form-item label="手机号"><el-input v-model="form.phone" placeholder="请输入手机号" /></el-form-item>
            <el-form-item label="地区"><el-input v-model="form.location" placeholder="所在地区" /></el-form-item>
          </div>
        </div>
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">账号状态</div><div class="drawer-section-sub">认证与启用状态</div></div>
          <div class="drawer-grid drawer-grid-2">
            <el-form-item label="认证"><el-switch v-model="form.certified" active-text="已认证" inactive-text="未认证" /></el-form-item>
            <el-form-item label="状态"><el-switch v-model="form.status" :active-value="1" :inactive-value="0" active-text="启用" inactive-text="停用" /></el-form-item>
          </div>
        </div>
        <div class="drawer-footer">
          <el-button @click="formOpen=false">取消</el-button>
          <el-button type="primary" @click="submit">保存</el-button>
        </div>
      </el-form>
    </el-drawer>
  </div>
</template>
<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { ElMessage, FormInstance } from 'element-plus';
import { Plus } from '@element-plus/icons-vue';
import { CustomersApi, UploadApi } from '@/api';
import { formatDate as fmt, fullUrl } from '@/utils/common';
const query = reactive({ page:1, pageSize:10, keyword:'', certified:'', status:'' });
const list = ref<any[]>([]); const total = ref(0); const loading = ref(false);
async function load(page=query.page){ query.page=page; loading.value=true;
  try{ const r = await CustomersApi.list({...query}); list.value=r.list||[]; total.value=r.total||0; } finally{ loading.value=false; }
}
function reset(){ query.keyword=''; query.certified=''; query.status=''; load(1); }
const formOpen = ref(false); const editId = ref<any>(null); const formRef=ref<FormInstance>();
const form = reactive<any>({ avatar:'', nickname:'', phone:'', location:'', certified:false, status:1 });
const rules = { nickname:[{required:true, message:'请填写昵称'}]};
function openForm(row?:any){
  editId.value = row?.id || null;
  Object.assign(form, { avatar:row?.avatar||'', nickname:row?.nickname||'', phone:row?.phone||'', location:row?.location||'', certified:!!row?.certified, status:row?.status ?? 1 });
  formOpen.value = true;
}
async function uploadAvatar({file}:any){ const d = await UploadApi.upload(file,'avatars'); form.avatar = d.url; ElMessage.success('上传成功'); }
async function submit(){ await formRef.value?.validate();
  if(editId.value) await CustomersApi.update(editId.value, form); else await CustomersApi.create(form);
  ElMessage.success('保存成功'); formOpen.value=false; load();
}
async function remove(row:any){ await CustomersApi.remove(row.id); ElMessage.success('已停用'); load(); }
onMounted(load);
</script>
<style lang="scss" scoped>
.pager{padding-top:16px; display:flex; justify-content:flex-end;}
.mono{font-family:Menlo,monospace; font-size:12px; color:var(--text-sub);}
</style>
