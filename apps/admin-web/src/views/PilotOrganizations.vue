<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div>
        <div class="page-title">服务组织</div>
        <div class="page-sub">管理组织档案、团队成员与队长权限，让接单与团队协作有序衔接</div>
      </div>
      <el-button type="primary" :icon="Plus" @click="openForm()">新增组织</el-button>
    </div>

    <div class="organization-guide mb-20">
      <el-icon><OfficeBuilding /></el-icon>
      <div><strong>服务组织队长</strong><p>队长是独立权限标签，保留原有飞手接单能力。在“配置队长”中绑定本组织成员，账号即可使用小程序组织工作台。</p></div>
      <el-tag effect="plain" type="success">{{ total }} 个组织</el-tag>
    </div>
    <div class="card mb-20">
      <el-form :inline="true" :model="query">
        <el-form-item label="关键字">
          <el-input v-model="query.keyword" placeholder="组织名称/编码/联系人" clearable style="width:260px" @keyup.enter="load(1)" />
        </el-form-item>
        <el-form-item label="状态">
          <el-select v-model="query.status" clearable placeholder="全部" style="width:140px" @change="load(1)">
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
      <el-table :data="list" style="width:100%" v-loading="loading">
        <el-table-column label="头像" width="80">
          <template #default="{ row }"><el-avatar :size="44" :src="fullUrl(row.avatar)">{{ row.name?.[0] }}</el-avatar></template>
        </el-table-column>
        <el-table-column prop="org_code" label="组织ID" width="130" />
        <el-table-column prop="name" label="组织名称" min-width="160" show-overflow-tooltip />
        <el-table-column prop="captain_names" label="服务组织队长" min-width="160" show-overflow-tooltip>
          <template #default="{ row }"><span :class="{ 'captain-empty': !row.captain_names }">{{ row.captain_names || '暂未配置' }}</span></template>
        </el-table-column>
        <el-table-column label="营业执照" width="110" align="center">
          <template #default="{ row }">
            <el-image v-if="row.business_license" :src="fullUrl(row.business_license)" :preview-src-list="[fullUrl(row.business_license)]" style="width:44px;height:32px;border-radius:4px;cursor:pointer;" fit="cover" />
            <span v-else style="color:#94a3b8">未上传</span>
          </template>
        </el-table-column>
        <el-table-column prop="contact_name" label="联系人" width="100" />
        <el-table-column prop="contact_phone" label="联系电话" width="140" />
        <el-table-column prop="pilot_count" label="飞手数" width="90" align="right" />
        <el-table-column prop="address" label="地址" min-width="160" show-overflow-tooltip />
        <el-table-column label="状态" width="80">
          <template #default="{ row }">
            <el-tag :type="row.status===1?'success':'info'" size="small">{{ row.status===1?'启用':'停用' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="创建时间" width="160"><template #default="{row}">{{ fmt(row.created_at) }}</template></el-table-column>
        <el-table-column label="操作" width="280" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openForm(row)">编辑</el-button>
            <el-button link type="primary" size="small" @click="viewPilots(row)">查看飞手</el-button>
            <el-button link type="primary" size="small" @click="configureCaptains(row)">配置队长</el-button>
            <el-popconfirm title="确认删除该组织？（有飞手时不可删）" @confirm="remove(row)">
              <template #reference><el-button link type="danger" size="small">删除</el-button></template>
            </el-popconfirm>
          </template>
        </el-table-column>
      </el-table>
      <div class="pager">
        <el-pagination layout="total, sizes, prev, pager, next, jumper" background
          :current-page="query.page" :page-size="query.pageSize" :total="total"
          @current-change="load" @size-change="(s)=>{query.pageSize=s; load(1);}" />
      </div>
    </div>

    <el-drawer v-model="formOpen" direction="rtl" size="720px" :title="(editId?'编辑':'新增')+'组织'">
      <el-form :model="form" :rules="rules" ref="formRef" label-position="top" class="drawer-form">
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">基础信息</div><div class="drawer-section-sub">组织名称、编号与头像</div></div>
          <div class="drawer-grid drawer-grid-2">
            <el-form-item label="组织名称" prop="name"><el-input v-model="form.name" placeholder="企业/个体工商全称" /></el-form-item>
            <el-form-item label="组织ID">
              <el-input v-model="form.org_code" placeholder="留空自动生成" :disabled="!!editId" />
              <div class="form-tip">组织唯一编号，新增时留空系统自动生成</div>
            </el-form-item>
          </div>
          <el-form-item label="组织头像">
            <el-upload class="avatar-uploader" :http-request="uploadAvatar" :show-file-list="false" accept="image/*">
              <el-avatar :size="80" :src="fullUrl(form.avatar)"><Plus style="font-size:20px;" /></el-avatar>
            </el-upload>
          </el-form-item>
          <el-form-item label="组织简介"><el-input v-model="form.intro" type="textarea" :rows="3" placeholder="组织简介" /></el-form-item>
        </div>
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">资质材料</div><div class="drawer-section-sub">营业执照与相关实景照片</div></div>
          <el-form-item label="营业执照">
            <el-upload :http-request="uploadLicense" :show-file-list="false" accept="image/*">
              <div v-if="form.business_license" class="upload-thumb" style="height:160px;"><el-image :src="fullUrl(form.business_license)" fit="cover" style="width:100%;height:100%;" /></div>
              <div v-else class="upload-box" style="height:160px;"><Plus style="font-size:22px"/><div>上传营业执照</div></div>
            </el-upload>
          </el-form-item>
          <el-form-item label="相关照片">
            <div class="photo-list">
              <div v-for="(u,i) in form.photos" :key="i" class="photo-item">
                <el-image :src="fullUrl(u)" :preview-src-list="form.photos.map(fullUrl)" fit="cover" class="photo-img" />
                <el-button link type="danger" size="small" class="photo-del" @click="removePhoto(i)">删除</el-button>
              </div>
              <el-upload :http-request="uploadPhoto" :show-file-list="false" accept="image/*">
                <div class="photo-add"><Plus /> 上传</div>
              </el-upload>
            </div>
            <div class="form-tip">组织相关实景照片，可上传多张</div>
          </el-form-item>
        </div>
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">联系信息</div><div class="drawer-section-sub">地址与联系方式</div></div>
          <div class="drawer-grid drawer-grid-2">
            <el-form-item label="组织地址"><el-input v-model="form.address" placeholder="详细地址" /></el-form-item>
            <el-form-item label="联系人"><el-input v-model="form.contact_name" placeholder="负责人姓名" /></el-form-item>
            <el-form-item label="联系电话"><el-input v-model="form.contact_phone" placeholder="联系电话" /></el-form-item>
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

    <el-drawer v-model="captainsOpen" size="760px" :title="`${captainOrganization?.name || ''} · 队长权限`">
      <el-alert title="仅可授权本组织中正常启用、已绑定微信的成员。撤销队长或停用账号后，组织权限立即失效。" type="info" :closable="false" show-icon class="mb-20" />
      <el-table :data="captainMembers" v-loading="captainsLoading">
        <el-table-column label="成员" min-width="150"><template #default="{ row }"><strong>{{ row.name }}</strong><div class="form-tip">{{ row.phone || '未绑定手机号' }}</div></template></el-table-column>
        <el-table-column label="队长身份" width="110"><template #default="{ row }"><el-switch v-model="row.is_captain" :disabled="(!row.has_account || Number(row.status) !== 1) && !row.is_captain" /></template></el-table-column>
        <el-table-column label="成员管理" width="110"><template #default="{ row }"><el-switch v-model="row.can_manage_members" :disabled="!row.is_captain" /></template></el-table-column>
        <el-table-column label="订单分派" width="110"><template #default="{ row }"><el-switch v-model="row.can_dispatch" :disabled="!row.is_captain" /></template></el-table-column>
        <el-table-column label="操作" width="100"><template #default="{ row }"><el-button type="primary" size="small" :loading="savingCaptain === row.id" :disabled="savingCaptain !== null" @click="saveCaptain(row)">保存</el-button></template></el-table-column>
      </el-table>
      <el-empty v-if="!captainsLoading && !captainMembers.length" description="暂无成员，请先在飞手管理中设置所属组织" />
      <div class="form-tip" style="margin-top:20px">队长可直接添加未归属组织的已有飞手。认证审核与权限授予仍由平台负责。</div>
    </el-drawer>
    <el-dialog v-model="pilotsOpen" width="640px" title="关联飞手列表">
      <el-table :data="orgPilots" style="width:100%">
        <el-table-column label="头像" width="70"><template #default="{row}"><el-avatar :size="36" :src="fullUrl(row.avatar)">{{ row.name?.[0] }}</el-avatar></template></el-table-column>
        <el-table-column prop="name" label="姓名" width="130" />
        <el-table-column label="类型" width="110"><template #default="{row}"><el-tag size="small" :type="row.type==='platformPilot'?'success':row.type==='orgPilot'?'warning':'primary'">{{ row.type==='platformPilot'?'平台':row.type==='orgPilot'?'合作组织':'社会' }}</el-tag></template></el-table-column>
        <el-table-column label="状态" width="80"><template #default="{row}"><el-tag :type="row.status===1?'success':'info'" size="small">{{ row.status===1?'启用':'停用' }}</el-tag></template></el-table-column>
      </el-table>
      <div v-if="!orgPilots.length" class="empty-tip">该组织暂无关联飞手</div>
    </el-dialog>
  </div>
</template>
<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { ElMessage, FormInstance } from 'element-plus';
import { Plus, OfficeBuilding } from '@element-plus/icons-vue';
import { PilotOrganizationsApi, UploadApi } from '@/api';
import { formatDate as fmt, fullUrl } from '@/utils/common';

const query = reactive({ page: 1, pageSize: 10, keyword: '', status: '' });
const captainsOpen = ref(false), captainsLoading = ref(false);
const captainOrganization = ref<{ id: number; name: string } | null>(null);
const captainMembers = ref<any[]>([]);
const savingCaptain = ref<number | null>(null);
async function configureCaptains(row: { id: number; name: string }) {
  captainOrganization.value = row;
  captainsOpen.value = true; captainsLoading.value = true; captainMembers.value = [];
  try {
    captainMembers.value = (await PilotOrganizationsApi.captains(row.id)).map((member: any) => ({
      ...member, is_captain: !!member.is_captain, can_manage_members: !!member.can_manage_members, can_dispatch: !!member.can_dispatch,
    }));
  } finally { captainsLoading.value = false; }
}
async function saveCaptain(row: any) {
  if (!captainOrganization.value || savingCaptain.value !== null) return;
  savingCaptain.value = row.id;
  try {
    await PilotOrganizationsApi.setCaptain(captainOrganization.value.id, row.id, {
      is_captain: row.is_captain, can_manage_members: row.can_manage_members, can_dispatch: row.can_dispatch,
    });
    ElMessage.success('队长权限已保存'); await load();
  } finally { savingCaptain.value = null; }
}
const list = ref<any[]>([]); const total = ref(0); const loading = ref(false);

async function load(page = query.page) {
  query.page = page; loading.value = true;
  try {
    const r = await PilotOrganizationsApi.list({
      page: query.page, pageSize: query.pageSize, keyword: query.keyword,
      status: query.status === '' ? undefined : query.status,
    });
    list.value = r.list || []; total.value = r.total || 0;
  } finally { loading.value = false; }
}
function reset() { query.keyword = ''; query.status = ''; load(1); }

const formOpen = ref(false); const editId = ref<number | string | null>(null);
const formRef = ref<FormInstance>();
const form = reactive<any>({
  org_code: '', name: '', intro: '', avatar: '', photos: [],
  address: '', business_license: '', contact_name: '', contact_phone: '',
  sort: 0, status: 1,
});
const rules = {
  name: [{ required: true, message: '请填写组织名称' }],
};
function parsePhotos(p: any) {
  try { const arr = typeof p === 'string' ? JSON.parse(p) : p; return Array.isArray(arr) ? arr : []; } catch { return []; }
}
function openForm(row?: any) {
  editId.value = row?.id || null;
  Object.assign(form, {
    org_code: row?.org_code || '', name: row?.name || '', intro: row?.intro || '',
    avatar: row?.avatar || '', photos: parsePhotos(row?.photos),
    address: row?.address || '', business_license: row?.business_license || '',
    contact_name: row?.contact_name || '', contact_phone: row?.contact_phone || '',
    sort: row?.sort ?? 0, status: row?.status ?? 1,
  });
  formOpen.value = true;
}
async function uploadAvatar({ file }: any) {
  const d = await UploadApi.upload(file, 'orgs');
  form.avatar = d.url; ElMessage.success('上传成功');
}
async function uploadLicense({ file }: any) {
  const d = await UploadApi.upload(file, 'orgs');
  form.business_license = d.url; ElMessage.success('上传成功');
}
async function uploadPhoto({ file }: any) {
  const d = await UploadApi.upload(file, 'orgs');
  form.photos.push(d.url);
}
function removePhoto(i: number) { form.photos.splice(i, 1); }
async function submit() {
  await formRef.value?.validate();
  if (editId.value) await PilotOrganizationsApi.update(editId.value, form);
  else await PilotOrganizationsApi.create(form);
  ElMessage.success('保存成功');
  formOpen.value = false; load();
}
async function remove(row: any) {
  await PilotOrganizationsApi.remove(row.id);
  ElMessage.success('已删除'); load();
}

const pilotsOpen = ref(false);
const orgPilots = ref<any[]>([]);
async function viewPilots(row: any) {
  try {
    const r = await PilotOrganizationsApi.detail(row.id);
    orgPilots.value = r?.pilots || [];
    pilotsOpen.value = true;
  } catch { orgPilots.value = []; pilotsOpen.value = true; }
}

onMounted(load);
</script>
<style lang="scss" scoped>
.organization-guide { display:flex; align-items:center; gap:18px; padding:22px 24px; background:linear-gradient(110deg,#eaf6ef,#f8fbf9); border:1px solid #dcebe2; border-radius:14px; }
.organization-guide > .el-icon { font-size:30px; color:#158452; }
.organization-guide > div { flex:1; }.organization-guide strong { font-size:14px; color:#1d5138; }
.organization-guide p { font-size:12px; line-height:1.8; color:#789184; margin:6px 0 0; }
.captain-empty { color:#9eaaa2; }
.pager { padding-top:16px; display:flex; justify-content:flex-end; }
.avatar-uploader { :deep(.el-upload) { cursor:pointer; border-radius:12px; overflow:hidden; background:#f1f5f9; } }
.photo-list { display:flex; gap:10px; flex-wrap:wrap; align-items:center; }
.photo-item { position:relative; width:100px; }
.photo-img { width:100px; height:100px; border-radius:8px; border:1px solid #e2e8f0; }
.photo-del { position:absolute; top:2px; right:2px; background:rgba(255,255,255,.9); border-radius:4px; }
.photo-add { width:100px; height:100px; border:1px dashed #cbd5e1; border-radius:8px; display:flex; align-items:center; justify-content:center; color:#94a3b8; font-size:12px; cursor:pointer; flex-direction:column; gap:4px; &:hover { border-color:#409eff; color:#409eff; } }
.empty-tip { text-align:center; padding:24px 0; color:#94a3b8; font-size:13px; }
</style>
