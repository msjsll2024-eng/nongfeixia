import config from '../config';
import jwt from 'jsonwebtoken';

const ADMIN_SECRET = config.jwt.adminSecret;
const MINI_SECRET = config.jwt.miniSecret;

export interface AdminJwtPayload {
  type: 'admin';
  id: number;
  username: string;
  role: string;
}

export interface MiniJwtPayload {
  type: 'mini';
  userType: 'customer' | 'pilot';
  userId: number;
  openid: string;
  appId: string;
  role: 'customer' | 'pilot';
}

export const signAdmin = (payload: AdminJwtPayload, expiresIn: string | number = '7d') =>
  jwt.sign(payload as object, ADMIN_SECRET as any, { expiresIn: expiresIn as any });

export const verifyAdmin = (token: string): AdminJwtPayload | null => {
  try {
    return jwt.verify(token, ADMIN_SECRET as any) as AdminJwtPayload;
  } catch {
    return null;
  }
};

export const signMini = (payload: MiniJwtPayload, expiresIn: string | number = '7d') =>
  jwt.sign(payload as object, MINI_SECRET as any, { expiresIn: expiresIn as any });

export const verifyMini = (token: string): MiniJwtPayload | null => {
  try {
    return jwt.verify(token, MINI_SECRET as any) as MiniJwtPayload;
  } catch {
    return null;
  }
};
