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
    const where = [];
    const params = [];
    if (status !== undefined) {
        where.push('status = ?');
        params.push(status);
    }
    const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
    const total = Number((await db_1.default.queryOne(`SELECT COUNT(1) as n FROM banners ${whereSql}`, params))?.n || 0);
    const list = await db_1.default.Cache.getOrSet(`cache:banners:list:${page}:${pageSize}:${status ?? 'all'}`, () => db_1.default.query(`SELECT * FROM banners ${whereSql} ORDER BY sort DESC, id DESC LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize], 'banners'), 60);
    return res.json((0, response_1.ok)({ list, total, page, pageSize }));
});
router.get('/:id', async (req, res) => {
    const row = await db_1.default.queryOne('SELECT * FROM banners WHERE id = ?', [req.params.id], 'banners');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('轮播不存在'));
    return res.json((0, response_1.ok)(row));
});
router.post('/', adminAuth_1.adminAuth, async (req, res) => {
    const b = req.body || {};
    if (!b.title || !b.image_url)
        return res.status(400).json((0, response_1.BAD_PARAM)('title/image_url 必填'));
    const info = await db_1.default.exec('INSERT INTO banners (title, subtitle, image_url, tone, target_type, target_id, sort, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', [
        b.title, b.subtitle || '', b.image_url, b.tone || 'dark', b.target_type || b.link_type || 'demand',
        b.target_id || '', Number(b.sort ?? 0), b.status === 0 ? 0 : 1, Date.now(),
    ]);
    await db_1.default.Cache.delPattern('cache:banners:*');
    return res.json((0, response_1.ok)({ id: info.insertId }));
});
router.put('/:id', adminAuth_1.adminAuth, async (req, res) => {
    const ex = await db_1.default.queryOne('SELECT * FROM banners WHERE id = ?', [req.params.id], 'banners');
    if (!ex)
        return res.status(404).json((0, response_1.NOT_FOUND)('轮播不存在'));
    const b = req.body || {};
    await db_1.default.exec('UPDATE banners SET title=?, subtitle=?, image_url=?, tone=?, target_type=?, target_id=?, sort=?, status=? WHERE id = ?', [
        b.title ?? ex.title, b.subtitle ?? ex.subtitle, b.image_url ?? ex.image_url,
        b.tone ?? ex.tone, b.target_type ?? b.link_type ?? ex.target_type, b.target_id ?? ex.target_id,
        Number(b.sort ?? ex.sort), typeof b.status === 'undefined' ? ex.status : b.status ? 1 : 0,
        Number(req.params.id),
    ]);
    await db_1.default.Cache.delPattern('cache:banners:*');
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/:id', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM banners WHERE id = ?', [req.params.id]);
    await db_1.default.Cache.delPattern('cache:banners:*');
    return res.json((0, response_1.ok)(null, '删除成功'));
});
exports.default = router;
