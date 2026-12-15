import { Router } from 'express';
import db from '@/db';
import { ok, fail, BAD_PARAM, NOT_FOUND } from '@/utils/response';
import { miniAuth, MiniAuthRequest } from '@/middleware/miniAuth';

const router = Router();

function now() { return Date.now(); }

function normalize(row: any) {
  if (!row) return null;
  const parseJson = (v: any) => {
    if (v == null) return [];
    if (Array.isArray(v)) return v;
    if (typeof v === 'string') {
      try { return JSON.parse(v); } catch { return []; }
    }
    return [];
  };
  return {
    ...row,
    id: Number(row.id),
    customer_id: Number(row.customer_id),
    crop_id: row.crop_id ? Number(row.crop_id) : null,
    acreage: Number(row.acreage || 0),
    area_calc: row.area_calc ? Number(row.area_calc) : null,
    latitude: row.latitude != null ? Number(row.latitude) : null,
    longitude: row.longitude != null ? Number(row.longitude) : null,
    boundary: parseJson(row.boundary),
    images: parseJson(row.images),
    status: Number(row.status),
  };
}

router.get('/', miniAuth(true), async (req: MiniAuthRequest, res) => {
  const uid = req.miniUser?.userId || req.admin?.id;
  if (!uid) return res.status(401).json(fail(40101, '未登录'));
  const keyword = String(req.query.keyword || '').trim();
  let sql = 'SELECT * FROM farm_lands WHERE customer_id = ? AND deleted_at IS NULL';
  const params: any[] = [uid];
  if (keyword) {
    sql += ' AND (name LIKE ? OR location_name LIKE ? OR address LIKE ?)';
    const k = `%${keyword}%`;
    params.push(k, k, k);
  }
  sql += ' ORDER BY created_at DESC';
  const rows = await db.query(sql, params, 'farm_lands');
  const list = rows.map(normalize);
  const totalAcreage = list.reduce((s, r) => s + (Number(r.acreage) || 0), 0);
  return res.json(ok({ list, total: list.length, total_acreage: totalAcreage }));
});

router.get('/:id', miniAuth(true), async (req: MiniAuthRequest, res) => {
  const uid = req.miniUser?.userId || req.admin?.id;
  const row = await db.queryOne('SELECT * FROM farm_lands WHERE id = ? AND deleted_at IS NULL', [req.params.id], 'farm_lands');
  if (!row) return res.status(404).json(NOT_FOUND('地块不存在'));
  if (Number(row.customer_id) !== uid && !req.admin) {
    return res.status(403).json(fail(40301, '无权查看'));
  }
  return res.json(ok(normalize(row)));
});

router.post('/', miniAuth(true), async (req: MiniAuthRequest, res) => {
  const uid = req.miniUser?.userId || req.admin?.id;
  if (!uid) return res.status(401).json(fail(40101, '未登录'));
  const b = req.body || {};
  if (!b.name || !String(b.name).trim()) return res.status(400).json(BAD_PARAM('地块名称必填'));
  const acreage = Number(b.acreage || 0);
  if (acreage <= 0) return res.status(400).json(BAD_PARAM('面积必须大于0'));
  const ts = now();
  const boundary = b.boundary ? JSON.stringify(b.boundary) : null;
  const images = b.images ? JSON.stringify(b.images) : null;
  const info = await db.exec(
    `INSERT INTO farm_lands (customer_id, name, crop, crop_id, acreage, province, city, district, town, village, address, location_name, latitude, longitude, boundary, area_calc, soil_type, irrigation, terrain, obstacles, images, remark, status, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?)`,
    [
      uid, b.name, b.crop || null, b.crop_id || null, acreage,
      b.province || null, b.city || null, b.district || null, b.town || null, b.village || null,
      b.address || null, b.location_name || null,
      b.latitude != null ? Number(b.latitude) : null,
      b.longitude != null ? Number(b.longitude) : null,
      boundary, b.area_calc != null ? Number(b.area_calc) : null,
      b.soil_type || null, b.irrigation || null, b.terrain || null, b.obstacles || null,
      images, b.remark || null, ts, ts,
    ],
  );
  return res.json(ok({ id: info.insertId }));
});

router.put('/:id', miniAuth(true), async (req: MiniAuthRequest, res) => {
  const uid = req.miniUser?.userId || req.admin?.id;
  const ex = await db.queryOne('SELECT * FROM farm_lands WHERE id = ? AND deleted_at IS NULL', [req.params.id], 'farm_lands');
  if (!ex) return res.status(404).json(NOT_FOUND('地块不存在'));
  if (Number(ex.customer_id) !== uid && !req.admin) return res.status(403).json(fail(40301, '无权修改'));
  const b = req.body || {};
  const fields: string[] = [];
  const values: any[] = [];
  const allow = ['name', 'crop', 'crop_id', 'acreage', 'province', 'city', 'district', 'town', 'village', 'address', 'location_name', 'latitude', 'longitude', 'boundary', 'area_calc', 'soil_type', 'irrigation', 'terrain', 'obstacles', 'images', 'remark', 'status'];
  for (const k of allow) {
    if (k in b) {
      let v = b[k];
      if (k === 'boundary' || k === 'images') v = v ? JSON.stringify(v) : null;
      if (k === 'acreage' || k === 'area_calc' || k === 'latitude' || k === 'longitude') v = v != null ? Number(v) : null;
      if (k === 'crop_id') v = v ? Number(v) : null;
      fields.push(`${k} = ?`);
      values.push(v);
    }
  }
  fields.push('updated_at = ?');
  values.push(now());
  values.push(req.params.id);
  await db.exec(`UPDATE farm_lands SET ${fields.join(', ')} WHERE id = ?`, values);
  return res.json(ok(null, '更新成功'));
});

router.delete('/:id', miniAuth(true), async (req: MiniAuthRequest, res) => {
  const uid = req.miniUser?.userId || req.admin?.id;
  const ex = await db.queryOne('SELECT * FROM farm_lands WHERE id = ? AND deleted_at IS NULL', [req.params.id], 'farm_lands');
  if (!ex) return res.status(404).json(NOT_FOUND('地块不存在'));
  if (Number(ex.customer_id) !== uid && !req.admin) return res.status(403).json(fail(40301, '无权删除'));
  await db.exec('UPDATE farm_lands SET deleted_at = ?, updated_at = ? WHERE id = ?', [now(), now(), req.params.id]);
  return res.json(ok(null, '删除成功'));
});

export default router;
