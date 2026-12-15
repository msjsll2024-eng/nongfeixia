<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">作业报告</div><div class="page-sub">查看平台所有生成的作业报告，支持预览、编辑与删除</div></div>
      <el-button type="primary" :icon="Plus" @click="openForm()">新建报告</el-button>
    </div>
    <div class="card mb-20">
      <el-form :inline="true" :model="query">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="报告号/订单号/飞手" clearable style="width:260px" @keyup.enter="load(1)" /></el-form-item>
        <el-form-item label="类型"><el-select v-model="query.report_type" clearable style="width:160px" @change="load(1)"><el-option v-for="t in typeOptions" :key="t.value" :label="t.label" :value="t.value" /></el-select></el-form-item>
        <el-form-item><el-button type="primary" @click="load(1)">查询</el-button><el-button @click="reset">重置</el-button></el-form-item>
      </el-form>
    </div>
    <div class="card">
      <el-table :data="list" style="width:100%" :loading="loading">
        <el-table-column prop="report_no" label="报告号" width="180"><template #default="{row}"><span class="mono">{{ row.report_no }}</span></template></el-table-column>
        <el-table-column label="关联订单" width="140"><template #default="{row}"><el-button link type="primary">{{ row.order_id }}</el-button></template></el-table-column>
        <el-table-column prop="pilot_name" label="飞手" width="130" />
        <el-table-column prop="service_type" label="服务类型" width="120" />
        <el-table-column prop="crop_name" label="作物" width="90" />
        <el-table-column label="类型" width="100"><template #default="{row}"><el-tag :type="typeMap(row.report_type).type" size="small">{{ typeMap(row.report_type).label }}</el-tag></template></el-table-column>
        <el-table-column prop="area" label="作业面积(亩)" align="right" width="120" />
        <el-table-column prop="medicine_used" label="用药(L)" align="right" width="100" />
        <el-table-column label="时间点" width="90"><template #default="{row}">{{ row.timeline?.length || 0 }}</template></el-table-column>
        <el-table-column label="附件" width="90"><template #default="{row}">{{ row.attachments?.length || 0 }}</template></el-table-column>
        <el-table-column label="生成时间" width="160"><template #default="{row}">{{ fmt(row.created_at) }}</template></el-table-column>
        <el-table-column label="操作" width="220" fixed="right">
          <template #default="{row}">
            <el-button link type="primary" size="small" @click="openView(row)">预览</el-button>
            <el-button link type="primary" size="small" @click="openForm(row)">编辑</el-button>
            <el-popconfirm title="确认删除？" @confirm="remove(row)"><template #reference><el-button link type="danger" size="small">删除</el-button></template></el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
      <div class="pager"><el-pagination layout="total, sizes, prev, pager, next, jumper" background :current-page="query.page" :page-size="query.pageSize" :total="total" @current-change="load" @size-change="(s)=>{query.pageSize=s; load(1);}" /></div>
    </div>

    <el-dialog v-model="formOpen" width="720px" :title="(editId?'编辑':'新建')+'作业报告'">
      <el-form :model="form" :rules="rules" ref="formRef" label-width="110px">
        <el-form-item label="报告号" v-if="editId"><span class="mono">{{ form.report_no }}</span></el-form-item>
        <el-form-item label="关联订单" prop="order_id"><el-input v-model="form.order_id" placeholder="如 order-4" /></el-form-item>
        <el-form-item label="报告类型" prop="report_type">
          <el-select v-model="form.report_type" style="width:100%"><el-option v-for="t in typeOptions" :key="t.value" :label="t.label" :value="t.value" /></el-select>
        </el-form-item>
        <el-form-item label="飞手" prop="pilot_name"><el-input v-model="form.pilot_name" /></el-form-item>
        <el-form-item label="服务"><el-input v-model="form.service_type" /></el-form-item>
        <el-form-item label="作物"><el-input v-model="form.crop_name" /></el-form-item>
        <el-form-item label="面积(亩)"><el-input-number v-model="form.area" :min="0" style="width:180px" /></el-form-item>
        <el-form-item label="用药(L)"><el-input-number v-model="form.medicine_used" :min="0" style="width:180px" /></el-form-item>
        <el-form-item label="地点"><el-input v-model="form.location" /></el-form-item>
        <el-form-item label="结论" span="2"><el-input v-model="form.summary" type="textarea" :rows="2" /></el-form-item>
        <el-form-item label="时间点JSON"><el-input v-model="form.timelineStr" type="textarea" :rows="3" placeholder="数组JSON格式" /></el-form-item>
        <el-form-item label="飞行轨迹JSON"><el-input v-model="form.gridStr" type="textarea" :rows="2" placeholder="数组JSON格式" /></el-form-item>
        <el-form-item label="附件">
          <el-upload multiple :http-request="uploadRep" accept="image/*" :show-file-list="false">
            <el-button size="small" type="primary">添加图片</el-button>
          </el-upload>
          <div class="flex atts" style="gap:10px; margin-top:8px; flex-wrap:wrap;">
            <div v-for="(a,i) in parseArr(form.attachments)" :key="i" class="att-box">
              <el-image :src="fullUrl(a)" :preview-src-list="parseArr(form.attachments).map(fullUrl)" :preview-teleported="true" fit="cover" style="width:120px; height:90px; border-radius:8px;" />
              <el-button class="rm" size="small" link type="danger" @click="rmAtt(i)">移除</el-button>
            </div>
          </div>
        </el-form-item>
      </el-form>
      <template #footer><el-button @click="formOpen=false">取消</el-button><el-button type="primary" @click="submit">保存</el-button></template>
    </el-dialog>

    <el-dialog v-model="viewOpen" width="780px" :title="`报告预览 · ${viewData?.report_no||''}`">
      <div v-if="viewData" class="report">
        <div class="rp-head">
          <div><span class="tag tag-success">{{ typeMap(viewData.report_type).label }}</span></div>
          <h2>{{ viewData.report_no }}</h2>
          <div class="rp-sub">生成时间：{{ fmt(viewData.created_at) }} · 飞手：{{ viewData.pilot_name }}</div>
        </div>
        <el-descriptions :column="2" border size="default" class="mb-12">
          <el-descriptions-item label="服务类型">{{ viewData.service_type }}</el-descriptions-item>
          <el-descriptions-item label="作物">{{ viewData.crop_name || '-' }}</el-descriptions-item>
          <el-descriptions-item label="作业面积">{{ viewData.area }} 亩</el-descriptions-item>
          <el-descriptions-item label="用药量">{{ viewData.medicine_used }} L</el-descriptions-item>
          <el-descriptions-item label="作业地点" :span="2">{{ viewData.location || '-' }}</el-descriptions-item>
          <el-descriptions-item label="报告结论" :span="2"><p style="margin:0; color:var(--text-sub)">{{ viewData.summary || '-' }}</p></el-descriptions-item>
        </el-descriptions>
        <div class="sec-title">作业时间线</div>
        <el-timeline v-if="parseArr(viewData.timeline).length">
          <el-timeline-item v-for="(t,i) in parseArr(viewData.timeline)" :key="i" :timestamp="t.time" :type="t.type==='success'?'success':(t.type==='warning'?'warning':'primary')" :hollow="!t.highlight">
            <div style="font-weight:600;">{{ t.title }}</div>
            <div style="color:var(--text-sub); font-size:12px; margin-top:2px;">{{ t.desc }}</div>
            <div v-if="t.items && t.items.length" style="margin-top:6px;">
              <div v-for="(it, j) in t.items" :key="j" style="font-size:12px; color:#606266; padding:2px 0;">
                <el-tag size="small" :type="it.status==='已完成'?'success':'info'" style="margin-right:6px;">{{ it.status }}</el-tag>
                {{ it.title }}
                <span v-if="it.check_types && it.check_types.length" style="color:#909399; margin-left:6px;">{{ it.check_types.join('、') }}</span>
              </div>
            </div>
            <div v-if="t.images && t.images.length" class="flex atts" style="gap:6px; margin-top:8px; flex-wrap:wrap;">
              <el-image v-for="(img, k) in t.images" :key="k" :src="fullUrl(img)" :preview-src-list="t.images.map(fullUrl)" :preview-teleported="true" fit="cover" style="width:80px; height:60px; border-radius:6px;" />
            </div>
          </el-timeline-item>
        </el-timeline>
        <el-empty v-else description="暂无时间线数据" />
        <div class="sec-title" style="margin-top:20px;">作业基本数据</div>
        <div class="flex atts" style="gap:10px; flex-wrap:wrap;">
          <template v-for="(a,i) in parseArr(viewData.attachments)" :key="i">
            <div v-if="a.type==='image'" class="att-box">
              <el-image :src="fullUrl(a.url)" :preview-src-list="parseArr(viewData.attachments).filter((x:any)=>x.type==='image').map((x:any)=>fullUrl(x.url))" :preview-teleported="true" fit="cover" style="width:160px; height:120px; border-radius:8px;" />
              <div style="font-size:12px; color:#606266; text-align:center; margin-top:4px;">{{ a.title }}</div>
            </div>
            <div v-else-if="a.type==='link'" class="att-box" style="width:160px; background:#f5f7fa; border-radius:8px; padding:12px;">
              <el-link :href="a.url" target="_blank" type="primary">{{ a.title }}</el-link>
            </div>
            <div v-else class="att-box" style="width:160px; background:#f5f7fa; border-radius:8px; padding:12px;">
              <div style="font-weight:600; font-size:13px;">{{ a.title }}</div>
              <div style="font-size:12px; color:#909399; margin-top:4px; word-break:break-all;">{{ a.url }}</div>
            </div>
          </template>
          <el-empty v-if="!parseArr(viewData.attachments).length" description="暂无作业数据" :image-size="60" style="padding:10px;" />
        </div>
      </div>
    </el-dialog>
  </div>
</template>
<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { ElMessage, FormInstance } from 'element-plus';
import { Plus } from '@element-plus/icons-vue';
import { useRoute } from 'vue-router';
import { ReportsApi, UploadApi } from '@/api';
import { formatDate as fmt, fullUrl } from '@/utils/common';
const typeOptions = [
  { label:'植保作业报告', value:'spray', type:'success' },
  { label:'播种作业报告', value:'seed', type:'primary' },
  { label:'农业吊运报告', value:'lift', type:'warning' },
  { label:'巡检作业报告', value:'survey', type:'info' },
];
function typeMap(v:string){ return typeOptions.find(t=>t.value===v) || {label:v||'-', type:'info' as any}; }
function parseArr(v:any){ try { const arr = typeof v==='string' ? JSON.parse(v) : v; return Array.isArray(arr)?arr:[]; } catch { return []; } }
const query = reactive({ page:1, pageSize:10, keyword:'', report_type:'' });
const list = ref<any[]>([]); const total = ref(0); const loading = ref(false);
async function load(page=query.page){ query.page=page; loading.value=true;
  try { const r = await ReportsApi.list({...query}); list.value = r?.list || []; total.value = r?.total || 0; } finally { loading.value=false; }
}
function reset(){ query.keyword=''; query.report_type=''; load(1); }
const formOpen = ref(false); const editId = ref<any>(null); const formRef = ref<FormInstance>();
const form = reactive<any>({ report_no:'', order_id:'', report_type:'spray', pilot_name:'', service_type:'', crop_name:'', area:0, medicine_used:0, location:'', summary:'', timelineStr:'[]', gridStr:'[]', attachments:'[]' });
const rules = { order_id:[{required:true, message:'请输入关联订单号'}], report_type:[{required:true}], pilot_name:[{required:true, message:'请输入飞手'}] };
function openForm(row?:any){
  editId.value = row?.id || null;
  Object.assign(form, {
    report_no: row?.report_no || '', order_id: row?.order_id || '',
    report_type: row?.report_type || 'spray', pilot_name: row?.pilot_name || '',
    service_type: row?.service_type || '', crop_name: row?.crop_name || '',
    area: row?.area ?? 0, medicine_used: row?.medicine_used ?? 0,
    location: row?.location || '', summary: row?.summary || '',
    timelineStr: JSON.stringify(parseArr(row?.timeline||[]), null, 0),
    gridStr: JSON.stringify(parseArr(row?.trace_grid||[]), null, 0),
    attachments: JSON.stringify(parseArr(row?.attachments||[]), null, 0),
  });
  formOpen.value = true;
}
async function uploadRep({file}:any){ const d = await UploadApi.upload(file, 'reports'); const arr = parseArr(form.attachments); arr.push(d.url); form.attachments = JSON.stringify(arr); ElMessage.success('已添加'); }
function rmAtt(i:number){ const arr = parseArr(form.attachments); arr.splice(i,1); form.attachments=JSON.stringify(arr); }
async function submit(){
  await formRef.value?.validate();
  const payload = {
    ...form,
    timeline: JSON.parse(form.timelineStr || '[]'),
    trace_grid: JSON.parse(form.gridStr || '[]'),
    attachments: JSON.parse(form.attachments || '[]'),
  };
  delete payload.timelineStr; delete payload.gridStr;
  if (editId.value) await ReportsApi.update(editId.value, payload); else await ReportsApi.create(payload);
  ElMessage.success('保存成功'); formOpen.value = false; load();
}
async function remove(row:any){ await ReportsApi.remove(row.id); ElMessage.success('已删除'); load(); }
const viewOpen = ref(false); const viewData = ref<any>(null);
async function openView(row:any){ viewData.value = await ReportsApi.detail(row.id); viewOpen.value = true; }
onMounted(() => {
  const route = useRoute();
  if (route.query.orderId) {
    query.keyword = String(route.query.orderId);
  }
  load();
});
</script>
<style lang="scss" scoped>
.mono{font-family:Menlo,monospace; color:var(--text-sub);}
.pager{padding-top:16px; display:flex; justify-content:flex-end;}
.mb-12{margin-bottom:12px;}
.report{ padding: 4px;
  .rp-head{ margin-bottom: 14px;
    h2{ margin: 6px 0 2px; } .rp-sub{ color:var(--text-mute); font-size:12px; } }
  .sec-title{ font-weight:600; margin: 10px 0 8px; font-size:14px; }
  .atts{ min-height: 60px; }
}
.att-box{ position:relative; .rm{ position:absolute; right:2px; top:2px; background:rgba(255,255,255,.9); border-radius:6px; } }
</style>
