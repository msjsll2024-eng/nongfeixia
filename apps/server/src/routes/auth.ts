import { Router } from 'express';
import bcrypt from 'bcryptjs';
import db from '@/db';
import { signAdmin } from '@/utils/jwt';
import { ok, fail, BAD_PARAM, UNAUTHORIZED } from '@/utils/response';
import { adminAuth, AdminAuthRequest } from '@/middleware/adminAuth';

const router = Router();

router.post('/login', async (req, res) => {
  const { username, password } = req.body || {};
  if (!username || !password) return res.status(400).json(BAD_PARAM('用户名或密码不可为空'));
  const row = await db.queryOne('SELECT * FROM admins WHERE username = ?', [username], 'admins');
  if (!row) return res.status(401).json(fail(40101, '用户名或密码错误'));
  const okPwd = bcrypt.compareSync(password, String(row.password_hash));
  if (!okPwd) return res.status(401).json(fail(40101, '用户名或密码错误'));
  const token = signAdmin({ type: 'admin', id: Number(row.id), username: row.username, role: row.role });
  await db.exec('UPDATE admins SET updated_at = ? WHERE id = ?', [Date.now(), row.id]);
  await db.Cache.delPattern('admin:session:*');
  return res.json(
    ok({
      token,
      adminInfo: {
        id: Number(row.id),
        username: row.username,
        nickname: row.nickname,
        avatar: row.avatar,
        role: row.role,
      },
    }),
  );
});

router.get('/me', adminAuth, async (req: AdminAuthRequest, res) => {
  const row = await db.queryOne('SELECT id, username, nickname, avatar, role, created_at FROM admins WHERE id = ?', [req.admin!.id], 'admins');
  if (!row) return res.status(401).json(UNAUTHORIZED());
  return res.json(ok({ ...row, id: Number(row.id) }));
});

router.post('/password', adminAuth, async (req: AdminAuthRequest, res) => {
  const { oldPassword, newPassword } = req.body || {};
  if (!oldPassword || !newPassword || newPassword.length < 6)
    return res.status(400).json(BAD_PARAM('新密码至少 6 位'));
  const row = await db.queryOne('SELECT * FROM admins WHERE id = ?', [req.admin!.id], 'admins');
  if (!row || !bcrypt.compareSync(oldPassword, String(row.password_hash)))
    return res.status(400).json(fail(40001, '原密码错误'));
  await db.exec('UPDATE admins SET password_hash = ?, updated_at = ? WHERE id = ?', [
    bcrypt.hashSync(newPassword, 10),
    Date.now(),
    req.admin!.id,
  ]);
  return res.json(ok(null, '密码修改成功'));
});

export default router;
