import { Router, Response, NextFunction } from 'express';
import db from '@/db';
import { miniAuth, MiniAuthRequest } from '@/middleware/miniAuth';
import { ok, BAD_PARAM, FORBIDDEN, NOT_FOUND } from '@/utils/response';
import { dispatchError, organizationOrderScope, photoUrls } from '@/utils/serviceOrganization';

const router = Router();
type Conn = ReturnType<typeof db.connWrap>;
interface Captain {
  id: number; pilot_id: number; pilot_name: string; can_manage_members: number; can_dispatch: number;
}
interface OrgRequest extends MiniAuthRequest { captain?: Captain }
const handle = (fn: (req: OrgRequest, res: Response) => Promise<unknown>) =>
  (req: OrgRequest, res: Response, next: NextFunction) => { fn(req, res).catch(next); };

async function captainFor(req: MiniAuthRequest, c: Pick<Conn, 'queryOne'> = db, lock = false) {
  if (!req.miniUser) return null;
  return c.queryOne(
    `SELECT po.*, p.id AS pilot_id, p.name AS pilot_name, oc.can_manage_members, oc.can_dispatch
     FROM organization_captains oc JOIN pilots p ON p.id = oc.pilot_id
     JOIN pilot_organizations po ON po.id = oc.organization_id
     WHERE p.wechat_openid = ? AND p.pilot_organization_id = po.id AND p.status = 1 AND po.status = 1
     ${lock ? 'FOR UPDATE' : ''}`, [req.miniUser.openid],
  );
}

router.use(miniAuth(true));
router.get('/check', handle(async (req, res) => {
  const captain = await captainFor(req);
  return res.json(ok({ is_captain: !!captain, organization: captain ? { id: Number(captain.id), name: captain.name } : null }));
}));
router.use((req: OrgRequest, res, next) => {
  captainFor(req).then(captain => {
    if (!captain || req.miniUser?.userType !== 'pilot' || Number(captain.pilot_id) !== req.miniUser.userId) {
      return res.status(403).json(FORBIDDEN('服务组织权限已失效，请切换身份'));
    }
    req.captain = captain;
    next();
  }).catch(next);
});

router.get('/mine', handle(async (req, res) => {
  const captain = req.captain!;
  const organization = await db.queryOne(
    'SELECT id, org_code, name, intro, avatar, address, contact_name, contact_phone FROM pilot_organizations WHERE id = ?', [captain.id],
  );
  return res.json(ok({ organization, captain: { id: Number(captain.pilot_id), name: captain.pilot_name },
    permissions: { manage_members: !!captain.can_manage_members, dispatch: !!captain.can_dispatch, configure_permissions: false } }));
}));

router.get('/dashboard', handle(async (req, res) => {
  const id = req.captain!.id;
  const members = await db.queryOne(
    `SELECT COUNT(*) AS total, COALESCE(SUM(certified = 1 OR certification_status = 'approved'), 0) AS certified,
      COALESCE(SUM(status = 1), 0) AS enabled FROM pilots WHERE pilot_organization_id = ?`, [id],
  );
  const states = await db.query(
    `SELECT o.status, COUNT(*) AS count, COALESCE(SUM(o.acreage), 0) AS acreage
     FROM orders o WHERE ${organizationOrderScope} GROUP BY o.status`, [id, id],
  );
  const amounts = await db.queryOne(
    `SELECT COALESCE(SUM(CASE WHEN o.status <> 'canceled' THEN COALESCE(o.selected_quote_price, o.price, 0) ELSE 0 END), 0) AS order_amount,
      COALESCE(SUM(CASE WHEN o.status = 'completed' THEN COALESCE(o.selected_quote_price, o.price, 0) ELSE 0 END), 0) AS accepted_amount
     FROM orders o WHERE ${organizationOrderScope}`, [id, id],
  );
  const services = await db.query(
    `SELECT o.service_type, COUNT(*) AS count, SUM(o.acreage) AS acreage FROM orders o
     WHERE ${organizationOrderScope} AND o.status <> 'canceled' GROUP BY o.service_type ORDER BY acreage DESC`, [id, id],
  );
  const locations = await db.query(
    `SELECT id, name, latitude, longitude FROM pilots WHERE pilot_organization_id = ?
      AND status = 1 AND latitude BETWEEN -90 AND 90 AND longitude BETWEEN -180 AND 180
      AND NOT (latitude = 0 AND longitude = 0)`, [id],
  );
  return res.json(ok({ members, states, amounts, services, locations,
    amount_note: '按订单已记录金额汇总，非实际到账或分账金额',
    location_note: '成员最近保存的位置，非实时定位', updated_at: Date.now() }));
}));

router.get('/members', handle(async (req, res) => {
  const id = req.captain!.id;
  const keyword = String(req.query.keyword || '').trim().slice(0, 64);
  const page = Math.max(1, Math.floor(Number(req.query.page) || 1));
  const pageSize = Math.min(100, Math.max(1, Math.floor(Number(req.query.pageSize) || 20)));
  const params = [id, `%${keyword}%`, `%${keyword}%`];
  const where = 'p.pilot_organization_id = ? AND (p.name LIKE ? OR p.phone LIKE ?)';
  const total = await db.queryOne(`SELECT COUNT(*) AS total FROM pilots p WHERE ${where}`, params);
  const list = await db.query(
    `SELECT p.id, p.name, p.phone, p.avatar, p.certified, p.certification_status, p.status,
      p.experience_years, EXISTS(SELECT 1 FROM organization_captains oc WHERE oc.pilot_id = p.id AND oc.organization_id = p.pilot_organization_id) AS is_captain,
      (SELECT COUNT(*) FROM orders o WHERE o.pilot_id = p.id AND ${organizationOrderScope}) AS order_count,
      (SELECT COALESCE(SUM(o.acreage), 0) FROM orders o WHERE o.pilot_id = p.id AND o.status = 'completed' AND ${organizationOrderScope}) AS completed_acreage
     FROM pilots p WHERE ${where} ORDER BY p.id DESC LIMIT ? OFFSET ?`,
    [id, id, id, id, ...params, pageSize, (page - 1) * pageSize],
  );
  return res.json(ok({ list, total: Number(total.total), page, pageSize }));
}));

router.get('/member-search', handle(async (req, res) => {
  if (!req.captain!.can_manage_members) return res.status(403).json(FORBIDDEN());
  const phone = String(req.query.phone || '').trim();
  if (!/^1\d{10}$/.test(phone)) return res.status(400).json(BAD_PARAM('请输入完整手机号'));
  const list = await db.query(
    `SELECT id, name, avatar, certified, certification_status FROM pilots
     WHERE phone = ? AND status = 1 AND (pilot_organization_id IS NULL OR pilot_organization_id = 0)
     AND wechat_openid IS NOT NULL AND wechat_openid <> '' LIMIT 10`, [phone],
  );
  return res.json(ok(list));
}));

router.post('/members', handle(async (req, res) => {
  const pilotId = Number(req.body?.pilot_id);
  if (!Number.isSafeInteger(pilotId) || pilotId < 1) return res.status(400).json(BAD_PARAM('请选择飞手'));
  const error = await db.tx(async conn => {
    const c = db.connWrap(conn);
    const captain = await captainFor(req, c, true);
    if (!captain?.can_manage_members) return '无成员管理权限';
    const pilot = await c.queryOne('SELECT * FROM pilots WHERE id = ? FOR UPDATE', [pilotId]);
    if (!pilot || Number(pilot.status) !== 1 || !pilot.wechat_openid) return '飞手账号不存在或不可用';
    if (pilot.pilot_organization_id) return '该飞手已有所属组织，请刷新后重试';
    await c.exec('UPDATE pilots SET pilot_organization_id = ?, organization = ?, updated_at = ? WHERE id = ?',
      [captain.id, captain.name, Date.now(), pilotId]);
    return '';
  });
  if (error) return res.status(400).json(BAD_PARAM(error));
  await db.Cache.delPattern('cache:pilot_orgs:*');
  await db.Cache.delPattern('cache:pilots:*');
  return res.json(ok(null, '已加入组织'));
}));

router.get('/members/:id', handle(async (req, res) => {
  const id = req.captain!.id;
  const pilot = await db.queryOne(
    `SELECT id, name, phone, avatar, age, gender, experience_years, certified, certification_status,
      certification_region, certification_intro, id_card_front, id_card_back, certificates, status
     FROM pilots WHERE id = ? AND pilot_organization_id = ?`, [req.params.id, id],
  );
  if (!pilot) return res.status(404).json(NOT_FOUND('本组织中没有该飞手'));
  const stats = await db.queryOne(
    `SELECT COUNT(*) AS order_count, COALESCE(SUM(o.status = 'completed'), 0) AS completed_count,
      COALESCE(SUM(CASE WHEN o.status = 'completed' THEN o.acreage ELSE 0 END), 0) AS completed_acreage
     FROM orders o WHERE o.pilot_id = ? AND ${organizationOrderScope}`, [pilot.id, id, id],
  );
  return res.json(ok({ ...pilot, certificates: photoUrls(pilot.certificates), ...stats }));
}));

router.get('/orders', handle(async (req, res) => {
  const captain = req.captain!;
  const page = Math.max(1, Math.floor(Number(req.query.page) || 1));
  const pageSize = Math.min(100, Math.max(1, Math.floor(Number(req.query.pageSize) || 20)));
  const states: Record<string, string[]> = {
    pending: ['pending_supplement', 'pending_confirm', 'pending_start', 'platform_guarantee'],
    working: ['working', 'acceptance_failed'], worked: ['pending_acceptance'], accepted: ['completed'],
  };
  const status = String(req.query.status || '');
  if (status && !states[status]) return res.status(400).json(BAD_PARAM('订单状态无效'));
  const params: (string | number)[] = [captain.id, captain.id];
  let where = organizationOrderScope;
  if (status) { where += ` AND o.status IN (${states[status].map(() => '?').join(',')})`; params.push(...states[status]); }
  const keyword = String(req.query.keyword || '').trim().slice(0, 64);
  if (keyword) { where += ' AND (o.id LIKE ? OR o.location_name LIKE ? OR o.pilot_name LIKE ?)'; params.push(...Array(3).fill(`%${keyword}%`)); }
  const total = await db.queryOne(`SELECT COUNT(*) AS total FROM orders o WHERE ${where}`, params);
  const list = await db.query(
    `SELECT o.*, d.pilot_name AS dispatched_to, d.captain_name AS dispatched_by,
      (SELECT COUNT(*) FROM prep_check_records pc WHERE pc.order_id = o.id) AS preparation_count
     FROM orders o LEFT JOIN organization_dispatches d ON d.order_id = o.id
     WHERE ${where} ORDER BY o.updated_at DESC LIMIT ? OFFSET ?`, [...params, pageSize, (page - 1) * pageSize],
  );
  return res.json(ok({ list: list.map(order => ({ ...order, can_dispatch: !!captain.can_dispatch &&
    !order.dispatched_to && !Number(order.preparation_count) && Number(order.pilot_id) === Number(captain.pilot_id) &&
    Number(order.contracting_pilot_id || order.pilot_id) === Number(captain.pilot_id) &&
    ['pending_supplement', 'pending_confirm', 'pending_start'].includes(order.status) })),
    total: Number(total.total), page, pageSize }));
}));

router.get('/orders/:id', handle(async (req, res) => {
  const id = req.captain!.id;
  const order = await db.queryOne(`SELECT o.* FROM orders o WHERE o.id = ? AND ${organizationOrderScope}`, [req.params.id, id, id]);
  if (!order) return res.status(404).json(NOT_FOUND('本组织中没有该订单'));
  const acceptance = await db.query('SELECT result, comment, images, created_at FROM acceptance_records WHERE order_id = ? ORDER BY created_at DESC', [order.id], 'acceptance_records');
  const dispatches = await db.query('SELECT captain_name, pilot_name, created_at FROM organization_dispatches WHERE order_id = ? AND organization_id = ?', [order.id, id]);
  return res.json(ok({ ...order, acceptance, dispatches }));
}));

router.post('/orders/:id/dispatch', handle(async (req, res) => {
  const pilotId = Number(req.body?.pilot_id);
  if (!Number.isSafeInteger(pilotId) || pilotId < 1) return res.status(400).json(BAD_PARAM('请选择飞手'));
  const error = await db.tx(async conn => {
    const c = db.connWrap(conn);
    const captain = await captainFor(req, c, true);
    if (!captain?.can_dispatch) return '无订单分派权限';
    const target = await c.queryOne('SELECT * FROM pilots WHERE id = ? FOR UPDATE', [pilotId]);
    const order = await c.queryOne('SELECT * FROM orders WHERE id = ? FOR UPDATE', [req.params.id]);
    if (!target || !order) return '订单或飞手不存在';
    const reason = dispatchError(order, target, Number(captain.pilot_id), Number(captain.id));
    if (reason) return reason;
    const existing = await c.queryOne('SELECT id FROM organization_dispatches WHERE order_id = ?', [order.id]);
    if (existing) return '该订单已分派，请刷新';
    const preparation = await c.queryOne('SELECT id FROM prep_check_records WHERE order_id = ? LIMIT 1', [order.id]);
    if (preparation) return '订单已有作业准备记录，不允许分派';
    const now = Date.now();
    await c.exec(`UPDATE orders SET pilot_id = ?, pilot_name = ?, contracting_pilot_id = ?,
      service_organization_id = ?, updated_at = ? WHERE id = ?`,
    [target.id, target.name, captain.pilot_id, captain.id, now, order.id]);
    await c.exec(`INSERT INTO organization_dispatches
      (order_id, organization_id, captain_id, pilot_id, captain_name, pilot_name, created_at) VALUES (?, ?, ?, ?, ?, ?, ?)`,
    [order.id, captain.id, captain.pilot_id, target.id, captain.pilot_name, target.name, now]);
    return '';
  });
  if (error) return res.status(400).json(BAD_PARAM(error));
  await db.Cache.delPattern('cache:orders:*');
  return res.json(ok(null, '分派成功，订单已进入该飞手的任务列表'));
}));

export default router;
