<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div><div class="page-title">登录统计</div><div class="page-sub">小程序端按日、按用户、按端聚合的登录数据统计</div></div>
      <el-button :icon="Refresh" @click="load">刷新</el-button>
    </div>

    <div class="stats-grid mb-20">
      <div class="stat-card grad-green"><div class="label">7日累计登录</div><div class="value">{{ data?.sevenDay?.total ?? 0 }}</div><div class="delta">成功 {{ data?.sevenDay?.success ?? 0 }} · 需求方 {{ data?.sevenDay?.customer ?? 0 }} · 飞手 {{ data?.sevenDay?.pilot ?? 0 }}</div><div class="deco"></div></div>
      <div class="stat-card grad-blue"><div class="label">30日累计登录</div><div class="value">{{ data?.thirtyDay?.total ?? 0 }}</div><div class="delta">成功 {{ data?.thirtyDay?.success ?? 0 }} · 需求方 {{ data?.thirtyDay?.customer ?? 0 }} · 飞手 {{ data?.thirtyDay?.pilot ?? 0 }}</div><div class="deco"></div></div>
      <div class="stat-card grad-orange"><div class="label">需求方账号</div><div class="value">{{ data?.accountCountByRole?.customer ?? 0 }}</div><div class="delta">飞手账号 {{ data?.accountCountByRole?.pilot ?? 0 }}</div><div class="deco"></div></div>
      <div class="stat-card grad-purple"><div class="label">活跃TOP</div><div class="value">{{ data?.topCustomers?.length ?? 0 }} + {{ data?.topPilots?.length ?? 0 }}</div><div class="delta">Top登录客户 & Top登录飞手</div><div class="deco"></div></div>
    </div>

    <div class="card mb-20">
      <div class="card-title"><span><el-icon style="color:#059669"><DataLine /></el-icon> 近30天登录趋势</span><el-tag size="small" effect="plain">按日统计</el-tag></div>
      <div ref="trendChartRef" class="chart"></div>
    </div>

    <div class="grid-2 mb-20">
      <div class="card">
        <div class="card-title"><span><el-icon style="color:#f59e0b"><PieChart /></el-icon> 失败原因Top</span></div>
        <div ref="failChartRef" class="chart"></div>
      </div>
      <div class="card">
        <div class="card-title"><span><el-icon style="color:#2563eb"><UserFilled /></el-icon> Top登录需求方</span></div>
          <el-table :data="data?.topCustomers || []" size="default">
            <el-table-column label="#" width="54"><template #default="{$index}"><span class="rank r{{$index+1}}">{{ $index+1 }}</span></template></el-table-column>
            <el-table-column label="用户"><template #default="{row}"><div class="u"><el-avatar :size="28">{{ row.nickname?.[0] }}</el-avatar><div style="margin-left:8px;"><b>{{ row.nickname }}</b><div style="font-size:12px;color:var(--text-mute)">累计 {{ row.login_count }} 次</div></div></div></template></el-table-column>
            <el-table-column label="近30天" width="100" align="right"><template #default="{row}"><b>{{ row.recent ?? 0 }}</b></template></el-table-column>
        </el-table>
      </div>
    </div>

    <div class="card">
      <div class="card-title"><span><el-icon style="color:#059669"><Trophy /></el-icon> Top登录飞手</span></div>
        <el-table :data="data?.topPilots || []" size="default">
          <el-table-column label="#" width="54"><template #default="{$index}"><span class="rank r{{$index+1}}">{{ $index+1 }}</span></template></el-table-column>
          <el-table-column label="飞手"><template #default="{row}"><div class="u"><el-avatar :size="28">{{ row.name?.[0] }}</el-avatar><div style="margin-left:8px;"><b>{{ row.name }}</b><div style="font-size:12px;color:var(--text-mute)">累计 {{ row.login_count }} 次</div></div></div></template></el-table-column>
          <el-table-column label="近30天" width="100" align="right"><template #default="{row}"><b>{{ row.recent ?? 0 }}</b></template></el-table-column>
      </el-table>
    </div>
  </div>
</template>
<script setup lang="ts">
import { computed, nextTick, onBeforeUnmount, onMounted, ref, watch } from 'vue';
import * as echarts from 'echarts';
import { Refresh, DataLine, PieChart as PieChartIc, UserFilled, Trophy } from '@element-plus/icons-vue';
import { miniLoginStats } from '@/api/stats';

const data = ref<any>(null);
const trendChartRef = ref<HTMLElement | null>(null);
const failChartRef = ref<HTMLElement | null>(null);
let trendIns: echarts.ECharts | null = null;
let failIns: echarts.ECharts | null = null;
let ro: ResizeObserver | null = null;

const trendOption = computed(() => {
  const days = data.value?.last30Days || [];
  const labels = days.map((d:any)=>d.date);
  return {
    grid: { top: 50, left: 40, right: 20, bottom: 30 },
    tooltip: { trigger: 'axis' },
    legend: { top: 0, right: 0, icon:'roundRect', data:['需求方','飞手','成功'] },
    xAxis: { type:'category', data: labels, boundaryGap: false, axisLine:{ lineStyle:{ color:'#cbd5e1' } }, axisLabel:{ color:'#64748b', fontSize:11 } },
    yAxis: { type:'value', splitLine:{ lineStyle:{ color:'#e2e8f0' } } },
    series: [
      { name:'需求方', type:'line', smooth:true, data: days.map((d:any)=>d.customer), itemStyle:{color:'#059669'}, lineStyle:{width:2.5}, areaStyle:{color:'rgba(5,150,105,.18)'} },
      { name:'飞手',   type:'line', smooth:true, data: days.map((d:any)=>d.pilot), itemStyle:{color:'#2563eb'}, lineStyle:{width:2.5}, areaStyle:{color:'rgba(37,99,235,.16)'} },
      { name:'成功',   type:'bar',   data: days.map((d:any)=>d.success), itemStyle:{color:'rgba(245,158,11,.7)', borderRadius:[4,4,0,0]}, barMaxWidth:10 },
    ],
  };
});
const failOption = computed(() => {
  const list = data.value?.failReasons || [];
  return {
    tooltip: { trigger:'item', formatter:'{b}: {c} ({d}%)' },
    legend: { bottom: 0, left:'center' },
    color: ['#ef4444','#f59e0b','#2563eb','#8b5cf6','#059669','#14b8a6'],
    series:[{ type:'pie', radius:['40%','70%'], avoidLabelOverlap:true, itemStyle:{borderRadius:6, borderColor:'#fff', borderWidth:2}, data: list.map((x:any)=>({name: x.reason || '未知', value: x.n })) }],
  };
});

function render() {
  if (trendChartRef.value && !trendIns) trendIns = echarts.init(trendChartRef.value as unknown as HTMLDivElement);
  if (failChartRef.value && !failIns) failIns = echarts.init(failChartRef.value as unknown as HTMLDivElement);
  if (trendIns) trendIns.setOption(trendOption.value, true);
  if (failIns) failIns.setOption(failOption.value, true);
}
function resize() { trendIns?.resize(); failIns?.resize(); }

watch([trendOption, failOption], () => nextTick(render), { deep: true });

async function load(){ data.value = await miniLoginStats(); }
onMounted(async () => {
  await load();
  await nextTick();
  render();
  try {
    if ('ResizeObserver' in window) {
      ro = new ResizeObserver(resize);
      if (trendChartRef.value) ro.observe(trendChartRef.value);
      if (failChartRef.value) ro.observe(failChartRef.value);
    }
  } catch {}
  window.addEventListener('resize', resize);
});
onBeforeUnmount(() => {
  window.removeEventListener('resize', resize);
  try { ro?.disconnect(); } catch {}
  trendIns?.dispose(); failIns?.dispose();
  trendIns = failIns = null;
});
</script>
<style lang="scss" scoped>
.stats-grid{display:grid; grid-template-columns:repeat(4, 1fr); gap:16px;}
.grid-2{display:grid; grid-template-columns:1.2fr 1fr; gap:16px;}
.chart{ height: 320px; width:100%; }
.u{display:flex; align-items:center;}
.rank{display:inline-flex; align-items:center; justify-content:center; width:22px; height:22px; border-radius:6px; font-weight:700; font-size:12px; background:#e2e8f0; color:#475569;}
.rank.r1{background:linear-gradient(135deg,#f59e0b,#c2410c); color:#fff;}
.rank.r2{background:linear-gradient(135deg,#64748b,#334155); color:#fff;}
.rank.r3{background:linear-gradient(135deg,#a16207,#92400e); color:#fff;}
</style>
