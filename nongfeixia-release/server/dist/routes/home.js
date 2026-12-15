"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const db_1 = __importDefault(require("../db.js"));
const response_1 = require("../utils/response.js");
const router = (0, express_1.Router)();
// 单条查询失败时降级为空数组，避免首页整体空白
const safe = (p) => p.catch((err) => {
    console.error('[home/summary] query failed:', err?.message || err);
    return [];
});
router.get('/summary', async (req, res) => {
    try {
        const data = await db_1.default.Cache.getOrSet('cache:home:summary', async () => {
            const [banners, services, featured, crops, pilots] = await Promise.all([
                safe(db_1.default.query('SELECT * FROM banners WHERE status = 1 ORDER BY sort DESC, id DESC LIMIT 10', [], 'banners')),
                safe(db_1.default.query('SELECT * FROM service_categories WHERE status = 1 ORDER BY sort ASC, id ASC LIMIT 4', [], 'service_categories')),
                safe(db_1.default.query("SELECT * FROM orders WHERE status NOT IN ('canceled','rejected') ORDER BY created_at DESC LIMIT 3", [], 'orders')),
                safe(db_1.default.query('SELECT * FROM crop_categories WHERE status = 1 ORDER BY sort ASC, id ASC', [], 'crop_categories')),
                safe(db_1.default.query(
                // 仅返回已通过认证的飞手，未过审（仅切换身份）的飞手不展示在附近飞手
                "SELECT p.*, po.name AS pilot_organization_name FROM pilots p LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id WHERE p.status = 1 AND (p.certified = 1 OR p.certification_status = 'approved') ORDER BY p.created_at DESC LIMIT 20", [], 'pilots')),
            ]);
            return {
                banners,
                services,
                featured,
                crops,
                pilots: pilots.map((p) => ({
                    ...p,
                    tags: Array.isArray(p?.tags) ? p.tags : (typeof p?.tags === 'string' ? JSON.parse(p.tags || '[]') : []),
                    certificates: Array.isArray(p?.certificates) ? p.certificates : (typeof p?.certificates === 'string' ? JSON.parse(p.certificates || '[]') : []),
                })),
            };
        }, 20);
        return res.json((0, response_1.ok)(data));
    }
    catch (e) {
        console.error('[home/summary] failed:', e);
        return res.status(500).json((0, response_1.fail)(500, e?.message || '获取首页数据失败'));
    }
});
exports.default = router;
