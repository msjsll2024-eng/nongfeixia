<template>
  <view class="page-root certify-page">
    <view class="hero">
      <view class="hero-title">飞手认证</view>
      <view class="hero-sub">提交资料后等待人工审查，通过电话通知结果</view>
    </view>

    <view v-if="submitted" class="success-card">
      <view class="success-icon">✔</view>
      <view class="success-title">资料已提交</view>
      <view class="success-desc">等待审查通过，后续通过电话通知，请注意接听。</view>
      <view class="success-actions">
        <view class="btn ghost" @tap="goBack">返回大厅</view>
      </view>
    </view>

    <template v-else>
      <view class="form-card">
        <view class="sec-title">基础资料</view>

        <view class="avatar-row">
          <button class="avatar-btn" open-type="chooseAvatar" @chooseavatar="onChooseAvatar">
            <image v-if="form.avatar" class="avatar-img" :src="displayImage(form.avatar)" mode="aspectFill" />
            <view v-else class="avatar-placeholder">选择头像</view>
          </button>
          <view class="avatar-tip">头像默认取登录头像，可点击修改</view>
        </view>

        <view class="field">
          <view class="label">昵称</view>
          <input class="input" type="nickname" :value="form.nickname" placeholder="请输入昵称" @input="onNicknameInput" @blur="onNicknameInput" />
        </view>

        <view class="field">
          <view class="label">性别</view>
          <view class="seg-row">
            <view :class="['seg-item', form.gender === 1 && 'active']" @tap="form.gender = 1">男</view>
            <view :class="['seg-item', form.gender === 2 && 'active']" @tap="form.gender = 2">女</view>
          </view>
        </view>

        <view class="field">
          <view class="label">年龄</view>
          <picker :range="ageOptions" :value="ageIndex" @change="onAgeChange">
            <view class="picker">{{ form.age || '请选择年龄' }}</view>
          </picker>
        </view>

        <view class="field">
          <view class="label">飞手类型</view>
          <view class="seg-row">
            <view :class="['seg-item', form.pilot_type === 'socialPilot' && 'active']" @tap="form.pilot_type = 'socialPilot'">社会飞手</view>
            <view :class="['seg-item', form.pilot_type === 'platformPilot' && 'active']" @tap="form.pilot_type = 'platformPilot'">平台飞手</view>
          </view>
        </view>

        <view class="field">
          <view class="label">所属组织</view>
          <picker :range="organizationOptions" range-key="name" :value="organizationIndex" @change="onOrgChange">
            <view class="picker">{{ currentOrgLabel }}</view>
          </picker>
        </view>

        <view class="field">
          <view class="label">电话</view>
          <view class="phone-row">
            <view class="phone-text">{{ form.phone || '请先授权手机号' }}</view>
            <button class="phone-btn" open-type="getPhoneNumber" @getphonenumber="onGetPhoneNumber">微信授权</button>
          </view>
        </view>
      </view>

      <view class="form-card">
        <view class="sec-title">证件资料</view>

        <view class="field">
          <view class="label">证书图片</view>
          <view class="upload-grid">
            <view v-for="(item, idx) in form.certificates" :key="idx" class="upload-item">
                <image class="upload-img" :src="displayImage(item.url)" mode="aspectFill" />
              <view class="upload-del" @tap.stop="removeCert(idx)">✕</view>
            </view>
            <view v-if="form.certificates.length < 9" class="upload-add" @tap="chooseCertificates">+ 添加</view>
          </view>
          <view class="field-tip">支持的证书：大疆农用无人驾驶航空器操作证、UTC 无人驾驶航空器系统操作手合格证、慧飞学员合格证书、极飞农业无人飞机操作许可证、AOPA 民用无人机驾驶员职业教育培训中心（植保方向）等</view>
        </view>

        <view class="field">
          <view class="label">经验年限</view>
          <picker :range="experienceOptions" :value="experienceIndex" @change="onExperienceChange">
            <view class="picker">{{ experienceLabel }}</view>
          </picker>
        </view>

        <view class="field">
          <view class="label">身份证正面</view>
          <view class="doc-box" @tap="chooseIdCard('front')">
              <image v-if="form.id_card_front" class="doc-img" :src="displayImage(form.id_card_front)" mode="aspectFill" />
            <view v-else class="doc-placeholder">上传身份证正面</view>
          </view>
        </view>

        <view class="field">
          <view class="label">身份证反面</view>
          <view class="doc-box" @tap="chooseIdCard('back')">
              <image v-if="form.id_card_back" class="doc-img" :src="displayImage(form.id_card_back)" mode="aspectFill" />
            <view v-else class="doc-placeholder">上传身份证反面</view>
          </view>
        </view>
      </view>

      <view class="form-card">
        <view class="sec-title">补充信息</view>

        <view class="field">
          <view class="label">常驻地区</view>
          <picker mode="region" :value="form.region_arr" @change="onRegionChange">
            <view class="picker">{{ regionLabel }}</view>
          </picker>
        </view>

        <view class="field">
          <view class="label">个人简介</view>
          <textarea v-model="form.intro" class="textarea" placeholder="介绍你的作业经验、擅长方向、常驻区域等" maxlength="300" />
        </view>
      </view>

      <view class="bottom-bar">
        <view class="btn main" @tap="submitForm">提交认证资料</view>
      </view>
    </template>
  </view>
</template>

<script setup lang="ts">
import { computed, onMounted, reactive, ref } from 'vue';
import { useAuthStore } from '@/stores/auth';
import { API_BASE, CANDIDATE_BASES, fullUrl, getToken, request } from '@/utils/request';
import { showLoading, hideLoading } from '@/utils/loading';

const auth = useAuthStore();
const submitted = ref(false);
const organizationOptions = ref<any[]>([{ id: 0, name: '无组织' }]);
const ageOptions = Array.from({ length: 48 }, (_, i) => 18 + i);
const experienceOptions = Array.from({ length: 21 }, (_, i) => i);

const form = reactive({
  avatar: '',
  nickname: '',
  gender: 1,
  age: 0,
  pilot_type: 'socialPilot',
  pilot_organization_id: 0,
  pilot_organization_name: '无组织',
  phone: '',
  certificates: [] as { url: string; name?: string }[],
  id_card_front: '',
  id_card_back: '',
  region_arr: [] as string[],
  intro: '',
  experience_years: 0,
});

const ageIndex = computed(() => {
  const idx = ageOptions.findIndex((item) => item === form.age);
  return idx >= 0 ? idx : 0;
});
const experienceIndex = computed(() => {
  const idx = experienceOptions.findIndex((item) => item === form.experience_years);
  return idx >= 0 ? idx : 0;
});
const organizationIndex = computed(() => {
  const idx = organizationOptions.value.findIndex((item) => Number(item.id) === Number(form.pilot_organization_id));
  return idx >= 0 ? idx : 0;
});
const experienceLabel = computed(() => `${form.experience_years} 年`);
const currentOrgLabel = computed(() => {
  const current = organizationOptions.value.find((item) => Number(item.id) === Number(form.pilot_organization_id));
  return current?.name || '无组织';
});
const regionLabel = computed(() => form.region_arr.length ? form.region_arr.join(' ') : '请选择省市区');

function displayImage(url: string) {
  if (!url) return '';
  if (/^(https?:\/\/|wxfile:\/\/|data:)/.test(url)) return url;
  return fullUrl(url);
}

onMounted(async () => {
  await auth.ensureLogin(true).catch(() => null);
  await Promise.all([loadOrganizations(), loadMine()]);
});

async function loadOrganizations() {
  const res = await request<any[]>({ url: '/pilot-organizations/all', method: 'GET', auth: false, silent: true });
  const rows = res.code === 0 && Array.isArray(res.data) ? res.data : [];
  organizationOptions.value = [{ id: 0, name: '无组织' }, ...rows];
}

async function loadMine() {
  const res = await request<any>({ url: '/pilots/mine/profile', method: 'GET', auth: true, silent: true });
  if (res.code !== 0 || !res.data?.pilot) return;
  const pilot = res.data.pilot;
  const latest = res.data.latest_certification;
  form.avatar = auth.me?.avatar || pilot.avatar || '';
  form.nickname = auth.me?.nickname || pilot.name || '';
  form.gender = Number((auth.me?.gender || pilot.gender || 1)) || 1;
  form.age = Number(pilot.age || 0) || 0;
  form.pilot_type = pilot.type || 'socialPilot';
  form.pilot_organization_id = Number(pilot.pilot_organization_id || 0) || 0;
  form.pilot_organization_name = pilot.pilot_organization_name || pilot.organization || '无组织';
  form.phone = auth.me?.phone || pilot.phone || '';
  form.experience_years = Number(pilot.experience_years || 0) || 0;
  form.certificates = Array.isArray(pilot.certificates)
    ? pilot.certificates.map((item: any) => typeof item === 'string' ? { url: item } : item).filter((item: any) => item?.url)
    : [];
  if (latest && latest.status === 'pending') {
    submitted.value = true;
  }
}

function onNicknameInput(e: any) {
  form.nickname = String(e?.detail?.value || form.nickname || '');
}
function onChooseAvatar(e: any) {
  const avatarUrl = e?.detail?.avatarUrl || '';
  if (avatarUrl) form.avatar = avatarUrl;
}
function onAgeChange(e: any) {
  form.age = Number(ageOptions[Number(e.detail.value)] || 0);
}
function onExperienceChange(e: any) {
  form.experience_years = Number(experienceOptions[Number(e.detail.value)] || 0);
}
function onOrgChange(e: any) {
  const item = organizationOptions.value[Number(e.detail.value)] || organizationOptions.value[0];
  form.pilot_organization_id = Number(item.id || 0);
  form.pilot_organization_name = item.name || '无组织';
}
function onRegionChange(e: any) {
  form.region_arr = Array.isArray(e.detail.value) ? e.detail.value : [];
}

function onGetPhoneNumber(e: any) {
  const code = e?.detail?.code || '';
  const errMsg = String(e?.detail?.errMsg || '');
  if (!code || (errMsg && !errMsg.includes('ok'))) {
    uni.showToast({ title: '手机号授权取消', icon: 'none' });
    return;
  }
  auth.bindPhone(code).then((phone) => {
    if (phone) {
      form.phone = phone;
      uni.showToast({ title: '手机号已授权', icon: 'success' });
    } else {
      uni.showToast({ title: '手机号授权失败', icon: 'none' });
    }
  });
}

async function uploadFile(tempPath: string, folder = 'general') {
  const tryUpload = (idx: number): Promise<string> => new Promise((resolve) => {
    const base = CANDIDATE_BASES[idx] || API_BASE;
    uni.uploadFile({
      url: base.replace(/\/$/, '') + `/api/upload/mini?folder=${folder}`,
      filePath: tempPath,
      name: 'file',
      header: { Authorization: `Bearer ${getToken()}` },
      success: (res) => {
        try {
          const data = JSON.parse(res.data);
          resolve(data?.code === 0 ? String(data.data?.url || '') : '');
        } catch {
          resolve('');
        }
      },
      fail: () => {
        if (idx + 1 < CANDIDATE_BASES.length) {
          tryUpload(idx + 1).then(resolve);
        } else {
          resolve('');
        }
      },
    });
  });
  return tryUpload(0);
}

async function uploadIfNeeded(path: string) {
  if (!path) return '';
  if (/^https?:\/\//.test(path) || path.startsWith('/uploads/')) return path;
  return uploadFile(path, 'general');
}

function chooseCertificates() {
  uni.chooseImage({
    count: 9 - form.certificates.length,
    sizeType: ['compressed'],
    success: async (res) => {
      const paths = res.tempFilePaths || [];
      if (!paths.length) return;
      showLoading('上传中…');
      try {
        for (const path of paths) {
          const url = await uploadFile(path, 'general');
          if (url) form.certificates.push({ url });
        }
      } finally {
        hideLoading();
      }
    },
  });
}
function removeCert(index: number) {
  form.certificates.splice(index, 1);
}

function chooseIdCard(side: 'front' | 'back') {
  uni.chooseImage({
    count: 1,
    sourceType: ['album', 'camera'],
    success: async (res) => {
      const path = res.tempFilePaths?.[0];
      if (!path) return;
      showLoading('上传中…');
      try {
        const url = await uploadFile(path, 'general');
        if (!url) {
          uni.showToast({ title: '上传失败', icon: 'none' });
          return;
        }
        if (side === 'front') form.id_card_front = url;
        else form.id_card_back = url;
      } finally {
        hideLoading();
      }
    },
  });
}

async function submitForm() {
  const nickname = form.nickname.trim();
  if (!nickname) return uni.showToast({ title: '请输入昵称', icon: 'none' });
  if (!form.phone) return uni.showToast({ title: '请先授权手机号', icon: 'none' });
  if (!form.age) return uni.showToast({ title: '请选择年龄', icon: 'none' });
  if (!form.id_card_front || !form.id_card_back) return uni.showToast({ title: '请上传身份证正反面', icon: 'none' });
  if (!form.region_arr.length) return uni.showToast({ title: '请选择常驻地区', icon: 'none' });
  showLoading('提交中…');
  try {
    const avatar = await uploadIfNeeded(form.avatar);
    const res = await request<any>({
      url: '/pilots/mine/certification/self',
      method: 'POST',
      auth: true,
      data: {
        avatar,
        nickname,
        gender: form.gender,
        age: form.age,
        pilot_type: form.pilot_type,
        pilot_organization_id: form.pilot_organization_id || null,
        pilot_organization_name: form.pilot_organization_id ? currentOrgLabel.value : '无组织',
        phone: form.phone,
        certificates: form.certificates,
        id_card_front: form.id_card_front,
        id_card_back: form.id_card_back,
        region: form.region_arr.join(' '),
        intro: form.intro.trim(),
        experience_years: form.experience_years,
      },
    });
    if (res.code === 0) {
      await auth.updateProfile({ nickname, avatar } as any);
      submitted.value = true;
      uni.showToast({ title: '资料已提交', icon: 'success' });
    }
  } finally {
    hideLoading();
  }
}

function goBack() {
  uni.reLaunch({ url: '/pages/pilot/hall/index', fail: () => uni.navigateBack({ fail: () => {} }) });
}
</script>

<style lang="scss">
.certify-page { background: $nfx-bg; min-height: 100vh; padding-bottom: 180rpx; }
.hero { padding: calc(88rpx + env(safe-area-inset-top)) 32rpx 40rpx; background: linear-gradient(135deg,#148653,#14a66b); color: #fff; }
.hero-title { font-size: 42rpx; font-weight: 800; }
.hero-sub { margin-top: 10rpx; font-size: 24rpx; color: rgba(255,255,255,.88); }
.form-card, .success-card { margin: 24rpx 32rpx 0; background: #fff; border-radius: 24rpx; padding: 28rpx; box-shadow: 0 4rpx 16rpx rgba(0,0,0,.05); }
.sec-title { font-size: 30rpx; font-weight: 700; color: #111827; margin-bottom: 24rpx; }
.avatar-row { display: flex; align-items: center; gap: 24rpx; margin-bottom: 24rpx; }
.avatar-btn { width: 132rpx; height: 132rpx; border-radius: 50%; border: none; padding: 0; overflow: hidden; background: #f3f4f6; }
.avatar-btn::after { border: none; }
.avatar-img { width: 100%; height: 100%; }
.avatar-placeholder { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; color: #6b7280; font-size: 24rpx; }
.avatar-tip { flex: 1; color: #6b7280; font-size: 24rpx; line-height: 1.6; }
.field { margin-top: 22rpx; }
.label { margin-bottom: 12rpx; font-size: 26rpx; font-weight: 600; color: #374151; }
.input, .picker, .textarea { width: 100%; background: #f9fafb; border: 1rpx solid #e5e7eb; border-radius: 18rpx; font-size: 28rpx; color: #111827; box-sizing: border-box; }
.input, .picker { height: 88rpx; line-height: 88rpx; padding: 0 24rpx; }
.textarea { min-height: 180rpx; padding: 22rpx 24rpx; line-height: 1.7; }
.seg-row { display: flex; gap: 16rpx; }
.seg-item { flex: 1; height: 84rpx; line-height: 84rpx; text-align: center; background: #f3f4f6; border-radius: 18rpx; color: #4b5563; font-size: 28rpx; font-weight: 600; }
.seg-item.active { background: #dcfce7; color: #15803d; }
.phone-row { display: flex; gap: 16rpx; align-items: center; }
.phone-text { flex: 1; height: 88rpx; line-height: 88rpx; padding: 0 24rpx; background: #f9fafb; border: 1rpx solid #e5e7eb; border-radius: 18rpx; color: #111827; font-size: 28rpx; }
.phone-btn { width: 220rpx; height: 88rpx; line-height: 88rpx; border-radius: 18rpx; background: linear-gradient(135deg,#14a66b,#148653); color: #fff; font-size: 28rpx; font-weight: 700; border: none; padding: 0; }
.phone-btn::after { border: none; }
.upload-grid { display: flex; flex-wrap: wrap; gap: 16rpx; }
.upload-item, .upload-add { width: 160rpx; height: 160rpx; border-radius: 18rpx; overflow: hidden; position: relative; }
.upload-add { display: flex; align-items: center; justify-content: center; background: #f3f4f6; color: #6b7280; font-size: 28rpx; border: 1rpx dashed #cbd5e1; }
.upload-img, .doc-img { width: 100%; height: 100%; }
.upload-del { position: absolute; right: 8rpx; top: 8rpx; width: 36rpx; height: 36rpx; line-height: 36rpx; text-align: center; border-radius: 50%; background: rgba(0,0,0,.55); color: #fff; font-size: 22rpx; }
.doc-box { width: 100%; height: 220rpx; border-radius: 18rpx; overflow: hidden; background: #f9fafb; border: 1rpx dashed #cbd5e1; }
.doc-placeholder { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; color: #6b7280; font-size: 28rpx; }
.field-tip { margin-top: 12rpx; font-size: 22rpx; color: #6b7280; line-height: 1.7; }
.bottom-bar { padding: 32rpx; }
.btn { height: 92rpx; line-height: 92rpx; text-align: center; border-radius: 46rpx; font-size: 30rpx; font-weight: 700; }
.btn.main { background: linear-gradient(135deg,#14a66b,#148653); color: #fff; }
.btn.ghost { background: #f3f4f6; color: #374151; }
.success-card { display: flex; flex-direction: column; align-items: center; text-align: center; padding: 70rpx 40rpx; }
.success-icon { width: 120rpx; height: 120rpx; line-height: 120rpx; border-radius: 50%; background: #dcfce7; color: #16a34a; font-size: 54rpx; font-weight: 800; }
.success-title { margin-top: 26rpx; font-size: 36rpx; font-weight: 800; color: #111827; }
.success-desc { margin-top: 12rpx; font-size: 26rpx; color: #6b7280; line-height: 1.7; }
.success-actions { width: 100%; margin-top: 40rpx; }
</style>
