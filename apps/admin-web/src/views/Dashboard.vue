<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">运营驾驶舱</div><div class="page-sub">{{ dayjs().format('YYYY年M月D日') }} · 平台运营与团队协作概览</div></div>
      <div class="flex" style="gap:10px;">
        <span class="updated-label">{{ updatedAt ? `更新于 ${updatedAt}` : '等待数据加载' }}</span>
        <el-button :icon="Refresh" :loading="loading" @click="load">刷新</el-button>
        <el-button type="primary" @click="router.push('/orders')">订单管理</el-button>
      </div>
    </div>

    <div class="stats-grid mb-20">
      <div class="stat-card grad-green">
        <div class="label">累计已验收作业面积</div>
        <div class="value">{{ Number(completedAcreage).toLocaleString() }} <small>亩</small></div>
        <div class="delta">{{ completedCount }} 单已完成验收</div>
        <div class="deco"></div>
      </div>
      <div class="stat-card grad-blue">
        <div class="label">认证供给 / 在册飞手</div>
        <div class="value">{{ certifiedCount }} <small>/ {{ totals.pilotsTotal || 0 }} 人</small></div>
        <div class="delta">VIP {{ vipCount }} · 组织协作与自主接单</div>
        <div class="deco"></div>
      </div>
      <div class="stat-card grad-orange">
        <div class="label">进行中的订单</div>
        <div class="value">{{ workingCount }} <small>单</small></div>
        <div class="delta">累计订单 {{ totals.ordersTotal || 0 }} · 需求方 {{ totals.customersTotal || 0 }}</div>
        <div class="deco"></div>
      </div>
      <div class="stat-card grad-purple">
        <div class="label">累计已验收订单金额</div>
        <div class="value"><small>¥</small> {{ Number(totals.completedAmount || 0).toLocaleString() }}</div>
        <div class="delta">按订单金额汇总 · 非实际到账</div>
        <div class="deco"></div>
      </div>
    </div>

    <div class="operations-strip mb-20">
      <div><span class="strip-label">订单待办</span><strong>{{ pendingOrders }} 单待推进</strong><span>报价、接单与验收及时跟进</span></div>
      <el-button link type="primary" @click="router.push('/orders')">前往订单调度 <el-icon><ArrowRight /></el-icon></el-button>
    </div>
    <div class="grid-2 mb-20">
      <div class="card">
        <div class="card-title">
          <span><el-icon style="color:#059669"><DataLine /></el-icon> 近7天任务趋势</span>
          <el-tag size="small" effect="plain">单位：单</el-tag>
        </div>
        <div ref="weekChartRef" class="chart"></div>
      </div>
      <div class="card">
        <div class="card-title">
          <span><el-icon style="color:#2563eb"><PieChart /></el-icon> 服务类型分布</span>
          <el-tag size="small" effect="plain">占比</el-tag>
        </div>
        <div ref="pieChartRef" class="chart"></div>
      </div>
    </div>

    <div class="grid-2 mb-20">
      <div class="card">
        <div class="card-title">
          <span><el-icon style="color:#f59e0b"><List /></el-icon> 最新任务</span>
          <el-tag size="small" effect="plain">TOP 10</el-tag>
        </div>
        <el-table :data="latestOrders || []" size="default" style="width:100%">
          <el-table-column label="编号" prop="id" min-width="180">
            <template #default="{ row }"><span class="mono">{{ row.id }}</span></template>
          </el-table-column>
          <el-table-column label="服务" prop="service_type" width="100" />
          <el-table-column label="需求方" width="150">
            <template #default="{ row }">
              <span v-if="String(row.creator_type || 'admin') !== 'customer'">官方发布</span>
              <span v-else>{{ row.creator_name || `需求方${row.customer_id || ''}` }}</span>
            </template>
          </el-table-column>
          <el-table-column label="金额" width="110">
            <template #default="{ row }"><span style="color:#ef4444; font-weight:600">¥{{ row.selected_quote_price ?? row.price ?? '-' }}</span></template>
          </el-table-column>
          <el-table-column label="状态" width="110">
            <template #default="{ row }">
              <el-tag :type="statusTag(row.status).type" effect="light" size="small">{{ statusTag(row.status).text }}</el-tag>
            </template>
          </el-table-column>
          <el-table-column label="创建时间" width="160">
            <template #default="{ row }">{{ fmt(row.created_at) }}</template>
          </el-table-column>
        </el-table>
      </div>
      <div class="card">
        <div class="card-title">
          <span><el-icon style="color:#059669"><Trophy /></el-icon> 飞手排行榜</span>
          <el-tag size="small" effect="plain">TOP 5</el-tag>
        </div>
        <el-table :data="pilotsTop || []" size="default" style="width:100%">
          <el-table-column label="#" width="54">
            <template #default="{ $index }">
              <span :class="'rank r'+(($index+1))">{{ $index + 1 }}</span>
            </template>
          </el-table-column>
          <el-table-column label="飞手">
            <template #default="{ row }">
              <div class="pilot-row">
                <el-avatar :size="32" :src="fullUrl(row.avatar)">{{ row.name?.[0] }}</el-avatar>
                <div class="pilot-info">
                  <div class="pname">{{ row.name }}</div>
                  <div class="ptag"><el-tag size="small" effect="plain" type="success" v-if="row.certified">认证</el-tag> {{ row.type === 'platformPilot' ? '平台' : '社会' }}飞手</div>
                </div>
              </div>
            </template>
          </el-table-column>
          <el-table-column label="评分" width="100">
            <template #default="{ row }"><span style="color:#f59e0b">★ {{ row.rating || '—' }}</span></template>
          </el-table-column>
          <el-table-column label="订单数" width="100">
            <template #default="{ row }"><b>{{ row.order_count ?? row.cnt ?? 0 }}</b></template>
          </el-table-column>
          <el-table-column label="经验" width="90">
            <template #default="{ row }">{{ row.experience_years ?? 0 }}年</template>
          </el-table-column>
        </el-table>
      </div>
    </div>
    <div class="card">
      <div class="card-title"><span>服务组织与团队</span><el-button link type="primary" @click="router.push('/pilot-organizations')">组织管理 <el-icon><ArrowRight /></el-icon></el-button></div>
      <el-table :data="organizations">
        <el-table-column prop="name" label="组织名称" min-width="180" />
        <el-table-column prop="member_count" label="飞手成员" min-width="100" />
        <el-table-column prop="captain_count" label="服务组织队长" min-width="130" />
        <el-table-column label="状态" min-width="100"><template #default="{ row }"><el-tag :type="Number(row.status) === 1 ? 'success' : 'info'" size="small">{{ Number(row.status) === 1 ? '启用中' : '已停用' }}</el-tag></template></el-table-column>
        <el-table-column label="管理" width="100"><template #default><el-button link type="primary" @click="router.push('/pilot-organizations')">查看组织</el-button></template></el-table-column>
      </el-table>
    </div>
  </div>
</template>
<script setup lang="ts">
import { nextTick, onBeforeUnmount, onMounted, reactive, ref, computed, watch } from 'vue';
import { useRouter } from 'vue-router';
import * as echarts from 'echarts';
import { ElMessage } from 'element-plus';
import { Refresh, DataLine, PieChart, List, Trophy, ArrowRight } from '@element-plus/icons-vue';
import dayjs from 'dayjs';
import request from '@/utils/request';
import { fullUrl } from '@/utils/common';

const totals = reactive<any>({
  ordersTotal: 0, pilotsTotal: 0, customersTotal: 0, reportsTotal: 0,
  completedAcreage: 0,
});
const statusDist = ref<{ status: string; n: number }[]>([]);
const weekData = reactive<any>({ labels: [] as string[], values: [] as number[] });
const servicePie = ref<any[]>([]);
const latestOrders = ref<any[]>([]);
const pilotsTop = ref<any[]>([]);
const router = useRouter();
const organizations = ref<any[]>([]);
const loading = ref(false), updatedAt = ref('');

const workingCount = computed(() => (statusDist.value.find(r => r.status==='working')?.n ?? 0) + (statusDist.value.find(r => r.status==='pending_acceptance')?.n ?? 0));
const completedCount = computed(() => statusDist.value.find(r => r.status==='completed')?.n ?? 0);
const vipCount = computed(() => totals.vipPilots || 0);
const certifiedCount = computed(() => totals.certifiedPilots || 0);
const pendingOrders = computed(() => statusDist.value.filter(row => ['pending_review', 'pending_quote', 'pending_pickup', 'pending_acceptance', 'pending_confirm', 'pending_start', 'pending_supplement'].includes(row.status)).reduce((sum, row) => sum + Number(row.n), 0));
const completedAcreage = computed(() => totals.completedAcreage || 0);

const weekChartRef = ref<HTMLElement | null>(null);
const pieChartRef = ref<HTMLElement | null>(null);
let weekChartIns: echarts.ECharts | null = null;
let pieChartIns: echarts.ECharts | null = null;
let ro: ResizeObserver | null = null;

const weekOption = computed(() => {
  return {
    grid: { top: 40, left: 40, right: 20, bottom: 30 },
    tooltip: { trigger: 'axis' },
    legend: { data: ['新增任务'], top: 0, right: 0, icon: 'roundRect' },
    xAxis: { type: 'category', data: weekData.labels || [], boundaryGap: false, axisLine: { lineStyle: { color: '#cbd5e1' } }, axisLabel: { color: '#64748b' } },
    yAxis: { type: 'value', splitLine: { lineStyle: { color: '#e2e8f0' } }, axisLabel: { color: '#64748b' } },
    series: [
      { name: '新增任务', type: 'line', smooth: true, data: weekData.values || [], symbolSize: 8,
        itemStyle: { color: '#059669' }, lineStyle: { width: 3 },
        areaStyle: { color: { type: 'linear', x:0,y:0,x2:0,y2:1, colorStops:[{offset:0,color:'rgba(5,150,105,.3)'},{offset:1,color:'rgba(5,150,105,0)'}] } } },
    ],
  };
});
const pieOption = computed(() => {
  const list = servicePie.value || [];
  const colors = ['#059669', '#2563eb', '#f59e0b', '#8b5cf6', '#ef4444', '#14b8a6'];
  return {
    tooltip: { trigger: 'item', formatter: '{b}: {c} ({d}%)' },
    legend: { bottom: 0, left: 'center' },
    color: colors,
    series: [{
      name: '服务类型',
      type: 'pie',
      radius: ['40%', '72%'],
      avoidLabelOverlap: true,
      itemStyle: { borderRadius: 8, borderColor: '#fff', borderWidth: 2 },
      label: { formatter: '{b}\n{d}%', color: '#334155' },
      data: list.map((it: any) => ({ name: it.name || it.service_type, value: it.n || it.count || 0 })),
    }],
  };
});

function fmt(t: any) { return t ? dayjs(Number(t)).format('MM-DD HH:mm') : '-'; }
function statusTag(s: string) {
  const map: any = {
    pending_review: ['待审核', 'danger'],
    pending_quote: ['等待报价', 'warning'], pending_pickup: ['待接单', 'warning'],
    platform_guarantee: ['平台保障', 'info'], pending_supplement: ['飞手接单', 'primary'],
    pending_confirm: ['待确认', 'warning'], pending_start: ['待开始', 'warning'],
    working: ['作业中', 'success'], pending_acceptance: ['待验收', 'warning'],
    completed: ['已完成', 'success'], canceled: ['已取消', 'info'],
  };
  const r = map[s] || [s || '—', 'info'];
  return { text: r[0], type: r[1] as any };
}

async function load() {
  if (loading.value) return;
  loading.value = true;
  try {
    const { data } = await request<any>({ url: '/stats/dashboard' });
    Object.assign(totals, data.totals);
    statusDist.value = data.statusDistribution || [];
    servicePie.value = data.servicePie || [];
    latestOrders.value = data.recentOrders || [];
    pilotsTop.value = data.pilotsTop || [];
    organizations.value = data.organizations || [];
    weekData.labels = data.weekLine?.labels || []; weekData.values = data.weekLine?.values || [];
    updatedAt.value = dayjs().format('HH:mm:ss');
  } catch (e) { ElMessage.error('数据加载失败'); }
  finally { loading.value = false; }
}

function renderCharts() {
  if (weekChartRef.value && !weekChartIns) {
    weekChartIns = echarts.init(weekChartRef.value as unknown as HTMLDivElement);
  }
  if (pieChartRef.value && !pieChartIns) {
    pieChartIns = echarts.init(pieChartRef.value as unknown as HTMLDivElement);
  }
  if (weekChartIns) weekChartIns.setOption(weekOption.value, true);
  if (pieChartIns) pieChartIns.setOption(pieOption.value, true);
}
function resizeCharts() { weekChartIns?.resize(); pieChartIns?.resize(); }

watch([weekOption, pieOption], () => nextTick(renderCharts), { deep: true });

onMounted(async () => {
  await load();
  await nextTick();
  renderCharts();
  try {
    if ('ResizeObserver' in window) {
      ro = new ResizeObserver(resizeCharts);
      if (weekChartRef.value) ro.observe(weekChartRef.value);
      if (pieChartRef.value) ro.observe(pieChartRef.value);
    }
  } catch {}
  window.addEventListener('resize', resizeCharts);
});
onBeforeUnmount(() => {
  window.removeEventListener('resize', resizeCharts);
  try { ro?.disconnect(); } catch {}
  weekChartIns?.dispose(); pieChartIns?.dispose();
  weekChartIns = pieChartIns = null;
});
</script>
<style lang="scss" scoped>
.stats-grid { display:grid; grid-template-columns: repeat(4, 1fr); gap: 16px; }
.grid-2 { display:grid; grid-template-columns: 1.4fr 1fr; gap: 16px; }
.chart { height: 320px; width: 100%; }
.grid-2 > .card { min-width:0; }
.value small { font-size:14px; font-weight:400; letter-spacing:0; color:#90a293; }
.updated-label { font-size:11px; color:#8ba092; align-self:center; }
.operations-strip { background:#eaf4ed; border:1px solid #dbeadd; border-radius:12px; padding:18px 24px; display:flex; align-items:center; justify-content:space-between; gap:16px; }
.operations-strip > div { display:flex; align-items:center; flex-wrap:wrap; gap:16px; }.operations-strip strong { font-size:13px; }.operations-strip span { color:#7b9584; font-size:12px; }.operations-strip .strip-label { color:#16844f; font-weight:600; }
.mono { font-family: 'SFMono-Regular', Menlo, monospace; font-size:12px; color: var(--text-sub); }
.pilot-row { display:flex; align-items:center; gap:10px;
  .pname { font-weight:600; } .ptag { margin-top:2px; font-size:12px; color: var(--text-sub); }
}
.rank { display:inline-flex; align-items:center; justify-content:center;
  width: 22px; height: 22px; border-radius:6px; font-weight:700; font-size:12px;
  background:#e2e8f0; color:#475569;
}
.rank.r1 { background:linear-gradient(135deg,#f59e0b,#c2410c); color:#fff; }
.rank.r2 { background:linear-gradient(135deg,#64748b,#334155); color:#fff; }
.rank.r3 { background:linear-gradient(135deg,#a16207,#92400e); color:#fff; }
</style>
