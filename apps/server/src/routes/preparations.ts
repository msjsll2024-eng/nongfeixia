import { Router } from 'express';
import db from '@/db';
import { ok, NOT_FOUND, BAD_PARAM } from '@/utils/response';
import { adminAuth } from '@/middleware/adminAuth';
import { miniAuth, MiniAuthRequest } from '@/middleware/miniAuth';

const router = Router();

router.get('/templates', async (_req, res) => {
  const rows = await db.query('SELECT * FROM prep_templates ORDER BY sort ASC, id ASC', [], 'prep_templates');
  const list = rows.map((r: any) => ({ ...r, check_types: parseJson(r.check_types, []) }));
  return res.json(ok(list));
});

router.post('/templates', adminAuth, async (req, res) => {
  const { title, description, check_types, sort } = req.body || {};
  if (!title) return res.status(400).json(BAD_PARAM('title 必填'));
  const now = Date.now();
  const info = await db.exec(
    'INSERT INTO prep_templates (title, description, check_types, sort, status, created_at, updated_at) VALUES (?, ?, ?, ?, 1, ?, ?)',
    [title, description || '', JSON.stringify(check_types || []), sort || 0, now, now],
  );
  return res.json(ok({ id: info.insertId }));
});

router.put('/templates/:id', adminAuth, async (req, res) => {
  const { title, description, check_types, sort, status } = req.body || {};
  const now = Date.now();
  await db.exec(
    `UPDATE prep_templates SET title=COALESCE(?,title), description=COALESCE(?,description),
     check_types=COALESCE(?,check_types), sort=COALESCE(?,sort), status=COALESCE(?,status), updated_at=? WHERE id=?`,
    [title ?? null, description ?? null, check_types ? JSON.stringify(check_types) : null, sort ?? null, status ?? null, now, req.params.id],
  );
  return res.json(ok(null, '更新成功'));
});

router.delete('/templates/:id', adminAuth, async (req, res) => {
  await db.exec('DELETE FROM prep_templates WHERE id = ?', [req.params.id]);
  return res.json(ok(null, '删除成功'));
});

function parseJson<T>(v: any, fb: T): T {
  if (!v) return fb;
  if (typeof v === 'string') { try { return JSON.parse(v); } catch { return fb; } }
  return v;
}

export default router;
