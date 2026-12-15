<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">登录流水</div><div class="page-sub">查询小程序端所有微信登录行为日志（成功/失败/openid绑定情况）</div></div>
      <el-button :icon="Download" @click="exportCsv">导出CSV</el-button>
    </div>
    <div class="card mb-20">
      <el-form :inline="true" :model="query">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="昵称/openid/用户名" clearable style="width:260px" @keyup.enter="load(1)" /></el-form-item>
        <el-form-item label="端"><el-select v-model="query.role" clearable placeholder="全部" style="width:150px" @change="load(1)"><el-option label="需求方" value="customer"/><el-option label="飞手端" value="pilot"/></el-select></el-form-item>
        <el-form-item label="结果"><el-select v-model="query.result" clearable placeholder="全部" style="width:150px" @change="load(1)"><el-option label="成功" value="success"/><el-option label="失败" value="fail_mock"/><el-option label="失败(微信)" value="fail_wechat"/><el-option label="SEED绑定" value="seed_bind"/><el-option label="指定ID绑定" value="bind_user_id"/></el-select></el-form-item>
        <el-form-item><el-button type="primary" @click="load(1)">查询</el-button><el-button @click="reset">重置</el-button></el-form-item>
      </el-form>
    </div>
    <div class="card">
      <el-table :data="list" style="width:100%" :loading="loading">
        <el-table-column label="时间" width="160" fixed="left"><template #default="{row}">{{ fmt(row.created_at) }}</template></el-table-column>
        <el-table-column label="端" width="90"><template #default="{row}"><el-tag :type="row.role==='customer'?'success':'primary'" size="small">{{ row.role==='customer'?'需求方':'飞手' }}</el-tag></template></el-table-column>
        <el-table-column label="结果" width="110"><template #default="{row}"><el-tag :type="resultType(row.login_result)" effect="light" size="small">{{ resultText(row.login_result) }}</el-tag></template></el-table-column>
        <el-table-column label="关联用户" width="160"><template #default="{row}"><span v-if="row.customer_id || row.pilot_id">{{ row.customer_nickname || row.pilot_name }} <span class="mono">#{{ row.customer_id || row.pilot_id }}</span></span><el-tag v-else type="info" size="small">未绑定</el-tag></template></el-table-column>
        <el-table-column label="昵称" prop="nick_name" min-width="120" show-overflow-tooltip />
        <el-table-column label="OpenID" width="200"><template #default="{row}"><span class="mono">{{ row.openid || '-' }}</span></template></el-table-column>
        <el-table-column label="UnionID" width="200"><template #default="{row}"><span class="mono">{{ row.unionid || '-' }}</span></template></el-table-column>
        <el-table-column label="AppID" width="180"><template #default="{row}"><span class="mono">{{ row.app_id }}</span></template></el-table-column>
        <el-table-column label="登录IP" width="120" prop="login_ip" />
        <el-table-column label="版本" width="90" prop="app_version" />
        <el-table-column label="失败原因" min-width="180" show-overflow-tooltip><template #default="{row}"><span style="color:#ef4444">{{ row.fail_reason || '—' }}</span></template></el-table-column>
      </el-table>
      <div class="pager"><el-pagination layout="total, sizes, prev, pager, next, jumper" background :current-page="query.page" :page-size="query.pageSize" :total="total" @current-change="load" @size-change="(s)=>{query.pageSize=s; load(1);}" /></div>
    </div>
  </div>
</template>
<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { ElMessage } from 'element-plus';
import { Download } from '@element-plus/icons-vue';
import { WxApi } from '@/api';
import { formatDate as fmt } from '@/utils/common';
const query = reactive({ page:1, pageSize:20, keyword:'', role:'', result:'' });
const list = ref<any[]>([]); const total = ref(0); const loading = ref(false);
async function load(page=query.page){ query.page=page; loading.value=true;
  try { const r = await WxApi.loginLogs({...query}); list.value = r?.list || []; total.value = r?.total || 0; } finally { loading.value=false; }
}
function reset(){ query.keyword=''; query.role=''; query.result=''; load(1); }
function resultType(r:string){ if(r==='success'||r==='seed_bind'||r==='bind_user_id') return 'success'; if(r.startsWith('fail')) return 'danger'; return 'info'; }
function resultText(r:string){ return ({success:'成功',seed_bind:'SEED映射',bind_user_id:'指定ID',fail_mock:'Mock失败',fail_wechat:'微信失败'} as any)[r] || r || '—'; }
function exportCsv(){
  const rows = [['时间','端','结果','关联用户','昵称','OpenID','UnionID','AppID','IP','版本','失败原因']];
  list.value.forEach(r => rows.push([fmt(r.created_at), r.role, r.login_result, `${r.customer_nickname || r.pilot_name || ''} #${r.customer_id || r.pilot_id || ''}`, r.nick_name||'', r.openid||'', r.unionid||'', r.app_id||'', r.login_ip||'', r.app_version||'', r.fail_reason||'']));
  const csv = '\uFEFF' + rows.map(row=>row.map(v=>`"${String(v).replace(/"/g,'""')}"`).join(',')).join('\n');
  const blob = new Blob([csv], { type:'text/csv;charset=utf-8' });
  const a = document.createElement('a');
  a.href = URL.createObjectURL(blob); a.download = `wx_login_logs_${Date.now()}.csv`; a.click();
  URL.revokeObjectURL(a.href); ElMessage.success('已导出');
}
onMounted(load);
</script>
<style lang="scss" scoped>
.mono{font-family:Menlo,monospace; font-size:12px; color:var(--text-sub);}
.pager{padding-top:16px; display:flex; justify-content:flex-end;}
</style>
