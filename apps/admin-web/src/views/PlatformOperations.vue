<template>
  <div class="page-wrap">
    <div class="flex-between mb-20">
      <div>
        <div class="page-title">平台运营</div>
        <div class="page-sub">配置角色选择页的运营展示数据，当前先管理飞手入驻数量。</div>
      </div>
      <el-button type="primary" :loading="saving" @click="save">保存设置</el-button>
    </div>

    <div class="stats-grid mb-20">
      <div class="stat-card grad-green">
        <div class="label">角色页展示入驻飞手数</div>
        <div class="value">{{ form.pilot_settled_count || 0 }}</div>
        <div class="delta">该数字会直接展示在小程序角色选择页</div>
        <div class="deco" />
      </div>
      <div class="stat-card grad-blue">
        <div class="label">系统实际飞手总数</div>
        <div class="value">{{ actualPilotTotal }}</div>
        <div class="delta">这里是后台实时统计，仅供运营对照参考</div>
        <div class="deco" />
      </div>
    </div>

    <div class="content-grid">
      <div class="card">
        <div class="card-title">运营配置</div>
        <el-form label-position="top" class="op-form">
          <el-form-item label="飞手入驻数量">
            <el-input-number v-model="form.pilot_settled_count" :min="0" :step="1" style="width: 220px" />
            <div class="field-tip">用于角色选择页“已有 xx 名飞手入驻平台”的展示，可按运营口径单独维护。</div>
          </el-form-item>

          <el-form-item label="运营管理人员">
            <el-select
              v-model="form.operation_manager_openids"
              multiple
              filterable
              collapse-tags
              collapse-tags-tooltip
              placeholder="选择可进入小程序管理员后台的人员"
              style="width: 100%"
            >
              <el-option
                v-for="u in userOptions"
                :key="u.openid"
                :label="`${u.nickname || '未命名'}${u.phone ? ' · ' + u.phone : ''}`"
                :value="u.openid"
              >
                <div class="user-option">
                  <span class="user-name">{{ u.nickname || '未命名' }}</span>
                  <span v-if="u.phone" class="user-phone">{{ u.phone }}</span>
                  <el-tag size="small" type="success" effect="plain">
                    {{ u.user_types.includes('pilot') ? '飞手' : '' }}{{ u.user_types.includes('customer') ? '农场主' : '' }}
                  </el-tag>
                </div>
              </el-option>
            </el-select>
            <div class="field-tip">
              被选中的人员在小程序「角色选择页」和「我的-切换身份」中会出现「管理员」入口，可进入管理员后台。
            </div>
          </el-form-item>
        </el-form>
      </div>

      <div class="card preview-card">
        <div class="card-title">角色页文案预览</div>
        <div class="preview-title">为什么选择叫个飞手</div>
        <div class="preview-desc">
          当然，已有
          <span class="preview-count">{{ form.pilot_settled_count || 0 }}</span>
          名飞手入驻平台，平台为农场主提供更快响应、更稳妥的农业无人机作业服务。
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue';
import { ElMessage } from 'element-plus';
import { PilotsApi, PlatformOperationsApi } from '@/api';

const saving = ref(false);
const actualPilotTotal = ref(0);
const userOptions = ref<{ openid: string; nickname: string; phone: string; user_types: string[] }[]>([]);
const form = reactive({
  pilot_settled_count: 22,
  operation_manager_openids: [] as string[],
});

async function load() {
  const [opRes, pilotsRes, usersRes] = await Promise.allSettled([
    PlatformOperationsApi.current(),
    PilotsApi.list({ page: 1, pageSize: 1 }),
    PlatformOperationsApi.users(),
  ]);

  if (opRes.status === 'fulfilled') {
    form.pilot_settled_count = Number(opRes.value?.pilot_settled_count || 22);
    form.operation_manager_openids = Array.isArray(opRes.value?.operation_manager_openids) ? opRes.value.operation_manager_openids : [];
  } else {
    throw opRes.reason;
  }

  if (pilotsRes.status === 'fulfilled') {
    actualPilotTotal.value = Number(pilotsRes.value?.total || 0);
  } else {
    actualPilotTotal.value = 0;
  }

  if (usersRes.status === 'fulfilled') {
    userOptions.value = Array.isArray(usersRes.value?.list) ? usersRes.value.list : [];
  } else {
    userOptions.value = [];
  }
}

async function save() {
  try {
    saving.value = true;
    await PlatformOperationsApi.update({
      pilot_settled_count: Number(form.pilot_settled_count || 0),
      operation_manager_openids: form.operation_manager_openids,
    });
    await load();
    ElMessage.success('平台运营配置已保存');
  } catch (err: any) {
    ElMessage.error(err?.message || '平台运营配置保存失败');
  } finally {
    saving.value = false;
  }
}

onMounted(() => {
  load().catch(() => {
    ElMessage.error('运营配置加载失败');
  });
});
</script>

<style lang="scss" scoped>
.stats-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 16px;
}

.content-grid {
  display: grid;
  grid-template-columns: 1.1fr .9fr;
  gap: 16px;
}

.field-tip {
  margin-top: 10px;
  font-size: 12px;
  color: var(--text-mute);
}

.preview-card {
  min-height: 220px;
}

.preview-title {
  font-size: 28px;
  font-weight: 700;
  color: var(--text-dark);
}

.preview-desc {
  margin-top: 18px;
  font-size: 16px;
  line-height: 1.9;
  color: var(--text-sub);
}

.preview-count {
  margin: 0 6px;
  font-size: 34px;
  font-weight: 800;
  color: var(--text-dark);
}

.user-option {
  display: flex;
  align-items: center;
  gap: 10px;
}
.user-option .user-name {
  font-weight: 600;
  color: var(--text-dark);
}
.user-option .user-phone {
  color: var(--text-mute);
  font-size: 12px;
}
</style>
