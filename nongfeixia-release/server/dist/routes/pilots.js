"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const db_1 = __importDefault(require("../db.js"));
const response_1 = require("../utils/response.js");
const adminAuth_1 = require("../middleware/adminAuth.js");
const miniAuth_1 = require("../middleware/miniAuth.js");
const router = (0, express_1.Router)();
const listFormat = (row) => ({
    ...row,
    tags: Array.isArray(row?.tags) ? row.tags : (typeof row?.tags === 'string' ? JSON.parse(row.tags || '[]') : []),
    certificates: Array.isArray(row?.certificates) ? row.certificates : (typeof row?.certificates === 'string' ? JSON.parse(row.certificates || '[]') : []),
});
const fmtCertification = (pilot) => {
    if (!pilot || !pilot.certification_status || pilot.certification_status === 'none')
        return null;
    return {
        pilot_id: Number(pilot.id),
        apply_mode: pilot.certification_apply_mode || 'none',
        status: pilot.certification_status || 'none',
        note: pilot.certification_note || '',
        submitted_at: Number(pilot.certification_submitted_at || 0) || 0,
        reviewed_at: Number(pilot.certification_reviewed_at || 0) || 0,
        region: pilot.certification_region || '',
        intro: pilot.certification_intro || '',
        id_card_front: pilot.id_card_front || '',
        id_card_back: pilot.id_card_back || '',
        pilot_organization_id: pilot.pilot_organization_id ? Number(pilot.pilot_organization_id) : null,
        certificates: Array.isArray(pilot?.certificates) ? pilot.certificates : (typeof pilot?.certificates === 'string' ? JSON.parse(pilot.certificates || '[]') : []),
    };
};
const toBoolInt = (v, fallback = 0) => {
    if (v === undefined || v === null || v === '')
        return fallback;
    return Number(v) === 1 || v === true || v === '1' ? 1 : 0;
};
const toNullableNumber = (v) => {
    if (v === undefined || v === null || v === '')
        return null;
    const n = Number(v);
    return Number.isFinite(n) ? n : null;
};
const normalizePilotPayload = (body, fallback = {}) => {
    const b = body || {};
    const rawCertificates = b.certificates ?? fallback.certificates ?? [];
    const rawTags = b.tags ?? b.tagArr ?? fallback.tags ?? [];
    const parseArr = (v) => {
        if (Array.isArray(v))
            return v;
        if (typeof v === 'string') {
            try {
                return JSON.parse(v || '[]');
            }
            catch {
                return [];
            }
        }
        return [];
    };
    const certificates = parseArr(rawCertificates).map((item) => ({
        type: String(item?.type || 'other'),
        url: String(typeof item === 'string' ? item : item?.url || '').trim(),
        name: String(item?.name || '').trim(),
    })).filter((item) => item.url);
    const tags = parseArr(rawTags).map((item) => String(item || '').trim()).filter(Boolean);
    const gender = [1, 2].includes(Number(b.gender)) ? Number(b.gender) : 0;
    const certificationApplyMode = ['none', 'self', 'assist'].includes(String(b.certification_apply_mode || ''))
        ? String(b.certification_apply_mode)
        : (fallback.certification_apply_mode || 'none');
    const certificationStatus = ['none', 'pending', 'approved', 'rejected'].includes(String(b.certification_status || ''))
        ? String(b.certification_status)
        : (fallback.certification_status || 'none');
    return {
        external_id: String(b.external_id ?? fallback.external_id ?? '').trim(),
        type: String(b.type ?? fallback.type ?? 'socialPilot') || 'socialPilot',
        name: String(b.name ?? fallback.name ?? '').trim(),
        organization: String(b.organization ?? fallback.organization ?? '').trim(),
        pilot_organization_id: toNullableNumber(b.pilot_organization_id ?? fallback.pilot_organization_id),
        phone: String(b.phone ?? fallback.phone ?? '').trim(),
        certified: toBoolInt(b.certified, toBoolInt(fallback.certified, 0)),
        certificates,
        age: toNullableNumber(b.age ?? fallback.age),
        experience_years: toNullableNumber(b.experience_years ?? fallback.experience_years) ?? 0,
        rating: String(b.rating ?? fallback.rating ?? '4.8').trim() || '4.8',
        latitude: toNullableNumber(b.latitude ?? fallback.latitude),
        longitude: toNullableNumber(b.longitude ?? fallback.longitude),
        subtitle: String(b.subtitle ?? fallback.subtitle ?? '').trim(),
        tags,
        avatar: String(b.avatar ?? fallback.avatar ?? '').trim(),
        status: toBoolInt(b.status, toBoolInt(fallback.status, 1)),
        is_vip: toBoolInt(b.is_vip, toBoolInt(fallback.is_vip, 0)),
        gender,
        certification_apply_mode: certificationApplyMode,
        certification_status: certificationStatus,
        certification_note: String(b.certification_note ?? fallback.certification_note ?? '').trim(),
        certification_submitted_at: toNullableNumber(b.certification_submitted_at ?? fallback.certification_submitted_at),
        certification_reviewed_at: toNullableNumber(b.certification_reviewed_at ?? fallback.certification_reviewed_at),
        certification_region: String(b.certification_region ?? fallback.certification_region ?? '').trim(),
        certification_intro: String(b.certification_intro ?? fallback.certification_intro ?? '').trim(),
        id_card_front: String(b.id_card_front ?? fallback.id_card_front ?? '').trim(),
        id_card_back: String(b.id_card_back ?? fallback.id_card_back ?? '').trim(),
        wechat_openid: String(b.wechat_openid ?? fallback.wechat_openid ?? '').trim(),
        wechat_unionid: String(b.wechat_unionid ?? fallback.wechat_unionid ?? '').trim(),
        first_login_at: toNullableNumber(b.first_login_at ?? fallback.first_login_at),
        last_login_at: toNullableNumber(b.last_login_at ?? fallback.last_login_at),
        login_count: toNullableNumber(b.login_count ?? fallback.login_count) ?? 0,
    };
};
router.get('/', async (req, res) => {
    const page = Math.max(1, Number(req.query.page) || 1);
    const pageSize = Math.max(1, Math.min(200, Number(req.query.pageSize) || 20));
    const status = req.query.status === undefined || req.query.status === '' ? undefined : Number(req.query.status);
    const kw = req.query.keyword || '';
    const type = req.query.type === undefined || req.query.type === '' ? undefined : String(req.query.type);
    const orgId = req.query.org_id === undefined || req.query.org_id === '' ? undefined : Number(req.query.org_id);
    const where = [];
    const params = [];
    if (status !== undefined) {
        where.push('p.status = ?');
        params.push(status);
    }
    if (type) {
        where.push('p.type = ?');
        params.push(type);
    }
    if (orgId !== undefined) {
        where.push('p.pilot_organization_id = ?');
        params.push(orgId);
    }
    if (kw) {
        where.push('(p.name LIKE ? OR p.organization LIKE ? OR p.tags LIKE ? OR p.phone LIKE ? OR po.name LIKE ?)');
        const like = `%${kw}%`;
        params.push(like, like, like, like, like);
    }
    const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const total = Number((await db_1.default.queryOne(`SELECT COUNT(1) as n FROM pilots p LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id ${whereSql}`, params))?.n || 0);
    const rows = await db_1.default.Cache.getOrSet(`cache:pilots:list:${page}:${pageSize}:${JSON.stringify({ status: status ?? null, type, kw, orgId: orgId ?? null })}`, () => db_1.default.query(`SELECT p.*, po.name AS pilot_organization_name FROM pilots p LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id ${whereSql} ORDER BY p.created_at DESC LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize], 'pilots'), 45);
    const ordersCountMap = new Map();
    try {
        (await db_1.default.query('SELECT pilot_id, COUNT(1) as n FROM orders WHERE pilot_id IS NOT NULL GROUP BY pilot_id', [], 'orders')).forEach(r => ordersCountMap.set(Number(r.pilot_id), Number(r.n)));
    }
    catch { }
    const list = rows.map(listFormat).map((r) => ({ ...r, id: Number(r.id), order_count: ordersCountMap.get(Number(r.id)) || 0 }));
    return res.json((0, response_1.ok)({ list, total, page, pageSize }));
});
router.get('/mine/profile', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u || u.userType !== 'pilot')
        return res.status(403).json((0, response_1.FORBIDDEN)('仅飞手可访问'));
    const pilot = await db_1.default.queryOne('SELECT p.*, po.name AS pilot_organization_name FROM pilots p LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id WHERE p.id = ?', [u.userId], 'pilots');
    if (!pilot)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    return res.json((0, response_1.ok)({
        pilot: { ...listFormat(pilot), id: Number(pilot.id) },
        latest_certification: fmtCertification(pilot),
    }));
});
router.post('/mine/certification/self', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u || u.userType !== 'pilot')
        return res.status(403).json((0, response_1.FORBIDDEN)('仅飞手可访问'));
    const b = req.body || {};
    const nickname = String(b.nickname || '').trim().slice(0, 64);
    const avatar = String(b.avatar || '').trim().slice(0, 512);
    const phone = String(b.phone || '').trim().slice(0, 32);
    const gender = [1, 2].includes(Number(b.gender)) ? Number(b.gender) : 0;
    const age = Number(b.age || 0) || 0;
    const pilotType = String(b.pilot_type || 'socialPilot') === 'platformPilot' ? 'platformPilot' : 'socialPilot';
    const pilotOrganizationId = b.pilot_organization_id ? Number(b.pilot_organization_id) : null;
    const pilotOrganizationName = String(b.pilot_organization_name || '').trim().slice(0, 128);
    const certificates = Array.isArray(b.certificates) ? b.certificates : [];
    const idCardFront = String(b.id_card_front || '').trim().slice(0, 512);
    const idCardBack = String(b.id_card_back || '').trim().slice(0, 512);
    const region = String(b.region || '').trim().slice(0, 128);
    const intro = String(b.intro || '').trim().slice(0, 2000);
    const experienceYears = Math.max(0, Number(b.experience_years || 0) || 0);
    if (!nickname)
        return res.status(400).json((0, response_1.BAD_PARAM)('昵称不能为空'));
    if (!phone)
        return res.status(400).json((0, response_1.BAD_PARAM)('请先授权手机号'));
    if (!age)
        return res.status(400).json((0, response_1.BAD_PARAM)('请选择年龄'));
    if (!idCardFront || !idCardBack)
        return res.status(400).json((0, response_1.BAD_PARAM)('请上传身份证正反面'));
    if (!region)
        return res.status(400).json((0, response_1.BAD_PARAM)('请选择常驻地区'));
    const exist = await db_1.default.queryOne('SELECT * FROM pilots WHERE id = ?', [u.userId], 'pilots');
    if (!exist)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    const now = Date.now();
    await db_1.default.exec(`UPDATE pilots SET
       type=?, name=?, organization=?, pilot_organization_id=?, phone=?, certified=0, certificates=?, age=?, experience_years=?,
       avatar=?, gender=?, subtitle=?, certification_apply_mode='self', certification_status='pending', certification_note=?,
       certification_submitted_at=?, certification_reviewed_at=NULL, certification_region=?, certification_intro=?, id_card_front=?, id_card_back=?, updated_at=?
     WHERE id=?`, [
        pilotType,
        nickname,
        pilotOrganizationName || exist.organization || '',
        pilotOrganizationId,
        phone,
        JSON.stringify(certificates),
        age,
        experienceYears,
        avatar || exist.avatar || '',
        gender,
        '认证资料待审核，请耐心等待电话通知',
        '飞手自行认证资料已提交，等待人工审查',
        now,
        region,
        intro,
        idCardFront,
        idCardBack,
        now,
        u.userId,
    ]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    return res.json((0, response_1.ok)({ submitted: true }, '资料已提交，等待审查通过'));
});
router.post('/mine/certification/assist', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    if (!u || u.userType !== 'pilot')
        return res.status(403).json((0, response_1.FORBIDDEN)('仅飞手可访问'));
    const phone = String(req.body?.phone || '').trim().slice(0, 32);
    if (!phone)
        return res.status(400).json((0, response_1.BAD_PARAM)('请先授权手机号'));
    const exist = await db_1.default.queryOne('SELECT id, name, avatar FROM pilots WHERE id = ?', [u.userId], 'pilots');
    if (!exist)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    const now = Date.now();
    await db_1.default.exec(`UPDATE pilots SET
       phone=?, certified=0, subtitle=?, certification_apply_mode='assist', certification_status='pending',
       certification_note=?, certification_submitted_at=?, certification_reviewed_at=NULL, updated_at=?
     WHERE id=?`, [
        phone,
        '协助认证申请已提交，请注意接听电话',
        '用户申请协助认证，请回拨 177 开头海南号码完成飞手认证沟通',
        now,
        now,
        u.userId,
    ]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    return res.json((0, response_1.ok)({ submitted: true }, '已提交协助认证申请'));
});
router.get('/:id', async (req, res) => {
    const row = await db_1.default.queryOne('SELECT p.*, po.name AS pilot_organization_name FROM pilots p LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id WHERE p.id = ? OR p.external_id = ?', [req.params.id, req.params.id], 'pilots');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    return res.json((0, response_1.ok)({ ...listFormat(row), id: Number(row.id) }));
});
router.post('/', adminAuth_1.adminAuth, async (req, res) => {
    const body = normalizePilotPayload(req.body || {});
    if (!body.name)
        return res.status(400).json((0, response_1.BAD_PARAM)('name 必填'));
    const now = Date.now();
    const info = await db_1.default.exec(`INSERT INTO pilots (
      external_id, type, name, organization, pilot_organization_id, phone, certified, certificates, age, experience_years,
      rating, latitude, longitude, subtitle, tags, avatar, status, is_vip, gender,
      certification_apply_mode, certification_status, certification_note, certification_submitted_at, certification_reviewed_at,
      certification_region, certification_intro, id_card_front, id_card_back, wechat_openid, wechat_unionid,
      first_login_at, last_login_at, login_count, created_at, updated_at
    )
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [
        body.external_id || `r-${now}`,
        body.type || 'platformPilot',
        body.name,
        body.organization || '',
        body.pilot_organization_id || null,
        body.phone || '',
        body.certified ? 1 : 0,
        JSON.stringify(body.certificates || []),
        body.age || null,
        body.experience_years ?? 0,
        body.rating || '4.8',
        body.latitude || null,
        body.longitude || null,
        body.subtitle || '',
        JSON.stringify(body.tags || []),
        body.avatar || '',
        body.status === 0 ? 0 : 1,
        body.is_vip ? 1 : 0,
        body.gender ?? 0,
        body.certification_apply_mode || 'none',
        body.certification_status || 'none',
        body.certification_note || '',
        body.certification_submitted_at || null,
        body.certification_reviewed_at || null,
        body.certification_region || '',
        body.certification_intro || '',
        body.id_card_front || '',
        body.id_card_back || '',
        body.wechat_openid || '',
        body.wechat_unionid || '',
        body.first_login_at || null,
        body.last_login_at || null,
        body.login_count ?? 0,
        now,
        now,
    ]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    if (body.pilot_organization_id) {
        await db_1.default.exec('UPDATE pilot_organizations SET pilot_count = (SELECT COUNT(1) FROM pilots WHERE pilot_organization_id = ?), updated_at = ? WHERE id = ?', [body.pilot_organization_id, Date.now(), body.pilot_organization_id]);
    }
    return res.json((0, response_1.ok)({ id: info.insertId }));
});
router.put('/:id', adminAuth_1.adminAuth, async (req, res) => {
    const exist = await db_1.default.queryOne('SELECT * FROM pilots WHERE id = ?', [req.params.id], 'pilots');
    if (!exist)
        return res.status(404).json((0, response_1.NOT_FOUND)('飞手不存在'));
    const body = normalizePilotPayload(req.body || {}, exist);
    const newOrgId = body.pilot_organization_id !== undefined ? (body.pilot_organization_id || null) : exist.pilot_organization_id;
    await db_1.default.exec(`UPDATE pilots SET
       external_id=?, type=?, name=?, organization=?, pilot_organization_id=?, phone=?, certified=?, certificates=?, age=?, experience_years=?, rating=?,
       latitude=?, longitude=?, subtitle=?, tags=?, avatar=?, status=?, is_vip=?, gender=?,
       certification_apply_mode=?, certification_status=?, certification_note=?, certification_submitted_at=?, certification_reviewed_at=?,
       certification_region=?, certification_intro=?, id_card_front=?, id_card_back=?, wechat_openid=?, wechat_unionid=?,
       first_login_at=?, last_login_at=?, login_count=?, updated_at=? WHERE id = ?`, [
        body.external_id || exist.external_id,
        body.type ?? exist.type,
        body.name ?? exist.name,
        body.organization ?? exist.organization,
        newOrgId,
        body.phone ?? exist.phone,
        typeof body.certified === 'undefined' ? exist.certified : body.certified ? 1 : 0,
        JSON.stringify(body.certificates ?? (Array.isArray(exist.certificates) ? exist.certificates : JSON.parse(exist.certificates || '[]'))),
        body.age ?? exist.age,
        body.experience_years ?? exist.experience_years,
        body.rating ?? exist.rating,
        body.latitude ?? exist.latitude,
        body.longitude ?? exist.longitude,
        body.subtitle ?? exist.subtitle,
        JSON.stringify(body.tags ?? (Array.isArray(exist.tags) ? exist.tags : JSON.parse(exist.tags || '[]'))),
        body.avatar ?? exist.avatar,
        typeof body.status === 'undefined' ? exist.status : body.status ? 1 : 0,
        typeof body.is_vip === 'undefined' ? exist.is_vip : body.is_vip ? 1 : 0,
        body.gender ?? exist.gender ?? 0,
        body.certification_apply_mode ?? exist.certification_apply_mode ?? 'none',
        body.certification_status ?? exist.certification_status ?? 'none',
        body.certification_note ?? exist.certification_note ?? '',
        body.certification_submitted_at ?? exist.certification_submitted_at ?? null,
        body.certification_reviewed_at ?? exist.certification_reviewed_at ?? null,
        body.certification_region ?? exist.certification_region ?? '',
        body.certification_intro ?? exist.certification_intro ?? '',
        body.id_card_front ?? exist.id_card_front ?? '',
        body.id_card_back ?? exist.id_card_back ?? '',
        body.wechat_openid ?? exist.wechat_openid ?? '',
        body.wechat_unionid ?? exist.wechat_unionid ?? '',
        body.first_login_at ?? exist.first_login_at ?? null,
        body.last_login_at ?? exist.last_login_at ?? null,
        body.login_count ?? exist.login_count ?? 0,
        Date.now(),
        Number(req.params.id),
    ]);
    await db_1.default.Cache.delPattern('cache:pilots:*');
    const oldOrgId = exist.pilot_organization_id;
    if (oldOrgId) {
        await db_1.default.exec('UPDATE pilot_organizations SET pilot_count = (SELECT COUNT(1) FROM pilots WHERE pilot_organization_id = ?), updated_at = ? WHERE id = ?', [oldOrgId, Date.now(), oldOrgId]);
    }
    if (newOrgId && Number(newOrgId) !== Number(oldOrgId)) {
        await db_1.default.exec('UPDATE pilot_organizations SET pilot_count = (SELECT COUNT(1) FROM pilots WHERE pilot_organization_id = ?), updated_at = ? WHERE id = ?', [newOrgId, Date.now(), newOrgId]);
    }
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/:id', adminAuth_1.adminAuth, async (req, res) => {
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
