import { Request, Response, NextFunction } from 'express';
import { verifyMini, verifyAdmin } from '@/utils/jwt';
import { MINI_UNAUTHORIZED, UNAUTHORIZED } from '@/utils/response';

export interface MiniAuthRequest extends Request {
  miniUser?: {
    userType: 'customer' | 'pilot';
    userId: number;
    openid: string;
    appId: string;
    role: 'customer' | 'pilot';
  };
  admin?: { id: number; username: string; role: string };
}

export const miniAuth = (
  required: boolean,
): ((req: MiniAuthRequest, res: Response, next: NextFunction) => void) => {
  return (req, res, next) => {
    const header = req.headers.authorization || '';
    const token = header.startsWith('Bearer ') ? header.slice(7) : '';
    if (!token) {
      if (required) return res.status(401).json(MINI_UNAUTHORIZED());
      return next();
    }
    const adminPayload = verifyAdmin(token);
    if (adminPayload) {
      req.admin = { id: adminPayload.id, username: adminPayload.username, role: adminPayload.role };
      return next();
    }
    const payload = verifyMini(token);
    if (!payload) {
      if (required) return res.status(401).json(MINI_UNAUTHORIZED());
      return next();
    }
    req.miniUser = {
      userType: payload.userType,
      userId: payload.userId,
      openid: payload.openid,
      appId: payload.appId,
      role: payload.role,
    };
    next();
  };
};
