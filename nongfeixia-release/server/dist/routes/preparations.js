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
router.get('/templates', async (_req, res) => {
    const rows = await db_1.default.query('SELECT * FROM prep_templates ORDER BY sort ASC, id ASC', [], 'prep_templates');
    const list = rows.map((r) => ({ ...r, check_types: parseJson(r.check_types, []) }));
    return res.json((0, response_1.ok)(list));
});
router.post('/templates', adminAuth_1.adminAuth, async (req, res) => {
    const { title, description, check_types, sort } = req.body || {};
    if (!title)
        return res.status(400).json((0, response_1.BAD_PARAM)('title 必填'));
    const now = Date.now();
    const info = await db_1.default.exec('INSERT INTO prep_templates (title, description, check_types, sort, status, created_at, updated_at) VALUES (?, ?, ?, ?, 1, ?, ?)', [title, description || '', JSON.stringify(check_types || []), sort || 0, now, now]);
    return res.json((0, response_1.ok)({ id: info.insertId }));
});
router.put('/templates/:id', adminAuth_1.adminAuth, async (req, res) => {
    const { title, description, check_types, sort, status } = req.body || {};
    const now = Date.now();
    await db_1.default.exec(`UPDATE prep_templates SET title=COALESCE(?,title), description=COALESCE(?,description),
     check_types=COALESCE(?,check_types), sort=COALESCE(?,sort), status=COALESCE(?,status), updated_at=? WHERE id=?`, [title ?? null, description ?? null, check_types ? JSON.stringify(check_types) : null, sort ?? null, status ?? null, now, req.params.id]);
    return res.json((0, response_1.ok)(null, '更新成功'));
});
router.delete('/templates/:id', adminAuth_1.adminAuth, async (req, res) => {
    await db_1.default.exec('DELETE FROM prep_templates WHERE id = ?', [req.params.id]);
    return res.json((0, response_1.ok)(null, '删除成功'));
});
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
exports.default = router;
