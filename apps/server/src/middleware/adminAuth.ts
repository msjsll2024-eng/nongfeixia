import { Request, Response, NextFunction } from 'express';
import { verifyAdmin } from '@/utils/jwt';
import { UNAUTHORIZED } from '@/utils/response';

export interface AdminAuthRequest extends Request {
  admin?: {
    id: number;
    username: string;
    role: string;
  };
}

export const adminAuth = (req: AdminAuthRequest, res: Response, next: NextFunction) => {
  const header = req.headers.authorization || '';
  const token = header.startsWith('Bearer ') ? header.slice(7) : '';
  if (!token) return res.status(401).json(UNAUTHORIZED());
  const payload = verifyAdmin(token);
  if (!payload) return res.status(401).json(UNAUTHORIZED());
  req.admin = { id: payload.id, username: payload.username, role: payload.role };
  next();
};
