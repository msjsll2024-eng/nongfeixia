"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const express_1 = require("express");
const db_1 = __importDefault(require("../db.js"));
const config_1 = __importDefault(require("../config.js"));
const response_1 = require("../utils/response.js");
const miniAuth_1 = require("../middleware/miniAuth.js");
const router = (0, express_1.Router)();
const now = () => Date.now();
function normalize(row) {
    if (!row)
        return null;
    return {
        ...row,
        id: Number(row.id),
        customer_id: Number(row.customer_id),
        acreage: Number(row.acreage || 0),
        latitude: row.latitude == null ? null : Number(row.latitude),
        longitude: row.longitude == null ? null : Number(row.longitude),
        land_count: Number(row.land_count || 0),
        land_acreage: Number(row.land_acreage || 0),
        status: Number(row.status),
    };
}
function ownerId(req) {
    if (req.miniUser?.userType !== 'customer' && !req.admin)
        return 0;
    return req.miniUser?.userId || req.admin?.id || 0;
}
async function reverseGeocode(latitude, longitude) {
    const key = config_1.default.map.tencentKey;
    if (!key)
        return null;
    try {
        const url = `https://apis.map.qq.com/ws/geocoder/v1/?location=${latitude},${longitude}&key=${key}&get_poi=0&coord_type=5`;
        const response = await fetch(url);
        const json = await response.json();
        if (json.status !== 0)
            return null;
        const c = json.result?.address_component || {};
        return {
            province: c.province || '',
            city: c.city || '',
            district: c.district || '',
            town: c.town || '',
            village: c.village || c.street || '',
            address: json.result?.address || '',
            location_name: [c.city, c.district, c.town, c.village || c.street].filter(Boolean).join(''),
        };
    }
    catch (error) {
        console.error('[Farms] reverse geocode failed', error);
        return null;
    }
}
router.get('/', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可管理农场'));
    const keyword = String(req.query.keyword || '').trim();
    let sql = `SELECT f.*,
      COUNT(l.id) AS land_count,
      COALESCE(SUM(l.acreage), 0) AS land_acreage
    FROM farms f
    LEFT JOIN farm_lands l ON l.farm_id = f.id AND l.deleted_at IS NULL
    WHERE f.customer_id = ? AND f.deleted_at IS NULL`;
    const params = [uid];
    if (keyword) {
        sql += ' AND (f.name LIKE ? OR f.location_name LIKE ? OR f.address LIKE ?)';
        const q = `%${keyword}%`;
        params.push(q, q, q);
    }
    sql += ' GROUP BY f.id ORDER BY f.created_at DESC';
    const rows = await db_1.default.query(sql, params, 'farms');
    const list = rows.map(normalize);
    return res.json((0, response_1.ok)({
        list,
        total: list.length,
        total_acreage: list.reduce((sum, item) => sum + item.acreage, 0),
    }));
});
router.get('/:id', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可管理农场'));
    const row = await db_1.default.queryOne(`SELECT f.*,
       COUNT(l.id) AS land_count,
       COALESCE(SUM(l.acreage), 0) AS land_acreage
     FROM farms f
     LEFT JOIN farm_lands l ON l.farm_id = f.id AND l.deleted_at IS NULL
     WHERE f.id = ? AND f.deleted_at IS NULL
     GROUP BY f.id`, [req.params.id], 'farms');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('农场不存在'));
    if (Number(row.customer_id) !== uid && !req.admin) {
        return res.status(403).json((0, response_1.fail)(40301, '无权查看该农场'));
    }
    return res.json((0, response_1.ok)(normalize(row)));
});
router.post('/', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可创建农场'));
    const b = req.body || {};
    const name = String(b.name || '').trim();
    const acreage = Number(b.acreage);
    const latitude = Number(b.latitude);
    const longitude = Number(b.longitude);
    if (!name)
        return res.status(400).json((0, response_1.BAD_PARAM)('农场名称必填'));
    if (!Number.isFinite(acreage) || acreage <= 0)
        return res.status(400).json((0, response_1.BAD_PARAM)('农场面积必须大于0'));
    if (!Number.isFinite(latitude) || latitude < -90 || latitude > 90
        || !Number.isFinite(longitude) || longitude < -180 || longitude > 180) {
        return res.status(400).json((0, response_1.BAD_PARAM)('请在地图上选择农场中心位置'));
    }
    const geo = await reverseGeocode(latitude, longitude);
    const ts = now();
    const info = await db_1.default.exec(`INSERT INTO farms (
      customer_id, name, acreage, province, city, district, town, village, address,
      location_name, latitude, longitude, contact_name, contact_phone, remark, status, created_at, updated_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)`, [
        uid, name, acreage,
        b.province || geo?.province || null,
        b.city || geo?.city || null,
        b.district || geo?.district || null,
        b.town || geo?.town || null,
        b.village || geo?.village || null,
        b.address || geo?.address || null,
        b.location_name || geo?.location_name || null,
        latitude, longitude, b.contact_name || null, b.contact_phone || null, b.remark || null, ts, ts,
    ]);
    await db_1.default.Cache.delPattern('cache:farms:*');
    return res.json((0, response_1.ok)({ id: Number(info.insertId) }, '农场创建成功'));
});
router.put('/:id', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可编辑农场'));
    const existing = await db_1.default.queryOne('SELECT * FROM farms WHERE id = ? AND deleted_at IS NULL', [req.params.id], 'farms');
    if (!existing)
        return res.status(404).json((0, response_1.NOT_FOUND)('农场不存在'));
    if (Number(existing.customer_id) !== uid && !req.admin) {
        return res.status(403).json((0, response_1.fail)(40301, '无权编辑该农场'));
    }
    const b = req.body || {};
    const allowed = [
        'name', 'acreage', 'province', 'city', 'district', 'town', 'village',
        'address', 'location_name', 'latitude', 'longitude', 'contact_name', 'contact_phone', 'remark', 'status',
    ];
    const fields = [];
    const values = [];
    for (const key of allowed) {
        if (!(key in b))
            continue;
        fields.push(`\`${key}\` = ?`);
        values.push(['acreage', 'latitude', 'longitude'].includes(key) && b[key] !== null ? Number(b[key]) : b[key]);
    }
    if (!fields.length)
        return res.json((0, response_1.ok)(null, '无变更'));
    if ('latitude' in b && 'longitude' in b && Number.isFinite(Number(b.latitude)) && Number.isFinite(Number(b.longitude))) {
        const latitude = Number(b.latitude);
        const longitude = Number(b.longitude);
        const coordinatesChanged = Number(existing.latitude) !== latitude || Number(existing.longitude) !== longitude;
        const geo = await reverseGeocode(latitude, longitude);
        if (geo) {
            for (const [key, value] of Object.entries(geo)) {
                const suppliedValue = b[key];
                const isMissing = suppliedValue == null || String(suppliedValue).trim() === '';
                if (!coordinatesChanged && !isMissing)
                    continue;
                fields.push(`\`${key}\` = ?`);
                values.push(value || null);
            }
        }
    }
    fields.push('updated_at = ?');
    values.push(now(), req.params.id);
    await db_1.default.exec(`UPDATE farms SET ${fields.join(', ')} WHERE id = ?`, values);
    await db_1.default.Cache.delPattern('cache:farms:*');
    return res.json((0, response_1.ok)(null, '农场更新成功'));
});
router.delete('/:id', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可删除农场'));
    const existing = await db_1.default.queryOne('SELECT * FROM farms WHERE id = ? AND deleted_at IS NULL', [req.params.id], 'farms');
    if (!existing)
        return res.status(404).json((0, response_1.NOT_FOUND)('农场不存在'));
    if (Number(existing.customer_id) !== uid && !req.admin) {
        return res.status(403).json((0, response_1.fail)(40301, '无权删除该农场'));
    }
    const count = await db_1.default.queryOne('SELECT COUNT(*) AS total FROM farm_lands WHERE farm_id = ? AND deleted_at IS NULL', [req.params.id], 'farm_lands');
    if (Number(count?.total || 0) > 0) {
        return res.status(400).json((0, response_1.fail)(40021, '请先删除或转移该农场下的地块'));
    }
    await db_1.default.exec('UPDATE farms SET deleted_at = ?, updated_at = ? WHERE id = ?', [now(), now(), req.params.id]);
    await db_1.default.Cache.delPattern('cache:farms:*');
    return res.json((0, response_1.ok)(null, '农场已删除'));
});
exports.default = router;
