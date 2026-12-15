"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const crypto_1 = __importDefault(require("crypto"));
const fs_1 = __importDefault(require("fs"));
const https_1 = __importDefault(require("https"));
const path_1 = __importDefault(require("path"));
const express_1 = require("express");
const config_1 = __importDefault(require("../config.js"));
const miniAuth_1 = require("../middleware/miniAuth.js");
const response_1 = require("../utils/response.js");
const router = (0, express_1.Router)();
const uploadDir = path_1.default.resolve(__dirname, '..', '..', 'uploads', 'orders');
const host = 'asr.tencentcloudapi.com';
function hmac(key, value) {
    return crypto_1.default.createHmac('sha256', key).update(value, 'utf8').digest();
}
function hash(value) {
    return crypto_1.default.createHash('sha256').update(value, 'utf8').digest('hex');
}
function callTencentAsr(audio, format) {
    const secretId = config_1.default.speech.tencentSecretId;
    const secretKey = config_1.default.speech.tencentSecretKey;
    if (!secretId || !secretKey) {
        return Promise.reject(new Error('语音识别尚未配置腾讯云密钥'));
    }
    const timestamp = Math.floor(Date.now() / 1000);
    const date = new Date(timestamp * 1000).toISOString().slice(0, 10);
    const payload = JSON.stringify({
        ProjectId: 0,
        EngSerViceType: config_1.default.speech.engineType,
        SourceType: 1,
        VoiceFormat: format,
        Data: audio.toString('base64'),
        DataLen: audio.length,
        SubServiceType: 2,
    });
    const contentType = 'application/json; charset=utf-8';
    const canonicalHeaders = `content-type:${contentType}\nhost:${host}\n`;
    const signedHeaders = 'content-type;host';
    const canonicalRequest = `POST\n/\n\n${canonicalHeaders}\n${signedHeaders}\n${hash(payload)}`;
    const scope = `${date}/asr/tc3_request`;
    const stringToSign = `TC3-HMAC-SHA256\n${timestamp}\n${scope}\n${hash(canonicalRequest)}`;
    const secretDate = hmac(`TC3${secretKey}`, date);
    const secretService = hmac(secretDate, 'asr');
    const secretSigning = hmac(secretService, 'tc3_request');
    const signature = crypto_1.default.createHmac('sha256', secretSigning).update(stringToSign, 'utf8').digest('hex');
    const authorization = `TC3-HMAC-SHA256 Credential=${secretId}/${scope}, SignedHeaders=${signedHeaders}, Signature=${signature}`;
    return new Promise((resolve, reject) => {
        const req = https_1.default.request({
            hostname: host,
            method: 'POST',
            path: '/',
            headers: {
                Authorization: authorization,
                'Content-Type': contentType,
                Host: host,
                'X-TC-Action': 'SentenceRecognition',
                'X-TC-Timestamp': String(timestamp),
                'X-TC-Version': '2019-06-14',
            },
            timeout: 20000,
        }, (res) => {
            let body = '';
            res.setEncoding('utf8');
            res.on('data', (chunk) => { body += chunk; });
            res.on('end', () => {
                try {
                    const parsed = JSON.parse(body || '{}');
                    const response = parsed?.Response;
                    if (res.statusCode !== 200 || response?.Error) {
                        return reject(new Error(response?.Error?.Message || `腾讯云语音识别失败 (${res.statusCode || 0})`));
                    }
                    resolve(String(response?.Result || '').trim());
                }
                catch (error) {
                    reject(error);
                }
            });
        });
        req.on('timeout', () => req.destroy(new Error('语音识别请求超时')));
        req.on('error', reject);
        req.end(payload);
    });
}
router.post('/transcribe', (0, miniAuth_1.miniAuth)(true), async (req, res) => {
    if (req.miniUser?.userType !== 'customer') {
        return res.status(403).json((0, response_1.fail)(40300, '请以农场主身份识别作业录音'));
    }
    const audioUrl = String(req.body?.audio_url || '');
    const filename = path_1.default.basename(audioUrl);
    if (!audioUrl.startsWith('/uploads/orders/') || filename !== audioUrl.split('/').pop()
        || !new RegExp(`^${req.miniUser.userId}-\\d+-[a-f0-9]{16}\\.(mp3|m4a|aac|wav|amr)$`, 'i').test(filename)) {
        return res.status(400).json((0, response_1.fail)(40000, '录音文件地址无效'));
    }
    const audioPath = path_1.default.join(uploadDir, filename);
    try {
        const stat = await fs_1.default.promises.stat(audioPath);
        if (!stat.isFile() || stat.size > 3 * 1024 * 1024) {
            return res.status(400).json((0, response_1.fail)(40000, '录音文件超过3MB，请缩短录音后重试'));
        }
        const result = await callTencentAsr(await fs_1.default.promises.readFile(audioPath), path_1.default.extname(filename).slice(1).toLowerCase());
        return res.json((0, response_1.ok)({ text: result }));
    }
    catch (error) {
        console.error('[speech/transcribe] failed:', error?.message || error);
        const message = String(error?.message || '');
        const status = message.includes('尚未配置') ? 503 : 502;
        return res.status(status).json((0, response_1.fail)(status, message || '语音识别失败'));
    }
});
exports.default = router;
