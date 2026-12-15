<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">轮播管理</div><div class="page-sub">管理小程序首页顶部轮播图，支持排序与上下架</div></div>
      <el-button type="primary" :icon="Plus" @click="openForm()">新增轮播</el-button>
    </div>
    <div class="card mb-20">
      <el-form :inline="true" :model="query">
        <el-form-item label="状态"><el-select v-model="query.status" clearable placeholder="全部" style="width:140px" @change="load(1)"><el-option label="启用" :value="1"/><el-option label="停用" :value="0"/></el-select></el-form-item>
        <el-form-item><el-button type="primary" @click="load(1)">查询</el-button><el-button @click="reset">重置</el-button></el-form-item>
      </el-form>
    </div>
    <div class="card">
      <el-table :data="list" style="width:100%" :loading="loading">
        <el-table-column label="预览" width="180">
          <template #default="{row}"><el-image :src="fullUrl(row.image_url)" :preview-teleported="true" fit="cover" style="width:160px; height:72px; border-radius:10px;" /></template>
        </el-table-column>
        <el-table-column prop="title" label="标题" min-width="180" />
        <el-table-column prop="subtitle" label="副标题" min-width="220" />
        <el-table-column prop="sort" label="排序" width="90" align="right" />
        <el-table-column label="跳转" width="160"><template #default="{row}"><el-tag size="small" effect="plain">{{ row.target_type==='page'?'小程序页面': row.target_type==='demand'?'任务详情':'无跳转' }}</el-tag></template></el-table-column>
        <el-table-column prop="target_id" label="目标ID" width="140" />
        <el-table-column label="色调" width="120"><template #default="{row}"><span class="tone-dot" :style="{background: row.tone || '#059669'}"></span> {{ row.tone }}</template></el-table-column>
        <el-table-column label="状态" width="90"><template #default="{row}"><el-tag :type="row.status===1?'success':'info'" size="small">{{ row.status===1?'启用':'停用' }}</el-tag></template></el-table-column>
        <el-table-column label="创建时间" width="160"><template #default="{row}">{{ fmt(row.created_at) }}</template></el-table-column>
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" size="small" @click="openForm(row)">编辑</el-button>
            <el-button link type="primary" size="small" @click="toggle(row)">{{ row.status===1 ? '下架' : '上架' }}</el-button>
            <el-popconfirm title="确认删除？" @confirm="remove(row)"><template #reference><el-button link type="danger" size="small">删除</el-button></template></el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
      <div class="pager"><el-pagination layout="total, sizes, prev, pager, next, jumper" background :current-page="query.page" :page-size="query.pageSize" :total="total" @current-change="load" @size-change="(s)=>{query.pageSize=s; load(1);}" /></div>
    </div>
    <el-drawer v-model="formOpen" direction="rtl" size="720px" :title="(editId?'编辑':'新增')+'轮播'">
      <el-form :model="form" :rules="rules" ref="formRef" label-position="top" class="drawer-form">
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">轮播图片</div><div class="drawer-section-sub">建议尺寸 1125 × 500</div></div>
          <el-upload :http-request="uploadImg" :show-file-list="false" accept="image/*">
            <div v-if="form.image_url" class="upload-thumb"><el-image :src="fullUrl(form.image_url)" fit="cover" style="width:100%;height:100%;" /></div>
            <div v-else class="upload-box"><Plus style="font-size:24px" /><div>点击上传轮播图</div></div>
          </el-upload>
        </div>
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">文案信息</div><div class="drawer-section-sub">标题、副标题与跳转配置</div></div>
          <div class="drawer-grid drawer-grid-2">
            <el-form-item label="标题" prop="title"><el-input v-model="form.title" placeholder="主标题" /></el-form-item>
            <el-form-item label="色调"><el-color-picker v-model="form.tone" /></el-form-item>
            <el-form-item label="副标题" class="drawer-span-2"><el-input v-model="form.subtitle" placeholder="副标题" /></el-form-item>
            <el-form-item label="跳转类型">
              <el-select v-model="form.target_type" style="width:100%">
                <el-option label="无跳转" value="demand" />
                <el-option label="任务详情" value="demand" />
                <el-option label="小程序页面" value="page" />
              </el-select>
            </el-form-item>
            <el-form-item label="目标ID"><el-input v-model="form.target_id" placeholder="当跳转=任务详情时输入订单号" /></el-form-item>
          </div>
        </div>
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">展示设置</div><div class="drawer-section-sub">排序与上下架</div></div>
          <div class="drawer-grid drawer-grid-2">
            <el-form-item label="排序"><el-input-number v-model="form.sort" :min="0" style="width:100%" /></el-form-item>
            <el-form-item label="状态"><el-switch v-model="form.status" :active-value="1" :inactive-value="0" active-text="启用" inactive-text="停用" style="margin-top:8px;" /></el-form-item>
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
import { BannersApi, UploadApi } from '@/api';
import { formatDate as fmt, fullUrl } from '@/utils/common';
const query = reactive({ page:1, pageSize:20, status:'' });
const list = ref<any[]>([]); const total=ref(0); const loading=ref(false);
async function load(page=query.page){ query.page=page; loading.value=true;
  try{ const r = await BannersApi.list({ ...query }); list.value = r?.list || (Array.isArray(r)?r:[]); total.value = r?.total ?? list.value.length; } finally{ loading.value=false; }
}
function reset(){ query.status=''; load(1); }
const formOpen = ref(false); const editId = ref<any>(null); const formRef = ref<FormInstance>();
const form = reactive<any>({ image_url:'', title:'', subtitle:'', target_type:'demand', target_id:'', tone:'#059669', sort:0, status:1 });
const rules = { title:[{required:true,message:'请输入标题'}], image_url:[{required:true,message:'请上传图片'}] };
function openForm(row?:any){
  editId.value = row?.id || null;
  Object.assign(form, { image_url:row?.image_url||'', title:row?.title||'', subtitle:row?.subtitle||'', target_type:row?.target_type||'demand', target_id:row?.target_id||'', tone:row?.tone||'#059669', sort:row?.sort ?? 0, status:row?.status ?? 1 });
  formOpen.value = true;
}
async function uploadImg({file}:any){ const d = await UploadApi.upload(file,'banners'); form.image_url = d.url; ElMessage.success('上传成功'); }
async function submit(){ if(!form.image_url) return ElMessage.warning('请先上传图片'); await formRef.value?.validate();
  if(editId.value) await BannersApi.update(editId.value, form); else await BannersApi.create(form);
  ElMessage.success('保存成功'); formOpen.value=false; load();
}
async function toggle(row:any){ await BannersApi.update(row.id,{ status: row.status===1?0:1 }); ElMessage.success('已更新'); load(); }
async function remove(row:any){ await BannersApi.remove(row.id); ElMessage.success('已删除'); load(); }
onMounted(load);
</script>
<style lang="scss" scoped>
.pager{padding-top:16px; display:flex; justify-content:flex-end;}
.tone-dot{ display:inline-block; width:14px; height:14px; border-radius:4px; margin-right:6px; vertical-align:middle; border:1px solid rgba(0,0,0,.1); }
</style>
