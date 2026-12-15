import axios from 'axios';
import config from '../config';
import db from '@/db';

/** 根据 appId 取对应的 AppSecret（不区分客户/飞手端，两者可共用同一小程序） */
export function appSecretFor(appId: string): string | undefined {
  const { customerAppId, customerAppSecret, pilotAppId, pilotAppSecret } = config.wechat;
  if (customerAppId && appId === customerAppId) return customerAppSecret;
  if (pilotAppId && appId === pilotAppId) return pilotAppSecret;
  return undefined;
}

/** 获取（并缓存）小程序 access_token */
export async function getAccessToken(appId: string): Promise<string> {
  const cacheKey = `nfx:wechat:access_token:${appId}`;
  const cached = await db.Cache.get(cacheKey);
  if (cached) return String(cached);
  const secret = appSecretFor(appId);
  if (!secret) throw new Error('未配置 AppSecret');
  const resp = await axios.get('https://api.weixin.qq.com/cgi-bin/token', {
    params: { grant_type: 'client_credential', appid: appId, secret },
    timeout: 5000,
  });
  const token = String((resp.data && resp.data.access_token) || '');
  if (!token) {
    const err = (resp.data && (resp.data.errmsg || resp.data.errcode)) || '获取 access_token 失败';
    throw new Error(String(err));
  }
  const expiresIn = Math.min(7150, Math.max(60, Number(resp.data && resp.data.expires_in) || 7200));
  await db.Cache.set(cacheKey, token, expiresIn);
  return token;
}

export interface SubscribeSendResult {
  ok: boolean;
  errcode: number;
  errmsg: string;
}

/**
 * 发送订阅消息。
 * errcode 43101 = 用户拒收/未授权，调用方应据此把该用户配额清零。
 */
export async function sendSubscribeMessage(opts: {
  appId: string;
  openid: string;
  templateId: string;
  data: Record<string, { value: string }>;
  page?: string;
}): Promise<SubscribeSendResult> {
  try {
    const token = await getAccessToken(opts.appId);
    const resp = await axios.post(
      `https://api.weixin.qq.com/cgi-bin/message/subscribe/send?access_token=${encodeURIComponent(token)}`,
      {
        touser: opts.openid,
        template_id: opts.templateId,
        page: opts.page || 'pages/pilot/hall/index',
        miniprogram_state: config.wechat.miniprogramState,
        lang: 'zh_CN',
        data: opts.data,
      },
      { timeout: 6000 },
    );
    const errcode = Number(resp.data?.errcode) || 0;
    const errmsg = String(resp.data?.errmsg || '');
    return { ok: errcode === 0, errcode, errmsg };
  } catch (e: any) {
    return { ok: false, errcode: -1, errmsg: e?.message || String(e) };
  }
}
