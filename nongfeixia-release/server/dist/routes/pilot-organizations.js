"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const db_1 = __importDefault(require("../db.js"));
const response_1 = require("../utils/response.js");
const adminAuth_1 = require("../middleware/adminAuth.js");
const router = (0, express_1.Router)();
const fmtPhotos = (v) => Array.isArray(v) ? v : (typeof v === 'string' ? JSON.parse(v || '[]') : []);
const listFormat = (row) => ({
    ...row,
    photos: fmtPhotos(row?.photos),
});
router.get('/', async (req, res) => {
    const page = Math.max(1, Number(req.query.page) || 1);
    const pageSize = Math.max(1, Math.min(200, Number(req.query.pageSize) || 20));
    const status = req.query.status === undefined || req.query.status === '' ? undefined : Number(req.query.status);
    const kw = req.query.keyword || '';
    const where = [];
    const params = [];
    if (status !== undefined) {
        where.push('status = ?');
        params.push(status);
    }
    if (kw) {
        where.push('(name LIKE ? OR org_code LIKE ? OR contact_name LIKE ? OR contact_phone LIKE ? OR address LIKE ?)');
        const like = `%${kw}%`;
        params.push(like, like, like, like, like);
    }
    const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const total = Number((await db_1.default.queryOne(`SELECT COUNT(1) as n FROM pilot_organizations ${whereSql}`, params))?.n || 0);
    const rows = await db_1.default.Cache.getOrSet(`cache:pilot_orgs:list:${page}:${pageSize}:${JSON.stringify({ status: status ?? null, kw })}`, () => db_1.default.query(`SELECT pilot_organizations.*,
        (SELECT COUNT(*) FROM pilots p WHERE p.pilot_organization_id = pilot_organizations.id) AS pilot_count,
        (SELECT GROUP_CONCAT(p.name SEPARATOR '、') FROM organization_captains oc JOIN pilots p ON p.id = oc.pilot_id
          WHERE oc.organization_id = pilot_organizations.id AND p.pilot_organization_id = pilot_organizations.id) AS captain_names
        FROM pilot_organizations ${whereSql} ORDER BY sort ASC, created_at DESC LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize], 'pilot_organizations'), 30);
    const list = rows.map(listFormat).map((r) => ({ ...r, id: Number(r.id) }));
    return res.json((0, response_1.ok)({ list, total, page, pageSize }));
});
router.get('/all', async (_req, res) => {
    const rows = await db_1.default.Cache.getOrSet('cache:pilot_orgs:all', () => db_1.default.query('SELECT id, org_code, name, avatar, status FROM pilot_organizations WHERE status = 1 ORDER BY sort ASC, name ASC', [], 'pilot_organizations'), 60);
    return res.json((0, response_1.ok)(rows.map((r) => ({ ...r, id: Number(r.id) }))));
});
router.get('/:id/captains', adminAuth_1.adminAuth, async (req, res, next) => {
    try {
        const members = await db_1.default.query(`SELECT p.id, p.name, p.phone, p.avatar, p.status, (p.wechat_openid IS NOT NULL AND p.wechat_openid <> '') AS has_account,
        (oc.pilot_id IS NOT NULL) AS is_captain, COALESCE(oc.can_manage_members, 1) AS can_manage_members,
        COALESCE(oc.can_dispatch, 1) AS can_dispatch FROM pilots p
        LEFT JOIN organization_captains oc ON oc.pilot_id = p.id AND oc.organization_id = p.pilot_organization_id
        WHERE p.pilot_organization_id = ? ORDER BY p.id`, [req.params.id]);
        res.json((0, response_1.ok)(members));
    }
    catch (error) {
        next(error);
    }
});
router.put('/:id/captains/:pilotId', adminAuth_1.adminAuth, async (req, res, next) => {
    try {
        const body = req.body || {};
        if (typeof body.is_captain !== 'boolean' || typeof body.can_manage_members !== 'boolean' || typeof body.can_dispatch !== 'boolean') {
            return res.status(400).json((0, response_1.BAD_PARAM)('权限参数必须为布尔值'));
        }
        const error = await db_1.default.tx(async (conn) => {
            const c = db_1.default.connWrap(conn);
            const org = await c.queryOne('SELECT id FROM pilot_organizations WHERE id = ? FOR UPDATE', [req.params.id]);
            const p = await c.queryOne('SELECT id, pilot_organization_id, status, wechat_openid FROM pilots WHERE id = ? FOR UPDATE', [req.params.pilotId]);
            if (!org || !p || Number(p.pilot_organization_id) !== Number(org.id))
                return '只能配置本组织成员';
            if (!body.is_captain) {
                await c.exec('DELETE FROM organization_captains WHERE organization_id = ? AND pilot_id = ?', [org.id, p.id]);
                return '';
            }
            if (Number(p.status) !== 1 || !p.wechat_openid)
                return '请选择已绑定微信账号且正常启用的成员';
            await c.exec(`INSERT INTO organization_captains
        (pilot_id, organization_id, can_manage_members, can_dispatch, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE organization_id = VALUES(organization_id), can_manage_members = VALUES(can_manage_members),
          can_dispatch = VALUES(can_dispatch), updated_at = VALUES(updated_at)`, [p.id, org.id, Number(body.can_manage_members), Number(body.can_dispatch), Date.now(), Date.now()]);
            return '';
        });
        if (error)
            return res.status(400).json((0, response_1.BAD_PARAM)(error));
        await db_1.default.Cache.delPattern('cache:pilot_orgs:*');
        return res.json((0, response_1.ok)(null, '队长权限已更新'));
    }
    catch (error) {
        next(error);
    }
});
router.get('/:id', async (req, res) => {
    const row = await db_1.default.queryOne('SELECT * FROM pilot_organizations WHERE id = ?', [req.params.id], 'pilot_organizations');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('组织不存在'));
    const pilots = await db_1.default.query('SELECT id, name, avatar, type, status FROM pilots WHERE pilot_organization_id = ? ORDER BY created_at DESC', [req.params.id], 'pilots');
    return res.json((0, response_1.ok)({ ...listFormat(row), id: Number(row.id), pilots }));
});
router.post('/', adminAuth_1.adminAuth, async (req, res) => {
    const body = req.body || {};
    if (!body.name)
        return res.status(400).json((0, response_1.BAD_PARAM)('name 必填'));
    const orgCode = body.org_code || `ORG${Date.now().toString().slice(-6)}`;
    const info = await db_1.default.exec(`INSERT INTO pilot_organizations (org_code, name, intro, avatar, photos, address, business_license, contact_name, contact_phone, sort, status, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [
        orgCode,
        body.name,
        body.intro || '',
        body.avatar || '',
        typeof body.photos === 'string' ? body.photos : JSON.stringify(body.photos || []),
        body.address || '',
        body.business_license || '',
        body.contact_name || '',
        body.contact_phone || '',
        body.sort || 0,
        body.status === 0 ? 0 : 1,
        Date.now(),
    ]);
    await db_1.default.Cache.delPattern('cache:pilot_orgs:*');
    return res.json((0, response_1.ok)({ id: info.insertId, org_code: orgCode }));
});
router.put('/:id', adminAuth_1.adminAuth, async (req, res) => {
    const exist = await db_1.default.queryOne('SELECT * FROM pilot_organizations WHERE id = ?', [req.params.id], 'pilot_organizations');
    if (!exist)
        return res.status(404).json((0, response_1.NOT_FOUND)('组织不存在'));
    const body = req.body || {};
    await db_1.default.exec(`UPDATE pilot_organizations SET name=?, intro=?, avatar=?, photos=?, address=?, business_license=?, contact_name=?, contact_phone=?, sort=?, status=?, updated_at=? WHERE id = ?`, [
        body.name ?? exist.name,
        body.intro ?? exist.intro,
        body.avatar ?? exist.avatar,
        typeof body.photos === 'string' ? body.photos : JSON.stringify(body.photos ?? fmtPhotos(exist.photos)),
        body.address ?? exist.address,
        body.business_license ?? exist.business_license,
        body.contact_name ?? exist.contact_name,
        body.contact_phone ?? exist.contact_phone,
        body.sort ?? exist.sort,
        typeof body.status === 'undefined' ? exist.status : body.status ? 1 : 0,
        Date.now(),
        Number(req.params.id),
    ]);
    await db_1.default.Cache.delPattern('cache:pilot_orgs:*');
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/:id', adminAuth_1.adminAuth, async (req, res) => {
    const exist = await db_1.default.queryOne('SELECT * FROM pilot_organizations WHERE id = ?', [req.params.id], 'pilot_organizations');
    if (!exist)
        return res.status(404).json((0, response_1.NOT_FOUND)('组织不存在'));
    const pilotCount = Number((await db_1.default.queryOne('SELECT COUNT(1) as n FROM pilots WHERE pilot_organization_id = ?', [req.params.id]))?.n || 0);
    if (pilotCount > 0) {
        return res.status(400).json((0, response_1.BAD_PARAM)(`该组织下还有 ${pilotCount} 名飞手，请先调整飞手归属后再删除`));
    }
    const orderCount = await db_1.default.queryOne('SELECT COUNT(*) AS n FROM orders WHERE service_organization_id = ?', [req.params.id]);
    if (Number(orderCount?.n))
        return res.status(400).json((0, response_1.BAD_PARAM)('组织有关联历史订单，不允许删除'));
    await db_1.default.exec('DELETE FROM pilot_organizations WHERE id = ?', [req.params.id]);
    await db_1.default.Cache.delPattern('cache:pilot_orgs:*');
    return res.json((0, response_1.ok)(null, '删除成功'));
});
exports.default = router;
