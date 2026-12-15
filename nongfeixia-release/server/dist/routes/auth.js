"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const bcryptjs_1 = __importDefault(require("bcryptjs"));
const db_1 = __importDefault(require("../db.js"));
const jwt_1 = require("../utils/jwt.js");
const response_1 = require("../utils/response.js");
const adminAuth_1 = require("../middleware/adminAuth.js");
const router = (0, express_1.Router)();
router.post('/login', async (req, res) => {
    const { username, password } = req.body || {};
    if (!username || !password)
        return res.status(400).json((0, response_1.BAD_PARAM)('用户名或密码不可为空'));
    const row = await db_1.default.queryOne('SELECT * FROM admins WHERE username = ?', [username], 'admins');
    if (!row)
        return res.status(401).json((0, response_1.fail)(40101, '用户名或密码错误'));
    const okPwd = bcryptjs_1.default.compareSync(password, String(row.password_hash));
    if (!okPwd)
        return res.status(401).json((0, response_1.fail)(40101, '用户名或密码错误'));
    const token = (0, jwt_1.signAdmin)({ type: 'admin', id: Number(row.id), username: row.username, role: row.role });
    await db_1.default.exec('UPDATE admins SET updated_at = ? WHERE id = ?', [Date.now(), row.id]);
    await db_1.default.Cache.delPattern('admin:session:*');
    return res.json((0, response_1.ok)({
        token,
        adminInfo: {
            id: Number(row.id),
            username: row.username,
            nickname: row.nickname,
            avatar: row.avatar,
            role: row.role,
        },
    }));
});
router.get('/me', adminAuth_1.adminAuth, async (req, res) => {
    const row = await db_1.default.queryOne('SELECT id, username, nickname, avatar, role, created_at FROM admins WHERE id = ?', [req.admin.id], 'admins');
    if (!row)
        return res.status(401).json((0, response_1.UNAUTHORIZED)());
    return res.json((0, response_1.ok)({ ...row, id: Number(row.id) }));
});
router.post('/password', adminAuth_1.adminAuth, async (req, res) => {
    const { oldPassword, newPassword } = req.body || {};
    if (!oldPassword || !newPassword || newPassword.length < 6)
        return res.status(400).json((0, response_1.BAD_PARAM)('新密码至少 6 位'));
    const row = await db_1.default.queryOne('SELECT * FROM admins WHERE id = ?', [req.admin.id], 'admins');
    if (!row || !bcryptjs_1.default.compareSync(oldPassword, String(row.password_hash)))
        return res.status(400).json((0, response_1.fail)(40001, '原密码错误'));
    await db_1.default.exec('UPDATE admins SET password_hash = ?, updated_at = ? WHERE id = ?', [
        bcryptjs_1.default.hashSync(newPassword, 10),
        Date.now(),
        req.admin.id,
    ]);
    return res.json((0, response_1.ok)(null, '密码修改成功'));
});
exports.default = router;
