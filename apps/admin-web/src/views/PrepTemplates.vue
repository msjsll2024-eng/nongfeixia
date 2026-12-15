<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div>
        <div class="page-title">作业准备配置</div>
        <div class="page-sub">管理作业前的准备检查项模板，支持多类检查项配置</div>
      </div>
      <el-button type="primary" :icon="Plus" @click="openForm()">新增准备项模板</el-button>
    </div>
    <div class="card">
      <el-table :data="list" v-loading="loading">
        <el-table-column label="序号" type="index" width="60" />
        <el-table-column label="准备项名称" prop="title" min-width="200" />
        <el-table-column label="说明" prop="description" min-width="200" show-overflow-tooltip />
        <el-table-column label="后置检查项" min-width="400">
          <template #default="{ row }">
            <el-tag v-for="t in row.check_types" :key="t" size="small" effect="plain" style="margin-right:4px; margin-bottom:2px;">{{ CHECK_TYPE_LABELS[t] }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="排序" prop="sort" width="80" align="center" />
        <el-table-column label="状态" width="80" align="center">
          <template #default="{ row }">
            <el-tag size="small" :type="row.status ? 'success' : 'info'">{{ row.status ? '启用' : '停用' }}</el-tag>
          </template>
        </el-table-column>
        <el-table-column label="操作" width="160" fixed="right">
          <template #default="{ row }">
            <el-button link type="primary" size="small" @click="openForm(row)">编辑</el-button>
            <el-button link type="danger" size="small" @click="remove(row)">删除</el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>

    <el-drawer v-model="formOpen" direction="rtl" size="600px" :title="form.id ? '编辑模板' : '新增模板'">
      <el-form label-position="top" class="drawer-form">
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">基础信息</div><div class="drawer-section-sub">准备项名称与说明</div></div>
          <div class="drawer-grid">
            <el-form-item label="准备项名称"><el-input v-model="form.title" placeholder="例如：确认到达客户指定作业点" /></el-form-item>
            <el-form-item label="说明"><el-input v-model="form.description" type="textarea" :rows="3" placeholder="补充说明" /></el-form-item>
          </div>
        </div>
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">后置检查项</div><div class="drawer-section-sub">完成准备项后需要提交的检查内容</div></div>
          <el-checkbox-group v-model="form.check_types">
            <el-checkbox v-for="(label, key) in CHECK_TYPE_LABELS" :key="key" :value="key" style="width:48%; margin-bottom:12px;">{{ label }}</el-checkbox>
          </el-checkbox-group>
        </div>
        <div class="drawer-section">
          <div class="drawer-section-head"><div class="drawer-section-title">排序与状态</div></div>
          <div class="drawer-grid drawer-grid-2">
            <el-form-item label="排序"><el-input-number v-model="form.sort" :min="0" :max="999" style="width:100%" /></el-form-item>
            <el-form-item label="状态"><el-switch v-model="form.status" :active-value="1" :inactive-value="0" active-text="启用" inactive-text="停用" style="margin-top:8px;" /></el-form-item>
          </div>
        </div>
        <div class="drawer-footer">
          <el-button @click="formOpen = false">取消</el-button>
          <el-button type="primary" @click="submit">保存</el-button>
        </div>
      </el-form>
    </el-drawer>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { ElMessage, ElMessageBox } from 'element-plus';
import { Plus } from '@element-plus/icons-vue';
import { PrepApi } from '@/api';

const CHECK_TYPE_LABELS: Record<string, string> = {
  location: '定位',
  photo: '照片',
  camera: '拍照',
  watermark_camera: '水印拍照',
  video: '视频',
  record_video: '录制视频',
  voice: '语音',
  text: '文本文字',
  notify: '通知',
  confirm: '业主平台确认',
};

const list = ref<any[]>([]);
const loading = ref(false);
async function load() {
  loading.value = true;
  try {
    list.value = await PrepApi.listTemplates();
  } finally {
    loading.value = false;
  }
}

const formOpen = ref(false);
const form = reactive<any>({ id: null, title: '', description: '', check_types: [], sort: 0, status: 1 });
function openForm(row?: any) {
  if (row) {
    form.id = row.id;
    form.title = row.title;
    form.description = row.description || '';
    form.check_types = [...(row.check_types || [])];
    form.sort = row.sort || 0;
    form.status = row.status ?? 1;
  } else {
    form.id = null;
    form.title = '';
    form.description = '';
    form.check_types = [];
    form.sort = list.value.length + 1;
    form.status = 1;
  }
  formOpen.value = true;
}
async function submit() {
  if (!form.title) { ElMessage.warning('请输入准备项名称'); return; }
  const payload = { title: form.title, description: form.description, check_types: form.check_types, sort: form.sort, status: form.status };
  if (form.id) {
    await PrepApi.updateTemplate(form.id, payload);
    ElMessage.success('已更新');
  } else {
    await PrepApi.createTemplate(payload);
    ElMessage.success('已新增');
  }
  formOpen.value = false;
  load();
}
async function remove(row: any) {
  await ElMessageBox.confirm(`删除模板「${row.title}」？`, '提示', { type: 'warning' });
  await PrepApi.removeTemplate(row.id);
  ElMessage.success('已删除');
  load();
}

onMounted(load);
</script>

<style lang="scss" scoped>
.pager { padding-top:16px; display:flex; justify-content:flex-end; }
</style>
