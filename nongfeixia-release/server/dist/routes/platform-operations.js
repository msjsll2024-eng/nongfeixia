"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const db_1 = __importDefault(require("../db.js"));
const adminAuth_1 = require("../middleware/adminAuth.js");
const miniAuth_1 = require("../middleware/miniAuth.js");
const response_1 = require("../utils/response.js");
const router = (0, express_1.Router)();
function parseOpenIds(raw) {
    if (!raw)
        return [];
    if (Array.isArray(raw))
        return raw.map((s) => String(s || '').trim()).filter(Boolean);
    try {
        const arr = JSON.parse(String(raw));
        if (Array.isArray(arr))
            return arr.map((s) => String(s || '').trim()).filter(Boolean);
    }
    catch { }
    return [];
}
async function getCurrentOperation() {
    let row = await db_1.default.queryOne('SELECT * FROM platform_operations ORDER BY updated_at DESC, id DESC LIMIT 1', [], 'platform_operations');
    if (row)
        return row;
    const now = Date.now();
    const info = await db_1.default.exec('INSERT INTO platform_operations (pilot_settled_count, created_at, updated_at) VALUES (?, ?, ?)', [22, now, now]);
    row = await db_1.default.queryOne('SELECT * FROM platform_operations WHERE id = ? LIMIT 1', [info.insertId], 'platform_operations');
    return row;
}
function publicFields(row) {
    return {
        id: Number(row?.id || 0),
        pilot_settled_count: Number(row?.pilot_settled_count || 22),
        operation_manager_openids: parseOpenIds(row?.operation_manager_openids),
        updated_at: Number(row?.updated_at || 0),
    };
}
router.get('/public', async (_req, res) => {
    const row = await getCurrentOperation();
    return res.json((0, response_1.ok)(publicFields(row)));
});
router.get('/', adminAuth_1.adminAuth, async (_req, res) => {
    const row = await getCurrentOperation();
    return res.json((0, response_1.ok)(publicFields(row)));
});
router.put('/', adminAuth_1.adminAuth, async (req, res) => {
    const nextCount = Number(req.body?.pilot_settled_count);
    if (!Number.isFinite(nextCount) || nextCount < 0) {
        return res.status(400).json((0, response_1.BAD_PARAM)('飞手入驻数量不能为空且不能小于 0'));
    }
    const managerOpenIds = parseOpenIds(req.body?.operation_manager_openids);
    const row = await getCurrentOperation();
    const now = Date.now();
    await db_1.default.exec('UPDATE platform_operations SET pilot_settled_count = ?, operation_manager_openids = ?, updated_at = ? WHERE id = ?', [Math.floor(nextCount), JSON.stringify(managerOpenIds), now, Number(row?.id || 0)]);
    return res.json((0, response_1.ok)({
        id: Number(row?.id || 0),
        pilot_settled_count: Math.floor(nextCount),
        operation_manager_openids: managerOpenIds,
        updated_at: now,
    }, '保存成功'));
});
router.get('/users', adminAuth_1.adminAuth, async (_req, res) => {
    const pilots = await db_1.default.query("SELECT id, name as nickname, phone, wechat_openid, 'pilot' as user_type, last_login_at FROM pilots WHERE wechat_openid IS NOT NULL AND wechat_openid != '' ORDER BY last_login_at DESC", [], 'pilots');
    const customers = await db_1.default.query("SELECT id, nickname, phone, wechat_openid, 'customer' as user_type, last_login_at FROM customers WHERE wechat_openid IS NOT NULL AND wechat_openid != '' ORDER BY last_login_at DESC", [], 'customers');
    const map = new Map();
    for (const r of [...pilots, ...customers]) {
        const openid = String(r.wechat_openid || '');
        if (!openid)
            continue;
        if (!map.has(openid)) {
            map.set(openid, {
                openid,
                nickname: String(r.nickname || ''),
                phone: String(r.phone || ''),
                user_types: [],
                last_login_at: Number(r.last_login_at || 0),
            });
        }
        map.get(openid).user_types.push(String(r.user_type));
        if (Number(r.last_login_at || 0) > map.get(openid).last_login_at) {
            map.get(openid).last_login_at = Number(r.last_login_at || 0);
        }
    }
    const list = Array.from(map.values()).sort((a, b) => b.last_login_at - a.last_login_at);
    return res.json((0, response_1.ok)({ list }));
});
router.get('/mini/check', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.json((0, response_1.ok)({ is_manager: false }));
    const row = await getCurrentOperation();
    const ids = parseOpenIds(row?.operation_manager_openids);
    return res.json((0, response_1.ok)({ is_manager: ids.includes(String(u.openid)) }));
});
router.get('/mini/dashboard', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.status(403).json({ code: 403, msg: '未登录', data: null });
    const row = await getCurrentOperation();
    const ids = parseOpenIds(row?.operation_manager_openids);
    if (!ids.includes(String(u.openid))) {
        return res.status(403).json({ code: 403, msg: '无管理员权限', data: null });
    }
    const count = async (sql, params = []) => Number((await db_1.default.queryOne(sql, params))?.n || 0);
    const [pilotTotal, customerTotal, orgTotal, pendingCerts, pendingQuotes, pendingAcceptance, inProgress, todayOrders,] = await Promise.all([
        count('SELECT COUNT(1) as n FROM pilots'),
        count('SELECT COUNT(1) as n FROM customers'),
        count('SELECT COUNT(1) as n FROM pilot_organizations'),
        count("SELECT COUNT(1) as n FROM pilots WHERE certification_status = 'pending'"),
        count("SELECT COUNT(1) as n FROM orders WHERE status = 'pending_quote'"),
        count("SELECT COUNT(1) as n FROM orders WHERE status = 'pending_acceptance'"),
        count("SELECT COUNT(1) as n FROM orders WHERE status = 'working'"),
        count("SELECT COUNT(1) as n FROM orders WHERE created_at >= ?", [new Date().setHours(0, 0, 0, 0)]),
    ]);
    const todayTodo = pendingCerts + pendingQuotes + pendingAcceptance + inProgress;
    const todoItems = [];
    if (pendingCerts)
        todoItems.push({ type: 'cert', label: '飞手认证待审核', count: pendingCerts });
    if (pendingQuotes)
        todoItems.push({ type: 'quote', label: '订单待报价/抢单', count: pendingQuotes });
    if (inProgress)
        todoItems.push({ type: 'working', label: '作业进行中', count: inProgress });
    if (pendingAcceptance)
        todoItems.push({ type: 'acceptance', label: '作业待验收', count: pendingAcceptance });
    return res.json((0, response_1.ok)({
        pilot_settled_count: Number(row?.pilot_settled_count || 22),
        pilot_total: pilotTotal,
        customer_total: customerTotal,
        organization_total: orgTotal,
        today_orders: todayOrders,
        today_todo: todayTodo,
        todo_items: todoItems,
    }));
});
router.get('/mini/pilots', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.status(403).json({ code: 403, msg: '未登录', data: null });
    const row = await getCurrentOperation();
    const ids = parseOpenIds(row?.operation_manager_openids);
    if (!ids.includes(String(u.openid))) {
        return res.status(403).json({ code: 403, msg: '无管理员权限', data: null });
    }
    const page = Math.max(1, Number(req.query.page) || 1);
    const pageSize = Math.max(1, Math.min(100, Number(req.query.pageSize) || 20));
    const tab = String(req.query.tab || 'all');
    const kw = String(req.query.keyword || '').trim();
    const where = [];
    const params = [];
    if (tab === 'pending') {
        where.push("p.certification_status = 'pending'");
    }
    else if (tab === 'approved') {
        where.push("(p.certification_status = 'approved' OR p.certified = 1) AND p.status = 1");
    }
    else if (tab === 'disabled') {
        where.push('p.status = 0');
    }
    if (kw) {
        where.push('(p.name LIKE ? OR p.phone LIKE ? OR p.organization LIKE ?)');
        const like = `%${kw}%`;
        params.push(like, like, like);
    }
    const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const totalSql = `SELECT COUNT(1) as n FROM pilots p ${whereSql}`;
    const total = Number((await db_1.default.queryOne(totalSql, params))?.n || 0);
    const rows = await db_1.default.query(`SELECT p.id, p.name, p.phone, p.avatar, p.organization, p.certification_status, p.certified,
            p.status, p.certification_submitted_at, p.certification_region, p.rating, p.created_at,
            p.pilot_organization_id, po.name AS pilot_organization_name,
            p.wechat_openid
     FROM pilots p
     LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id
     ${whereSql}
     ORDER BY p.certification_status = 'pending' DESC, p.created_at DESC
     LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize], 'pilots');
    const openids = rows.map((r) => String(r.wechat_openid || '')).filter(Boolean);
    const phoneMap = new Map();
    if (openids.length) {
        const placeholders = openids.map(() => '?').join(',');
        const binds = await db_1.default.query(`SELECT openid, pure_phone FROM wx_phone_binds WHERE success = 1 AND openid IN (${placeholders}) ORDER BY created_at DESC`, openids, 'wx_phone_binds');
        for (const b of binds) {
            if (!phoneMap.has(b.openid))
                phoneMap.set(b.openid, b.pure_phone);
        }
    }
    const pilotIds = rows.map((r) => Number(r.id));
    const orderCounts = new Map();
    const completedCounts = new Map();
    if (pilotIds.length) {
        const placeholders = pilotIds.map(() => '?').join(',');
        const allOrders = await db_1.default.query(`SELECT pilot_id, status, COUNT(1) as n FROM orders WHERE pilot_id IN (${placeholders}) GROUP BY pilot_id, status`, pilotIds, 'orders');
        for (const o of allOrders) {
            const pid = Number(o.pilot_id);
            orderCounts.set(pid, (orderCounts.get(pid) || 0) + Number(o.n));
            if (o.status === 'completed') {
                completedCounts.set(pid, (completedCounts.get(pid) || 0) + Number(o.n));
            }
        }
    }
    const countSql = (extraWhere, extraParams = []) => db_1.default.queryOne(`SELECT COUNT(1) as n FROM pilots p ${extraWhere}`, extraParams);
    const [cPending, cApproved, cDisabled] = await Promise.all([
        countSql("WHERE p.certification_status = 'pending'"),
        countSql("WHERE (p.certification_status = 'approved' OR p.certified = 1) AND p.status = 1"),
        countSql('WHERE p.status = 0'),
    ]);
    const list = rows.map((r) => ({
        id: Number(r.id),
        name: String(r.name || ''),
        phone: String(r.phone || phoneMap.get(String(r.wechat_openid || '')) || ''),
        avatar: String(r.avatar || ''),
        organization: String(r.organization || r.pilot_organization_name || ''),
        certification_status: String(r.certification_status || 'none'),
        certified: Number(r.certified || 0),
        status: Number(r.status || 0),
        certification_region: String(r.certification_region || ''),
        rating: String(r.rating || '4.8'),
        created_at: Number(r.created_at || 0),
        certification_submitted_at: Number(r.certification_submitted_at || 0),
        order_count: orderCounts.get(Number(r.id)) || 0,
        completed_count: completedCounts.get(Number(r.id)) || 0,
    }));
    return res.json((0, response_1.ok)({
        list,
        total,
        page,
        pageSize,
        counts: {
            all: total,
            pending: Number(cPending?.n || 0),
            approved: Number(cApproved?.n || 0),
            disabled: Number(cDisabled?.n || 0),
        },
    }));
});
router.post('/mini/pilots/:id/approve', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.status(403).json({ code: 403, msg: '未登录', data: null });
    const row = await getCurrentOperation();
    if (!parseOpenIds(row?.operation_manager_openids).includes(String(u.openid))) {
        return res.status(403).json({ code: 403, msg: '无管理员权限', data: null });
    }
    const pilot = await db_1.default.queryOne('SELECT * FROM pilots WHERE id = ?', [req.params.id], 'pilots');
    if (!pilot)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    const now = Date.now();
    await db_1.default.exec(`UPDATE pilots SET certified = 1, certification_status = 'approved', certification_reviewed_at = ?, updated_at = ? WHERE id = ?`, [now, now, Number(req.params.id)]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    return res.json((0, response_1.ok)(null, '已通过审核'));
});
router.post('/mini/pilots/:id/reject', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.status(403).json({ code: 403, msg: '未登录', data: null });
    const row = await getCurrentOperation();
    if (!parseOpenIds(row?.operation_manager_openids).includes(String(u.openid))) {
        return res.status(403).json({ code: 403, msg: '无管理员权限', data: null });
    }
    const pilot = await db_1.default.queryOne('SELECT * FROM pilots WHERE id = ?', [req.params.id], 'pilots');
    if (!pilot)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    const note = String(req.body?.note || '资料不符合要求，请修改后重新提交').slice(0, 255);
    const now = Date.now();
    await db_1.default.exec(`UPDATE pilots SET certified = 0, certification_status = 'rejected', certification_note = ?, certification_reviewed_at = ?, updated_at = ? WHERE id = ?`, [note, now, now, Number(req.params.id)]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    return res.json((0, response_1.ok)(null, '已驳回'));
});
router.post('/mini/pilots/:id/disable', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.status(403).json({ code: 403, msg: '未登录', data: null });
    const row = await getCurrentOperation();
    if (!parseOpenIds(row?.operation_manager_openids).includes(String(u.openid))) {
        return res.status(403).json({ code: 403, msg: '无管理员权限', data: null });
    }
    const pilot = await db_1.default.queryOne('SELECT id FROM pilots WHERE id = ?', [req.params.id], 'pilots');
    if (!pilot)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    await db_1.default.exec('UPDATE pilots SET status = 0, updated_at = ? WHERE id = ?', [Date.now(), Number(req.params.id)]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    return res.json((0, response_1.ok)(null, '已停用账号'));
});
router.post('/mini/pilots/:id/enable', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.status(403).json({ code: 403, msg: '未登录', data: null });
    const row = await getCurrentOperation();
    if (!parseOpenIds(row?.operation_manager_openids).includes(String(u.openid))) {
        return res.status(403).json({ code: 403, msg: '无管理员权限', data: null });
    }
    const pilot = await db_1.default.queryOne('SELECT id FROM pilots WHERE id = ?', [req.params.id], 'pilots');
    if (!pilot)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    await db_1.default.exec('UPDATE pilots SET status = 1, updated_at = ? WHERE id = ?', [Date.now(), Number(req.params.id)]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    return res.json((0, response_1.ok)(null, '已启用账号'));
});
router.get('/mini/pilots/:id', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.status(403).json({ code: 403, msg: '未登录', data: null });
    const row = await getCurrentOperation();
    if (!parseOpenIds(row?.operation_manager_openids).includes(String(u.openid))) {
        return res.status(403).json({ code: 403, msg: '无管理员权限', data: null });
    }
    const p = await db_1.default.queryOne(`SELECT p.id, p.name, p.phone, p.avatar, p.age, p.gender, p.experience_years, p.organization,
            p.certification_status, p.certified, p.certification_region, p.certification_intro,
            p.certification_submitted_at, p.certification_reviewed_at, p.certification_note,
            p.id_card_front, p.id_card_back, p.certificates,
            p.status, p.rating, p.created_at, p.wechat_openid, p.pilot_organization_id,
            po.name AS pilot_organization_name
     FROM pilots p
     LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id
     WHERE p.id = ?`, [req.params.id], 'pilots');
    if (!p)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    let bindPhone = '';
    if (p.wechat_openid) {
        const bind = await db_1.default.queryOne('SELECT pure_phone FROM wx_phone_binds WHERE success = 1 AND openid = ? ORDER BY created_at DESC LIMIT 1', [p.wechat_openid], 'wx_phone_binds');
        bindPhone = String(bind?.pure_phone || '');
    }
    let certList = [];
    try {
        const parsed = JSON.parse(String(p.certificates || '[]'));
        if (Array.isArray(parsed)) {
            certList = parsed.map((c) => (typeof c === 'string' ? c : c?.url || '')).filter(Boolean);
        }
    }
    catch { }
    const stats = await db_1.default.queryOne(`SELECT COUNT(1) as total, SUM(status='completed') as completed FROM orders WHERE pilot_id = ?`, [p.id], 'orders');
    return res.json((0, response_1.ok)({
        id: Number(p.id),
        name: String(p.name || ''),
        phone: String(p.phone || bindPhone || ''),
        avatar: String(p.avatar || ''),
        age: p.age ? Number(p.age) : null,
        gender: String(p.gender || ''),
        experience_years: p.experience_years ? Number(p.experience_years) : null,
        organization: String(p.organization || p.pilot_organization_name || ''),
        certification_status: String(p.certification_status || 'none'),
        certified: Number(p.certified || 0),
        certification_region: String(p.certification_region || ''),
        certification_intro: String(p.certification_intro || ''),
        certification_note: String(p.certification_note || ''),
        certification_submitted_at: Number(p.certification_submitted_at || 0),
        certification_reviewed_at: Number(p.certification_reviewed_at || 0),
        id_card_front: String(p.id_card_front || ''),
        id_card_back: String(p.id_card_back || ''),
        certificates: certList,
        status: Number(p.status || 0),
        rating: String(p.rating || '4.8'),
        created_at: Number(p.created_at || 0),
        order_count: Number(stats?.total || 0),
        completed_count: Number(stats?.completed || 0),
    }));
});
router.delete('/mini/pilots/:id', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u)
        return res.status(403).json({ code: 403, msg: '未登录', data: null });
    const row = await getCurrentOperation();
    if (!parseOpenIds(row?.operation_manager_openids).includes(String(u.openid))) {
        return res.status(403).json({ code: 403, msg: '无管理员权限', data: null });
    }
    const id = Number(req.params.id);
    const pilot = await db_1.default.queryOne('SELECT id, wechat_openid FROM pilots WHERE id = ?', [id], 'pilots');
    if (!pilot)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    const orderRow = await db_1.default.queryOne('SELECT COUNT(1) as n FROM orders WHERE pilot_id = ? OR contracting_pilot_id = ?', [id, id], 'orders');
    if (Number(orderRow?.n || 0) > 0) {
        return res.status(400).json({ code: 400, msg: '该飞手存在订单绑定，请先解除再删除', data: null });
    }
    const openid = String(pilot.wechat_openid || '');
    await db_1.default.exec('DELETE FROM quotes WHERE pilot_id = ?', [id]);
    await db_1.default.exec('DELETE FROM reports WHERE pilot_id = ?', [id]);
    await db_1.default.exec('DELETE FROM prep_check_records WHERE pilot_id = ?', [id]);
    await db_1.default.exec('DELETE FROM wx_accounts WHERE (user_type = ? AND user_id = ?) OR openid = ?', ['pilot', id, openid]);
    await db_1.default.exec('DELETE FROM wx_phone_binds WHERE (user_type = ? AND user_id = ?) OR openid = ?', ['pilot', id, openid]);
    await db_1.default.exec('DELETE FROM wx_login_logs WHERE openid = ?', [openid]);
    await db_1.default.exec('DELETE FROM wx_subscribe_grants WHERE (user_type = ? AND user_id = ?) OR openid = ?', ['pilot', id, openid]);
    await db_1.default.exec('DELETE FROM pilots WHERE id = ?', [id]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    return res.json((0, response_1.ok)(null, '已删除'));
});
exports.default = router;
