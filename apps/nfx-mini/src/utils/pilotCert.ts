/**
 * 飞手认证状态判定与统一引导
 * none     未提交认证
 * pending  已提交，待审核
 * rejected 已驳回
 * approved 已通过
 */
export type PilotCertState = 'approved' | 'pending' | 'rejected' | 'none';

export const CERTIFY_PAGE = '/pages/pilot/certify/index';

export function normalizeCertState(profile?: any, latest?: any): PilotCertState {
  // 以数据库 certification_status 为唯一依据；certified=1 视为已通过。
  // 不能再用 certification_submitted_at 兜底判为 pending：后台取消认证后状态已重置为
  // none，但提交时间会残留，会导致未提交的飞手被误显示为「审核中」。
  const profileStatus = String(profile?.certification_status || '').toLowerCase();
  const latestStatus = String(latest?.status || '').toLowerCase();
  if (Number(profile?.certified || 0) === 1 || profileStatus === 'approved' || latestStatus === 'approved') return 'approved';
  if (profileStatus === 'rejected' || latestStatus === 'rejected') return 'rejected';
  if (profileStatus === 'pending' || latestStatus === 'pending') return 'pending';
  return 'none';
}

export function extractRejectReason(profile?: any, latest?: any): string {
  return String(latest?.note || profile?.certification_note || '').trim();
}

export function goCertifyPage(): void {
  uni.navigateTo({ url: CERTIFY_PAGE, fail: () => { uni.reLaunch({ url: CERTIFY_PAGE }); } });
}

/**
 * 按认证状态给出对应提示：
 * - none      引导提交认证（确认后跳转认证页）
 * - pending   提示审核中
 * - rejected  提示已驳回并引导重新认证
 * onDone 回调参数 wentCertify 表示用户是否已跳转认证页
 */
export function promptPilotCertGuide(
  state: PilotCertState,
  reason?: string,
  onDone?: (wentCertify: boolean) => void,
): void {
  if (state === 'pending') {
    uni.showModal({
      title: '认证资料审核中',
      content: '你的飞手认证资料已提交，平台审核通过后即可接单、查看任务与作业报告。',
      showCancel: false,
      confirmText: '知道了',
      success: () => { onDone?.(false); },
      fail: () => { onDone?.(false); },
    });
    return;
  }
  if (state === 'rejected') {
    uni.showModal({
      title: '认证未通过',
      content: reason || '你的飞手认证未通过，请检查并修改认证资料后重新提交。',
      cancelText: '稍后',
      confirmText: '重新认证',
      success: (r: any) => {
        if (r.confirm) { goCertifyPage(); onDone?.(true); } else { onDone?.(false); }
      },
      fail: () => { onDone?.(false); },
    });
    return;
  }
  uni.showModal({
    title: '请先完成飞手认证',
    content: '接单、任务、作业报告与监管等功能需要先完成飞手认证。现在去提交认证资料吗？',
    cancelText: '稍后',
    confirmText: '去认证',
    success: (r: any) => {
      if (r.confirm) { goCertifyPage(); onDone?.(true); } else { onDone?.(false); }
    },
    fail: () => { onDone?.(false); },
  });
}
