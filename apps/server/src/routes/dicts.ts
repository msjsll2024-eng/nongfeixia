import { Router } from 'express';
import db from '@/db';
import { ok, NOT_FOUND, BAD_PARAM } from '@/utils/response';
import { adminAuth } from '@/middleware/adminAuth';
const router = Router();

router.get('/service-categories', async (req, res) => {
  const status = req.query.status === undefined ? undefined : Number(req.query.status);
  const rows = await db.Cache.getOrSet(
    `cache:dicts:services:${status ?? 'all'}`,
    () => status === undefined
      ? db.query('SELECT * FROM service_categories ORDER BY sort ASC, id ASC', [], 'service_categories')
      : db.query('SELECT * FROM service_categories WHERE status = ? ORDER BY sort ASC, id ASC', [status], 'service_categories'),
    120,
  );
  return res.json(ok(rows.map((r: any) => ({ ...r, id: Number(r.id) }))));
});

router.get('/crop-categories', async (req, res) => {
  const status = req.query.status === undefined ? undefined : Number(req.query.status);
  const rows = await db.Cache.getOrSet(
    `cache:dicts:crops:${status ?? 'all'}`,
    () => status === undefined
      ? db.query('SELECT * FROM crop_categories ORDER BY sort ASC, id ASC', [], 'crop_categories')
      : db.query('SELECT * FROM crop_categories WHERE status = ? ORDER BY sort ASC, id ASC', [status], 'crop_categories'),
    120,
  );
  return res.json(ok(rows.map((r: any) => ({ ...r, id: Number(r.id) }))));
});

router.post('/services', adminAuth, async (req, res) => {
  const b = req.body || {};
  if (!b.name) return res.status(400).json(BAD_PARAM('name 必填'));
  try {
    const maxRow = await db.queryOne('SELECT code FROM service_categories ORDER BY id DESC LIMIT 1', [], 'service_categories');
    let code = b.code;
    if (!code) {
      let maxNum = 0;
      const all = await db.query('SELECT code FROM service_categories', [], 'service_categories');
      for (const r of all) {
        const m = /(\d+)$/.exec(String(r.code || ''));
        if (m) maxNum = Math.max(maxNum, parseInt(m[1], 10));
      }
      code = 'SV' + String(maxNum + 1).padStart(3, '0');
    }
    const info = await db.exec(
      'INSERT INTO service_categories (name, code, category, icon, unit, description, sort, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, 1, ?)',
      [b.name, code, b.category || '', b.icon || '', b.unit || '亩', b.description || '', Number(b.sort || 0), Date.now()],
    );
    await db.Cache.delPattern('cache:dicts:*');
    return res.json(ok({ id: info.insertId, code }));
  } catch (e: any) {
    return res.status(400).json(fail(40020, '保存失败: ' + (e?.message || '')));
  }
});

router.put('/services/:id', adminAuth, async (req, res) => {
  const ex = await db.queryOne('SELECT * FROM service_categories WHERE id = ?', [req.params.id], 'service_categories');
  if (!ex) return res.status(404).json(NOT_FOUND('服务类型不存在'));
  const b = req.body || {};
  await db.exec(
    'UPDATE service_categories SET name=?, category=?, icon=?, unit=?, description=?, sort=?, status=? WHERE id = ?',
    [
      b.name ?? ex.name, b.category ?? ex.category, b.icon ?? ex.icon,
      b.unit ?? ex.unit, b.description ?? ex.description, Number(b.sort ?? ex.sort),
      typeof b.status === 'undefined' ? ex.status : b.status ? 1 : 0, Number(req.params.id),
    ],
  );
  await db.Cache.delPattern('cache:dicts:*');
  return res.json(ok(null, '更新成功'));
});

router.delete('/services/:id', adminAuth, async (req, res) => {
  await db.exec('DELETE FROM service_categories WHERE id = ?', [req.params.id]);
  await db.Cache.delPattern('cache:dicts:*');
  return res.json(ok(null, '删除成功'));
});

router.post('/crops', adminAuth, async (req, res) => {
  const b = req.body || {};
  if (!b.name) return res.status(400).json(BAD_PARAM('name 必填'));
  try {
    let code = b.code;
    if (!code) {
      let maxNum = 0;
      const all = await db.query('SELECT code FROM crop_categories', [], 'crop_categories');
      for (const r of all) {
        const m = /(\d+)$/.exec(String(r.code || ''));
        if (m) maxNum = Math.max(maxNum, parseInt(m[1], 10));
      }
      code = 'CRP' + String(maxNum + 1).padStart(3, '0');
    }
    const info = await db.exec(
      'INSERT INTO crop_categories (name, code, icon, season, region, reference_price, description, sort, status, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, ?)',
      [b.name, code, b.icon || '', b.season || '', b.region || '', Number(b.reference_price || 0), b.description || '', Number(b.sort || 0), Date.now()],
    );
    await db.Cache.delPattern('cache:dicts:*');
    return res.json(ok({ id: info.insertId, code }));
  } catch (e: any) {
    return res.status(400).json(fail(40021, '保存失败: ' + (e?.message || '')));
  }
});

router.put('/crops/:id', adminAuth, async (req, res) => {
  const ex = await db.queryOne('SELECT * FROM crop_categories WHERE id = ?', [req.params.id], 'crop_categories');
  if (!ex) return res.status(404).json(NOT_FOUND('作物不存在'));
  const b = req.body || {};
  await db.exec(
    'UPDATE crop_categories SET name=?, icon=?, season=?, region=?, reference_price=?, description=?, sort=?, status=? WHERE id = ?',
    [
      b.name ?? ex.name, b.icon ?? ex.icon, b.season ?? ex.season, b.region ?? ex.region,
      Number(b.reference_price ?? ex.reference_price ?? 0), b.description ?? ex.description,
      Number(b.sort ?? ex.sort), typeof b.status === 'undefined' ? ex.status : b.status ? 1 : 0, Number(req.params.id),
    ],
  );
  await db.Cache.delPattern('cache:dicts:*');
  return res.json(ok(null, '更新成功'));
});

router.delete('/crops/:id', adminAuth, async (req, res) => {
  await db.exec('DELETE FROM crop_categories WHERE id = ?', [req.params.id]);
  await db.Cache.delPattern('cache:dicts:*');
  return res.json(ok(null, '删除成功'));
});

function fail(code: number, msg: string) {
  return { code, msg, data: null };
}

export default router;
