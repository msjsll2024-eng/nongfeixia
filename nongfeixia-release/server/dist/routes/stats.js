"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const dayjs_1 = __importDefault(require("dayjs"));
const db_1 = __importDefault(require("../db.js"));
const response_1 = require("../utils/response.js");
const adminAuth_1 = require("../middleware/adminAuth.js");
const router = (0, express_1.Router)();
const countFrom = async (table, where = '', params = []) => Number((await db_1.default.queryOne(`SELECT COUNT(1) as n FROM ${table} ${where}`, params))?.n || 0);
const sumFrom = async (table, col, where = '', params = []) => Number((await db_1.default.queryOne(`SELECT COALESCE(SUM(${col}),0) as n FROM ${table} ${where}`, params))?.n || 0);
router.get('/dashboard', adminAuth_1.adminAuth, async (req, res) => {
    const todayStart = (0, dayjs_1.default)().startOf('day').valueOf();
    const [pilotsTotal, customersTotal, ordersTotal, quotesTotal, reportsTotal, bannersTotal, todayOrders, todayCustomers, todayPilots, todayCompleted, totalAcreage, completedAcreage, totalAmount, completedAmount, inProgressCount,] = await Promise.all([
        countFrom('pilots'), countFrom('customers'), countFrom('orders'), countFrom('quotes'),
        countFrom('reports'), countFrom('banners', 'WHERE status = 1'),
        countFrom('orders', 'WHERE created_at >= ?', [todayStart]),
        countFrom('customers', 'WHERE created_at >= ?', [todayStart]),
        countFrom('wx_login_logs', "WHERE created_at >= ? AND role = 'pilot' AND login_result = 'success'", [todayStart]),
        countFrom('orders', "WHERE status = 'completed' AND updated_at >= ?", [todayStart]),
        sumFrom('orders', 'acreage'),
        sumFrom('orders', 'acreage', "WHERE status = 'completed'"),
        sumFrom('orders', 'COALESCE(selected_quote_price, price, 0)', "WHERE status <> 'canceled'"),
        sumFrom('orders', 'COALESCE(selected_quote_price, price, 0)', "WHERE status = 'completed'"),
        countFrom('orders', "WHERE status IN ('working','pending_acceptance')"),
    ]);
    const [certifiedPilots, vipPilots, certifiedCustomers, organizations] = await Promise.all([
        countFrom('pilots', "WHERE certified = 1 OR certification_status = 'approved'"),
        countFrom('pilots', 'WHERE is_vip = 1'),
        countFrom('customers', 'WHERE certified = 1'),
        db_1.default.query(`SELECT po.id, po.name, po.status,
      (SELECT COUNT(*) FROM pilots p WHERE p.pilot_organization_id = po.id) AS member_count,
      (SELECT COUNT(*) FROM organization_captains oc JOIN pilots p ON p.id = oc.pilot_id
        WHERE oc.organization_id = po.id AND p.pilot_organization_id = po.id AND p.status = 1) AS captain_count
      FROM pilot_organizations po ORDER BY po.sort, po.id DESC LIMIT 6`),
    ]);
    const statusRows = await db_1.default.query("SELECT status, COUNT(1) as n FROM orders GROUP BY status");
    const recentOrders = await db_1.default.query('SELECT * FROM orders ORDER BY updated_at DESC LIMIT 10', [], 'orders');
    const pilotsTop = await db_1.default.query(`SELECT p.id, p.name, p.rating, p.login_count, p.avatar, p.type, p.certified, p.experience_years, COUNT(o.id) as cnt
     FROM pilots p LEFT JOIN orders o ON o.pilot_id = p.id
     GROUP BY p.id, p.name, p.rating, p.login_count, p.avatar, p.type, p.certified, p.experience_years ORDER BY cnt DESC, p.login_count DESC LIMIT 5`);
    const weekStart = (0, dayjs_1.default)().subtract(6, 'day').startOf('day').valueOf();
    const weekRows = await db_1.default.query('SELECT created_at FROM orders WHERE created_at >= ? ORDER BY created_at ASC', [weekStart], 'orders');
    const weekLabels = [];
    const weekValues = [];
    for (let i = 6; i >= 0; i--) {
        const d = (0, dayjs_1.default)().subtract(i, 'day');
        weekLabels.push(d.format('MM-DD'));
        const s = d.startOf('day').valueOf();
        const e = d.endOf('day').valueOf();
        weekValues.push(weekRows.filter(r => Number(r.created_at) >= s && Number(r.created_at) <= e).length);
    }
    const serviceRows = await db_1.default.query("SELECT service_type as name, COUNT(1) as n FROM orders GROUP BY service_type ORDER BY n DESC LIMIT 8");
    return res.json((0, response_1.ok)({
        cards: [
            { label: '今日任务', value: todayOrders, color: 'blue' },
            { label: '在作业中', value: inProgressCount, color: 'green' },
            { label: '在册飞手', value: pilotsTotal, delta: todayPilots, color: 'orange' },
            { label: '累计已验收订单金额(元)', value: Math.round(completedAmount), color: 'purple' },
        ],
        totals: {
            pilotsTotal, customersTotal, ordersTotal, quotesTotal, reportsTotal, bannersTotal,
            todayOrders, todayCustomers, todayPilots, todayCompleted,
            totalAcreage, totalAmount, completedAcreage, completedAmount, certifiedPilots, vipPilots, certifiedCustomers,
        },
        statusDistribution: statusRows,
        weekLine: { labels: weekLabels, values: weekValues },
        servicePie: serviceRows,
        recentOrders,
        pilotsTop: pilotsTop.map(r => ({ ...r, id: Number(r.id) })),
        organizations,
    }));
});
router.get('/mini-login-stats', adminAuth_1.adminAuth, async (req, res) => {
    const roleCount = await db_1.default.query("SELECT role, COUNT(1) as n FROM wx_accounts GROUP BY role");
    const now = Date.now();
    const d7 = now - 7 * 86400000;
    const d30 = now - 30 * 86400000;
    const count = async (start, role, result) => {
        let sql = 'SELECT COUNT(1) as n FROM wx_login_logs WHERE created_at >= ?';
        const p = [start];
        if (role) {
            sql += ' AND role = ?';
            p.push(role);
        }
        if (result) {
            sql += ' AND login_result = ?';
            p.push(result);
        }
        return countFrom('', sql.replace('COUNT(1) as n FROM wx_login_logs', '').trim().replace('WHERE ', 'wx_login_logs WHERE ') || 'wx_login_logs', p).catch(() => {
            return Number(db_1.default.queryOne(sql, p).n);
        });
    };
    const sevenDayTotal = countFrom('wx_login_logs', 'WHERE created_at >= ?', [d7]);
    const sevenDaySuccess = countFrom('wx_login_logs', "WHERE created_at >= ? AND login_result = 'success'", [d7]);
    const sevenDayCustomer = countFrom('wx_login_logs', "WHERE created_at >= ? AND role = 'customer'", [d7]);
    const sevenDayPilot = countFrom('wx_login_logs', "WHERE created_at >= ? AND role = 'pilot'", [d7]);
    const thirtyDayTotal = countFrom('wx_login_logs', 'WHERE created_at >= ?', [d30]);
    const thirtyDaySuccess = countFrom('wx_login_logs', "WHERE created_at >= ? AND login_result = 'success'", [d30]);
    const thirtyDayCustomer = countFrom('wx_login_logs', "WHERE created_at >= ? AND role = 'customer'", [d30]);
    const thirtyDayPilot = countFrom('wx_login_logs', "WHERE created_at >= ? AND role = 'pilot'", [d30]);
    const last30Days = [];
    for (let i = 29; i >= 0; i--) {
        const d = (0, dayjs_1.default)().subtract(i, 'day');
        const s = d.startOf('day').valueOf();
        const e = d.endOf('day').valueOf();
        const rows = await db_1.default.query("SELECT role, login_result FROM wx_login_logs WHERE created_at >= ? AND created_at <= ?", [s, e], 'wx_login_logs');
        const customer = rows.filter(r => r.role === 'customer').length;
        const pilot = rows.filter(r => r.role === 'pilot').length;
        const success = rows.filter(r => r.login_result === 'success').length;
        last30Days.push({ date: d.format('MM-DD'), customer, pilot, total: rows.length, success });
    }
    const failReasons = await db_1.default.query("SELECT fail_reason as reason, COUNT(1) as n FROM wx_login_logs WHERE fail_reason IS NOT NULL AND fail_reason != '' GROUP BY fail_reason ORDER BY n DESC LIMIT 10");
    const todayStart = (0, dayjs_1.default)().startOf('day').valueOf();
    const topCustomers = await db_1.default.query(`SELECT c.id, c.nickname, c.wechat_openid, c.login_count, COUNT(l.id) as recent
     FROM customers c LEFT JOIN wx_login_logs l ON l.openid = c.wechat_openid AND l.created_at >= ?
     GROUP BY c.id, c.nickname, c.wechat_openid, c.login_count ORDER BY recent DESC, c.login_count DESC LIMIT 10`, [todayStart - 30 * 86400000], 'customers');
    const topPilots = await db_1.default.query(`SELECT p.id, p.name, p.wechat_openid, p.login_count, COUNT(l.id) as recent
     FROM pilots p LEFT JOIN wx_login_logs l ON l.openid = p.wechat_openid AND l.created_at >= ?
     GROUP BY p.id, p.name, p.wechat_openid, p.login_count ORDER BY recent DESC, p.login_count DESC LIMIT 10`, [todayStart - 30 * 86400000], 'pilots');
    return res.json((0, response_1.ok)({
        accountCountByRole: roleCount,
        sevenDay: {
            total: await sevenDayTotal, success: await sevenDaySuccess, customer: await sevenDayCustomer, pilot: await sevenDayPilot,
        },
        thirtyDay: {
            total: await thirtyDayTotal, success: await thirtyDaySuccess, customer: await thirtyDayCustomer, pilot: await thirtyDayPilot,
        },
        last30Days,
        failReasons,
        topCustomers: topCustomers.map(r => ({ ...r, id: Number(r.id) })),
        topPilots: topPilots.map(r => ({ ...r, id: Number(r.id) })),
    }));
});
router.get('/wx-login-logs', adminAuth_1.adminAuth, async (req, res) => {
    const page = Math.max(1, Number(req.query.page) || 1);
    const pageSize = Math.max(1, Math.min(200, Number(req.query.pageSize) || 20));
    const keyword = req.query.keyword || '';
    const role = req.query.role || '';
    const result = req.query.result || '';
    const whereSql = [];
    const params = [];
    if (keyword) {
        whereSql.push('(l.openid LIKE ? OR COALESCE(c.nickname, \'\') LIKE ? OR COALESCE(p.name, \'\') LIKE ?)');
        const like = `%${keyword}%`;
        params.push(like, like, like);
    }
    if (role) {
        whereSql.push('l.role = ?');
        params.push(role);
    }
    if (result) {
        whereSql.push('l.login_result = ?');
        params.push(result);
    }
    const where = whereSql.length ? `WHERE ${whereSql.join(' AND ')}` : '';
    const total = Number((await db_1.default.queryOne(`SELECT COUNT(1) as n FROM wx_login_logs l ${where}`, params))?.n || 0);
    const list = await db_1.default.query(`SELECT l.*, c.id as customer_id, c.nickname as customer_nickname, p.id as pilot_id, p.name as pilot_name
     FROM wx_login_logs l
     LEFT JOIN customers c ON c.wechat_openid = l.openid
     LEFT JOIN pilots p    ON p.wechat_openid = l.openid
     ${where} ORDER BY l.created_at DESC LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize], 'wx_login_logs');
    return res.json((0, response_1.ok)({ list, total, page, pageSize }));
});
exports.default = router;
