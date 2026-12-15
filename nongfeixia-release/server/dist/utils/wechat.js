"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
exports.appSecretFor = appSecretFor;
exports.getAccessToken = getAccessToken;
exports.sendSubscribeMessage = sendSubscribeMessage;
const axios_1 = __importDefault(require("axios"));
const config_1 = __importDefault(require("../config.js"));
const db_1 = __importDefault(require("../db.js"));
/** 根据 appId 取对应的 AppSecret（不区分客户/飞手端，两者可共用同一小程序） */
function appSecretFor(appId) {
    const { customerAppId, customerAppSecret, pilotAppId, pilotAppSecret } = config_1.default.wechat;
    if (customerAppId && appId === customerAppId)
        return customerAppSecret;
    if (pilotAppId && appId === pilotAppId)
        return pilotAppSecret;
    return undefined;
}
/** 获取（并缓存）小程序 access_token */
async function getAccessToken(appId) {
    const cacheKey = `nfx:wechat:access_token:${appId}`;
    const cached = await db_1.default.Cache.get(cacheKey);
    if (cached)
        return String(cached);
    const secret = appSecretFor(appId);
    if (!secret)
        throw new Error('未配置 AppSecret');
    const resp = await axios_1.default.get('https://api.weixin.qq.com/cgi-bin/token', {
        params: { grant_type: 'client_credential', appid: appId, secret },
        timeout: 5000,
    });
    const token = String((resp.data && resp.data.access_token) || '');
    if (!token) {
        const err = (resp.data && (resp.data.errmsg || resp.data.errcode)) || '获取 access_token 失败';
        throw new Error(String(err));
    }
    const expiresIn = Math.min(7150, Math.max(60, Number(resp.data && resp.data.expires_in) || 7200));
    await db_1.default.Cache.set(cacheKey, token, expiresIn);
    return token;
}
/**
 * 发送订阅消息。
 * errcode 43101 = 用户拒收/未授权，调用方应据此把该用户配额清零。
 */
async function sendSubscribeMessage(opts) {
    try {
        const token = await getAccessToken(opts.appId);
        const resp = await axios_1.default.post(`https://api.weixin.qq.com/cgi-bin/message/subscribe/send?access_token=${encodeURIComponent(token)}`, {
            touser: opts.openid,
            template_id: opts.templateId,
            page: opts.page || 'pages/pilot/hall/index',
            miniprogram_state: config_1.default.wechat.miniprogramState,
            lang: 'zh_CN',
            data: opts.data,
        }, { timeout: 6000 });
        const errcode = Number(resp.data?.errcode) || 0;
        const errmsg = String(resp.data?.errmsg || '');
        return { ok: errcode === 0, errcode, errmsg };
    }
    catch (e) {
        return { ok: false, errcode: -1, errmsg: e?.message || String(e) };
    }
}
