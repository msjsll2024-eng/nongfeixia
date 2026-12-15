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
router.get('/', async (req, res) => {
    const page = Math.max(1, Number(req.query.page) || 1);
    const pageSize = Math.max(1, Math.min(200, Number(req.query.pageSize) || 20));
    const status = req.query.status === undefined ? undefined : Number(req.query.status);
    const kw = req.query.keyword || '';
    const certified = req.query.certified === '' || req.query.certified === undefined ? undefined : Number(req.query.certified);
    const where = [];
    const params = [];
    if (status !== undefined) {
        where.push('status = ?');
        params.push(status);
    }
    if (certified !== undefined) {
        where.push('certified = ?');
        params.push(certified);
    }
    if (kw) {
        where.push('(nickname LIKE ? OR phone LIKE ? OR location LIKE ? OR wechat_openid LIKE ?)');
        const like = `%${kw}%`;
        params.push(like, like, like, like);
    }
    const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const total = Number((await db_1.default.queryOne(`SELECT COUNT(1) as n FROM customers ${whereSql}`, params))?.n || 0);
    const listRaw = await db_1.default.query(`SELECT * FROM customers ${whereSql} ORDER BY created_at DESC LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize], 'customers');
    const orderCountMap = new Map();
    try {
        (await db_1.default.query('SELECT customer_id, COUNT(1) as n FROM orders WHERE customer_id IS NOT NULL GROUP BY customer_id', [], 'orders')).forEach(r => orderCountMap.set(Number(r.customer_id), Number(r.n)));
    }
    catch { }
    const enriched = listRaw.map((r) => ({ ...r, id: Number(r.id), order_count: orderCountMap.get(Number(r.id)) || 0 }));
    return res.json((0, response_1.ok)({ list: enriched, total, page, pageSize }));
});
router.get('/:id', async (req, res) => {
    const row = await db_1.default.queryOne('SELECT * FROM customers WHERE id = ? OR external_id = ?', [req.params.id, req.params.id], 'customers');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('用户不存在'));
    return res.json((0, response_1.ok)({ ...row, id: Number(row.id) }));
});
router.post('/', adminAuth_1.adminAuth, async (req, res) => {
    const b = req.body || {};
    if (!b.nickname)
        return res.status(400).json((0, response_1.BAD_PARAM)('nickname 必填'));
    const info = await db_1.default.exec('INSERT INTO customers (external_id, nickname, phone, avatar, location, certified, status, wechat_openid, wechat_unionid, created_at) VALUES (?, ?, ?, ?, ?, ?, 1, ?, ?, ?)', [
        b.external_id || `c-${Date.now()}`,
        b.nickname,
        b.phone || '',
        b.avatar || '',
        b.location || '',
        b.certified ? 1 : 0,
        b.wechat_openid || null,
        b.wechat_unionid || null,
        Date.now(),
    ]);
    return res.json((0, response_1.ok)({ id: info.insertId }));
});
router.put('/:id', adminAuth_1.adminAuth, async (req, res) => {
    const ex = await db_1.default.queryOne('SELECT * FROM customers WHERE id = ?', [req.params.id], 'customers');
    if (!ex)
        return res.status(404).json((0, response_1.NOT_FOUND)('用户不存在'));
    const b = req.body || {};
    await db_1.default.exec(`UPDATE customers SET nickname=?, phone=?, avatar=?, location=?, certified=?, status=?,
       wechat_openid=COALESCE(?, wechat_openid), wechat_unionid=COALESCE(?, wechat_unionid), updated_at=? WHERE id = ?`, [
        b.nickname ?? ex.nickname, b.phone ?? ex.phone, b.avatar ?? ex.avatar, b.location ?? ex.location,
        typeof b.certified === 'undefined' ? ex.certified : b.certified ? 1 : 0,
        typeof b.status === 'undefined' ? ex.status : b.status ? 1 : 0,
        b.wechat_openid || null, b.wechat_unionid || null, Date.now(), Number(req.params.id),
    ]);
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/:id', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('UPDATE customers SET status = 0, updated_at = ? WHERE id = ?', [Date.now(), req.params.id]);
    return res.json((0, response_1.ok)(null, '已禁用'));
});
exports.default = router;
