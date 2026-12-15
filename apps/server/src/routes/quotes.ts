import { Router } from 'express';
import db from '@/db';
import { ok, NOT_FOUND, BAD_PARAM } from '@/utils/response';
import { adminAuth } from '@/middleware/adminAuth';
import { miniAuth, MiniAuthRequest } from '@/middleware/miniAuth';
const router = Router();

const formatTags = (q: any) => ({
  ...q,
  tags: Array.isArray(q?.tags) ? q.tags : (typeof q?.tags === 'string' ? JSON.parse(q.tags || '[]') : []),
});

router.get('/orders/:orderId/quotes', async (req, res) => {
  const rows = await db.Cache.getOrSet(
    `cache:quotes:order:${req.params.orderId}`,
    () => db.query('SELECT * FROM quotes WHERE order_id = ? ORDER BY created_at ASC', [req.params.orderId], 'quotes'),
    30,
  );
  return res.json(ok(rows.map(formatTags)));
});

router.get('/orders/:orderId', async (req, res) => {
  const rows = await db.query('SELECT * FROM quotes WHERE order_id = ? ORDER BY created_at ASC', [req.params.orderId], 'quotes');
  return res.json(ok(rows.map(formatTags)));
});

router.get('/', adminAuth, async (req, res) => {
  const page = Math.max(1, Number(req.query.page || 1));
  const pageSize = Math.max(1, Math.min(200, Number(req.query.pageSize || 20)));
  const orderId = req.query.order_id as string;
  const kw = (req.query.keyword as string) || '';
  const isWon = req.query.is_won === '' || req.query.is_won === undefined ? undefined : Number(req.query.is_won);
  const where: string[] = [];
  const params: any[] = [];
  if (orderId) { where.push('order_id = ?'); params.push(orderId); }
  if (isWon !== undefined) { where.push('is_won = ?'); params.push(isWon); }
  if (kw) {
    where.push('(CONVERT(id USING utf8mb4) LIKE ? OR order_id LIKE ? OR pilot_name LIKE ? OR arrival_hint LIKE ?)');
    const like = `%${kw}%`;
    params.push(like, like, like, like);
  }
  const whereSql = where.length ? 'WHERE ' + where.join(' AND ') : '';
  const total = Number((await db.queryOne(`SELECT COUNT(1) as n FROM quotes ${whereSql}`, params))?.n || 0);
  const rows = await db.query(
    `SELECT * FROM quotes ${whereSql} ORDER BY created_at DESC LIMIT ? OFFSET ?`,
    [...params, pageSize, (page - 1) * pageSize],
    'quotes',
  );
  const enriched = await Promise.all(
    rows.map(async (r: any) => {
      const pilot = r.pilot_id ? await db.queryOne('SELECT type, certified, rating FROM pilots WHERE id = ?', [r.pilot_id], 'pilots') : null;
      const order = await db.queryOne('SELECT acreage FROM orders WHERE id = ?', [r.order_id], 'orders');
      const acreage = Number(order?.acreage || 0);
      const totalPrice = Number(r.price || 0);
      const unit = acreage > 0 ? Math.round((totalPrice / acreage) * 100) / 100 : null;
      return {
        ...formatTags(r),
        quote_no: `Q-${String(r.id).padStart(6, '0')}`,
        pilot_type: pilot?.type || (String(r.pilot_name || '').includes('平台') ? 'platformPilot' : 'socialPilot'),
        price_per_mu: unit,
        remark: r.arrival_hint || '',
      };
    }),
  );
  return res.json(ok({ list: enriched, total, page, pageSize }));
});

router.get('/:id', adminAuth, async (req, res) => {
  const row = await db.queryOne('SELECT * FROM quotes WHERE id = ?', [req.params.id], 'quotes');
  if (!row) return res.status(404).json(NOT_FOUND('报价不存在'));
  const pilot = row.pilot_id ? await db.queryOne('SELECT type, certified, rating FROM pilots WHERE id = ?', [row.pilot_id], 'pilots') : null;
  const order = await db.queryOne('SELECT acreage FROM orders WHERE id = ?', [row.order_id], 'orders');
  const acreage = Number(order?.acreage || 0);
  const totalPrice = Number(row.price || 0);
  const unit = acreage > 0 ? Math.round((totalPrice / acreage) * 100) / 100 : null;
  return res.json(ok({
    ...formatTags(row),
    quote_no: `Q-${String(row.id).padStart(6, '0')}`,
    pilot_type: pilot?.type || 'socialPilot',
    price_per_mu: unit,
    remark: row.arrival_hint || '',
  }));
});

router.post('/', miniAuth(false), async (req: MiniAuthRequest, res) => {
  const b = req.body || {};
  if (!b.order_id || !b.pilot_name || !b.price) return res.status(400).json(BAD_PARAM('order_id/pilot_name/price 必填'));
  const pilotId = b.pilot_id || null;
  const order = await db.queryOne('SELECT * FROM orders WHERE id = ?', [b.order_id], 'orders');
  if (!order) return res.status(404).json(NOT_FOUND('任务不存在'));
  const info = await db.exec(
    `INSERT INTO quotes (order_id, pilot_id, pilot_name, type_label, distance, score, price, arrival_hint, tags, is_won, created_at)
     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 0, ?)`,
    [
      b.order_id, pilotId, b.pilot_name, b.type_label || '报价', b.distance || '',
      b.score || '4.8', Number(b.price), b.arrival_hint || '', JSON.stringify(b.tags || []), Date.now(),
    ],
  );
  await db.exec(
    "UPDATE orders SET quotes_count = quotes_count + 1, updated_at = ?, status = CASE WHEN status = ? THEN ? ELSE status END WHERE id = ?",
    [Date.now(), 'pending_pickup', 'pending_quote', b.order_id],
  );
  await db.Cache.delPattern('cache:orders:*');
  await db.Cache.delPattern('cache:quotes:*');
  return res.json(ok({ id: info.insertId }));
});

router.put('/:id', adminAuth, async (req, res) => {
  const ex = await db.queryOne('SELECT * FROM quotes WHERE id = ?', [req.params.id], 'quotes');
  if (!ex) return res.status(404).json(NOT_FOUND('报价不存在'));
  const b = req.body || {};
  await db.exec(
    'UPDATE quotes SET order_id=?, pilot_id=?, pilot_name=?, type_label=?, distance=?, score=?, price=?, arrival_hint=?, tags=?, is_won=? WHERE id = ?',
    [
      b.order_id ?? ex.order_id, b.pilot_id ?? ex.pilot_id, b.pilot_name ?? ex.pilot_name,
      b.type_label ?? ex.type_label, b.distance ?? ex.distance, b.score ?? ex.score,
      b.price ?? ex.price, b.arrival_hint ?? ex.arrival_hint,
      JSON.stringify(b.tags ?? (Array.isArray(ex.tags) ? ex.tags : JSON.parse(ex.tags || '[]'))),
      b.is_won ? 1 : 0, req.params.id,
    ],
  );
  await db.Cache.delPattern('cache:quotes:*');
  return res.json(ok(null, '更新成功'));
});

router.post('/:id/win', miniAuth(false), async (req: MiniAuthRequest, res) => {
  const ex = await db.queryOne('SELECT * FROM quotes WHERE id = ?', [req.params.id], 'quotes');
  if (!ex) return res.status(404).json(NOT_FOUND('报价不存在'));
  const order = await db.queryOne('SELECT * FROM orders WHERE id = ?', [ex.order_id], 'orders');
  if (!order) return res.status(404).json(NOT_FOUND('任务不存在'));
  const u = req.miniUser;
  const isAdmin = (req as any).admin;
  if (!isAdmin && (!u || u.userType !== 'customer' || Number(order.customer_id) !== u.userId))
    return res.status(403).json(BAD_PARAM('只有客户本人可确认中标'));
  const error = await db.tx(async (conn) => {
    const c = db.connWrap(conn);
    const locked = await c.queryOne('SELECT status FROM orders WHERE id = ? FOR UPDATE', [order.id]);
    if (!locked || !['pending_quote', 'pending_pickup'].includes(locked.status)) return '订单已确认承接，不能重复确认报价';
    await c.exec('UPDATE quotes SET is_won = 0 WHERE order_id = ?', [order.id]);
    await c.exec('UPDATE quotes SET is_won = 1 WHERE id = ?', [req.params.id]);
    await c.exec(
      `UPDATE orders SET pilot_name = ?, pilot_id = ?, selected_quote_price = ?, can_edit = 0,
        contracting_pilot_id = ?, service_organization_id = (SELECT NULLIF(pilot_organization_id, 0) FROM pilots WHERE id = ?),
        status = 'pending_supplement', updated_at = ? WHERE id = ?`,
      [ex.pilot_name, ex.pilot_id || null, Number(ex.price), ex.pilot_id || null, ex.pilot_id || null, Date.now(), order.id],
    );
    return '';
  });
  if (error) return res.status(409).json(BAD_PARAM(error));
  await db.Cache.delPattern('cache:orders:*');
  await db.Cache.delPattern('cache:quotes:*');
  return res.json(ok(null, '已确认中标，任务推进至待确认'));
});

router.delete('/:id', adminAuth, async (req, res) => {
  const ex = await db.queryOne('SELECT * FROM quotes WHERE id = ?', [req.params.id], 'quotes');
  if (!ex) return res.status(404).json(NOT_FOUND('报价不存在'));
  await db.exec('DELETE FROM quotes WHERE id = ?', [req.params.id]);
  await db.exec("UPDATE orders SET quotes_count = GREATEST(0, quotes_count - 1), updated_at = ? WHERE id = ?", [Date.now(), ex.order_id]);
  await db.Cache.delPattern('cache:orders:*');
  await db.Cache.delPattern('cache:quotes:*');
  return res.json(ok(null, '删除成功'));
});

export default router;
