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
const EARTH_RADIUS_M = 6371008.8;
const SQM_PER_MU = 2000 / 3;
const now = () => Date.now();
function ownerId(req) {
    if (req.miniUser?.userType !== 'customer' && !req.admin)
        return 0;
    return req.miniUser?.userId || req.admin?.id || 0;
}
function parseBoundary(value) {
    let points = value;
    if (typeof points === 'string') {
        try {
            points = JSON.parse(points);
        }
        catch {
            return [];
        }
    }
    if (!Array.isArray(points))
        return [];
    return points.map((p) => ({
        latitude: Number(p?.latitude ?? p?.lat),
        longitude: Number(p?.longitude ?? p?.lng),
    })).filter((p) => Number.isFinite(p.latitude) && p.latitude >= -90 && p.latitude <= 90
        && Number.isFinite(p.longitude) && p.longitude >= -180 && p.longitude <= 180);
}
function polygonAreaMu(points) {
    if (points.length < 3)
        return 0;
    let sum = 0;
    for (let i = 0; i < points.length; i += 1) {
        const current = points[i];
        const next = points[(i + 1) % points.length];
        const lat1 = current.latitude * Math.PI / 180;
        const lat2 = next.latitude * Math.PI / 180;
        const lonDelta = (next.longitude - current.longitude) * Math.PI / 180;
        sum += lonDelta * (2 + Math.sin(lat1) + Math.sin(lat2));
    }
    return Math.round(Math.abs(sum * EARTH_RADIUS_M * EARTH_RADIUS_M / 2) / SQM_PER_MU * 100) / 100;
}
function normalize(row) {
    if (!row)
        return null;
    const parseJson = (value) => {
        if (Array.isArray(value))
            return value;
        if (typeof value === 'string') {
            try {
                return JSON.parse(value);
            }
            catch {
                return [];
            }
        }
        return [];
    };
    return {
        ...row,
        id: Number(row.id),
        farm_id: Number(row.farm_id),
        customer_id: Number(row.customer_id),
        crop_id: row.crop_id ? Number(row.crop_id) : null,
        acreage: Number(row.acreage || 0),
        area_calc: Number(row.area_calc || 0),
        latitude: row.latitude == null ? null : Number(row.latitude),
        longitude: row.longitude == null ? null : Number(row.longitude),
        boundary: parseJson(row.boundary),
        images: parseJson(row.images),
        status: Number(row.status),
    };
}
async function getOwnedFarm(farmId, uid, admin) {
    const farm = await db_1.default.queryOne('SELECT * FROM farms WHERE id = ? AND deleted_at IS NULL', [farmId], 'farms');
    if (!farm || (Number(farm.customer_id) !== uid && !admin))
        return null;
    return farm;
}
router.get('/', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可管理地块'));
    const farmId = Number(req.query.farm_id);
    const keyword = String(req.query.keyword || '').trim();
    let sql = `SELECT l.*, f.name AS farm_name
    FROM farm_lands l
    INNER JOIN farms f ON f.id = l.farm_id AND f.deleted_at IS NULL
    WHERE l.customer_id = ? AND l.deleted_at IS NULL`;
    const params = [uid];
    if (farmId) {
        const farm = await getOwnedFarm(farmId, uid, !!req.admin);
        if (!farm)
            return res.status(404).json((0, response_1.NOT_FOUND)('农场不存在或无权访问'));
        sql += ' AND l.farm_id = ?';
        params.push(farmId);
    }
    if (keyword) {
        sql += ' AND (l.name LIKE ? OR l.crop LIKE ? OR l.location_name LIKE ?)';
        const q = `%${keyword}%`;
        params.push(q, q, q);
    }
    sql += ' ORDER BY l.created_at DESC';
    const rows = await db_1.default.query(sql, params, 'farm_lands');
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
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可查看地块'));
    const row = await db_1.default.queryOne(`SELECT l.*, f.name AS farm_name, f.province AS farm_province, f.city AS farm_city,
      f.district AS farm_district, f.town AS farm_town, f.village AS farm_village,
      f.address AS farm_address
     FROM farm_lands l
     INNER JOIN farms f ON f.id = l.farm_id AND f.deleted_at IS NULL
     WHERE l.id = ? AND l.deleted_at IS NULL`, [req.params.id], 'farm_lands');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('地块不存在'));
    if (Number(row.customer_id) !== uid && !req.admin) {
        return res.status(403).json((0, response_1.fail)(40301, '无权查看该地块'));
    }
    return res.json((0, response_1.ok)(normalize(row)));
});
router.post('/', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可新增地块'));
    const b = req.body || {};
    const farmId = Number(b.farm_id);
    const farm = farmId ? await getOwnedFarm(farmId, uid, !!req.admin) : null;
    if (!farm)
        return res.status(400).json((0, response_1.BAD_PARAM)('请选择有效农场'));
    const name = String(b.name || '').trim();
    if (!name)
        return res.status(400).json((0, response_1.BAD_PARAM)('地块名称必填'));
    const boundary = parseBoundary(b.boundary);
    if (boundary.length < 3)
        return res.status(400).json((0, response_1.BAD_PARAM)('请至少绘制3个边界点'));
    const acreage = polygonAreaMu(boundary);
    if (acreage <= 0)
        return res.status(400).json((0, response_1.BAD_PARAM)('地块边界无效，无法计算面积'));
    const latitude = boundary.reduce((sum, p) => sum + p.latitude, 0) / boundary.length;
    const longitude = boundary.reduce((sum, p) => sum + p.longitude, 0) / boundary.length;
    const ts = now();
    const images = Array.isArray(b.images) ? JSON.stringify(b.images) : null;
    const info = await db_1.default.exec(`INSERT INTO farm_lands (
      farm_id, customer_id, name, crop, crop_id, acreage,
      province, city, district, town, village, address, location_name,
      latitude, longitude, boundary, area_calc,
      soil_type, irrigation, terrain, obstacles, images, remark, status, created_at, updated_at
    ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)`, [
        farmId, uid, name, b.crop || null, b.crop_id ? Number(b.crop_id) : null, acreage,
        farm.province || null, farm.city || null, farm.district || null, farm.town || null, farm.village || null,
        farm.address || null, farm.location_name || null, latitude, longitude, JSON.stringify(boundary), acreage,
        b.soil_type || null, b.irrigation || null, b.terrain || null, b.obstacles || null,
        images, b.remark || null, ts, ts,
    ]);
    return res.json((0, response_1.ok)({ id: Number(info.insertId), farm_id: farmId, acreage }, '地块创建成功'));
});
router.put('/:id', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可编辑地块'));
    const row = await db_1.default.queryOne('SELECT * FROM farm_lands WHERE id = ? AND deleted_at IS NULL', [req.params.id], 'farm_lands');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('地块不存在'));
    if (Number(row.customer_id) !== uid && !req.admin) {
        return res.status(403).json((0, response_1.fail)(40301, '无权编辑该地块'));
    }
    const b = req.body || {};
    const farmId = Number(b.farm_id ?? row.farm_id);
    const farm = await getOwnedFarm(farmId, uid, !!req.admin);
    if (!farm)
        return res.status(400).json((0, response_1.BAD_PARAM)('请选择有效农场'));
    const boundary = 'boundary' in b ? parseBoundary(b.boundary) : parseBoundary(row.boundary);
    if (boundary.length < 3)
        return res.status(400).json((0, response_1.BAD_PARAM)('请至少绘制3个边界点'));
    const acreage = polygonAreaMu(boundary);
    if (acreage <= 0)
        return res.status(400).json((0, response_1.BAD_PARAM)('地块边界无效，无法计算面积'));
    const latitude = boundary.reduce((sum, p) => sum + p.latitude, 0) / boundary.length;
    const longitude = boundary.reduce((sum, p) => sum + p.longitude, 0) / boundary.length;
    const ts = now();
    const images = 'images' in b ? (Array.isArray(b.images) ? JSON.stringify(b.images) : null) : row.images;
    await db_1.default.exec(`UPDATE farm_lands SET
      farm_id = ?, name = ?, crop = ?, crop_id = ?, acreage = ?,
      province = ?, city = ?, district = ?, town = ?, village = ?, address = ?, location_name = ?,
      latitude = ?, longitude = ?, boundary = ?, area_calc = ?,
      soil_type = ?, irrigation = ?, terrain = ?, obstacles = ?, images = ?, remark = ?, updated_at = ?
     WHERE id = ?`, [
        farmId, String(b.name ?? row.name).trim(), b.crop ?? row.crop, b.crop_id ?? row.crop_id, acreage,
        farm.province || null, farm.city || null, farm.district || null, farm.town || null, farm.village || null,
        farm.address || null, farm.location_name || null, latitude, longitude, JSON.stringify(boundary), acreage,
        b.soil_type ?? row.soil_type, b.irrigation ?? row.irrigation, b.terrain ?? row.terrain,
        b.obstacles ?? row.obstacles, images, b.remark ?? row.remark, ts, req.params.id,
    ]);
    return res.json((0, response_1.ok)({ acreage }, '地块更新成功'));
});
router.delete('/:id', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const uid = ownerId(req);
    if (!uid)
        return res.status(403).json((0, response_1.fail)(40301, '仅农户可删除地块'));
    const row = await db_1.default.queryOne('SELECT * FROM farm_lands WHERE id = ? AND deleted_at IS NULL', [req.params.id], 'farm_lands');
    if (!row)
        return res.status(404).json((0, response_1.NOT_FOUND)('地块不存在'));
    if (Number(row.customer_id) !== uid && !req.admin) {
        return res.status(403).json((0, response_1.fail)(40301, '无权删除该地块'));
    }
    const ts = now();
    await db_1.default.exec('UPDATE farm_lands SET deleted_at = ?, updated_at = ? WHERE id = ?', [ts, ts, req.params.id]);
    return res.json((0, response_1.ok)(null, '地块已删除'));
});
exports.default = router;
