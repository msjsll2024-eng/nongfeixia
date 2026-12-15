"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.buildReportFromOrder = buildReportFromOrder;
const express_1 = require("express");
const db_1 = __importDefault(require("../db.js"));
const response_1 = require("../utils/response.js");
const adminAuth_1 = require("../middleware/adminAuth.js");
const router = (0, express_1.Router)();
const rnd = () => Math.floor(100 + Math.random() * 900);
const reportNo = () => `NF-REP-${Date.now()}-${rnd()}`;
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
const parseArr = (v) => {
    if (!v)
        return [];
    if (typeof v === 'string') {
        try {
            const a = JSON.parse(v);
            return Array.isArray(a) ? a : [];
        }
        catch {
            return [];
        }
    }
    return Array.isArray(v) ? v : [];
};
const fmtTime = (ts) => {
    if (!ts)
        return '';
    const n = Number(ts);
    if (!n)
        return '';
    const d = new Date(n);
    const p = (x) => String(x).padStart(2, '0');
    return `${d.getFullYear()}-${p(d.getMonth() + 1)}-${p(d.getDate())} ${p(d.getHours())}:${p(d.getMinutes())}`;
};
const parseDurationMin = (s) => {
    if (!s)
        return 0;
    const str = String(s);
    const m = str.match(/(\d+(?:\.\d+)?)\s*(分|min|分钟|h|小时|m)?/i);
    if (!m)
        return 0;
    const v = parseFloat(m[1]);
    const unit = (m[2] || '').toLowerCase();
    if (unit === 'h' || unit === '小时')
        return Math.round(v * 60);
    return Math.round(v);
};
async function buildReportFromOrder(orderId) {
    const timeline = [];
    const order = await db_1.default.queryOne('SELECT * FROM orders WHERE id = ?', [orderId], 'orders');
    const preps = await db_1.default.query('SELECT op.*, (SELECT COUNT(*) FROM prep_check_records pcr WHERE pcr.order_preparation_id = op.id AND pcr.status = 1) AS done_count FROM order_preparations op WHERE op.order_id = ? ORDER BY op.sort ASC, op.id ASC', [orderId], 'order_preparations');
    const checkRecords = await db_1.default.query('SELECT * FROM prep_check_records WHERE order_id = ? ORDER BY id ASC', [orderId], 'prep_check_records');
    if (preps.length) {
        const doneCount = preps.filter((p) => Number(p.status) === 1).length;
        const lastUpdated = preps.reduce((max, p) => Math.max(max, Number(p.updated_at || p.created_at || 0)), 0);
        timeline.push({
            title: '作业准备',
            time: fmtTime(lastUpdated),
            desc: `共 ${preps.length} 项准备内容，已完成 ${doneCount} 项`,
            type: 'success',
            highlight: true,
            items: preps.map((p) => ({
                title: p.title,
                status: Number(p.status) === 1 ? '已完成' : '未完成',
                check_types: parseArr(p.check_types),
            })),
        });
    }
    if (checkRecords.length) {
        const firstRec = checkRecords[0];
        timeline.push({
            title: '开始作业',
            time: fmtTime(firstRec.created_at),
            desc: '飞手到场并开始执行作业',
            type: 'primary',
            highlight: true,
        });
    }
    const accList = await db_1.default.query('SELECT * FROM acceptance_records WHERE order_id = ? ORDER BY created_at ASC', [orderId], 'acceptance_records');
    for (const acc of accList) {
        timeline.push({
            title: acc.result === 'pass' ? '验收通过' : '验收未通过',
            time: fmtTime(acc.created_at),
            desc: acc.comment || (acc.result === 'pass' ? '业主验收通过，作业质量合格' : '作业质量未达标，请重新作业'),
            type: acc.result === 'pass' ? 'success' : 'warning',
            highlight: acc.result === 'pass',
            images: parseArr(acc.images),
        });
    }
    const workData = await db_1.default.query('SELECT * FROM order_work_data WHERE order_id = ? ORDER BY sort ASC, id DESC', [orderId], 'order_work_data');
    const attachments = workData.map((w) => ({
        title: w.title,
        url: w.value,
        type: w.data_type,
    }));
    const tracks = await db_1.default.query('SELECT * FROM order_flight_tracks WHERE order_id = ?', [orderId], 'order_flight_tracks');
    const traceGrid = {};
    if (tracks.length) {
        let totalAcreage = 0;
        let totalDuration = 0;
        let totalAmount = 0;
        const altitudes = [];
        const speeds = [];
        for (const t of tracks) {
            if (t.acreage != null)
                totalAcreage += Number(t.acreage);
            if (t.total_amount != null)
                totalAmount += Number(t.total_amount);
            totalDuration += parseDurationMin(t.flight_duration);
            if (t.altitude)
                altitudes.push(String(t.altitude));
            if (t.speed)
                speeds.push(String(t.speed));
        }
        traceGrid['作业架次'] = `${tracks.length} 架次`;
        traceGrid['作业面积'] = `${totalAcreage.toFixed(2)} 亩`;
        if (totalAmount)
            traceGrid['作业总量'] = `${totalAmount.toFixed(2)}`;
        traceGrid['飞行时长'] = `${totalDuration} 分钟`;
        if (altitudes.length)
            traceGrid['飞行高度'] = altitudes[0];
        if (speeds.length)
            traceGrid['飞行速度'] = speeds[0];
    }
    else if (order) {
        traceGrid['作业面积'] = `${Number(order.acreage || 0)} 亩`;
        traceGrid['飞行时长'] = `${Math.max(5, Math.round(Number(order.acreage) * 2))} 分钟`;
        traceGrid['作业架次'] = `${Math.max(1, Math.ceil(Number(order.acreage) / 12))} 架次`;
    }
    return { timeline, attachments, trace_grid: traceGrid };
}
const formatReport = (r) => ({
    ...r,
    tags: parseObj(r.tags, []),
    timeline: parseObj(r.timeline, []),
    trace_grid: parseObj(r.trace_grid, {}),
    attachments: parseObj(r.attachments, []),
});
router.get('/orders/:orderId/report', async (req, res) => {
    const row = await db_1.default.Cache.getOrSet(`cache:reports:order:${req.params.orderId}`, async () => db_1.default.queryOne('SELECT * FROM reports WHERE order_id = ?', [req.params.orderId], 'reports'), 60);
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('该任务暂未生成作业报告'));
    const live = await buildReportFromOrder(req.params.orderId);
    const data = formatReport(row);
    return res.json((0, response_1.ok)({
        ...data,
        timeline: live.timeline.length ? live.timeline : data.timeline,
        attachments: live.attachments.length ? live.attachments : data.attachments,
        trace_grid: Object.keys(live.trace_grid).length ? live.trace_grid : data.trace_grid,
    }));
});
router.get('/', adminAuth_1.adminAuth, async (req, res) => {
    const page = Math.max(1, Number(req.query.page) || 1);
    const pageSize = Math.max(1, Math.min(200, Number(req.query.pageSize) || 20));
    const orderId = req.query.order_id;
    const kw = req.query.keyword || '';
    const where = [];
    const params = [];
    if (orderId) {
        where.push('order_id = ?');
        params.push(orderId);
    }
    if (kw) {
        where.push('(report_no LIKE ? OR order_id LIKE ? OR location LIKE ? OR conclusion LIKE ?)');
        const like = `%${kw}%`;
        params.push(like, like, like, like);
    }
    const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const total = Number((await db_1.default.queryOne(`SELECT COUNT(1) as n FROM reports ${whereSql}`, params))?.n || 0);
    const rows = await db_1.default.query(`SELECT * FROM reports ${whereSql} ORDER BY created_at DESC LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize], 'reports');
    const enriched = await Promise.all(rows.map(async (r) => {
        const order = await db_1.default.queryOne('SELECT service_type, crop, pilot_id, pilot_name, acreage FROM orders WHERE id = ?', [r.order_id], 'orders');
        const pilot = r.pilot_id ? await db_1.default.queryOne('SELECT name FROM pilots WHERE id = ?', [r.pilot_id], 'pilots') : null;
        return {
            ...formatReport(r),
            service_type: order?.service_type || '',
            crop_name: order?.crop || '',
            area: r.acreage,
            pilot_name: pilot?.name || order?.pilot_name || (r.pilot_id ? String(r.pilot_id) : ''),
            report_type: order?.service_type === '巡检' ? 'survey' :
                order?.service_type === '播撒' ? 'seed' :
                    order?.service_type === '吊运' ? 'lift' : 'spray',
            summary: r.conclusion || '',
            medicine_used: 0,
        };
    }));
    return res.json((0, response_1.ok)({ list: enriched, total, page, pageSize }));
});
router.get('/:id', adminAuth_1.adminAuth, async (req, res) => {
    const row = await db_1.default.queryOne('SELECT * FROM reports WHERE id = ?', [req.params.id], 'reports');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('报告不存在'));
    const order = await db_1.default.queryOne('SELECT service_type, crop, pilot_id, pilot_name, acreage FROM orders WHERE id = ?', [row.order_id], 'orders');
    const pilot = row.pilot_id ? await db_1.default.queryOne('SELECT name FROM pilots WHERE id = ?', [row.pilot_id], 'pilots') : null;
    const live = await buildReportFromOrder(row.order_id);
    const data = formatReport(row);
    return res.json((0, response_1.ok)({
        ...data,
        timeline: live.timeline.length ? live.timeline : data.timeline,
        attachments: live.attachments.length ? live.attachments : data.attachments,
        trace_grid: Object.keys(live.trace_grid).length ? live.trace_grid : data.trace_grid,
        service_type: order?.service_type || '',
        crop_name: order?.crop || '',
        area: data.acreage,
        pilot_name: pilot?.name || order?.pilot_name || '',
        report_type: order?.service_type === '巡检' ? 'survey' :
            order?.service_type === '播撒' ? 'seed' :
                order?.service_type === '吊运' ? 'lift' : 'spray',
        summary: data.conclusion || '',
        medicine_used: 0,
    }));
});
router.post('/', adminAuth_1.adminAuth, async (req, res) => {
    const b = req.body || {};
    if (!b.order_id || !b.location)
        return res.status(400).json((0, response_1.BAD_PARAM)('order_id/location 必填'));
    const exist = await db_1.default.queryOne('SELECT id FROM reports WHERE order_id = ?', [b.order_id], 'reports');
    if (exist)
        return res.status(400).json((0, response_1.BAD_PARAM)('该任务已有报告，请走编辑接口'));
    const acreage = Number(b.acreage !== undefined ? b.acreage : (b.area ?? 0));
    const conclusion = b.conclusion || b.summary || '';
    const info = await db_1.default.exec(`INSERT INTO reports (order_id, pilot_id, report_no, location, acreage, weather, rating, tags, timeline, trace_grid, attachments, conclusion, customer_sig_url, pilot_sig_url, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`, [
        b.order_id, b.pilot_id || null, b.report_no || reportNo(), b.location, acreage, b.weather || '',
        b.rating || '5.0', JSON.stringify(b.tags || []), JSON.stringify(b.timeline || []),
        JSON.stringify(b.trace_grid || {}), JSON.stringify(b.attachments || []), conclusion,
        b.customer_sig_url || '', b.pilot_sig_url || '', Date.now(),
    ]);
    await db_1.default.Cache.delPattern('cache:reports:*');
    return res.json((0, response_1.ok)({ id: info.insertId }));
});
router.put('/:id', adminAuth_1.adminAuth, async (req, res) => {
    const ex = await db_1.default.queryOne('SELECT * FROM reports WHERE id = ?', [req.params.id], 'reports');
    if (!ex)
        return res.status(404).json((0, response_1.NOT_FOUND)('报告不存在'));
    const b = req.body || {};
    const acreage = Number(b.acreage !== undefined ? b.acreage : (b.area !== undefined ? b.area : ex.acreage));
    const conclusion = b.conclusion !== undefined ? b.conclusion : (b.summary !== undefined ? b.summary : ex.conclusion);
    await db_1.default.exec(`UPDATE reports SET order_id=?, pilot_id=?, report_no=?, location=?, acreage=?, weather=?, rating=?, tags=?, timeline=?, trace_grid=?, attachments=?, conclusion=?, customer_sig_url=?, pilot_sig_url=? WHERE id = ?`, [
        b.order_id ?? ex.order_id, b.pilot_id ?? ex.pilot_id, b.report_no ?? ex.report_no, b.location ?? ex.location,
        acreage, b.weather ?? ex.weather, b.rating ?? ex.rating,
        JSON.stringify(b.tags ?? parseObj(ex.tags, [])),
        JSON.stringify(b.timeline ?? parseObj(ex.timeline, [])),
        JSON.stringify(b.trace_grid ?? parseObj(ex.trace_grid, {})),
        JSON.stringify(b.attachments ?? parseObj(ex.attachments, [])),
        conclusion, b.customer_sig_url ?? ex.customer_sig_url, b.pilot_sig_url ?? ex.pilot_sig_url,
        Number(req.params.id),
    ]);
    await db_1.default.Cache.delPattern('cache:reports:*');
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/:id', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM reports WHERE id = ?', [req.params.id]);
    await db_1.default.Cache.delPattern('cache:reports:*');
    return res.json((0, response_1.ok)(null, '删除成功'));
});
exports.default = router;
