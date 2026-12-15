<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">服务类型</div><div class="page-sub">字典：平台提供的服务分类，如水稻植保、果树飞防、农业吊运等</div></div>
      <el-button type="primary" :icon="Plus" @click="openForm()">新增服务</el-button>
    </div>
    <div class="card">
      <el-table :data="list" style="width:100%" :loading="loading">
        <el-table-column label="图标" width="80"><template #default="{row}"><span class="ic-emoji">{{ row.icon || '🚁' }}</span></template></el-table-column>
        <el-table-column prop="name" label="服务名称" width="180" />
        <el-table-column prop="code" label="编码" width="120" />
        <el-table-column prop="category" label="大类" width="120" />
        <el-table-column prop="unit" label="单位" width="80" />
        <el-table-column prop="description" label="描述" min-width="180" show-overflow-tooltip />
        <el-table-column prop="sort" label="排序" width="80" align="right" />
        <el-table-column label="状态" width="80"><template #default="{row}"><el-tag :type="row.status===1?'success':'info'" size="small">{{ row.status===1?'启用':'停用' }}</el-tag></template></el-table-column>
        <el-table-column label="操作" width="200" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" size="small" @click="openForm(row)">编辑</el-button>
            <el-button link type="primary" size="small" @click="toggle(row)">{{ row.status===1?'停用':'启用' }}</el-button>
            <el-popconfirm title="确认删除？" @confirm="remove(row)"><template #reference><el-button link type="danger" size="small">删除</el-button></template></el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
    </div>
    <el-drawer v-model="formOpen" direction="rtl" size="640px" :title="(editId?'编辑':'新增')+'服务类型'">
      <el-form :model="form" :rules="rules" ref="formRef" label-position="top" class="drawer-form">
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">基础信息</div><div class="drawer-section-sub">服务名称、分类与计费单位</div></div>
          <div class="drawer-grid drawer-grid-2">
            <el-form-item label="名称" prop="name"><el-input v-model="form.name" placeholder="例如：农业飞防" /></el-form-item>
            <el-form-item label="大类"><el-input v-model="form.category" placeholder="例如：植保" /></el-form-item>
            <el-form-item label="图标"><el-input v-model="form.icon" placeholder="支持emoji如 🚁 🌾 🍊" /></el-form-item>
            <el-form-item label="单位"><el-input v-model="form.unit" placeholder="亩 / 次 / 吨" /></el-form-item>
            <el-form-item label="排序"><el-input-number v-model="form.sort" :min="0" style="width:100%" /></el-form-item>
            <el-form-item label="状态"><el-switch v-model="form.status" :active-value="1" :inactive-value="0" active-text="启用" inactive-text="停用" style="margin-top:8px;" /></el-form-item>
          </div>
        </div>
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">描述</div><div class="drawer-section-sub">服务说明</div></div>
          <el-form-item label="描述"><el-input v-model="form.description" type="textarea" :rows="3" placeholder="服务描述" /></el-form-item>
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
import { DictsApi } from '@/api';
const query = reactive({ page:1, pageSize:999 });
const list = ref<any[]>([]); const loading = ref(false);
async function load(){ loading.value=true; try { const r = await DictsApi.services({...query}); list.value = Array.isArray(r)?r:r?.list||[]; } finally{ loading.value=false; } }
const formOpen = ref(false); const editId = ref<any>(null); const formRef = ref<FormInstance>();
const form = reactive<any>({ name:'', category:'', icon:'', unit:'亩', description:'', sort:0, status:1 });
const rules = { name:[{required:true}] };
function openForm(row?:any){
  editId.value = row?.id || null;
  Object.assign(form, { name:row?.name||'', category:row?.category||'', icon:row?.icon||'', unit:row?.unit||'亩', description:row?.description||'', sort:row?.sort ?? 0, status:row?.status ?? 1 });
  formOpen.value = true;
}
async function submit(){
  await formRef.value?.validate();
  if (editId.value) await DictsApi.serviceUpsert(form, editId.value);
  else await DictsApi.serviceUpsert(form);
  ElMessage.success('保存成功'); formOpen.value=false; load();
}
async function toggle(row:any){ await DictsApi.serviceUpsert({ status: row.status===1?0:1 }, row.id); ElMessage.success('已更新'); load(); }
async function remove(row:any){ await DictsApi.serviceRemove(row.id); ElMessage.success('已删除'); load(); }
onMounted(load);
</script>
<style lang="scss" scoped>
.ic-emoji{ font-size:22px; }
.price{ color:#ef4444; font-weight:600; }
</style>
