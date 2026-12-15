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
const reports_1 = require("./reports.js");
const subscribe_1 = require("./subscribe.js");
const router = (0, express_1.Router)();
const rnd = () => Math.floor(1000 + Math.random() * 9000);
router.get('/featured', async (req, res) => {
    const limit = Math.min(20, Number(req.query.limit || 3));
    const rows = await db_1.default.Cache.getOrSet(`cache:orders:featured:${limit}`, () => db_1.default.query('SELECT * FROM orders WHERE featured = 1 ORDER BY updated_at DESC LIMIT ?', [limit], 'orders'), 30);
    return res.json((0, response_1.ok)(rows));
});
router.get('/home', async (req, res) => {
    const limit = Math.min(20, Number(req.query.limit || 6));
    const rows = await db_1.default.Cache.getOrSet(`cache:orders:home:${limit}`, () => db_1.default.query('SELECT * FROM orders ORDER BY featured DESC, updated_at DESC LIMIT ?', [limit], 'orders'), 20);
    return res.json((0, response_1.ok)(rows));
});
router.get('/', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const page = Math.max(1, Number(req.query.page) || 1);
    const pageSize = Math.max(1, Math.min(200, Number(req.query.pageSize) || 20));
    const kw = req.query.keyword || '';
    const status = req.query.status || '';
    const u = req.miniUser;
    const isAdmin = req.admin;
    const where = [];
    const params = [];
    if (!isAdmin) {
        if (u?.userType === 'customer') {
            where.push('(o.customer_id = ? OR o.is_demo = 1)');
            params.push(u.userId);
        }
        else if (u?.userType === 'pilot') {
            where.push('(o.pilot_id = ? OR (o.pilot_id IS NULL AND o.pilot_name = (SELECT name FROM pilots WHERE id = ? LIMIT 1)))');
            params.push(u.userId, u.userId);
        }
    }
    if (kw) {
        where.push('(o.location_name LIKE ? OR o.crop LIKE ? OR o.id LIKE ?)');
        const like = `%${kw}%`;
        params.push(like, like, like);
    }
    if (status) {
        where.push('o.status = ?');
        params.push(status);
    }
    const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const totalRow = await db_1.default.queryOne(`SELECT COUNT(1) as n FROM orders o ${whereSql}`, params);
    const total = Number(totalRow?.n || 0);
    const list = await db_1.default.query(`SELECT o.*, COALESCE(po.name, p.organization) AS pilot_organization FROM orders o LEFT JOIN pilots p ON o.pilot_id = p.id LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id ${whereSql} ORDER BY o.updated_at DESC LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize], 'orders');
    if (list.length) {
        const ids = list.map((o) => o.id);
        const placeholders = ids.map(() => '?').join(',');
        const accRows = await db_1.default.query(`SELECT ar.* FROM acceptance_records ar INNER JOIN (SELECT order_id, MAX(created_at) AS max_at FROM acceptance_records WHERE order_id IN (${placeholders}) GROUP BY order_id) m ON ar.order_id = m.order_id AND ar.created_at = m.max_at`, ids, 'acceptance_records');
        const accMap = new Map();
        accRows.forEach((r) => accMap.set(r.order_id, r));
        list.forEach((o) => {
            o.acceptance = accMap.get(o.id) || null;
        });
    }
    return res.json((0, response_1.ok)({ list, total, page, pageSize }));
});
router.get('/:id', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const row = await db_1.default.queryOne('SELECT o.*, COALESCE(po.name, p.organization) AS pilot_organization FROM orders o LEFT JOIN pilots p ON o.pilot_id = p.id LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id WHERE o.id = ?', [req.params.id], 'orders');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('任务不存在'));
    const u = req.miniUser;
    const isAdmin = req.admin;
    if (!isAdmin && u) {
        if (u.userType === 'customer' && row.customer_id && Number(row.customer_id) !== u.userId && Number(row.is_demo) !== 1)
            return res.status(403).json((0, response_1.FORBIDDEN)());
        if (u.userType === 'pilot' && row.pilot_id && Number(row.pilot_id) !== u.userId) {
            return res.status(403).json((0, response_1.FORBIDDEN)());
        }
    }
    const quotes = await db_1.default.query('SELECT q.*, COALESCE(po.name, p.organization) AS pilot_organization FROM quotes q LEFT JOIN pilots p ON q.pilot_id = p.id LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id WHERE q.order_id = ? ORDER BY q.created_at ASC', [row.id], 'quotes');
    const acceptanceList = await db_1.default.query('SELECT * FROM acceptance_records WHERE order_id = ? ORDER BY created_at DESC', [row.id], 'acceptance_records');
    const acceptance = acceptanceList.length ? acceptanceList[0] : null;
    const report = await db_1.default.queryOne('SELECT id, report_no FROM reports WHERE order_id = ? LIMIT 1', [row.id], 'reports');
    const workData = await db_1.default.query('SELECT * FROM order_work_data WHERE order_id = ? ORDER BY sort ASC, id DESC', [row.id], 'order_work_data');
    const ftCount = await db_1.default.queryOne('SELECT COUNT(1) as n FROM order_flight_tracks WHERE order_id = ?', [row.id]);
    return res.json((0, response_1.ok)({ ...row, quotes, acceptance, acceptance_list: acceptanceList, has_report: !!report, report_no: report?.report_no || null, work_data: workData, flight_tracks_count: Number(ftCount?.n || 0) }));
});
router.get('/:id/report', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const row = await db_1.default.queryOne('SELECT * FROM reports WHERE order_id = ?', [req.params.id], 'reports');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('该任务暂未生成作业报告'));
    const parseObj = (v, fallback) => {
        if (typeof v === 'string') {
            try {
                return JSON.parse(v || 'null') ?? fallback;
            }
            catch {
                return fallback;
            }
        }
        return v ?? fallback;
    };
    const live = await (0, reports_1.buildReportFromOrder)(req.params.id);
    const base = {
        ...row,
        tags: parseObj(row.tags, []),
        timeline: parseObj(row.timeline, []),
        trace_grid: parseObj(row.trace_grid, {}),
        attachments: parseObj(row.attachments, []),
    };
    return res.json((0, response_1.ok)({
        ...base,
        timeline: live.timeline.length ? live.timeline : base.timeline,
        attachments: live.attachments.length ? live.attachments : base.attachments,
        trace_grid: Object.keys(live.trace_grid).length ? live.trace_grid : base.trace_grid,
    }));
});
router.post('/', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const b = req.body || {};
    if (!b.crop || !b.service_type)
        return res.status(400).json((0, response_1.BAD_PARAM)('crop/service_type 必填'));
    const u = req.miniUser;
    const isAdmin = !!req.admin;
    let creatorType = 'admin';
    let creatorName = '官方发布';
    let customerId = isAdmin ? (b.customer_id ? Number(b.customer_id) : null) : null;
    let customerCertified = true;
    if (!isAdmin) {
        if (u?.userType === 'customer') {
            creatorType = 'customer';
            customerId = u.userId;
            const c = await db_1.default.queryOne('SELECT nickname, certified FROM customers WHERE id = ?', [u.userId]);
            creatorName = c?.nickname || `需求方${u.userId}`;
            customerCertified = Number(c?.certified || 0) === 1;
        }
        else {
            return res.status(403).json((0, response_1.FORBIDDEN)());
        }
    }
    const orderType = ['dispatch', 'rush', 'quote'].includes(String(b.order_type))
        ? String(b.order_type)
        : (b.price ? 'rush' : 'quote');
    const requestedLandIds = Array.isArray(b.farm_land_ids)
        ? Array.from(new Set(b.farm_land_ids.map(Number).filter((id) => Number.isInteger(id) && id > 0)))
        : [];
    let farmLandData = [];
    if (requestedLandIds.length) {
        if (!customerId)
            return res.status(400).json((0, response_1.BAD_PARAM)('关联地块需要需求方账号'));
        const rows = await db_1.default.query(`SELECT l.*, f.name AS farm_name FROM farm_lands l
       INNER JOIN farms f ON f.id = l.farm_id AND f.deleted_at IS NULL
       WHERE l.customer_id = ? AND l.deleted_at IS NULL AND l.id IN (${requestedLandIds.map(() => '?').join(',')})`, [customerId, ...requestedLandIds], 'farm_lands');
        if (rows.length !== requestedLandIds.length)
            return res.status(403).json((0, response_1.FORBIDDEN)('所选地块不存在或无权使用'));
        const rowById = new Map(rows.map((row) => [Number(row.id), row]));
        farmLandData = requestedLandIds.map((id) => {
            const row = rowById.get(id);
            const boundary = Array.isArray(row.boundary) ? row.boundary : [];
            const boundaryPoints = boundary.map((point) => ({
                latitude: Number(point.latitude ?? point.lat),
                longitude: Number(point.longitude ?? point.lng),
            })).filter((point) => Number.isFinite(point.latitude) && Number.isFinite(point.longitude));
            const latitude = row.latitude != null
                ? Number(row.latitude)
                : boundaryPoints.length
                    ? boundaryPoints.reduce((sum, point) => sum + point.latitude, 0) / boundaryPoints.length
                    : null;
            const longitude = row.longitude != null
                ? Number(row.longitude)
                : boundaryPoints.length
                    ? boundaryPoints.reduce((sum, point) => sum + point.longitude, 0) / boundaryPoints.length
                    : null;
            return {
                id,
                farm_id: Number(row.farm_id),
                farm_name: row.farm_name || '',
                name: row.name,
                crop: row.crop || '',
                acreage: Number(row.area_calc || row.acreage || 0),
                latitude,
                longitude,
                location_name: row.location_name || '',
                address: row.address || '',
                boundary,
            };
        });
    }
    if (!b.location_name && !farmLandData.length)
        return res.status(400).json((0, response_1.BAD_PARAM)('请选择作业地块'));
    const locationName = (farmLandData.length
        ? (farmLandData.length === 1
            ? [farmLandData[0].farm_name, farmLandData[0].name].filter(Boolean).join(' · ')
            : `${farmLandData.length}个地块：${farmLandData.map((land) => land.name).join('、')}`)
        : String(b.location_name)).slice(0, 255);
    const acreage = farmLandData.length
        ? farmLandData.reduce((sum, land) => sum + land.acreage, 0)
        : Number(b.acreage || 0);
    if (!Number.isFinite(acreage) || acreage <= 0)
        return res.status(400).json((0, response_1.BAD_PARAM)('作业面积必须大于0'));
    const locationsWithCoords = farmLandData.filter((land) => Number.isFinite(land.latitude) && Number.isFinite(land.longitude));
    const locationLatitude = locationsWithCoords.length
        ? locationsWithCoords.reduce((sum, land) => sum + land.latitude, 0) / locationsWithCoords.length
        : (b.location_latitude == null ? null : Number(b.location_latitude));
    const locationLongitude = locationsWithCoords.length
        ? locationsWithCoords.reduce((sum, land) => sum + land.longitude, 0) / locationsWithCoords.length
        : (b.location_longitude == null ? null : Number(b.location_longitude));
    const expectedWorkDate = b.expected_work_date ? String(b.expected_work_date) : null;
    if (expectedWorkDate && !/^\d{4}-\d{2}-\d{2}$/.test(expectedWorkDate)) {
        return res.status(400).json((0, response_1.BAD_PARAM)('期望作业日期格式无效'));
    }
    const voiceUrl = b.voice_url ? String(b.voice_url) : null;
    if (voiceUrl && !/^\/uploads\/orders\/\d+-[a-f0-9]{16}\.(mp3|m4a|aac|wav|amr)$/i.test(voiceUrl)) {
        return res.status(400).json((0, response_1.BAD_PARAM)('录音文件地址无效'));
    }
    const id = b.id || `order-${Date.now()}-${rnd()}`;
    // 已认证农户直接进入正常流转；未认证农户先进入「待审核」，由后台调状态后进入待接单/待报价
    const normalStatus = b.price ? 'pending_pickup' : 'pending_quote';
    const status = isAdmin
        ? (b.status || normalStatus)
        : (customerCertified ? normalStatus : 'pending_review');
    const info = await db_1.default.exec(`INSERT INTO orders (id, customer_id, location_id, location_name, crop, acreage, service_type, price, note, status, pilot_name, pilot_id, selected_quote_price, quotes_count, can_edit, featured, created_at, updated_at, location_markers, location_polygons, customer_requirement, location_latitude, location_longitude, farm_land_ids, farm_land_data, voice_url, order_type, expected_work_date, creator_type, creator_name)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 0, 1, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [
        id, customerId, requestedLandIds.length ? `lands-${requestedLandIds.join('-')}` : (b.location_id || `loc-${rnd()}`), locationName, b.crop, acreage, b.service_type,
        b.price ? Number(b.price) : null, b.note || '', status,
        b.pilot_name || '', b.pilot_id || null, b.selected_quote_price ? Number(b.selected_quote_price) : null,
        b.featured ? 1 : 0, Date.now(), Date.now(),
        farmLandData.length
            ? JSON.stringify(farmLandData.filter((land) => land.latitude != null).map((land) => ({ latitude: land.latitude, longitude: land.longitude, name: land.name })))
            : (b.location_markers || ''),
        farmLandData.length
            ? JSON.stringify(farmLandData.map((land) => land.boundary).filter((boundary) => boundary.length >= 3))
            : (b.location_polygons || ''),
        b.customer_requirement || '',
        locationLatitude,
        locationLongitude,
        JSON.stringify(requestedLandIds),
        JSON.stringify(farmLandData),
        voiceUrl,
        orderType,
        expectedWorkDate,
        creatorType, creatorName,
    ]);
    await db_1.default.Cache.delPattern('cache:orders:*');
    // 发布新订单后向已授权飞手推送订阅消息（待审核订单暂不推送，审核通过后再进入大厅）
    if (status !== 'pending_review') {
        (0, subscribe_1.notifyNewOrder)({
            id, crop: b.crop, acreage, service_type: b.service_type, location_name: locationName,
        }).catch(() => null);
    }
    return res.json((0, response_1.ok)({ id, changes: info.affectedRows, lastInsertRowid: info.insertId }));
});
router.put('/:id', adminAuth_1.adminAuth, async (req, res) => {
    const ex = await db_1.default.queryOne('SELECT * FROM orders WHERE id = ?', [req.params.id], 'orders');
    if (!ex)
        return res.status(404).json((0, response_1.NOT_FOUND)('任务不存在'));
    const b = req.body || {};
    const patchCustomerId = b.customer_id !== undefined ? (b.customer_id ? Number(b.customer_id) : null) : ex.customer_id;
    await db_1.default.exec(`UPDATE orders SET customer_id=?, location_id=?, location_name=?, crop=?, acreage=?, service_type=?, price=?, note=?,
       status=?, pilot_name=?, pilot_id=?, selected_quote_price=?, quotes_count=?, can_edit=?, featured=?, updated_at=?,
       location_markers=?, location_polygons=?, customer_requirement=?, location_latitude=?, location_longitude=?,
       farm_land_ids=?, farm_land_data=?, voice_url=?, order_type=?, expected_work_date=? WHERE id = ?`, [
        patchCustomerId, b.location_id ?? ex.location_id, b.location_name ?? ex.location_name,
        b.crop ?? ex.crop, b.acreage !== undefined ? Number(b.acreage) : Number(ex.acreage),
        b.service_type ?? ex.service_type, b.price !== undefined ? (b.price ? Number(b.price) : null) : ex.price,
        b.note ?? ex.note, b.status ?? ex.status, b.pilot_name ?? ex.pilot_name,
        b.pilot_id !== undefined ? (b.pilot_id || null) : ex.pilot_id,
        b.selected_quote_price !== undefined ? (b.selected_quote_price ? Number(b.selected_quote_price) : null) : ex.selected_quote_price,
        b.quotes_count ?? ex.quotes_count, b.can_edit === undefined ? ex.can_edit : b.can_edit ? 1 : 0,
        b.featured === undefined ? ex.featured : b.featured ? 1 : 0, Date.now(),
        b.location_markers ?? ex.location_markers,
        b.location_polygons ?? ex.location_polygons,
        b.customer_requirement ?? ex.customer_requirement,
        b.location_latitude ?? ex.location_latitude,
        b.location_longitude ?? ex.location_longitude,
        JSON.stringify(b.farm_land_ids !== undefined ? b.farm_land_ids : (ex.farm_land_ids || [])),
        JSON.stringify(b.farm_land_data !== undefined ? b.farm_land_data : (ex.farm_land_data || [])),
        b.voice_url ?? ex.voice_url,
        b.order_type ?? ex.order_type,
        b.expected_work_date ?? ex.expected_work_date,
        ex.id,
    ]);
    await db_1.default.Cache.delPattern('cache:orders:*');
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.get('/:id/quotes', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const quotes = await db_1.default.query('SELECT q.*, COALESCE(po.name, p.organization) AS pilot_organization FROM quotes q LEFT JOIN pilots p ON q.pilot_id = p.id LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id WHERE q.order_id = ? ORDER BY q.created_at ASC', [req.params.id], 'quotes');
    return res.json((0, response_1.ok)(quotes));
});
router.post('/:id/quotes', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const b = req.body || {};
    if (!b.pilot_name || !b.price)
        return res.status(400).json((0, response_1.BAD_PARAM)('pilot_name/price 必填'));
    const order = await db_1.default.queryOne('SELECT * FROM orders WHERE id = ?', [req.params.id], 'orders');
    if (!order)
        return res.status(404).json((0, response_1.NOT_FOUND)('任务不存在'));
    const pilotId = b.pilot_id || null;
    const info = await db_1.default.exec(`INSERT INTO quotes (order_id, pilot_id, pilot_name, type_label, distance, score, price, arrival_hint, tags, is_won, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?)`, [
        req.params.id, pilotId, b.pilot_name, b.type_label || '报价', b.distance || '',
        b.score || '4.8', Number(b.price), b.arrival_hint || b.note || '', JSON.stringify(b.tags || []), Date.now(),
    ]);
    await db_1.default.exec("UPDATE orders SET quotes_count = quotes_count + 1, updated_at = ?, status = CASE WHEN status = ? THEN ? ELSE status END WHERE id = ?", [Date.now(), 'pending_pickup', 'pending_quote', req.params.id]);
    await db_1.default.Cache.delPattern('cache:orders:*');
    await db_1.default.Cache.delPattern('cache:quotes:*');
    return res.json((0, response_1.ok)({ id: info.insertId }));
});
router.post('/:id/accept', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const order = await db_1.default.queryOne('SELECT * FROM orders WHERE id = ?', [req.params.id], 'orders');
    if (!order)
        return res.status(404).json((0, response_1.NOT_FOUND)('任务不存在'));
    const u = req.miniUser;
    const isAdmin = req.admin;
    let pilotId = null;
    let pilotName = '';
    if (isAdmin) {
        pilotId = req.body?.pilot_id || order.pilot_id || null;
        pilotName = req.body?.pilot_name || order.pilot_name || '';
    }
    else if (u?.userType === 'pilot') {
        pilotId = u.userId;
        const pilotRow = await db_1.default.queryOne('SELECT name FROM pilots WHERE id = ?', [u.userId], 'pilots');
        pilotName = pilotRow?.name || `飞手${u.userId}`;
    }
    else {
        return res.status(403).json((0, response_1.FORBIDDEN)());
    }
    if (!pilotId && !pilotName)
        return res.status(400).json((0, response_1.BAD_PARAM)('无法确定飞手身份'));
    if (!['pending_pickup', 'pending_quote'].includes(order.status)) {
        return res.status(400).json((0, response_1.BAD_PARAM)('当前订单状态不可接单'));
    }
    const price = Number(order.price) > 0 ? Number(order.price) : null;
    const result = await db_1.default.exec(`UPDATE orders SET pilot_id = ?, pilot_name = ?, selected_quote_price = ?, can_edit = 0,
      contracting_pilot_id = ?, service_organization_id = (SELECT NULLIF(pilot_organization_id, 0) FROM pilots WHERE id = ?),
      status = 'pending_confirm', updated_at = ? WHERE id = ? AND status IN ('pending_pickup', 'pending_quote')`, [pilotId, pilotName, price, pilotId, pilotId, Date.now(), req.params.id]);
    if (!result.affectedRows)
        return res.status(409).json((0, response_1.BAD_PARAM)('订单已被承接，请刷新'));
    await db_1.default.Cache.delPattern('cache:orders:*');
    return res.json((0, response_1.ok)(null, '接单成功'));
});
router.patch('/:id/status', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const ex = await db_1.default.queryOne('SELECT * FROM orders WHERE id = ?', [req.params.id], 'orders');
    if (!ex)
        return res.status(404).json((0, response_1.NOT_FOUND)('任务不存在'));
    const rawStatus = req.body?.status;
    const status = String(rawStatus || '').trim();
    if (!status)
        return res.status(400).json((0, response_1.BAD_PARAM)('status 必填'));
    const allowedStatus = new Set(['pending_review', 'pending_quote', 'pending_pickup', 'platform_guarantee', 'pending_supplement', 'pending_confirm', 'pending_start', 'working', 'pending_acceptance', 'acceptance_failed', 'completed', 'canceled']);
    if (!allowedStatus.has(status))
        return res.status(400).json((0, response_1.BAD_PARAM)('非法 status 值'));
    const u = req.miniUser;
    const isAdmin = req.admin;
    if (!isAdmin) {
        if (u?.userType === 'pilot') {
            const pilotIds = [ex.pilot_id];
            if (ex.pilot_name && !pilotIds.some(Boolean)) {
                const r = await db_1.default.queryOne('SELECT id FROM pilots WHERE name = ? LIMIT 1', [ex.pilot_name], 'pilots');
                if (r)
                    pilotIds.push(r.id);
            }
            if (!pilotIds.some(v => Number(v) === u.userId))
                return res.status(403).json((0, response_1.FORBIDDEN)());
        }
        else if (u?.userType === 'customer') {
            if (ex.customer_id && Number(ex.customer_id) !== u.userId)
                return res.status(403).json((0, response_1.FORBIDDEN)());
            const customerOps = new Set(['canceled', 'pending_confirm']);
            if (!customerOps.has(status))
                return res.status(403).json((0, response_1.FORBIDDEN)());
        }
        else {
            return res.status(403).json((0, response_1.FORBIDDEN)());
        }
    }
    else {
        const currentStatus = String(ex.status || '').trim();
        const progressFlow = ['pending_review', 'pending_quote', 'pending_pickup', 'platform_guarantee', 'pending_supplement', 'pending_confirm', 'pending_start', 'working', 'pending_acceptance', 'completed'];
        if (currentStatus === 'completed') {
            return res.status(400).json((0, response_1.BAD_PARAM)('已完成订单不允许调整状态'));
        }
        const adminAllowedTargets = new Set([currentStatus]);
        if (currentStatus === 'acceptance_failed') {
            adminAllowedTargets.add('pending_start');
        }
        else if (currentStatus === 'canceled') {
            adminAllowedTargets.add('canceled');
        }
        else {
            const currentIndex = progressFlow.indexOf(currentStatus);
            if (currentIndex >= 0) {
                progressFlow.slice(currentIndex).forEach((item) => adminAllowedTargets.add(item));
                adminAllowedTargets.add('acceptance_failed');
                adminAllowedTargets.add('canceled');
            }
        }
        if (!adminAllowedTargets.has(status)) {
            return res.status(400).json((0, response_1.BAD_PARAM)('当前状态不允许调整为目标状态'));
        }
    }
    const now = Date.now();
    const updateError = await db_1.default.tx(async (conn) => {
        const c = db_1.default.connWrap(conn);
        const current = await c.queryOne('SELECT pilot_id, status FROM orders WHERE id = ? FOR UPDATE', [ex.id]);
        if (!current || current.status !== ex.status || Number(current.pilot_id || 0) !== Number(ex.pilot_id || 0)) {
            return '订单状态或执行飞手已变化，请刷新后重试';
        }
        if (current.status === 'completed' && status !== 'completed')
            return '已验收订单不允许调整状态';
        await c.exec('UPDATE orders SET status = ?, updated_at = ? WHERE id = ?', [status, now, ex.id]);
        if (isAdmin && status === 'acceptance_failed') {
            // 后台手动改为验收失败时，也需要按重新作业流程归档上一轮准备记录
            await c.exec('UPDATE prep_check_records SET status = 2, updated_at = ? WHERE order_id = ?', [now, ex.id]);
            await c.exec('UPDATE order_preparations SET status = 0, updated_at = ? WHERE order_id = ?', [now, ex.id]);
        }
        return '';
    });
    if (updateError)
        return res.status(409).json((0, response_1.BAD_PARAM)(updateError));
    await db_1.default.Cache.delPattern('cache:orders:*');
    return res.json((0, response_1.ok)(null, '状态已更新'));
});
router.post('/:id/acceptance', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const ex = await db_1.default.queryOne('SELECT * FROM orders WHERE id = ?', [req.params.id], 'orders');
    if (!ex)
        return res.status(404).json((0, response_1.NOT_FOUND)('任务不存在'));
    const { result, comment, images } = req.body || {};
    if (result !== 'pass' && result !== 'fail')
        return res.status(400).json((0, response_1.BAD_PARAM)('result 为 pass/fail'));
    const u = req.miniUser;
    const isAdmin = req.admin;
    if (!isAdmin && u && u.userType === 'customer' && ex.customer_id && Number(ex.customer_id) !== u.userId)
        return res.status(403).json((0, response_1.FORBIDDEN)());
    await db_1.default.tx(async (conn) => {
        const c = db_1.default.connWrap(conn);
        await c.exec('INSERT INTO acceptance_records (order_id, result, comment, images, created_at) VALUES (?, ?, ?, ?, ?)', [req.params.id, result, comment || '', JSON.stringify(images || []), Date.now()]);
        if (result === 'pass') {
            await c.exec("UPDATE orders SET status = 'completed', updated_at = ? WHERE id = ?", [Date.now(), req.params.id]);
            const pilotId = typeof ex.pilot_id === 'number' || typeof ex.pilot_id === 'bigint' ? Number(ex.pilot_id) : null;
            const hasReport = await c.queryOne('SELECT id FROM reports WHERE order_id = ?', [req.params.id], 'reports');
            if (!hasReport) {
                const reportNo = `NF-REP-${Date.now()}-${rnd()}`;
                const live = await (0, reports_1.buildReportFromOrder)(req.params.id);
                const timeline = JSON.stringify(live.timeline);
                const grid = JSON.stringify(live.trace_grid);
                const attachments = JSON.stringify(live.attachments);
                await c.exec(`INSERT INTO reports (order_id, pilot_id, report_no, location, acreage, weather, rating, tags, timeline, trace_grid, attachments, conclusion, created_at)
           VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [
                    req.params.id, pilotId, reportNo, ex.location_name || '', Number(ex.acreage) || 0,
                    '晴 28℃ 风力2级', '4.9', JSON.stringify([]), timeline, grid, attachments,
                    '业主验收通过，平台认定本次作业质量合格，自动生成归档报告', Date.now(),
                ]);
            }
        }
        else {
            const now = Date.now();
            await c.exec("UPDATE orders SET status = 'acceptance_failed', updated_at = ? WHERE id = ?", [now, req.params.id]);
            // 验收失败：归档本轮作业准备记录（status=2 保留，后台可查历史），重置准备项等待飞手按后台配置重新准备
            await c.exec('UPDATE prep_check_records SET status = 2, updated_at = ? WHERE order_id = ?', [now, req.params.id]);
            await c.exec('UPDATE order_preparations SET status = 0, updated_at = ? WHERE order_id = ?', [now, req.params.id]);
        }
    });
    await db_1.default.Cache.delPattern('cache:orders:*');
    await db_1.default.Cache.delPattern('cache:reports:*');
    return res.json((0, response_1.ok)(null, result === 'pass' ? '验收通过' : '已退回重新准备'));
});
router.delete('/:id', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM orders WHERE id = ?', [req.params.id]);
    await db_1.default.Cache.delPattern('cache:orders:*');
    return res.json((0, response_1.ok)(null, '删除成功'));
});
function parseJsonArr(v) {
    if (!v)
        return [];
    if (typeof v === 'string') {
        try {
            return JSON.parse(v);
        }
        catch {
            return [];
        }
    }
    if (Array.isArray(v))
        return v;
    return [];
}
function parseJson(v, fb) {
    if (!v)
        return fb;
    if (typeof v === 'string') {
        try {
            return JSON.parse(v);
        }
        catch {
            return fb;
        }
    }
    return v;
}
router.get('/:id/preparations', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const rows = await db_1.default.query('SELECT op.*, (SELECT COUNT(*) FROM prep_check_records pcr WHERE pcr.order_preparation_id = op.id AND pcr.status = 1) AS done_count FROM order_preparations op WHERE op.order_id = ? ORDER BY op.sort ASC, op.id ASC', [req.params.id], 'order_preparations');
    const list = rows.map((r) => ({ ...r, check_types: parseJsonArr(r.check_types) }));
    const records = await db_1.default.query('SELECT * FROM prep_check_records WHERE order_id = ? ORDER BY id ASC', [req.params.id], 'prep_check_records');
    const recMap = {};
    const historyMap = {};
    for (const r of records) {
        const opId = Number(r.order_preparation_id);
        const item = { ...r, result: parseJson(r.result, {}) };
        // status=2 为验收失败归档的上一轮（首次作业）记录，单独返回，不覆盖当前轮次
        if (Number(r.status) === 2) {
            if (!historyMap[opId])
                historyMap[opId] = [];
            historyMap[opId].push(item);
        }
        else {
            if (!recMap[opId])
                recMap[opId] = [];
            recMap[opId].push(item);
        }
    }
    for (const item of list) {
        item.records = recMap[item.id] || [];
        item.history = historyMap[item.id] || [];
    }
    return res.json((0, response_1.ok)(list));
});
router.post('/:id/preparations', adminAuth_1.adminAuth, async (req, res) => {
    const { title, check_types, sort } = req.body || {};
    if (!title)
        return res.status(400).json((0, response_1.BAD_PARAM)('title 必填'));
    const now = Date.now();
    const info = await db_1.default.exec('INSERT INTO order_preparations (order_id, title, check_types, sort, status, created_at, updated_at) VALUES (?, ?, ?, ?, 0, ?, ?)', [req.params.id, title, JSON.stringify(check_types || []), sort || 0, now, now]);
    return res.json((0, response_1.ok)({ id: info.insertId }));
});
router.put('/preparations/:pid', adminAuth_1.adminAuth, async (req, res) => {
    const { title, check_types, sort } = req.body || {};
    const now = Date.now();
    await db_1.default.exec(`UPDATE order_preparations SET title=COALESCE(?,title), check_types=COALESCE(?,check_types),
     sort=COALESCE(?,sort), updated_at=? WHERE id=?`, [title ?? null, check_types ? JSON.stringify(check_types) : null, sort ?? null, now, req.params.pid]);
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/preparations/:pid', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM order_preparations WHERE id = ?', [req.params.pid]);
    await db_1.default.exec('DELETE FROM prep_check_records WHERE order_preparation_id = ?', [req.params.pid]);
    return res.json((0, response_1.ok)(null, '删除成功'));
});
router.post('/preparations/:pid/check', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    const { check_type, result } = req.body || {};
    if (!check_type)
        return res.status(400).json((0, response_1.BAD_PARAM)('check_type 必填'));
    const pid = Number(req.params.pid);
    const prep = await db_1.default.queryOne('SELECT * FROM order_preparations WHERE id = ?', [pid], 'order_preparations');
    if (!prep)
        return res.status(404).json((0, response_1.NOT_FOUND)('准备项不存在'));
    const now = Date.now();
    const pilotId = req.miniUser?.userId || null;
    const outcome = await db_1.default.tx(async (conn) => {
        const c = db_1.default.connWrap(conn);
        const order = await c.queryOne('SELECT pilot_id, status FROM orders WHERE id = ? FOR UPDATE', [prep.order_id]);
        if (!order || (!req.admin && (req.miniUser?.userType !== 'pilot' || Number(order.pilot_id) !== req.miniUser.userId))) {
            return { error: '只有当前执行飞手可以提交准备记录', id: null, allDone: false };
        }
        if (!['pending_supplement', 'pending_confirm', 'pending_start', 'working', 'acceptance_failed'].includes(order.status)) {
            return { error: '订单当前状态不能提交准备记录', id: null, allDone: false };
        }
        const info = await c.exec(`INSERT INTO prep_check_records (order_preparation_id, order_id, pilot_id, check_type, result, status, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, 1, ?, ?)`, [pid, prep.order_id, pilotId, check_type, JSON.stringify(result || {}), now, now]);
        const types = parseJsonArr(prep.check_types);
        const done = await c.query('SELECT check_type FROM prep_check_records WHERE order_preparation_id = ? AND status = 1', [pid], 'prep_check_records');
        const doneTypes = new Set(done.map((d) => d.check_type));
        const allDone = types.length > 0 && types.every((t) => doneTypes.has(t));
        if (allDone) {
            await c.exec('UPDATE order_preparations SET status = 1, updated_at = ? WHERE id = ?', [now, pid]);
        }
        return { error: '', id: info.insertId, allDone };
    });
    if (outcome.error)
        return res.status(403).json((0, response_1.FORBIDDEN)(outcome.error));
    return res.json((0, response_1.ok)({ id: outcome.id, all_done: outcome.allDone }));
});
router.get('/:id/work-data', adminAuth_1.adminAuth, async (req, res) => {
    const orderId = req.params.id;
    const page = Math.max(1, Number(req.query.page || 1));
    const pageSize = Math.min(50, Math.max(1, Number(req.query.pageSize || 10)));
    const offset = (page - 1) * pageSize;
    const totalRow = await db_1.default.queryOne('SELECT COUNT(1) as n FROM order_work_data WHERE order_id = ?', [orderId]);
    const total = Number(totalRow?.n || 0);
    const list = await db_1.default.query('SELECT * FROM order_work_data WHERE order_id = ? ORDER BY sort ASC, id DESC LIMIT ? OFFSET ?', [orderId, pageSize, offset], 'order_work_data');
    return res.json((0, response_1.ok)({ list, total, page, pageSize }));
});
router.post('/:id/work-data', adminAuth_1.adminAuth, async (req, res) => {
    const { title, data_type = 'image', value, sort = 0 } = req.body || {};
    if (!title)
        return res.json((0, response_1.BAD_PARAM)('标题不能为空'));
    if (!['image', 'link', 'data'].includes(data_type))
        return res.json((0, response_1.BAD_PARAM)('数据类型无效'));
    const now = Date.now();
    const info = await db_1.default.exec('INSERT INTO order_work_data (order_id, title, data_type, value, sort, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?)', [req.params.id, title, data_type, value || '', sort, now, now]);
    return res.json((0, response_1.ok)({ id: info.insertId }));
});
router.put('/work-data/:wid', adminAuth_1.adminAuth, async (req, res) => {
    const { title, data_type, value, sort } = req.body || {};
    const sets = [];
    const params = [];
    if (title !== undefined) {
        sets.push('title = ?');
        params.push(title);
    }
    if (data_type !== undefined) {
        sets.push('data_type = ?');
        params.push(data_type);
    }
    if (value !== undefined) {
        sets.push('value = ?');
        params.push(value);
    }
    if (sort !== undefined) {
        sets.push('sort = ?');
        params.push(sort);
    }
    if (!sets.length)
        return res.json((0, response_1.BAD_PARAM)('无更新字段'));
    sets.push('updated_at = ?');
    params.push(Date.now());
    params.push(req.params.wid);
    await db_1.default.exec(`UPDATE order_work_data SET ${sets.join(', ')} WHERE id = ?`, params);
    return res.json((0, response_1.ok)(true));
});
router.delete('/work-data/:wid', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM order_work_data WHERE id = ?', [req.params.wid]);
    return res.json((0, response_1.ok)(true));
});
router.get('/:id/flight-tracks', adminAuth_1.adminAuth, async (req, res) => {
    const orderId = req.params.id;
    const page = Math.max(1, Number(req.query.page || 1));
    const pageSize = Math.min(100, Math.max(1, Number(req.query.pageSize || 20)));
    const offset = (page - 1) * pageSize;
    const totalRow = await db_1.default.queryOne('SELECT COUNT(1) as n FROM order_flight_tracks WHERE order_id = ?', [orderId]);
    const total = Number(totalRow?.n || 0);
    const list = await db_1.default.query('SELECT * FROM order_flight_tracks WHERE order_id = ? ORDER BY id DESC LIMIT ? OFFSET ?', [orderId, pageSize, offset], 'order_flight_tracks');
    return res.json((0, response_1.ok)({ list, total, page, pageSize }));
});
const FLIGHT_TRACK_COLUMNS = [
    'flight_time', 'work_location', 'drone_name', 'work_method', 'acreage', 'total_amount',
    'dosage_per_mu', 'flight_duration', 'work_target', 'pilot_name', 'team_name', 'field_name',
    'record_no', 'start_battery', 'end_battery', 'battery_sn', 'speed', 'altitude',
    'row_spacing', 'body_code', 'field_id',
];
router.post('/:id/flight-tracks/batch', adminAuth_1.adminAuth, async (req, res) => {
    const orderId = req.params.id;
    const rows = (req.body?.rows || []);
    if (!Array.isArray(rows) || !rows.length)
        return res.json((0, response_1.BAD_PARAM)('数据不能为空'));
    const now = Date.now();
    const placeholders = FLIGHT_TRACK_COLUMNS.map(() => '?').join(', ');
    let success = 0;
    for (const row of rows) {
        const values = FLIGHT_TRACK_COLUMNS.map((col) => {
            const v = row[col];
            if (v === undefined || v === null || v === '')
                return null;
            return v;
        });
        try {
            await db_1.default.exec(`INSERT INTO order_flight_tracks (order_id, ${FLIGHT_TRACK_COLUMNS.join(', ')}, created_at, updated_at) VALUES (?, ${placeholders}, ?, ?)`, [orderId, ...values, now, now]);
            success++;
        }
        catch (e) { }
    }
    return res.json((0, response_1.ok)({ success, total: rows.length }));
});
router.delete('/flight-tracks/:tid', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM order_flight_tracks WHERE id = ?', [req.params.tid]);
    return res.json((0, response_1.ok)(true));
});
router.delete('/:id/flight-tracks', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM order_flight_tracks WHERE order_id = ?', [req.params.id]);
    return res.json((0, response_1.ok)(true));
});
exports.default = router;
