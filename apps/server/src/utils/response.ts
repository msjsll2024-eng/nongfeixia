export const ok = <T = any>(data?: T, msg = 'ok') => ({ code: 0, msg, data: data ?? null });
export const fail = (code = 500, msg = 'server error', data: any = null) => ({ code, msg, data });
export const BAD_PARAM = (msg = '参数错误') => fail(40000, msg);
export const UNAUTHORIZED = (msg = '未登录或登录已过期') => fail(40100, msg);
export const MINI_UNAUTHORIZED = (msg = '请先微信登录') => fail(40101, msg);
export const FORBIDDEN = (msg = '无权限') => fail(40300, msg);
export const NOT_FOUND = (msg = '资源不存在') => fail(40400, msg);
