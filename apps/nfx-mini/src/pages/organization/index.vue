<template>
  <view class="org-page">
    <view class="org-hero" :style="{ paddingTop: statusBarHeight + 48 + 'px' }">
      <view class="org-topline"><text>服务组织工作台</text><text @tap="roleSwitchOpen = true">切换身份</text></view>
      <view class="org-name">{{ mine?.organization.name || '服务组织' }}</view>
      <view class="org-hero-bottom"><text>{{ titles[tab] }} · {{ mine?.captain.name || '队长' }}</text><button @tap="openHall">进入接单大厅</button></view>
    </view>
    <view class="org-content">
      <view v-if="error" class="org-error" @tap="load()">{{ error }} · 点击重试</view>
      <view v-if="loading && !mine" class="org-empty">正在加载组织信息...</view>
      <template v-if="mine">
        <template v-if="tab === 'overview' && dashboard">
          <view class="org-card org-summary">
            <view class="org-card-title">组织概况<text>全部成员</text></view>
            <view class="org-metrics">
              <view><text>{{ dashboard.members.total }}</text><label>组织飞手</label></view>
              <view><text>{{ dashboard.members.certified }}</text><label>已认证</label></view>
              <view><text>{{ totalOrders }}</text><label>累计订单</label></view>
              <view><text>{{ acceptedAcreage }}</text><label>验收面积 / 亩</label></view>
            </view>
          </view>
          <view class="org-card">
            <view class="org-card-title">订单执行分布<text @tap="changeTab('orders')">查看订单 ›</text></view>
            <view v-for="group in orderGroups" :key="group.key" class="org-row" @tap="openOrderGroup(group.key)">
              <view><text :class="['org-dot', group.key]" />{{ group.label }}</view><text>{{ countStates(group.states) }} 单</text>
            </view>
          </view>
          <view class="org-card">
            <view class="org-card-title">经营数据<text>订单口径</text></view>
            <view class="org-finance"><view><label>有效订单金额</label><text>¥{{ orgMoney(dashboard.amounts.order_amount) }}</text></view><view><label>已验收订单金额</label><text>¥{{ orgMoney(dashboard.amounts.accepted_amount) }}</text></view></view>
            <view class="org-note">{{ dashboard.amount_note }}</view>
          </view>
          <view class="org-card">
            <view class="org-card-title">作业场景<text>累计订单面积</text></view>
            <view v-for="service in dashboard.services" :key="service.service_type" class="org-service-row">
              <text>{{ service.service_type }}</text><view class="org-bar"><view :style="{ width: servicePercent(service.acreage) + '%' }" /></view><text>{{ Number(service.acreage).toFixed(0) }} 亩</text>
            </view>
            <view v-if="!dashboard.services.length" class="org-empty">暂无作业数据</view>
          </view>
          <view class="org-card">
            <view class="org-card-title">团队成员位置<text>{{ dashboard.locations.length }} 人有位置</text></view>
            <map v-if="markers.length" class="org-map" :latitude="markers[0].latitude" :longitude="markers[0].longitude" :markers="markers" :include-points="markers" :scale="9" :enable-satellite="true" @markertap="openMemberLocation" />
            <view v-else class="org-empty">成员尚未上报位置</view>
            <view class="org-note">{{ dashboard.location_note }}</view>
          </view>
        </template>
        <template v-if="tab === 'members'">
          <view class="org-toolbar"><view><text class="org-section-title">组织飞手</text><text class="org-note">共 {{ total }} 人</text></view><button v-if="mine.permissions.manage_members" @tap="addOpen = true">新增飞手</button></view>
          <view class="org-search"><input v-model="keyword" placeholder="搜索姓名或手机号" confirm-type="search" @confirm="load()" /><button @tap="load()">查询</button></view>
          <view v-for="member in members" :key="member.id" class="org-card org-member" @tap="openMember(member.id)">
            <image v-if="member.avatar" class="org-avatar" :src="fullUrl(member.avatar)" mode="aspectFill" />
            <view v-else class="org-avatar org-avatar-text">{{ member.name.slice(0, 1) }}</view>
            <view class="org-member-info"><view class="org-member-name">{{ member.name }} <text v-if="member.is_captain" class="org-tag">队长</text></view><view class="org-note" @tap.stop="call(member.phone)">{{ member.phone || '未绑定手机号' }}</view><view class="org-note">{{ member.order_count || 0 }} 单 · 已验收 {{ Number(member.completed_acreage || 0).toFixed(0) }} 亩</view></view>
            <view><text :class="['org-tag', { muted: !approved(member) }]">{{ Number(member.status) !== 1 ? '已停用' : approved(member) ? '已认证' : '未认证' }}</text><view class="org-detail-link">档案 ›</view></view>
          </view>
          <view v-if="!members.length && !loading" class="org-empty">暂无符合条件的成员</view>
          <button v-if="members.length < total" class="org-more" :disabled="loading" @tap="loadMore">{{ loading ? '加载中...' : '加载更多' }}</button>
        </template>
        <template v-if="tab === 'orders'">
          <view class="org-toolbar"><view><text class="org-section-title">组织订单</text><text class="org-note">共 {{ total }} 单</text></view><text class="org-note">只可分派本人承接订单</text></view>
          <scroll-view scroll-x class="org-filter-scroll"><view class="org-filters"><view v-for="item in filters" :key="item.key" :class="{ selected: orderFilter === item.key }" @tap="setOrderFilter(item.key)">{{ item.label }}</view></view></scroll-view>
          <view class="org-search"><input v-model="keyword" placeholder="搜索地块、订单号或飞手" confirm-type="search" @confirm="load()" /><button @tap="load()">查询</button></view>
          <view v-for="order in orders" :key="order.id" class="org-card">
            <view class="org-card-title" @tap="openOrder(order.id)"><text class="org-order-title">{{ order.location_name }}</text><text class="org-tag">{{ orderStatusLabels[order.status] || '处理中' }}</text></view>
            <view class="org-note">{{ order.id }}</view><view class="org-row"><text>{{ order.crop }} · {{ order.service_type }}</text><text>{{ order.acreage }} 亩</text></view>
            <view class="org-row"><text>执行飞手：{{ order.pilot_name || '未指定' }}</text><text>¥{{ orgMoney(order.selected_quote_price ?? order.price) }}</text></view>
            <view v-if="order.dispatched_to" class="org-note">由 {{ order.dispatched_by }} 分派给 {{ order.dispatched_to }}</view>
            <view class="org-order-actions"><button class="secondary" @tap="openOrder(order.id)">查看详情</button><button v-if="order.can_dispatch" @tap="openDispatch(order)">分派飞手</button></view>
          </view>
          <view v-if="!orders.length && !loading" class="org-empty">暂无符合条件的订单</view>
          <button v-if="orders.length < total" class="org-more" :disabled="loading" @tap="loadMore">{{ loading ? '加载中...' : '加载更多' }}</button>
        </template>
        <template v-if="tab === 'mine'">
          <view class="org-card">
            <view class="org-card-title">队长个人信息<text class="org-tag">独立权限标签</text></view>
            <view class="org-row"><text>姓名</text><text>{{ auth.me?.nickname || mine.captain.name }}</text></view>
            <view class="org-row"><text>手机号</text><text>{{ auth.me?.phone || '未绑定' }}</text></view>
            <view class="org-row" @tap="editNickname"><text>修改昵称</text><text>›</text></view>
          </view>
          <view class="org-card">
            <view class="org-card-title">本组织信息</view>
            <view class="org-row"><text>名称</text><text>{{ mine.organization.name }}</text></view>
            <view class="org-row"><text>编号</text><text>{{ mine.organization.org_code }}</text></view>
            <view class="org-row"><text>联系人</text><text>{{ mine.organization.contact_name || '未设置' }}</text></view>
            <view class="org-row" @tap="call(mine.organization.contact_phone)"><text>联系电话</text><text>{{ mine.organization.contact_phone || '未设置' }}</text></view>
            <view class="org-note">{{ mine.organization.address || '未填写地址' }}</view>
            <view v-if="mine.organization.intro" class="org-note">{{ mine.organization.intro }}</view>
          </view>
          <view class="org-card">
            <view class="org-card-title">权限设置<text>由平台管理员配置</text></view>
            <view class="org-row"><text>组织成员管理</text><text class="org-tag">{{ mine.permissions.manage_members ? '已开通' : '未开通' }}</text></view>
            <view class="org-row"><text>本人订单分派</text><text class="org-tag">{{ mine.permissions.dispatch ? '已开通' : '未开通' }}</text></view>
            <view class="org-note">队长保留原有飞手接单能力；认证要求不变。权限调整请联系平台管理员，队长不能自行提升权限。</view>
          </view>
          <view class="org-card"><view class="org-row" @tap="roleSwitchOpen = true"><text>切换身份</text><text>›</text></view><view class="org-row" @tap="openHall"><text>进入接单大厅</text><text>›</text></view><view class="org-row" @tap="logout"><text>退出登录</text><text>›</text></view></view>
        </template>
      </template>
    </view>
    <view v-if="addOpen" class="org-mask" @tap="closeAdd">
      <view class="org-sheet" @tap.stop>
        <view class="org-card-title">新增组织飞手<text @tap="closeAdd">关闭</text></view>
        <view class="org-note">输入完整手机号，查找已注册且尚未归属组织的飞手。</view>
        <view class="org-search"><input v-model="phoneSearch" type="number" maxlength="11" placeholder="请输入11位手机号" /><button :disabled="mutating" @tap="searchMember">查找</button></view>
        <view v-for="candidate in candidates" :key="candidate.id" class="org-row"><text>{{ candidate.name }}</text><button :disabled="mutating" @tap="bindMember(candidate)">加入组织</button></view>
        <view v-if="searched && !candidates.length" class="org-empty">未找到可加入的飞手，请确认已注册、已绑定手机号且没有所属组织。</view>
      </view>
    </view>
    <view v-if="dispatchOrder" class="org-mask" @tap="closeDispatch">
      <view class="org-sheet" @tap.stop>
        <view class="org-card-title">分派订单<text @tap="closeDispatch">关闭</text></view>
        <view class="org-note">{{ dispatchOrder.location_name }} · 请选择已认证飞手</view>
        <scroll-view scroll-y style="height:300px">
          <view v-for="pilot in dispatchCandidates" :key="pilot.id" class="org-row"><text>{{ pilot.name }}</text><button :disabled="mutating" @tap="dispatch(pilot)">分派</button></view>
          <view v-if="!dispatchCandidates.length" class="org-empty">暂无可分派成员</view>
        </scroll-view>
      </view>
    </view>
    <OrganizationTabBar :current="tab" embedded @change="changeTab" />
    <RoleSwitcher v-model="roleSwitchOpen" />
  </view>
</template>
<script setup lang="ts">
import { computed, ref } from 'vue';
import { onLoad, onShow, onHide, onUnload, onPullDownRefresh, onReachBottom } from '@dcloudio/uni-app';
import OrganizationTabBar from '@/components/OrganizationTabBar.vue';
import RoleSwitcher from '@/components/RoleSwitcher.vue';
import { useAuthStore } from '@/stores/auth';
import { fullUrl } from '@/utils/request';
import { organizationRequest, orgMoney, orderStatusLabels, type OrganizationDashboard, type OrganizationMember, type OrganizationOrder, type OrganizationMine, type PageResult } from '@/utils/organization';
const auth = useAuthStore();
const titles: Record<string, string> = { overview: '总览', members: '成员管理', orders: '订单管理', mine: '我的' };
const tab = ref('overview');
const statusBarHeight = ref(uni.getSystemInfoSync().statusBarHeight || 20);
const mine = ref<OrganizationMine | null>(null);
const dashboard = ref<OrganizationDashboard | null>(null);
const members = ref<OrganizationMember[]>([]);
const orders = ref<OrganizationOrder[]>([]);
const total = ref(0), page = ref(1), keyword = ref(''), error = ref(''), loading = ref(false);
const roleSwitchOpen = ref(false), addOpen = ref(false), phoneSearch = ref(''), searched = ref(false), mutating = ref(false);
const candidates = ref<OrganizationMember[]>([]), dispatchCandidates = ref<OrganizationMember[]>([]);
const dispatchOrder = ref<OrganizationOrder | null>(null);
const orderFilter = ref('');
const filters = [{ key: '', label: '全部' }, { key: 'pending', label: '待作业' }, { key: 'working', label: '作业中' }, { key: 'worked', label: '已作业' }, { key: 'accepted', label: '已验收' }];
const orderGroups = [
  { key: 'pending', label: '待作业', states: ['pending_supplement', 'pending_confirm', 'pending_start', 'platform_guarantee'] },
  { key: 'working', label: '作业中 / 验收退回', states: ['working', 'acceptance_failed'] },
  { key: 'worked', label: '已作业 · 待验收', states: ['pending_acceptance'] },
  { key: 'accepted', label: '已验收', states: ['completed'] },
];
const countStates = (states: string[]) => (dashboard.value?.states || []).filter(item => states.includes(item.status)).reduce((sum, item) => sum + Number(item.count), 0);
const totalOrders = computed(() => (dashboard.value?.states || []).reduce((sum, item) => sum + Number(item.count), 0));
const acceptedAcreage = computed(() => Number(dashboard.value?.states.find(item => item.status === 'completed')?.acreage || 0).toFixed(0));
const markers = computed(() => (dashboard.value?.locations || []).map(location => ({ id: Number(location.id), latitude: Number(location.latitude), longitude: Number(location.longitude), width: 24, height: 30, callout: { content: location.name, display: 'ALWAYS', padding: 6, borderRadius: 6 } })));
const servicePercent = (acreage: number) => Math.round(Number(acreage) / Math.max(1, ...(dashboard.value?.services || []).map(item => Number(item.acreage))) * 100);
const approved = (member: OrganizationMember) => Number(member.certified) === 1 || member.certification_status === 'approved';
let requestId = 0;
let timer: ReturnType<typeof setInterval> | null = null;
onLoad(query => { if (query?.tab && titles[query.tab]) tab.value = query.tab; });
onShow(() => { load(); stopTimer(); timer = setInterval(() => { if (!loading.value && !mutating.value && !addOpen.value && !dispatchOrder.value && tab.value === 'overview') load(false, true); }, 15000); });
function stopTimer() { if (timer) clearInterval(timer); timer = null; }
onHide(stopTimer); onUnload(() => { stopTimer(); requestId++; });
onPullDownRefresh(async () => { try { await load(); } finally { uni.stopPullDownRefresh(); } });
onReachBottom(loadMore);
function reportError(e: unknown) {
  const err = e as Error & { code?: number };
  error.value = err.message || '请求失败，请重试';
  if ([401, 40101, 403, 40300].includes(err.code || 0)) {
    mine.value = null; dashboard.value = null; members.value = []; orders.value = [];
    auth.isCaptain = false; auth.organization = null; dispatchOrder.value = null; candidates.value = [];
  }
}
async function load(more = false, silent = false) {
  const sequence = ++requestId;
  const currentTab = tab.value;
  const nextPage = more ? page.value + 1 : 1;
  if (!silent) loading.value = true;
  error.value = '';
  try {
    auth.restoreFromStorage();
    if (!auth.token || !auth.isOrganizationRole) {
      mine.value = null; error.value = '请先切换至服务组织身份'; return;
    }
    const info = await organizationRequest<OrganizationMine>('/mine');
    if (sequence !== requestId) return;
    mine.value = info;
    if (currentTab === 'overview') {
      const data = await organizationRequest<OrganizationDashboard>('/dashboard');
      if (sequence === requestId) dashboard.value = data;
    } else if (currentTab === 'members' || currentTab === 'orders') {
      const query = `?page=${nextPage}&pageSize=20&keyword=${encodeURIComponent(keyword.value)}${currentTab === 'orders' ? '&status=' + orderFilter.value : ''}`;
      if (currentTab === 'members') {
        const result = await organizationRequest<PageResult<OrganizationMember>>('/members' + query);
        if (sequence !== requestId) return;
        members.value = more ? [...members.value, ...result.list] : result.list; total.value = result.total;
      } else {
        const result = await organizationRequest<PageResult<OrganizationOrder>>('/orders' + query);
        if (sequence !== requestId) return;
        orders.value = more ? [...orders.value, ...result.list] : result.list; total.value = result.total;
      }
      page.value = nextPage;
    }
  } catch (e) { if (sequence === requestId) reportError(e); }
  finally { if (sequence === requestId) loading.value = false; }
}
function changeTab(next: string) { if (!titles[next]) return; tab.value = next; keyword.value = ''; total.value = 0; page.value = 1; members.value = []; orders.value = []; uni.pageScrollTo({ scrollTop: 0, duration: 0 }); load(); }
function loadMore() { if (loading.value || !['members', 'orders'].includes(tab.value)) return; if ((tab.value === 'members' ? members.value.length : orders.value.length) < total.value) load(true); }
function setOrderFilter(key: string) { orderFilter.value = key; load(); }
function openOrderGroup(key: string) { orderFilter.value = key; changeTab('orders'); }
function openMember(id: number) { uni.navigateTo({ url: `/pages/organization/detail?type=member&id=${id}` }); }
function openOrder(id: string) { uni.navigateTo({ url: `/pages/organization/detail?type=order&id=${encodeURIComponent(id)}` }); }
function openMemberLocation(e: { detail: { markerId: number } }) { openMember(e.detail.markerId); }
function call(phone?: string) { if (phone) uni.makePhoneCall({ phoneNumber: phone }); }
function openHall() { uni.navigateTo({ url: '/pages/pilot/hall/index' }); }
function closeAdd() { if (!mutating.value) { addOpen.value = false; candidates.value = []; searched.value = false; } }
function closeDispatch() { if (!mutating.value) dispatchOrder.value = null; }
async function action(fn: () => Promise<void>) {
  if (mutating.value) return;
  mutating.value = true;
  try { await fn(); }
  catch (e) { reportError(e); uni.showToast({ title: (e as Error).message.slice(0, 32), icon: 'none' }); }
  finally { mutating.value = false; }
}
async function searchMember() {
  if (!/^1\d{10}$/.test(phoneSearch.value)) return uni.showToast({ title: '请输入完整手机号', icon: 'none' });
  await action(async () => { candidates.value = []; searched.value = false; candidates.value = await organizationRequest<OrganizationMember[]>('/member-search?phone=' + encodeURIComponent(phoneSearch.value)); searched.value = true; });
}
function bindMember(member: OrganizationMember) {
  uni.showModal({ title: '确认加入组织', content: `将 ${member.name} 加入 ${mine.value?.organization.name}？`, success: r => {
    if (r.confirm) action(async () => {
      await organizationRequest('/members', { method: 'POST', data: { pilot_id: member.id } });
      addOpen.value = false; candidates.value = []; searched.value = false;
      await load(); uni.showToast({ title: '已加入组织', icon: 'success' });
    });
  } });
}
async function openDispatch(order: OrganizationOrder) {
  await action(async () => {
    const all: OrganizationMember[] = [];
    let nextPage = 1, memberTotal = 1;
    while (all.length < memberTotal) {
      const result = await organizationRequest<PageResult<OrganizationMember>>(`/members?page=${nextPage++}&pageSize=100`);
      all.push(...result.list); memberTotal = result.total;
      if (!result.list.length) break;
    }
    dispatchCandidates.value = all.filter(p => Number(p.id) !== Number(mine.value?.captain.id) && Number(p.status) === 1 && approved(p));
    dispatchOrder.value = order;
  });
}
function dispatch(member: OrganizationMember) {
  const order = dispatchOrder.value;
  if (!order) return;
  uni.showModal({ title: '确认分派', content: `将该订单交给 ${member.name} 执行？分派后本人不能再执行该订单。`, success: r => {
    if (r.confirm) action(async () => {
      await organizationRequest(`/orders/${encodeURIComponent(order.id)}/dispatch`, { method: 'POST', data: { pilot_id: member.id } });
      dispatchOrder.value = null; await load(); uni.showToast({ title: '分派成功', icon: 'success' });
    });
  } });
}
function editNickname() { uni.showModal({ title: '修改昵称', editable: true, content: auth.me?.nickname || '', success: async result => { if (result.confirm && result.content?.trim()) { if (await auth.updateProfile({ nickname: result.content.trim() })) load(); } } }); }
function logout() { uni.showModal({ title: '退出登录', content: '确认退出当前账号？', success: result => { if (result.confirm) auth.logout(); } }); }
</script>
<style scoped>
.org-page { min-height:100vh; background:#f2f7f4; color:#183d2c; padding-bottom:calc(136rpx + env(safe-area-inset-bottom)); }
.org-hero { background:linear-gradient(120deg,#096744,#14a66b); padding:32rpx 32rpx 60rpx; color:white; }
.org-topline { display:flex; justify-content:space-between; font-size:24rpx; color:#c8eadb; }
.org-name { font-size:44rpx; font-weight:700; margin:18rpx 0; word-break:break-all; }
.org-hero-bottom { display:flex; justify-content:space-between; align-items:center; font-size:24rpx; }
.org-hero-bottom button { margin:0; color:#fff; background:rgba(255,255,255,.18); border:1rpx solid rgba(255,255,255,.3); padding:0 22rpx; }
.org-content { padding:0 24rpx; margin-top:-28rpx; position:relative; }
.org-card { border:1rpx solid #e7efea; background:white; border-radius:24rpx; padding:28rpx; margin-bottom:20rpx; box-shadow:0 3rpx 8rpx rgba(26,66,46,.03); }
.org-card-title { display:flex; justify-content:space-between; align-items:center; gap:12rpx; font-weight:600; font-size:28rpx; margin-bottom:22rpx; }
.org-card-title > text { font-size:22rpx; color:#168653; font-weight:400; }
.org-metrics { display:grid; grid-template-columns:repeat(2,1fr); gap:16rpx; }
.org-metrics view { background:#f5f9f7; border-radius:16rpx; padding:24rpx 12rpx; text-align:center; }
.org-metrics text { display:block; font-size:38rpx; font-weight:700; }
.org-metrics label { color:#82968b; font-size:22rpx; }
.org-row { display:flex; justify-content:space-between; align-items:center; gap:18rpx; padding:18rpx 0; font-size:26rpx; border-bottom:1rpx solid #f1f5f2; }
.org-row > text:last-child { text-align:right; overflow-wrap:anywhere; }
.org-row:last-child { border-bottom:0; }
.org-dot { display:inline-block; height:12rpx; width:12rpx; border-radius:50%; background:#2ab779; margin-right:12rpx; }
.org-dot.pending { background:#528fea; }.org-dot.worked { background:#e7aa31; }.org-dot.accepted { background:#20533e; }
.org-finance { display:grid; grid-template-columns:1fr 1fr; gap:20rpx; }
.org-finance label { display:block; color:#80948a; font-size:22rpx; }.org-finance text { font-size:32rpx; font-weight:700; line-height:2; overflow-wrap:anywhere; }
.org-note { color:#83998c; font-size:22rpx; line-height:1.7; margin-top:6rpx; }
.org-service-row { display:flex; gap:16rpx; align-items:center; font-size:22rpx; margin:22rpx 0; }.org-service-row > text:first-child { width:88rpx; }.org-service-row > text:last-child { width:120rpx; text-align:right; color:#83998c; }
.org-bar { flex:1; height:10rpx; border-radius:10rpx; background:#ecf3ee; overflow:hidden; }.org-bar view { background:#21b578; height:100%; }
.org-map { width:100%; height:360rpx; border-radius:16rpx; }
.org-toolbar { background:white; padding:24rpx; border-radius:20rpx; display:flex; justify-content:space-between; align-items:center; gap:12rpx; margin-bottom:18rpx; }
.org-section-title { display:block; font-size:30rpx; font-weight:600; }
button { background:#128653; color:#fff; font-size:24rpx; line-height:64rpx; border-radius:12rpx; margin:0; padding:0 22rpx; white-space:nowrap; } button::after { border:0; } button:active { opacity:.8; }
.org-search { display:flex; align-items:center; gap:12rpx; margin:20rpx 0; }.org-search input { flex:1; min-width:0; height:72rpx; border-radius:14rpx; padding:0 20rpx; background:white; border:1rpx solid #e2ebe6; font-size:24rpx; }
.org-member { display:flex; align-items:center; gap:20rpx; }.org-avatar { width:80rpx; height:80rpx; border-radius:50%; flex-shrink:0; }.org-avatar-text { text-align:center; line-height:80rpx; background:#e0f0e7; color:#198251; }
.org-member-info { flex:1; min-width:0; }.org-member-name { font-size:28rpx; font-weight:600; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; }
.org-tag { display:inline-block; font-size:20rpx; color:#15834f; background:#eaf6ef; padding:5rpx 10rpx; border-radius:8rpx; font-weight:400; white-space:nowrap; }.org-tag.muted { color:#8e8a75; background:#f4f1e8; }
.org-detail-link { font-size:22rpx; text-align:right; color:#83998c; margin-top:18rpx; }
.org-filter-scroll { width:100%; }.org-filters { display:flex; gap:12rpx; white-space:nowrap; padding:4rpx 0 12rpx; }.org-filters view { display:inline-block; padding:14rpx 22rpx; border-radius:12rpx; background:white; font-size:24rpx; }.org-filters .selected { background:#158653; color:white; }
.org-order-title { flex:1; min-width:0; overflow:hidden; text-overflow:ellipsis; white-space:nowrap; color:#183d2c !important; font-size:28rpx !important; font-weight:600 !important; }
.org-order-actions { display:flex; justify-content:flex-end; gap:16rpx; margin-top:18rpx; }.secondary { background:#edf5f0; color:#168451; }
.org-error { padding:24rpx; background:#fff1ed; color:#a45233; border-radius:16rpx; font-size:24rpx; margin-bottom:20rpx; }
.org-empty { padding:40rpx 20rpx; color:#8b9b91; font-size:24rpx; text-align:center; line-height:1.8; }
.org-more { background:#e8f2eb; color:#528169; margin:20rpx auto; }
.org-mask { position:fixed; inset:0; background:rgba(12,36,24,.45); display:flex; align-items:flex-end; z-index:120; }
.org-sheet { width:100%; padding:32rpx 28rpx calc(32rpx + env(safe-area-inset-bottom)); background:white; border-radius:28rpx 28rpx 0 0; }
</style>
