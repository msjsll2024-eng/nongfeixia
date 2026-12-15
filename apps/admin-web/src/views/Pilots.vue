<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div>
        <div class="page-title">飞手管理</div>
        <div class="page-sub">维护飞手基础资料、组织信息、认证资料与业务状态</div>
      </div>
      <el-button type="primary" :icon="Plus" @click="openForm()">新增飞手</el-button>
    </div>

    <div class="card mb-20">
      <el-form :inline="true" :model="query">
        <el-form-item label="关键字">
          <el-input v-model="query.keyword" placeholder="姓名/组织/标签/手机号" clearable style="width:260px" @keyup.enter="load(1)" />
        </el-form-item>
        <el-form-item label="类型">
          <el-select v-model="query.type" placeholder="全部" clearable style="width:160px" @change="load(1)">
            <el-option v-for="item in pilotTypeOptions" :key="item.value" :label="item.label" :value="item.value" />
          </el-select>
        </el-form-item>
        <el-form-item label="所属组织">
          <el-select v-model="query.org_id" placeholder="全部组织" clearable filterable style="width:180px" @change="load(1)">
            <el-option v-for="o in orgOptions" :key="o.id" :label="o.name" :value="o.id" />
          </el-select>
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.status" placeholder="全部" clearable style="width:130px" @change="load(1)">
            <el-option label="启用" :value="1" />
            <el-option label="停用" :value="0" />
          </el-select>
        </el-form-item>
        <el-form-item>
          <el-button type="primary" @click="load(1)">查询</el-button>
          <el-button @click="reset">重置</el-button>
        </el-form-item>
      </el-form>
    </div>

    <div class="card">
      <el-table :data="list" style="width:100%" :loading="loading">
        <el-table-column label="头像" width="78">
          <template #default="{ row }">
            <el-avatar :size="42" :src="fullUrl(row.avatar)">{{ row.name?.[0] || 'F' }}</el-avatar>
          </template>
        </el-table-column>
        <el-table-column label="飞手" min-width="180">
          <template #default="{ row }">
            <div class="pilot-name-cell">
              <div class="main">{{ row.name || '-' }}</div>
              <div class="sub">ID: {{ row.id }} <span v-if="row.external_id">· {{ row.external_id }}</span></div>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="类型" width="120">
          <template #default="{ row }">
            <el-tag :type="typeTag(row.type)" size="small">{{ typeLabel(row.type) }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="认证状态" width="130">
          <template #default="{ row }">
            <el-tag :type="certStatusTag(row.certification_status, row.certified)" size="small">
              {{ certStatusLabel(row.certification_status, row.certified) }}
            </el-tag>
          </template>
        </el-table-column>
        <el-table-column label="所属组织" min-width="170" show-overflow-tooltip>
          <template #default="{ row }">
            <span v-if="row.pilot_organization_name">{{ row.pilot_organization_name }}</span>
            <span v-else style="color:#94a3b8">{{ row.organization || '无组织' }}</span>
          </template>
        </el-table-column>
        <el-table-column prop="phone" label="联系电话" width="140" />
        <el-table-column prop="age" label="年龄" width="72" />
        <el-table-column prop="experience_years" label="经验(年)" width="90" />
        <el-table-column prop="rating" label="评分" width="86">
          <template #default="{ row }"><span class="score-text">★ {{ row.rating || '—' }}</span></template>
        </el-table-column>
        <el-table-column prop="order_count" label="订单数" width="90" align="right" />
        <el-table-column label="VIP" width="80">
          <template #default="{ row }">
            <el-tag v-if="Number(row.is_vip) === 1" type="warning" effect="dark" size="small">VIP</el-tag>
            <span v-else style="color:#94a3b8">-</span>
          </template>
        </el-table-column>
        <el-table-column label="状态" width="88">
          <template #default="{ row }">
            <el-tag :type="Number(row.status)===1?'success':'info'" size="small">{{ Number(row.status)===1?'启用':'停用' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="标签" min-width="160">
          <template #default="{ row }">
            <div class="tag-wrap">
              <el-tag size="small" effect="plain" v-for="(t, i) in parseTags(row.tags)" :key="i">{{ t }}</el-tag>
            </div>
          </template>
        </el-table-column>
        <el-table-column label="创建时间" width="164">
          <template #default="{ row }">{{ fmt(row.created_at) }}</template>
        </el-table-column>
        <el-table-column label="操作" width="230" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openForm(row)">编辑</el-button>
            <el-button link type="primary" size="small" @click="toggleVip(row)">{{ Number(row.is_vip) === 1 ? '取消VIP' : '设为VIP' }}</el-button>
            <el-popconfirm title="确认删除该飞手？删除后将清除该飞手的所有微信授权、openid 等关联数据。" @confirm="remove(row)">
              <template #reference><el-button link type="danger" size="small">删除</el-button></template>
            </el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
      <div class="pager">
        <el-pagination
          layout="total, sizes, prev, pager, next, jumper"
          background
          :current-page="query.page"
          :page-size="query.pageSize"
          :total="total"
          @current-change="load"
          @size-change="(s)=>{query.pageSize=s; load(1);}"
        />
      </div>
    </div>

    <el-drawer v-model="formOpen" direction="rtl" size="900px" :title="(editId ? '编辑' : '新增') + '飞手'" class="pilot-drawer">
      <div class="pilot-dialog-shell">
        <div class="pilot-cover">
          <div class="cover-left">
            <div class="cover-badge">{{ editId ? '编辑模式' : '新增模式' }}</div>
            <div class="cover-title">{{ form.name || '飞手资料维护' }}</div>
            <div class="cover-sub">{{ certStatusLabel(form.certification_status, form.certified) }} · {{ typeLabel(form.type) }}</div>
          </div>
          <div class="cover-right">
            <el-avatar :size="72" :src="fullUrl(form.avatar)">{{ form.name?.[0] || 'F' }}</el-avatar>
          </div>
        </div>

        <el-form ref="formRef" :model="form" :rules="rules" label-position="top" class="pilot-form">
          <div class="form-section">
            <div class="section-head">
              <div class="section-title">基础信息</div>
              <div class="section-sub">头像、姓名、类型、性别、电话等核心资料</div>
            </div>
            <div class="form-grid form-grid-3">
              <el-form-item label="头像">
                <el-upload class="avatar-uploader" :http-request="uploadAvatar" :show-file-list="false" accept="image/*">
                  <div class="avatar-box">
                    <el-avatar :size="92" :src="fullUrl(form.avatar)">{{ form.name?.[0] || 'F' }}</el-avatar>
                    <div class="avatar-tip">上传头像</div>
                  </div>
                </el-upload>
              </el-form-item>
              <el-form-item label="姓名" prop="name">
                <el-input v-model="form.name" placeholder="请输入飞手姓名" />
              </el-form-item>
              <el-form-item label="飞手类型" prop="type">
                <el-select v-model="form.type" style="width:100%">
                  <el-option v-for="item in pilotTypeOptions" :key="item.value" :label="item.label" :value="item.value" />
                </el-select>
              </el-form-item>
              <el-form-item label="性别">
                <el-select v-model="form.gender" style="width:100%">
                  <el-option label="未知" :value="0" />
                  <el-option label="男" :value="1" />
                  <el-option label="女" :value="2" />
                </el-select>
              </el-form-item>
              <el-form-item label="联系电话">
                <el-input v-model="form.phone" placeholder="请输入手机号" />
              </el-form-item>
            </div>
          </div>

          <div class="form-section">
            <div class="section-head">
              <div class="section-title">组织与位置</div>
              <div class="section-sub">组织归属、地区备注与标签</div>
            </div>
            <div class="form-grid form-grid-3">
              <el-form-item label="所属组织">
                <el-select v-model="form.pilot_organization_id" placeholder="可为空" clearable filterable style="width:100%">
                  <el-option v-for="o in orgOptions" :key="o.id" :label="o.name" :value="o.id" />
                </el-select>
              </el-form-item>
              <el-form-item label="组织备注">
                <el-input v-model="form.organization" placeholder="组织名称补充或备注" />
              </el-form-item>
              <el-form-item label="常驻地区">
                <el-input v-model="form.certification_region" placeholder="例如：海南省 海口市 美兰区" />
              </el-form-item>
              <el-form-item label="标签">
                <el-select
                  v-model="form.tagArr"
                  multiple
                  filterable
                  allow-create
                  default-first-option
                  style="width:100%"
                  placeholder="回车新增或选择"
                >
                  <el-option v-for="item in tagOptions" :key="item" :label="item" :value="item" />
                </el-select>
              </el-form-item>
            </div>
          </div>

          <div class="form-section">
            <div class="section-head">
              <div class="section-title">认证资料</div>
              <div class="section-sub">按数据库字段维护认证状态、证书与身份证图片</div>
            </div>
            <div class="form-grid form-grid-4 compact-grid">
              <el-form-item label="认证标记">
                <el-switch v-model="form.certified" :active-value="1" :inactive-value="0" />
              </el-form-item>
              <el-form-item label="认证状态">
                <el-select v-model="form.certification_status" style="width:100%">
                  <el-option label="未提交" value="none" />
                  <el-option label="审核中" value="pending" />
                  <el-option label="已通过" value="approved" />
                  <el-option label="已驳回" value="rejected" />
                </el-select>
              </el-form-item>
              <el-form-item label="申请方式">
                <el-select v-model="form.certification_apply_mode" style="width:100%">
                  <el-option label="无" value="none" />
                  <el-option label="自行认证" value="self" />
                  <el-option label="协助认证" value="assist" />
                </el-select>
              </el-form-item>
              <el-form-item label="认证备注">
                <el-input v-model="form.certification_note" placeholder="审核说明 / 备注" />
              </el-form-item>
            </div>

            <div class="cert-card">
              <div class="cert-grid">
                <div v-for="group in certGroups" :key="group.value" class="cert-panel">
                  <div class="cert-panel-title">{{ group.label }}</div>
                  <div class="cert-panel-list">
                    <div v-for="item in certItems(group.value)" :key="item.url" class="cert-thumb">
                      <el-image :src="fullUrl(item.url)" :preview-src-list="[fullUrl(item.url)]" fit="cover" class="thumb-img" />
                      <div class="thumb-mask">
                        <el-button link type="danger" size="small" @click="removeCert(item.url)">删除</el-button>
                      </div>
                    </div>
                    <el-upload :http-request="(opt:any)=>uploadCert(opt, group.value)" :show-file-list="false" accept="image/*">
                      <div class="cert-upload">
                        <el-icon><Plus /></el-icon>
                        <span>上传</span>
                        <b>{{ group.label }}</b>
                      </div>
                    </el-upload>
                  </div>
                </div>
              </div>

              <div class="idcard-grid">
                <div class="idcard-box">
                  <div class="mini-title">身份证人像面</div>
                  <el-upload :http-request="(opt:any)=>uploadIdCard(opt, 'front')" :show-file-list="false" accept="image/*">
                    <div class="doc-upload-box">
                      <el-image v-if="form.id_card_front" :src="fullUrl(form.id_card_front)" fit="cover" class="doc-img" />
                      <div v-else class="doc-empty"><el-icon><Plus /></el-icon><span>上传正面</span></div>
                    </div>
                  </el-upload>
                </div>
                <div class="idcard-box">
                  <div class="mini-title">身份证国徽面</div>
                  <el-upload :http-request="(opt:any)=>uploadIdCard(opt, 'back')" :show-file-list="false" accept="image/*">
                    <div class="doc-upload-box">
                      <el-image v-if="form.id_card_back" :src="fullUrl(form.id_card_back)" fit="cover" class="doc-img" />
                      <div v-else class="doc-empty"><el-icon><Plus /></el-icon><span>上传反面</span></div>
                    </div>
                  </el-upload>
                </div>
              </div>
            </div>
          </div>

          <div class="form-section">
            <div class="section-head">
              <div class="section-title">业务信息</div>
              <div class="section-sub">评分、经验、VIP、状态与简介</div>
            </div>
            <div class="form-grid form-grid-4 compact-grid">
              <el-form-item label="年龄">
                <el-input-number v-model="form.age" :min="16" :max="80" style="width:100%" />
              </el-form-item>
              <el-form-item label="经验(年)">
                <el-input-number v-model="form.experience_years" :min="0" :max="50" style="width:100%" />
              </el-form-item>
              <el-form-item label="评分">
                <el-input v-model="form.rating" placeholder="例如 4.8" />
              </el-form-item>
              <el-form-item label="VIP">
                <el-switch v-model="form.is_vip" :active-value="1" :inactive-value="0" />
              </el-form-item>
              <el-form-item label="状态">
                <el-switch v-model="form.status" :active-value="1" :inactive-value="0" />
              </el-form-item>
              <el-form-item label="简介/副标题" class="span-2">
                <el-input v-model="form.subtitle" placeholder="首页卡片展示文案" />
              </el-form-item>
              <el-form-item label="个人简介" class="span-2">
                <el-input v-model="form.certification_intro" type="textarea" :rows="4" placeholder="飞手介绍、擅长作物、作业经验等" />
              </el-form-item>
            </div>
          </div>

          <div class="drawer-footer" style="margin:0 -40px; padding-left:40px; padding-right:40px;">
            <el-button @click="formOpen = false">取消</el-button>
            <el-button type="primary" @click="submit">确认保存</el-button>
          </div>
        </el-form>
      </div>
    </el-drawer>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue';
import { ElMessage, FormInstance } from 'element-plus';
import { Plus } from '@element-plus/icons-vue';
import { PilotsApi, PilotOrganizationsApi, UploadApi } from '@/api';
import { formatDate as fmt, fullUrl } from '@/utils/common';

const pilotTypeOptions = [
  { label: '平台飞手', value: 'platformPilot' },
  { label: '社会飞手', value: 'socialPilot' },
  { label: '合作组织飞手', value: 'orgPilot' },
];

const certGroups = [
  { label: 'CAAC 证书', value: 'caac' },
  { label: '大疆 OTC 证书', value: 'djisdk' },
  { label: '其他辅助类证书', value: 'other' },
];

const query = reactive({ page: 1, pageSize: 10, keyword: '', type: '', status: '', org_id: '' });
const list = ref<any[]>([]);
const total = ref(0);
const loading = ref(false);
const formOpen = ref(false);
const editId = ref<number | string | null>(null);
const formRef = ref<FormInstance>();
const orgOptions = ref<any[]>([]);

const blankForm = () => ({
  external_id: '',
  avatar: '',
  name: '',
  type: 'socialPilot',
  organization: '',
  pilot_organization_id: null,
  phone: '',
  certified: 0,
  certificates: [] as any[],
  age: null as number | null,
  experience_years: 0,
  rating: '4.8',
  latitude: '',
  longitude: '',
  subtitle: '',
  tagArr: [] as string[],
  status: 1,
  is_vip: 0,
  gender: 0,
  certification_apply_mode: 'none',
  certification_status: 'none',
  certification_note: '',
  certification_submitted_at: '',
  certification_reviewed_at: '',
  certification_region: '',
  certification_intro: '',
  id_card_front: '',
  id_card_back: '',
  wechat_openid: '',
  wechat_unionid: '',
  first_login_at: '',
  last_login_at: '',
  login_count: 0,
  created_at: 0,
  updated_at: 0,
});

const form = reactive<any>(blankForm());
const rules = {
  name: [{ required: true, message: '请填写姓名', trigger: 'blur' }],
  type: [{ required: true, message: '请选择飞手类型', trigger: 'change' }],
};

const tagOptions = computed(() => {
  const s = new Set<string>();
  list.value.forEach((row) => parseTags(row.tags).forEach((t: string) => s.add(t)));
  (form.tagArr || []).forEach((t: string) => s.add(t));
  return [...s];
});

function parseTags(t: any) {
  try {
    const arr = typeof t === 'string' ? JSON.parse(t || '[]') : t;
    return Array.isArray(arr) ? arr : [];
  } catch { return []; }
}

function parseCerts(c: any) {
  try {
    const arr = typeof c === 'string' ? JSON.parse(c || '[]') : c;
    return Array.isArray(arr) ? arr : [];
  } catch { return []; }
}

function resetForm() {
  Object.assign(form, blankForm());
}

function fillForm(row: any) {
  Object.assign(form, {
    external_id: row?.external_id || '',
    avatar: row?.avatar || '',
    name: row?.name || '',
    type: row?.type || 'socialPilot',
    organization: row?.organization || '',
    pilot_organization_id: row?.pilot_organization_id || null,
    phone: row?.phone || '',
    certified: Number(row?.certified || 0),
    certificates: parseCerts(row?.certificates),
    age: row?.age ?? null,
    experience_years: row?.experience_years ?? 0,
    rating: row?.rating || '4.8',
    latitude: row?.latitude ?? '',
    longitude: row?.longitude ?? '',
    subtitle: row?.subtitle || '',
    tagArr: parseTags(row?.tags),
    status: row?.status ?? 1,
    is_vip: Number(row?.is_vip || 0),
    gender: Number(row?.gender || 0),
    certification_apply_mode: row?.certification_apply_mode || 'none',
    certification_status: row?.certification_status || (Number(row?.certified || 0) === 1 ? 'approved' : 'none'),
    certification_note: row?.certification_note || '',
    certification_submitted_at: row?.certification_submitted_at || '',
    certification_reviewed_at: row?.certification_reviewed_at || '',
    certification_region: row?.certification_region || '',
    certification_intro: row?.certification_intro || '',
    id_card_front: row?.id_card_front || '',
    id_card_back: row?.id_card_back || '',
    wechat_openid: row?.wechat_openid || '',
    wechat_unionid: row?.wechat_unionid || '',
    first_login_at: row?.first_login_at || '',
    last_login_at: row?.last_login_at || '',
    login_count: Number(row?.login_count || 0),
    created_at: row?.created_at || 0,
    updated_at: row?.updated_at || 0,
  });
}

async function loadOrgs() {
  try {
    const r = await PilotOrganizationsApi.all();
    orgOptions.value = Array.isArray(r) ? r : [];
  } catch {
    orgOptions.value = [];
  }
}

async function load(page = query.page) {
  query.page = page;
  loading.value = true;
  try {
    const r = await PilotsApi.list({
      page: query.page,
      pageSize: query.pageSize,
      keyword: query.keyword,
      type: query.type || undefined,
      status: query.status === '' ? undefined : query.status,
      org_id: query.org_id || undefined,
    });
    list.value = r.list || [];
    total.value = r.total || 0;
  } finally {
    loading.value = false;
  }
}

function reset() {
  query.keyword = '';
  query.type = '';
  query.status = '';
  query.org_id = '';
  load(1);
}

function typeLabel(t: string) {
  return t === 'platformPilot' ? '平台飞手' : t === 'orgPilot' ? '合作组织飞手' : '社会飞手';
}

function typeTag(t: string) {
  return t === 'platformPilot' ? 'success' : t === 'orgPilot' ? 'warning' : 'primary';
}

function certStatusLabel(status: string, certified?: number) {
  if (Number(certified || 0) === 1) return '已认证';
  if (status === 'pending') return '审核中';
  if (status === 'approved') return '已通过';
  if (status === 'rejected') return '已驳回';
  return '未提交';
}

function certStatusTag(status: string, certified?: number) {
  if (Number(certified || 0) === 1 || status === 'approved') return 'success';
  if (status === 'pending') return 'warning';
  if (status === 'rejected') return 'danger';
  return 'info';
}

function certItems(type: string) {
  return (form.certificates || []).filter((item: any) => item.type === type && item.url);
}

async function openForm(row?: any) {
  resetForm();
  editId.value = row?.id || null;
  if (editId.value) {
    const detail = await PilotsApi.detail(editId.value);
    fillForm(detail || row || {});
  } else {
    fillForm({});
  }
  formOpen.value = true;
}

async function uploadAvatar({ file }: any) {
  const d = await UploadApi.upload(file, 'avatars');
  form.avatar = d.url;
  ElMessage.success('头像上传成功');
}

async function uploadCert({ file }: any, type: string) {
  const d = await UploadApi.upload(file, 'certificates');
  form.certificates.push({ type, url: d.url, name: file?.name || '' });
  ElMessage.success('证书上传成功');
}

async function uploadIdCard({ file }: any, side: 'front' | 'back') {
  const d = await UploadApi.upload(file, 'certificates');
  if (side === 'front') form.id_card_front = d.url;
  else form.id_card_back = d.url;
  ElMessage.success('身份证上传成功');
}

function removeCert(url: string) {
  form.certificates = (form.certificates || []).filter((item: any) => item.url !== url);
}

function cleanNumber(val: any) {
  return val === '' || val === null || val === undefined ? null : Number(val);
}

async function submit() {
  await formRef.value?.validate();
  const payload = {
    ...form,
    tags: form.tagArr || [],
    certificates: form.certificates || [],
    certified: Number(form.certified || 0),
    is_vip: Number(form.is_vip || 0),
    status: Number(form.status || 0),
    gender: Number(form.gender || 0),
    age: cleanNumber(form.age),
    experience_years: cleanNumber(form.experience_years) ?? 0,
    latitude: cleanNumber(form.latitude),
    longitude: cleanNumber(form.longitude),
    login_count: cleanNumber(form.login_count) ?? 0,
    certification_submitted_at: cleanNumber(form.certification_submitted_at),
    certification_reviewed_at: cleanNumber(form.certification_reviewed_at),
    first_login_at: cleanNumber(form.first_login_at),
    last_login_at: cleanNumber(form.last_login_at),
  };
  if (editId.value) await PilotsApi.update(editId.value, payload);
  else await PilotsApi.create(payload);
  ElMessage.success('保存成功');
  formOpen.value = false;
  load();
}

async function toggleVip(row: any) {
  await PilotsApi.update(row.id, { is_vip: Number(row.is_vip) === 1 ? 0 : 1 });
  ElMessage.success('已更新');
  load();
}

async function remove(row: any) {
  await PilotsApi.remove(row.id);
  ElMessage.success('已删除');
  load();
}

onMounted(() => {
  loadOrgs();
  load();
});
</script>

<style lang="scss" scoped>
.pager { padding-top: 16px; display: flex; justify-content: flex-end; }
.pilot-name-cell .main { font-size: 14px; font-weight: 700; color: #0f172a; }
.pilot-name-cell .sub { margin-top: 4px; font-size: 12px; color: #94a3b8; }
.score-text { color: #f59e0b; font-weight: 700; }
.tag-wrap { display: flex; gap: 6px; flex-wrap: wrap; }

.pilot-drawer {
  :deep(.el-drawer__header) {
    padding: 22px 28px 0;
  }
  :deep(.el-drawer__body) {
    padding: 18px 28px 10px;
    background: linear-gradient(180deg, #f8fafc 0%, #ffffff 100%);
  }
}

.pilot-dialog-shell { display: flex; flex-direction: column; gap: 18px; }
.pilot-cover {
  padding: 22px 24px;
  border-radius: 24px;
  background: linear-gradient(135deg, #f0fdf4 0%, #ecfeff 55%, #ffffff 100%);
  border: 1px solid rgba(16, 185, 129, 0.14);
  display: flex;
  align-items: center;
  justify-content: space-between;
}
.cover-badge {
  display: inline-flex;
  padding: 6px 12px;
  border-radius: 999px;
  background: rgba(15, 118, 110, 0.08);
  color: #0f766e;
  font-size: 12px;
  font-weight: 700;
}
.cover-title {
  margin-top: 10px;
  font-size: 24px;
  font-weight: 800;
  color: #0f172a;
}
.cover-sub {
  margin-top: 6px;
  color: #475569;
  font-size: 14px;
}

.pilot-form { display: flex; flex-direction: column; gap: 18px; }
.form-section {
  padding: 22px 22px 18px;
  border-radius: 24px;
  background: #fff;
  box-shadow: 0 10px 30px rgba(15, 23, 42, 0.04);
  border: 1px solid #eef2f7;
}
.section-head {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 12px;
  margin-bottom: 18px;
}
.section-title {
  font-size: 18px;
  font-weight: 800;
  color: #111827;
}
.section-sub {
  font-size: 13px;
  color: #94a3b8;
}

.form-grid {
  display: grid;
  gap: 16px 18px;
}
.form-grid-3 { grid-template-columns: repeat(3, minmax(0, 1fr)); }
.form-grid-4 { grid-template-columns: repeat(4, minmax(0, 1fr)); }
.compact-grid :deep(.el-form-item) { margin-bottom: 0; }
.span-2 { grid-column: span 2; }

.avatar-uploader {
  width: 100%;
  :deep(.el-upload) { width: 100%; }
}
.avatar-box {
  height: 144px;
  border-radius: 20px;
  border: 1px dashed #cbd5e1;
  background: linear-gradient(180deg, #f8fafc 0%, #f1f5f9 100%);
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 10px;
  cursor: pointer;
}
.avatar-tip { font-size: 13px; color: #64748b; font-weight: 600; }

.cert-card {
  padding: 18px;
  border-radius: 22px;
  background: #f8fafc;
}
.cert-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 16px;
}
.cert-panel {
  padding: 16px;
  border-radius: 20px;
  background: #fff;
  border: 1px solid #e5e7eb;
}
.cert-panel-title {
  font-size: 14px;
  font-weight: 700;
  color: #1f2937;
  margin-bottom: 12px;
}
.cert-panel-list {
  display: flex;
  gap: 12px;
  flex-wrap: wrap;
}
.cert-thumb {
  position: relative;
  width: 92px;
  height: 92px;
  border-radius: 16px;
  overflow: hidden;
  border: 1px solid #e5e7eb;
}
.thumb-img { width: 92px; height: 92px; }
.thumb-mask {
  position: absolute;
  inset: auto 0 0 0;
  display: flex;
  justify-content: center;
  background: rgba(255, 255, 255, 0.92);
}
.cert-upload {
  width: 118px;
  height: 118px;
  border: 1px dashed #cbd5e1;
  border-radius: 18px;
  background: #fff;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 8px;
  color: #64748b;
  cursor: pointer;
  b { color: #111827; font-weight: 700; }
}
.idcard-grid {
  margin-top: 18px;
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 16px;
}
.idcard-box {
  padding: 16px;
  border-radius: 20px;
  background: #fff;
  border: 1px solid #e5e7eb;
}
.mini-title {
  margin-bottom: 10px;
  font-size: 14px;
  font-weight: 700;
  color: #111827;
}
.doc-upload-box {
  height: 172px;
  border-radius: 18px;
  border: 1px dashed #cbd5e1;
  overflow: hidden;
  cursor: pointer;
  background: #f8fafc;
}
.doc-img {
  width: 100%;
  height: 172px;
  display: block;
}
.doc-empty {
  height: 172px;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  gap: 10px;
  color: #64748b;
}

.sys-summary {
  margin-top: 6px;
  padding: 14px 16px;
  border-radius: 18px;
  background: #f8fafc;
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 14px;
}
.sys-item .k {
  display: block;
  font-size: 12px;
  color: #94a3b8;
  margin-bottom: 6px;
}
.sys-item .v {
  font-size: 14px;
  color: #0f172a;
  font-weight: 600;
}

.dialog-footer { display:flex; justify-content:flex-end; gap:12px; }

@media (max-width: 1200px) {
  .form-grid-4 { grid-template-columns: repeat(2, minmax(0, 1fr)); }
  .cert-grid { grid-template-columns: 1fr; }
}

@media (max-width: 900px) {
  .form-grid-3, .form-grid-4, .idcard-grid, .sys-summary { grid-template-columns: 1fr; }
  .span-2 { grid-column: span 1; }
  .pilot-cover { flex-direction: column; align-items: flex-start; gap: 14px; }
}
</style>
