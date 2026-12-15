"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.notifyNewOrder = notifyNewOrder;
const express_1 = require("express");
const config_1 = __importDefault(require("../config.js"));
const db_1 = __importDefault(require("../db.js"));
const response_1 = require("../utils/response.js");
const miniAuth_1 = require("../middleware/miniAuth.js");
const wechat_1 = require("../utils/wechat.js");
const router = (0, express_1.Router)();
/**
 * 订单发布提醒模板（工单池工单发布提醒，模板编号 76245）
 * 字段：character_string1 工单编号 / thing2 工单类型 / thing3 工单名称 / thing4 项目名称 / phrase6 工单状态
 */
const ORDER_TEMPLATE_ID = config_1.default.wechat.subscribeOrderTemplate;
/** thing 类型：20 个以内字符；去掉换行与首尾空白 */
function thing(v, max = 20) {
    const s = String(v ?? '').replace(/[\r\n\t]/g, ' ').trim();
    return (s || '-').slice(0, max);
}
/** character_string 类型：仅数字/字母/符号，32 位以内 */
function charStr(v, max = 32) {
    const s = String(v ?? '').replace(/[^\w\-.]/g, '').trim();
    return (s || '-').slice(0, max);
}
/** phrase 类型：不超过 5 个汉字 */
function phrase(v) {
    return String(v ?? '待接单').replace(/[\r\n\t]/g, '').trim().slice(0, 5) || '待接单';
}
function buildOrderTemplateData(order) {
    const acreage = Number(order?.acreage || 0);
    const name = acreage > 0 ? `${order?.crop || ''}${acreage}亩` : String(order?.crop || '');
    return {
        character_string1: { value: charStr(order?.id) },
        thing2: { value: thing(order?.service_type) },
        thing3: { value: thing(name) },
        thing4: { value: thing(order?.location_name) },
        phrase6: { value: phrase('待接单') },
    };
}
/** 查询当前用户的订阅接收状态 */
router.get('/status', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    const row = await db_1.default.queryOne('SELECT remain_count FROM wx_subscribe_grants WHERE app_id = ? AND openid = ? AND template_id = ?', [u.appId, u.openid, ORDER_TEMPLATE_ID]);
    const remain = Number(row?.remain_count || 0);
    return res.json((0, response_1.ok)({
        template_id: ORDER_TEMPLATE_ID,
        granted: remain > 0,
        remain,
    }));
});
/** 用户授权成功后上报，累加可推送条数（一次性订阅每授权一次可推送一条） */
router.post('/grant', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    const templateId = String(req.body?.template_id || ORDER_TEMPLATE_ID);
    if (!templateId)
        return res.status(400).json((0, response_1.BAD_PARAM)('缺少 template_id'));
    const now = Date.now();
    await db_1.default.exec(`INSERT INTO wx_subscribe_grants (app_id, openid, user_type, user_id, template_id, remain_count, accepted_count, last_accepted_at, updated_at)
     VALUES (?, ?, ?, ?, ?, 1, 1, ?, ?)
     ON DUPLICATE KEY UPDATE remain_count = remain_count + 1, accepted_count = accepted_count + 1,
       user_type = VALUES(user_type), user_id = VALUES(user_id),
       last_accepted_at = VALUES(last_accepted_at), updated_at = VALUES(updated_at)`, [u.appId, u.openid, u.userType, u.userId, templateId, now, now]);
    const row = await db_1.default.queryOne('SELECT remain_count FROM wx_subscribe_grants WHERE app_id = ? AND openid = ? AND template_id = ?', [u.appId, u.openid, templateId]);
    return res.json((0, response_1.ok)({ remain: Number(row?.remain_count || 0) }));
});
/**
 * 新订单发布后，向所有还有推送配额的飞手发送订阅消息。
 * 由 orders 路由在创建订单后调用（不阻塞接口返回）。
 */
async function notifyNewOrder(order) {
    try {
        if (!ORDER_TEMPLATE_ID || !order?.id)
            return;
        const rows = await db_1.default.query('SELECT id, app_id, openid, remain_count FROM wx_subscribe_grants WHERE template_id = ? AND user_type = ? AND remain_count > 0', [ORDER_TEMPLATE_ID, 'pilot']);
        if (!rows.length)
            return;
        const data = buildOrderTemplateData(order);
        await Promise.all(rows.map(async (row) => {
            const result = await (0, wechat_1.sendSubscribeMessage)({
                appId: row.app_id,
                openid: row.openid,
                templateId: ORDER_TEMPLATE_ID,
                data,
                page: 'pages/pilot/hall/index',
            });
            if (result.ok) {
                await db_1.default.exec('UPDATE wx_subscribe_grants SET remain_count = GREATEST(remain_count - 1, 0), updated_at = ? WHERE id = ?', [Date.now(), row.id]);
            }
            else if (result.errcode === 43101) {
                // 用户已取消接收 → 清空配额，避免反复无效推送
                await db_1.default.exec('UPDATE wx_subscribe_grants SET remain_count = 0, updated_at = ? WHERE id = ?', [Date.now(), row.id]);
            }
            else {
                console.warn('[subscribe notify]', result.errcode, result.errmsg);
            }
        }));
    }
    catch (e) {
        console.warn('[subscribe notify]', e?.message || String(e));
    }
}
exports.default = router;
