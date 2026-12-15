import { Router } from 'express';
import db from '@/db';
import { ok, BAD_PARAM, FORBIDDEN, NOT_FOUND } from '@/utils/response';
import { miniAuth, MiniAuthRequest } from '@/middleware/miniAuth';
import config from '@/config';

const router = Router();

interface GeoResult {
  province?: string;
  city?: string;
  district?: string;
  town?: string;
  village?: string;
  address?: string;
}

async function reverseGeocode(lat: number, lng: number): Promise<GeoResult> {
  const key = config.map.tencentKey;
  const out: GeoResult = {};
  if (!key) return out;
  try {
    const url = `https://apis.map.qq.com/ws/geocoder/v1/?location=${lat},${lng}&key=${key}&get_poi=0&coord_type=5`;
    const resp = await fetch(url, { signal: AbortSignal.timeout(4000) });
    const data: any = await resp.json();
    if (data?.status === 0 && data?.result) {
      const r = data.result;
      const addr = r.address_component || {};
      out.province = addr.province || '';
      out.city = addr.city || '';
      out.district = addr.district || '';
      out.town = addr.town || '';
      out.village = addr.village || addr.street || '';
      out.address = r.address || '';
    }
  } catch {
    /* geocode failed, coords still saved */
  }
  return out;
}

router.post('/report', miniAuth(true), async (req: MiniAuthRequest, res) => {
  const u = req.miniUser;
  if (!u || u.userType !== 'pilot') return res.status(403).json(FORBIDDEN('仅飞手可上报坐标'));

  const b = req.body || {};
  const latitude = Number(b.latitude);
  const longitude = Number(b.longitude);
  if (!Number.isFinite(latitude) || !Number.isFinite(longitude)) {
    return res.status(400).json(BAD_PARAM('经纬度参数无效'));
  }
  if (latitude < -90 || latitude > 90 || longitude < -180 || longitude > 180) {
    return res.status(400).json(BAD_PARAM('经纬度超出范围'));
  }

  const type = b.type === 'working' ? 'working' : 'daily';
  const orderId = b.order_id ? String(b.order_id).slice(0, 64) : null;
  const source = String(b.source || 'gps').slice(0, 32);
  const remark = b.remark ? String(b.remark).slice(0, 255) : null;
  const accuracy = b.accuracy !== undefined && b.accuracy !== '' ? Number(b.accuracy) : null;
  const altitude = b.altitude !== undefined && b.altitude !== '' ? Number(b.altitude) : null;
  const speed = b.speed !== undefined && b.speed !== '' ? Number(b.speed) : null;
  const heading = b.heading !== undefined && b.heading !== '' ? Number(b.heading) : null;

  const geo = await reverseGeocode(latitude, longitude);
  const now = Date.now();

  await db.exec(
    `INSERT INTO pilot_coordinates
       (pilot_id, type, latitude, longitude, province, city, district, town, village, address,
        accuracy, altitude, speed, heading, order_id, source, remark, created_at, updated_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
    [
      u.userId, type, latitude, longitude,
      geo.province || null, geo.city || null, geo.district || null, geo.town || null, geo.village || null, geo.address || null,
      accuracy, altitude, speed, heading, orderId, source, remark, now, now,
    ],
  );

  await db.exec(
    'UPDATE pilots SET latitude = ?, longitude = ?, updated_at = ? WHERE id = ?',
    [latitude, longitude, now, u.userId],
  );

  await db.Cache.delPattern('cache:pilots:*');
  await db.Cache.delPattern('cache:home:*');

  return res.json(ok({ pilot_id: u.userId, type, latitude, longitude, geo, created_at: now }, '坐标上报成功'));
});

router.get('/nearby', async (req, res) => {
  const lat = Number(req.query.lat);
  const lng = Number(req.query.lng);
  const radius = Math.min(50, Math.max(1, Number(req.query.radius) || 50));
  const type = (req.query.type === 'working' ? 'working' : 'daily') as 'working' | 'daily';

  const hasCenter = Number.isFinite(lat) && Number.isFinite(lng) && lat !== 0 && lng !== 0;

  const where = [
    'p.status = 1',
    // 仅展示已通过认证的飞手：仅切换飞手身份但未过审的用户不上榜
    "(p.certified = 1 OR p.certification_status = 'approved')",
    'COALESCE(pc.latitude, p.latitude) IS NOT NULL',
    'COALESCE(pc.longitude, p.longitude) IS NOT NULL',
  ];
  const params: any[] = [];

  if (hasCenter) {
    const latDelta = radius / 111;
    const lngDelta = radius / (111 * Math.cos((lat * Math.PI) / 180));
    where.push('COALESCE(pc.latitude, p.latitude) BETWEEN ? AND ?');
    params.push(lat - latDelta, lat + latDelta);
    where.push('COALESCE(pc.longitude, p.longitude) BETWEEN ? AND ?');
    params.push(lng - lngDelta, lng + lngDelta);
  }

  const rows = await db.Cache.getOrSet(
    `cache:pilots:nearby:${hasCenter ? `${lat.toFixed(4)},${lng.toFixed(4)}` : 'all'}:${radius}:${type}`,
    async () => {
      const sql = `
        SELECT
          p.id, p.name, p.type, p.organization, p.pilot_organization_id, p.phone,
          p.certified, p.age, p.experience_years, p.rating, p.avatar, p.is_vip, p.tags,
          p.location AS profile_location,
          po.name AS pilot_organization_name,
          COALESCE(pc.latitude, p.latitude) AS latitude,
          COALESCE(pc.longitude, p.longitude) AS longitude,
          pc.province, pc.city, pc.district, pc.town, pc.village,
          pc.address, pc.accuracy, pc.altitude, pc.speed, pc.heading, pc.order_id,
          pc.type AS coord_type, COALESCE(pc.created_at, p.updated_at) AS coord_time
        FROM pilots p
        LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id
        LEFT JOIN (
          SELECT pilot_id, MAX(id) AS max_id
          FROM pilot_coordinates
          WHERE type = ?
          GROUP BY pilot_id
        ) latest ON p.id = latest.pilot_id
        LEFT JOIN pilot_coordinates pc ON latest.max_id = pc.id
        WHERE ${where.join(' AND ')}
        ORDER BY coord_time DESC
        LIMIT 200
      `;
      const list = await db.query(sql, [type, ...params], 'pilot_coordinates');
      return list.map((r: any) => ({
        ...r,
        id: Number(r.id),
        tags: Array.isArray(r?.tags) ? r.tags : (typeof r?.tags === 'string' ? JSON.parse(r.tags || '[]') : []),
        coord_time: Number(r.coord_time || 0),
      }));
    },
    15,
  );

  return res.json(ok({ list: rows, total: rows.length, type }));
});

router.get('/mine/latest', miniAuth(true), async (req: MiniAuthRequest, res) => {
  const u = req.miniUser;
  if (!u || u.userType !== 'pilot') return res.status(403).json(FORBIDDEN('仅飞手可访问'));
  const row = await db.queryOne(
    `SELECT * FROM pilot_coordinates WHERE pilot_id = ? ORDER BY id DESC LIMIT 1`,
    [u.userId],
    'pilot_coordinates',
  );
  if (!row) return res.status(404).json(NOT_FOUND('暂无坐标记录'));
  return res.json(ok(row));
});

router.get('/history', miniAuth(true), async (req: MiniAuthRequest, res) => {
  const u = req.miniUser;
  if (!u || u.userType !== 'pilot') return res.status(403).json(FORBIDDEN('仅飞手可访问'));
  const type = req.query.type === 'working' ? 'working' : 'daily';
  const limit = Math.min(200, Math.max(1, Number(req.query.limit) || 100));
  const rows = await db.query(
    `SELECT * FROM pilot_coordinates WHERE pilot_id = ? AND type = ? ORDER BY id DESC LIMIT ?`,
    [u.userId, type, limit],
    'pilot_coordinates',
  );
  return res.json(ok({ list: rows, total: rows.length }));
});

export default router;
