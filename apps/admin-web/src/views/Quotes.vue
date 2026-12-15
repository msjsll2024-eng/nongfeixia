<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">报价管理</div><div class="page-sub">查看所有飞手报价记录、手动指定中标飞手</div></div>
    </div>
    <div class="card mb-20">
      <el-form :inline="true" :model="query">
        <el-form-item label="关键字"><el-input v-model="query.keyword" placeholder="报价单号/订单号/飞手" clearable style="width:260px" @keyup.enter="load(1)" /></el-form-item>
        <el-form-item label="中标状态"><el-select v-model="query.is_won" clearable placeholder="全部" style="width:140px" @change="load(1)"><el-option label="已中标" :value="1" /><el-option label="未中标" :value="0" /></el-select></el-form-item>
        <el-form-item><el-button type="primary" @click="load(1)">查询</el-button><el-button @click="reset">重置</el-button></el-form-item>
      </el-form>
    </div>
    <div class="card">
      <el-table :data="list" style="width:100%" :loading="loading">
        <el-table-column prop="quote_no" label="报价单号" width="170"><template #default="{row}"><span class="mono">{{ row.quote_no }}</span></template></el-table-column>
        <el-table-column label="所属订单" width="170">
          <template #default="{row}"><el-button link type="primary" @click="$router.push(`/orders`); ">{{ row.order_id }}</el-button></template>
        </el-table-column>
        <el-table-column prop="pilot_name" label="飞手" width="140" />
        <el-table-column label="类型" width="100"><template #default="{row}"><el-tag :type="row.pilot_type==='platformPilot'?'success':'primary'" size="small">{{ row.pilot_type==='platformPilot'?'平台':'社会' }}</el-tag></template></el-table-column>
        <el-table-column prop="price_per_mu" label="单价(元/亩)" align="right" width="120" />
        <el-table-column label="总价" align="right" width="120"><template #default="{row}"><span class="price">¥{{ Number(row.price||0).toFixed(2) }}</span></template></el-table-column>
        <el-table-column prop="remark" label="备注" min-width="180" show-overflow-tooltip />
        <el-table-column label="是否中标" width="110"><template #default="{row}"><el-tag v-if="row.is_won" type="success" effect="dark" size="small">中标</el-tag><el-tag v-else size="small" type="info">未中</el-tag></template></el-table-column>
        <el-table-column label="报价时间" width="160"><template #default="{row}">{{ fmt(row.created_at) }}</template></el-table-column>
        <el-table-column label="操作" width="140" fixed="right">
          <template #default="{row}">
            <el-button v-if="!row.is_won" link type="primary" size="small" @click="setWin(row)">设为中标</el-button>
          </template>
        </el-table-column>
      </el-table>
      <div class="pager"><el-pagination layout="total, sizes, prev, pager, next, jumper" background :current-page="query.page" :page-size="query.pageSize" :total="total" @current-change="load" @size-change="(s)=>{query.pageSize=s; load(1);}" /></div>
    </div>
  </div>
</template>
<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';
import { QuotesApi } from '@/api';
import { formatDate as fmt } from '@/utils/common';
const query = reactive({ page:1, pageSize:20, keyword:'', is_won:'' });
const list = ref<any[]>([]); const total = ref(0); const loading = ref(false);
async function load(page=query.page){ query.page=page; loading.value=true; try { const r = await QuotesApi.list({ ...query }); list.value = r?.list || []; total.value = r?.total || 0; } finally { loading.value=false; } }
function reset(){ query.keyword=''; query.is_won=''; load(1); }
async function setWin(row:any){ await ElMessageBox.confirm(`确定将该报价设为中标？`, '提示', { type:'warning' }); await QuotesApi.win(row.id); ElMessage.success('已设为中标'); load(); }
onMounted(load);
</script>
<style lang="scss" scoped>
.mono{font-family:Menlo,monospace; font-size:12px; color:var(--text-sub);}
.price{color:#ef4444; font-weight:600;}
.pager{padding-top:16px; display:flex; justify-content:flex-end;}
</style>
