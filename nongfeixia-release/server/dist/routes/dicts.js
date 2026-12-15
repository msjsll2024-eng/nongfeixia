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
router.get('/service-categories', async (req, res) => {
    const status = req.query.status === undefined ? undefined : Number(req.query.status);
    const rows = await db_1.default.Cache.getOrSet(`cache:dicts:services:${status ?? 'all'}`, () => status === undefined
        ? db_1.default.query('SELECT * FROM service_categories ORDER BY sort ASC, id ASC', [], 'service_categories')
        : db_1.default.query('SELECT * FROM service_categories WHERE status = ? ORDER BY sort ASC, id ASC', [status], 'service_categories'), 120);
    return res.json((0, response_1.ok)(rows.map((r) => ({ ...r, id: Number(r.id) }))));
});
router.get('/crop-categories', async (req, res) => {
    const status = req.query.status === undefined ? undefined : Number(req.query.status);
    const rows = await db_1.default.Cache.getOrSet(`cache:dicts:crops:${status ?? 'all'}`, () => status === undefined
        ? db_1.default.query('SELECT * FROM crop_categories ORDER BY sort ASC, id ASC', [], 'crop_categories')
        : db_1.default.query('SELECT * FROM crop_categories WHERE status = ? ORDER BY sort ASC, id ASC', [status], 'crop_categories'), 120);
    return res.json((0, response_1.ok)(rows.map((r) => ({ ...r, id: Number(r.id) }))));
});
router.post('/services', adminAuth_1.adminAuth, async (req, res) => {
    const b = req.body || {};
    if (!b.name)
        return res.status(400).json((0, response_1.BAD_PARAM)('name 必填'));
    try {
        const maxRow = await db_1.default.queryOne('SELECT code FROM service_categories ORDER BY id DESC LIMIT 1', [], 'service_categories');
        let code = b.code;
        if (!code) {
            let maxNum = 0;
            const all = await db_1.default.query('SELECT code FROM service_categories', [], 'service_categories');
            for (const r of all) {
                const m = /(\d+)$/.exec(String(r.code || ''));
                if (m)
                    maxNum = Math.max(maxNum, parseInt(m[1], 10));
            }
            code = 'SV' + String(maxNum + 1).padStart(3, '0');
        }
        const info = await db_1.default.exec('INSERT INTO service_categories (name, code, category, icon, unit, description, sort, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)', [b.name, code, b.category || '', b.icon || '', b.unit || '亩', b.description || '', Number(b.sort || 0), Date.now()]);
        await db_1.default.Cache.delPattern('cache:dicts:*');
        return res.json((0, response_1.ok)({ id: info.insertId, code }));
    }
    catch (e) {
        return res.status(400).json(fail(40020, '保存失败: ' + (e?.message || '')));
    }
});
router.put('/services/:id', adminAuth_1.adminAuth, async (req, res) => {
    const ex = await db_1.default.queryOne('SELECT * FROM service_categories WHERE id = ?', [req.params.id], 'service_categories');
    if (!ex)
        return res.status(404).json((0, response_1.NOT_FOUND)('服务类型不存在'));
    const b = req.body || {};
    await db_1.default.exec('UPDATE service_categories SET name=?, category=?, icon=?, unit=?, description=?, sort=?, status=? WHERE id = ?', [
        b.name ?? ex.name, b.category ?? ex.category, b.icon ?? ex.icon,
        b.unit ?? ex.unit, b.description ?? ex.description, Number(b.sort ?? ex.sort),
        typeof b.status === 'undefined' ? ex.status : b.status ? 1 : 0, Number(req.params.id),
    ]);
    await db_1.default.Cache.delPattern('cache:dicts:*');
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/services/:id', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM service_categories WHERE id = ?', [req.params.id]);
    await db_1.default.Cache.delPattern('cache:dicts:*');
    return res.json((0, response_1.ok)(null, '删除成功'));
});
router.post('/crops', adminAuth_1.adminAuth, async (req, res) => {
    const b = req.body || {};
    if (!b.name)
        return res.status(400).json((0, response_1.BAD_PARAM)('name 必填'));
    try {
        let code = b.code;
        if (!code) {
            let maxNum = 0;
            const all = await db_1.default.query('SELECT code FROM crop_categories', [], 'crop_categories');
            for (const r of all) {
                const m = /(\d+)$/.exec(String(r.code || ''));
                if (m)
                    maxNum = Math.max(maxNum, parseInt(m[1], 10));
            }
            code = 'CRP' + String(maxNum + 1).padStart(3, '0');
        }
        const info = await db_1.default.exec('INSERT INTO crop_categories (name, code, icon, season, region, reference_price, description, sort, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, ?)', [b.name, code, b.icon || '', b.season || '', b.region || '', Number(b.reference_price || 0), b.description || '', Number(b.sort || 0), Date.now()]);
        await db_1.default.Cache.delPattern('cache:dicts:*');
        return res.json((0, response_1.ok)({ id: info.insertId, code }));
    }
    catch (e) {
        return res.status(400).json(fail(40021, '保存失败: ' + (e?.message || '')));
    }
});
router.put('/crops/:id', adminAuth_1.adminAuth, async (req, res) => {
    const ex = await db_1.default.queryOne('SELECT * FROM crop_categories WHERE id = ?', [req.params.id], 'crop_categories');
    if (!ex)
        return res.status(404).json((0, response_1.NOT_FOUND)('作物不存在'));
    const b = req.body || {};
    await db_1.default.exec('UPDATE crop_categories SET name=?, icon=?, season=?, region=?, reference_price=?, description=?, sort=?, status=? WHERE id = ?', [
        b.name ?? ex.name, b.icon ?? ex.icon, b.season ?? ex.season, b.region ?? ex.region,
        Number(b.reference_price ?? ex.reference_price ?? 0), b.description ?? ex.description,
        Number(b.sort ?? ex.sort), typeof b.status === 'undefined' ? ex.status : b.status ? 1 : 0, Number(req.params.id),
    ]);
    await db_1.default.Cache.delPattern('cache:dicts:*');
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/crops/:id', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM crop_categories WHERE id = ?', [req.params.id]);
    await db_1.default.Cache.delPattern('cache:dicts:*');
    return res.json((0, response_1.ok)(null, '删除成功'));
});
function fail(code, msg) {
    return { code, msg, data: null };
}
exports.default = router;
