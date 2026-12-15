"use strict";
Object.defineProperty(exports, "__esModule", { value: true });
exports.organizationOrderScope = void 0;
exports.dispatchError = dispatchError;
exports.photoUrls = photoUrls;
function dispatchError(order, target, captainId, orgId) {
    if (Number(order.pilot_id) !== captainId || Number(order.contracting_pilot_id || order.pilot_id) !== captainId) {
        return '只能分派队长本人承接且尚未分派的订单';
    }
    if (order.service_organization_id && Number(order.service_organization_id) !== orgId)
        return '订单不属于当前组织';
    if (!['pending_supplement', 'pending_confirm', 'pending_start'].includes(order.status))
        return '订单当前状态不允许分派';
    if (Number(target.id) === captainId)
        return '请选择其他组织成员';
    if (Number(target.pilot_organization_id) !== orgId)
        return '只能分派给本组织飞手';
    if (Number(target.status) !== 1)
        return '该飞手已停用';
    if (Number(target.certified) !== 1 && target.certification_status !== 'approved')
        return '该飞手尚未通过认证';
    return '';
}
function photoUrls(value) {
    let parsed = value;
    if (typeof value === 'string') {
        try {
            parsed = JSON.parse(value);
        }
        catch {
            return [];
        }
    }
    if (!Array.isArray(parsed))
        return [];
    return parsed.map((item) => typeof item === 'string' ? item : item?.url)
        .filter((url) => typeof url === 'string' && !!url);
}
// Legacy orders have no snapshot; new orders retain their organization after a member moves.
exports.organizationOrderScope = `(o.service_organization_id = ? OR
  (o.service_organization_id IS NULL AND o.pilot_id IN
    (SELECT id FROM pilots WHERE pilot_organization_id = ?)))`;
