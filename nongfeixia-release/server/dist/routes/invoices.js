"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const db_1 = __importDefault(require("../db.js"));
const response_1 = require("../utils/response.js");
const miniAuth_1 = require("../middleware/miniAuth.js");
const router = (0, express_1.Router)();
const now = () => Date.now();
function owner(req) {
    const u = req.miniUser;
    if (!u)
        return null;
    return { userType: u.userType, userId: u.userId };
}
function normalize(row) {
    if (!row)
        return null;
    return {
        ...row,
        id: Number(row.id),
        user_id: Number(row.user_id),
        type: row.type === 'company' ? 'company' : 'personal',
        status: Number(row.status || 0),
        created_at: Number(row.created_at || 0),
        updated_at: Number(row.updated_at || 0),
    };
}
router.get('/', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const o = owner(req);
    if (!o)
        return res.status(403).json((0, response_1.FORBIDDEN)('请先登录'));
    const rows = await db_1.default.query('SELECT * FROM invoices WHERE user_type = ? AND user_id = ? ORDER BY id DESC', [o.userType, o.userId], 'invoices');
    return res.json((0, response_1.ok)({ list: rows.map(normalize), total: rows.length }));
});
router.post('/', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const o = owner(req);
    if (!o)
        return res.status(403).json((0, response_1.FORBIDDEN)('请先登录'));
    const b = req.body || {};
    const type = b.type === 'company' ? 'company' : 'personal';
    const title = String(b.title || '').trim().slice(0, 255);
    if (!title)
        return res.status(400).json((0, response_1.BAD_PARAM)('请填写发票抬头'));
    const taxNo = b.tax_no ? String(b.tax_no).trim().slice(0, 64) : null;
    if (type === 'company' && !taxNo)
        return res.status(400).json((0, response_1.BAD_PARAM)('企业抬头请填写税号'));
    const email = b.email ? String(b.email).trim().slice(0, 128) : null;
    if (email && !/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) {
        return res.status(400).json((0, response_1.BAD_PARAM)('邮箱格式不正确'));
    }
    const ts = now();
    const result = await db_1.default.exec(`INSERT INTO invoices
       (user_type, user_id, type, title, tax_no, email, phone, address, bank, bank_account, remark, status, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)`, [
        o.userType, o.userId, type, title,
        taxNo,
        email,
        b.phone ? String(b.phone).trim().slice(0, 32) : null,
        b.address ? String(b.address).trim().slice(0, 255) : null,
        type === 'company' && b.bank ? String(b.bank).trim().slice(0, 128) : null,
        type === 'company' && b.bank_account ? String(b.bank_account).trim().slice(0, 64) : null,
        b.remark ? String(b.remark).trim().slice(0, 255) : null,
        ts, ts,
    ]);
    return res.json((0, response_1.ok)({ id: Number(result.insertId) }, '发票抬头已保存'));
});
router.delete('/:id', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const o = owner(req);
    if (!o)
        return res.status(403).json((0, response_1.FORBIDDEN)('请先登录'));
    const id = Number(req.params.id);
    if (!Number.isFinite(id))
        return res.status(400).json((0, response_1.BAD_PARAM)('参数错误'));
    const row = await db_1.default.queryOne('SELECT * FROM invoices WHERE id = ?', [id], 'invoices');
    if (!row || Number(row.user_id) !== o.userId || row.user_type !== o.userType) {
        return res.status(404).json((0, response_1.NOT_FOUND)('发票抬头不存在'));
    }
    await db_1.default.exec('DELETE FROM invoices WHERE id = ?', [id]);
    return res.json((0, response_1.ok)(null, '已删除'));
});
exports.default = router;
