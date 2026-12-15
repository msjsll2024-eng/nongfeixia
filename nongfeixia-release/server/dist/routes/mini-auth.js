"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const config_1 = __importDefault(require("../config.js"));
const axios_1 = __importDefault(require("axios"));
const path_1 = __importDefault(require("path"));
const fs_1 = __importDefault(require("fs"));
const crypto_1 = __importDefault(require("crypto"));
const express_1 = require("express");
const multer_1 = __importDefault(require("multer"));
const db_1 = __importDefault(require("../db.js"));
const jwt_1 = require("../utils/jwt.js");
const response_1 = require("../utils/response.js");
const miniAuth_1 = require("../middleware/miniAuth.js");
const wechat_1 = require("../utils/wechat.js");
const router = (0, express_1.Router)();
// 头像上传配置
const AVATAR_DIR = path_1.default.resolve(__dirname, '..', '..', 'uploads', 'avatars');
const avatarStorage = multer_1.default.diskStorage({
    destination: (_req, _file, cb) => {
        fs_1.default.mkdirSync(AVATAR_DIR, { recursive: true });
        cb(null, AVATAR_DIR);
    },
    filename: (_req, file, cb) => {
        const ext = (path_1.default.extname(file.originalname) || '').toLowerCase();
        const safeExt = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'].includes(ext) ? ext : '.jpg';
        cb(null, `${Date.now()}-${crypto_1.default.randomBytes(8).toString('hex')}${safeExt}`);
    },
});
const avatarUpload = (0, multer_1.default)({
    storage: avatarStorage,
    limits: { fileSize: 10 * 1024 * 1024 },
    fileFilter: (_req, file, cb) => {
        if (file.mimetype.startsWith('image/'))
            cb(null, true);
        else
            cb(new Error('仅支持上传图片'));
    },
});
async function saveSessionKey(appId, openid, role, sessionKey) {
    try {
        await db_1.default.Cache.set(`nfx:wechat:session_key:${role}:${appId}:${openid}`, sessionKey, 7 * 86400);
    }
    catch { }
}
router.post('/wechat', async (req, res) => {
    const body = req.body || {};
    const code = body.code ?? body.Code;
    const app_id = body.app_id ?? body.appId ?? body.APPID ?? config_1.default.wechat.customerAppId;
    const rawRole = body.role ?? 'customer';
    const role = rawRole === 'pilot' ? 'pilot' : 'customer';
    const bind_user_id = Number(body.bind_user_id ?? body.bindUserId ?? 0) || 0;
    // 微信授权的用户资料（由前端 getUserProfile 传入）
    const inNickname = String(body.nickname ?? body.nick_name ?? '').slice(0, 64);
    const inAvatar = String(body.avatar_url ?? body.avatarUrl ?? '').slice(0, 512);
    const inGender = (body.gender === 1 || body.gender === 2) ? Number(body.gender) : 0;
    const inCountry = String(body.country || '').slice(0, 64);
    const inProvince = String(body.province || '').slice(0, 64);
    const inCity = String(body.city || '').slice(0, 64);
    const mask = (s) => (!s || typeof s !== 'string' || s.length < 10) ? String(s || '') : s.slice(0, 6) + '***' + s.slice(-6);
    const tag = `[WX_LOGIN ${new Date().toISOString().slice(11, 23)}]`;
    console.info(`${tag} in: appid=${app_id} role=${role} bind=${bind_user_id || '-'} code=${mask(code)}`);
    if (!code) {
        console.info(`${tag} out 400: missing code`);
        return res.status(400).json((0, response_1.BAD_PARAM)('参数缺失：code'));
    }
    const appSecret = (0, wechat_1.appSecretFor)(app_id);
    let openid = '';
    let unionid = null;
    let sessionKey = '';
    let loginResult = 'success';
    let failReason = '';
    const ip = req.headers['x-forwarded-for']?.split(',')[0]?.trim() || (req.socket?.remoteAddress) || '127.0.0.1';
    const ua = req.headers['user-agent'] || '';
    if (!appSecret) {
        loginResult = 'fail_wechat_api';
        failReason = '服务端未配置 AppSecret，无法完成微信登录';
    }
    else {
        let httpStatus = 0;
        let respBody = null;
        let netErr = null;
        try {
            const resp = await axios_1.default.get('https://api.weixin.qq.com/sns/jscode2session', {
                params: { appid: app_id, secret: appSecret, js_code: code, grant_type: 'authorization_code' },
                timeout: 7000,
            });
            httpStatus = resp.status;
            respBody = resp.data || {};
        }
        catch (wxErr) {
            netErr = (wxErr?.message || String(wxErr)).slice(0, 200);
        }
        const { openid: wxOpenid, unionid: wxUnion, session_key: sk, errcode, errmsg } = (respBody || {});
        console.info(`${tag} wechat_http=${httpStatus || 'NET_ERR'} netErr=${netErr || '-'} errcode=${errcode ?? '-'} errmsg=${(errmsg || '').toString().slice(0, 80) || '-'} openid=${wxOpenid ? mask(wxOpenid) : '-'}`);
        if (netErr) {
            loginResult = 'fail_wechat_api';
            failReason = '请求微信服务器失败：' + netErr;
        }
        else if (errcode || !wxOpenid) {
            loginResult = 'fail_code_invalid';
            failReason = `微信登录失败：${errcode || 'empty openid'} ${errmsg || ''}`;
        }
        else {
            openid = wxOpenid;
            unionid = wxUnion || null;
            sessionKey = sk || '';
            loginResult = 'success';
            await saveSessionKey(app_id, openid, role, sessionKey);
        }
    }
    if (loginResult !== 'success') {
        try {
            await db_1.default.exec('INSERT INTO wx_login_logs (wx_account_id, app_id, openid, role, login_ip, login_ua, login_result, fail_reason, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', [null, app_id, '', role, ip, ua, loginResult, failReason || null, Date.now()]);
        }
        catch { }
        return res.status(401).json((0, response_1.fail)(40101, failReason || '微信登录失败，请重试'));
    }
    const userType = role;
    let userId = 0;
    let nickname = '';
    let avatar = '';
    const now = Date.now();
    let wxAccountId = null;
    const existAccount = await db_1.default.queryOne('SELECT * FROM wx_accounts WHERE app_id = ? AND openid = ?', [app_id, openid], 'wx_accounts');
    // 第一步：确保 customers/pilots 表中有对应该 openid 的用户记录
    const table = userType === 'customer' ? 'customers' : 'pilots';
    const openidField = 'wechat_openid';
    let userRow = await db_1.default.queryOne(`SELECT * FROM ${table} WHERE ${openidField} = ?`, [openid], table);
    if (userRow) {
        // 用户已存在 → 更新登录信息和资料
        userId = userRow.id;
        const nameField = userType === 'customer' ? 'nickname' : 'name';
        const existingName = userRow[nameField] || '';
        const existingAvatar = userRow.avatar || '';
        nickname = inNickname || existingName || (userType === 'customer' ? `微信用户${openid.slice(-4)}` : `飞手${openid.slice(-4)}`);
        avatar = inAvatar || existingAvatar;
        await db_1.default.exec(`UPDATE ${table} SET wechat_unionid = COALESCE(?, wechat_unionid), last_login_at = ?, login_count = login_count + 1,
       first_login_at = COALESCE(first_login_at, ?),
       ${nameField} = COALESCE(NULLIF(?, ''), ${nameField}),
       avatar = COALESCE(NULLIF(?, ''), avatar),
       gender = COALESCE(NULLIF(?, 0), gender),
       updated_at = ? WHERE id = ?`, [unionid, now, now, inNickname || null, inAvatar || null, inGender || null, now, userId]);
    }
    else {
        // 用户不存在 → 创建新用户记录
        const finalNick = inNickname || (userType === 'customer' ? `微信用户${openid.slice(-4)}` : `飞手${openid.slice(-4)}`);
        const finalAvatar = inAvatar || '';
        if (userType === 'customer') {
            const info = await db_1.default.exec('INSERT INTO customers (external_id, nickname, phone, avatar, location, gender, certified, status, wechat_openid, wechat_unionid, first_login_at, last_login_at, login_count, created_at) VALUES (?, ?, ?, ?, ?, ?, 0, 1, ?, ?, ?, ?, 1, ?)', [`c-${now}-${Math.random().toString(36).slice(2, 6)}`, finalNick, '', finalAvatar, inCountry ? `${inCountry} ${inProvince} ${inCity}`.trim() : '', inGender || 0, openid, unionid, now, now, now]);
            userId = Number(info.insertId);
        }
        else {
            const info = await db_1.default.exec(`INSERT INTO pilots (external_id, type, name, organization, certified, age, experience_years, rating, status, is_vip, wechat_openid, wechat_unionid, first_login_at, last_login_at, login_count, created_at, subtitle, tags, avatar, gender, location)
         VALUES (?, 'socialPilot', ?, '', 0, null, 0, '4.8', 1, 0, ?, ?, ?, ?, 1, ?, '', '[]', ?, ?, ?)`, [`p-${now}-${Math.random().toString(36).slice(2, 6)}`, finalNick, openid, unionid, now, now, now, finalAvatar, inGender || 0, inCountry ? `${inCountry} ${inProvince} ${inCity}`.trim() : '']);
            userId = Number(info.insertId);
        }
        nickname = finalNick;
        avatar = finalAvatar;
    }
    // 第二步：upsert wx_accounts（已存在则更新 role/user_id 等，不存在则插入）
    if (existAccount) {
        wxAccountId = existAccount.id;
        await db_1.default.exec(`UPDATE wx_accounts SET role = ?, user_type = ?, user_id = ?, session_key = ?,
       login_count = login_count + 1, last_login_at = ?, last_login_ip = ?,
       unionid = COALESCE(?, unionid),
       nick_name = COALESCE(NULLIF(?, ''), nick_name),
       avatar_url = COALESCE(NULLIF(?, ''), avatar_url)
       WHERE id = ?`, [role, userType, userId, sessionKey, now, ip, unionid, inNickname || null, inAvatar || null, existAccount.id]);
        if (!nickname)
            nickname = inNickname || existAccount.nick_name || '';
        if (!avatar)
            avatar = inAvatar || existAccount.avatar_url || '';
    }
    else {
        const acc = await db_1.default.exec(`INSERT INTO wx_accounts (app_id, openid, unionid, session_key, role, user_type, user_id, nick_name, avatar_url, login_count, first_login_at, last_login_at, last_login_ip, created_at)
       VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, 1, ?, ?, ?, ?)`, [app_id, openid, unionid, sessionKey, role, userType, userId, nickname, avatar, now, now, ip, now]);
        wxAccountId = acc.insertId;
    }
    try {
        await db_1.default.exec('INSERT INTO wx_login_logs (wx_account_id, app_id, openid, role, login_ip, login_ua, login_result, fail_reason, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)', [wxAccountId || null, app_id, openid, role, ip, ua, loginResult, failReason || null, now]);
    }
    catch { }
    const token = (0, jwt_1.signMini)({ type: 'mini', userType, userId, openid, appId: app_id, role });
    const expiresIn = 7 * 24 * 3600;
    const loginUserRow = await db_1.default.queryOne(`SELECT * FROM ${table} WHERE id = ?`, [userId], table);
    const wxAccount = await db_1.default.queryOne('SELECT login_count FROM wx_accounts WHERE id = ?', [wxAccountId], 'wx_accounts');
    const loginOutInfo = {
        token, expires_in: expiresIn,
        user: {
            id: userId, userType, role, openid, appId: app_id, nickname, avatar,
            phone: loginUserRow?.phone || '',
            region: userType === 'customer' ? (loginUserRow?.location || '') : '',
            gender: Number(loginUserRow?.gender || 0),
            certified: Number(loginUserRow?.certified || 0),
            hasSeenGuide: Number(loginUserRow?.has_seen_guide || 0),
            loginCount: Number(wxAccount?.login_count || 1),
        },
    };
    console.info(`${tag} out 200: loginResult=success openid=${mask(openid)} userType=${userType} userId=${userId} phone=${(loginUserRow?.phone || '').replace(/\d(?=\d{4})/g, '*') || '-'}`);
    return res.json((0, response_1.ok)(loginOutInfo));
});
router.get('/me', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    const table = u.userType === 'customer' ? 'customers' : 'pilots';
    const row = await db_1.default.queryOne(`SELECT * FROM ${table} WHERE id = ?`, [u.userId], table);
    if (!row)
        return res.status(404).json((0, response_1.fail)(40401, '用户不存在'));
    return res.json((0, response_1.ok)({
        id: row.id, userType: u.userType, role: u.role, openid: u.openid, appId: u.appId,
        nickname: row.nickname || row.name || '', avatar: row.avatar || '',
        phone: row.phone || '', region: row.location || '',
        gender: typeof row.gender === 'number' ? row.gender : 0,
        certified: Number(row.certified || 0),
        hasSeenGuide: Number(row.has_seen_guide || 0),
        loginCount: row.login_count, firstLoginAt: row.first_login_at, lastLoginAt: row.last_login_at,
    }));
});
// 标记用户已看完引导页
router.post('/guide/seen', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    const table = u.userType === 'customer' ? 'customers' : 'pilots';
    await db_1.default.exec(`UPDATE ${table} SET has_seen_guide = 1, updated_at = ? WHERE id = ?`, [Date.now(), u.userId]);
    return res.json((0, response_1.ok)({ hasSeenGuide: 1 }, '已记录'));
});
router.put('/profile', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    const table = u.userType === 'customer' ? 'customers' : 'pilots';
    const b = req.body || {};
    const nickname = String(b.nickname ?? b.nick_name ?? '').slice(0, 64);
    const avatar_url = String(b.avatar_url ?? b.avatar ?? '').slice(0, 512);
    const phone = String(b.phone ?? '').slice(0, 32);
    const region = String(b.region ?? b.location ?? '').slice(0, 128);
    const gender = (b.gender === 1 || b.gender === 2) ? Number(b.gender) : 0;
    const current = await db_1.default.queryOne(`SELECT * FROM ${table} WHERE id = ?`, [u.userId], table);
    if (!current)
        return res.status(404).json((0, response_1.fail)(40401, '用户不存在'));
    if (u.userType === 'customer') {
        await db_1.default.exec(`UPDATE customers SET
       nickname = CASE WHEN LENGTH(COALESCE(?, '')) = 0 THEN nickname ELSE ? END,
       avatar = CASE WHEN LENGTH(COALESCE(?, '')) = 0 THEN avatar ELSE ? END,
       phone = CASE WHEN LENGTH(COALESCE(?, '')) = 0 THEN phone ELSE ? END,
       location = CASE WHEN LENGTH(COALESCE(?, '')) = 0 THEN location ELSE ? END,
       gender = ?, updated_at = ? WHERE id = ?`, [nickname || null, nickname, avatar_url || null, avatar_url, phone || null, phone, region || null, region, gender, Date.now(), u.userId]);
    }
    else {
        await db_1.default.exec(`UPDATE pilots SET
       name = CASE WHEN LENGTH(COALESCE(?, '')) = 0 THEN name ELSE ? END,
       avatar = CASE WHEN LENGTH(COALESCE(?, '')) = 0 THEN avatar ELSE ? END,
       phone = CASE WHEN LENGTH(COALESCE(?, '')) = 0 THEN phone ELSE ? END,
       location = CASE WHEN LENGTH(COALESCE(?, '')) = 0 THEN location ELSE ? END,
       gender = ?, updated_at = ? WHERE id = ?`, [nickname || null, nickname, avatar_url || null, avatar_url, phone || null, phone, region || null, region, gender, Date.now(), u.userId]);
    }
    const after = await db_1.default.queryOne(`SELECT * FROM ${table} WHERE id = ?`, [u.userId], table);
    return res.json((0, response_1.ok)({
        id: after.id, userType: u.userType, role: u.role, openid: u.openid,
        nickname: u.userType === 'customer' ? after.nickname : after.name,
        avatar: after.avatar, phone: after.phone,
        region: u.userType === 'customer' ? after.location : '',
        gender: typeof after.gender === 'number' ? after.gender : 0,
        certified: Number(after.certified || 0),
    }));
});
router.post('/phone', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    const u = req.miniUser;
    const appId = u.appId || (u.userType === 'customer' ? config_1.default.wechat.customerAppId : config_1.default.wechat.pilotAppId) || '';
    const b = req.body || {};
    const code = String(b.code || b.phoneCode || '').slice(0, 256);
    if (!code)
        return res.status(400).json((0, response_1.BAD_PARAM)('缺少手机号授权 code'));
    const now = Date.now();
    let purePhone = '';
    let country = '';
    let phoneNumber = '';
    let wechatWatermark = null;
    let phoneSuccess = false;
    let phoneFailReason = '';
    try {
        if (code.startsWith('mock_phone_')) {
            purePhone = code.replace(/^mock_phone_/, '').slice(0, 11);
            country = 'CN';
            phoneNumber = purePhone;
            wechatWatermark = { appid: appId, timestamp: Math.floor(now / 1000) };
            phoneSuccess = true;
        }
        else if (!(0, wechat_1.appSecretFor)(appId)) {
            phoneFailReason = '未配置 AppSecret，无法调微信手机号接口';
        }
        else {
            const token = await (0, wechat_1.getAccessToken)(appId);
            const resp = await axios_1.default.post(`https://api.weixin.qq.com/wxa/business/getuserphonenumber?access_token=${encodeURIComponent(token)}`, { code }, { timeout: 5000 });
            const errcode = Number(resp.data && resp.data.errcode) || 0;
            const errmsg = String(resp.data && resp.data.errmsg) || '';
            if (errcode !== 0) {
                phoneFailReason = `微信返回错误: ${errcode} ${errmsg}`;
            }
            else {
                const info = (resp.data && resp.data.phone_info) || {};
                purePhone = String(info.purePhoneNumber || info.phoneNumber || '').slice(0, 16);
                country = String(info.countryCode || info.country || '');
                phoneNumber = String(info.phoneNumber || '').slice(0, 32);
                wechatWatermark = info.watermark || null;
                phoneSuccess = Boolean(purePhone || phoneNumber);
                if (!phoneSuccess)
                    phoneFailReason = errmsg || '手机号解析为空';
            }
        }
    }
    catch (e) {
        phoneFailReason = '请求微信异常: ' + (e?.message || String(e));
    }
    try {
        const table = u.userType === 'customer' ? 'customers' : 'pilots';
        if (purePhone) {
            if (u.userType === 'customer') {
                await db_1.default.exec('UPDATE customers SET phone = ?, updated_at = ?, last_login_at = COALESCE(last_login_at, ?), login_count = login_count + 1 WHERE id = ?', [purePhone, now, now, u.userId]);
            }
            else {
                await db_1.default.exec('UPDATE pilots SET phone = ?, updated_at = ?, last_login_at = COALESCE(last_login_at, ?), login_count = login_count + 1 WHERE id = ?', [purePhone, now, now, u.userId]);
            }
        }
        try {
            await db_1.default.exec('INSERT INTO wx_phone_binds (wx_account_id, app_id, openid, user_type, user_id, pure_phone, phone_number, country_code, watermark_appid, success, fail_reason, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', [null, appId, u.openid, u.userType, u.userId, purePhone, phoneNumber, country, wechatWatermark && wechatWatermark.appid ? String(wechatWatermark.appid) : '', phoneSuccess ? 1 : 0, phoneFailReason || null, now]);
        }
        catch (_) { /* table ensured by schema */ }
    }
    catch (e) {
        phoneSuccess = false;
        phoneFailReason = phoneFailReason || ('DB更新失败: ' + (e?.message || String(e)));
    }
    if (!phoneSuccess)
        return res.status(400).json((0, response_1.fail)(40015, phoneFailReason || '手机号授权失败'));
    const table = u.userType === 'customer' ? 'customers' : 'pilots';
    const after = await db_1.default.queryOne(`SELECT * FROM ${table} WHERE id = ?`, [u.userId], table);
    return res.json((0, response_1.ok)({
        phone: purePhone, phoneNumber: phoneNumber || purePhone, countryCode: country,
        user: {
            id: u.userId, userType: u.userType, role: u.role, openid: u.openid,
            nickname: u.userType === 'customer' ? after.nickname : after.name,
            avatar: after.avatar, phone: purePhone,
            region: u.userType === 'customer' ? after.location : '',
            gender: typeof after.gender === 'number' ? after.gender : 0,
            certified: Number(after.certified || 0),
        },
    }));
});
router.post('/logout', (0, miniAuth_1.miniAuth)(false), async (req, res) => {
    try {
        const bearer = (req.headers.authorization || '').replace(/^Bearer\s+/i, '');
        if (bearer && bearer.length > 8) {
            const key = `nfx:jwt:blacklist:${cryptoHash(bearer)}`;
            await db_1.default.Cache.set(key, '1', 7 * 86400);
        }
    }
    catch { }
    return res.json((0, response_1.ok)({ success: true }, '已退出登录'));
});
function cryptoHash(s) {
    try {
        return require('crypto').createHash('sha256').update(s).digest('hex').slice(0, 32);
    }
    catch {
        return s.slice(-32);
    }
}
// 小程序头像上传
router.post('/upload/avatar', (0, miniAuth_1.miniAuth)(true), avatarUpload.single('file'), (req, res) => {
    if (!req.file)
        return res.status(400).json((0, response_1.BAD_PARAM)('未接收到文件 file'));
    return res.json((0, response_1.ok)({
        url: `/uploads/avatars/${req.file.filename}`,
        filename: req.file.filename,
        size: req.file.size,
        mimetype: req.file.mimetype,
    }));
});
exports.default = router;
