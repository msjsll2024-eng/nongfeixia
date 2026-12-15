import { Router } from 'express';
import db from '@/db';
import { ok, fail } from '@/utils/response';
const router = Router();

// 单条查询失败时降级为空数组，避免首页整体空白
const safe = (p: Promise<any[]>) =>
  p.catch((err: any) => {
    console.error('[home/summary] query failed:', err?.message || err);
    return [] as any[];
  });

router.get('/summary', async (req, res) => {
  try {
    const data = await db.Cache.getOrSet(
      'cache:home:summary',
      async () => {
        const [banners, services, featured, crops, pilots] = await Promise.all([
          safe(db.query(
            'SELECT * FROM banners WHERE status = 1 ORDER BY sort DESC, id DESC LIMIT 10',
            [],
            'banners',
          )),
          safe(db.query(
            'SELECT * FROM service_categories WHERE status = 1 ORDER BY sort ASC, id ASC LIMIT 4',
            [],
            'service_categories',
          )),
          safe(db.query(
            "SELECT * FROM orders WHERE status NOT IN ('canceled','rejected') ORDER BY created_at DESC LIMIT 3",
            [],
            'orders',
          )),
          safe(db.query(
            'SELECT * FROM crop_categories WHERE status = 1 ORDER BY sort ASC, id ASC',
            [],
            'crop_categories',
          )),
          safe(db.query(
            // 仅返回已通过认证的飞手，未过审（仅切换身份）的飞手不展示在附近飞手
            "SELECT p.*, po.name AS pilot_organization_name FROM pilots p LEFT JOIN pilot_organizations po ON p.pilot_organization_id = po.id WHERE p.status = 1 AND (p.certified = 1 OR p.certification_status = 'approved') ORDER BY p.created_at DESC LIMIT 20",
            [],
            'pilots',
          )),
        ]);
        return {
          banners,
          services,
          featured,
          crops,
          pilots: pilots.map((p: any) => ({
            ...p,
            tags: Array.isArray(p?.tags) ? p.tags : (typeof p?.tags === 'string' ? JSON.parse(p.tags || '[]') : []),
            certificates: Array.isArray(p?.certificates) ? p.certificates : (typeof p?.certificates === 'string' ? JSON.parse(p.certificates || '[]') : []),
          })),
        };
      },
      20,
    );
    return res.json(ok(data));
  } catch (e: any) {
    console.error('[home/summary] failed:', e);
    return res.status(500).json(fail(500, e?.message || '获取首页数据失败'));
  }
});

export default router;
