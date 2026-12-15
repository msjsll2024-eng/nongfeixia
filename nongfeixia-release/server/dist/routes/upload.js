"use strict";
var __importDefault = (this && this.__importDefault) || function (mod) {
    return (mod && mod.__esModule) ? mod : { "default": mod };
};
Object.defineProperty(exports, "__esModule", { value: true });
const path_1 = __importDefault(require("path"));
const fs_1 = __importDefault(require("fs"));
const crypto_1 = __importDefault(require("crypto"));
const express_1 = require("express");
const multer_1 = __importDefault(require("multer"));
const response_1 = require("../utils/response.js");
const adminAuth_1 = require("../middleware/adminAuth.js");
const miniAuth_1 = require("../middleware/miniAuth.js");
const router = (0, express_1.Router)();
const UPLOAD_DIR = path_1.default.resolve(__dirname, '..', '..', 'uploads');
const ALLOW_FOLDER = new Set(['banners', 'avatars', 'reports', 'general', 'prep', 'work', 'orders']);
const storage = multer_1.default.diskStorage({
    destination: (req, file, cb) => {
        const folder = req.query.folder || 'general';
        const sub = ALLOW_FOLDER.has(folder) ? folder : 'general';
        const p = path_1.default.join(UPLOAD_DIR, sub);
        fs_1.default.mkdirSync(p, { recursive: true });
        cb(null, p);
    },
    filename: (req, file, cb) => {
        const ext = (path_1.default.extname(file.originalname) || '').toLowerCase();
        const folder = String(req.query.folder || '');
        const imgExts = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
        const vidExts = ['.mp4', '.mov', '.avi', '.mkv'];
        const audExts = ['.mp3', '.aac', '.wav', '.m4a', '.amr'];
        let safeExt = '.jpg';
        if (imgExts.includes(ext))
            safeExt = ext;
        else if (vidExts.includes(ext))
            safeExt = ext;
        else if (audExts.includes(ext))
            safeExt = ext;
        const userId = req.miniUser?.userId;
        const ownerPrefix = folder === 'orders' && userId ? `${userId}-` : '';
        const name = `${ownerPrefix}${Date.now()}-${crypto_1.default.randomBytes(8).toString('hex')}${safeExt}`;
        cb(null, name);
    },
});
const upload = (0, multer_1.default)({
    storage,
    limits: { fileSize: 100 * 1024 * 1024, files: 20 },
    fileFilter: (req, file, cb) => {
        const t = file.mimetype;
        if (t.startsWith('image/') || t.startsWith('video/') || t.startsWith('audio/'))
            cb(null, true);
        else
            cb(new Error('仅支持图片、视频、音频文件'));
    },
});
const miniUpload = (0, multer_1.default)({
    storage,
    limits: { fileSize: 100 * 1024 * 1024 },
    fileFilter: (req, file, cb) => {
        const t = file.mimetype;
        if (t.startsWith('image/') || t.startsWith('video/') || t.startsWith('audio/'))
            cb(null, true);
        else
            cb(new Error('仅支持图片、视频、音频文件'));
    },
});
const miniAudioUpload = (0, multer_1.default)({
    storage,
    limits: { fileSize: 3 * 1024 * 1024 },
    fileFilter: (req, file, cb) => {
        if (file.mimetype.startsWith('audio/'))
            cb(null, true);
        else
            cb(new Error('作业要求仅支持音频文件'));
    },
});
router.post('/', adminAuth_1.adminAuth, upload.single('file'), (req, res) => {
    if (!req.file)
        return res.status(400).json((0, response_1.BAD_PARAM)('未接收到文件 file'));
    const folder = ALLOW_FOLDER.has(String(req.query.folder || '')) ? String(req.query.folder) : 'general';
    return res.json((0, response_1.ok)({
        url: `/uploads/${folder}/${req.file.filename}`,
        filename: req.file.filename,
        size: req.file.size,
        mimetype: req.file.mimetype,
        originalName: req.file.originalname,
    }));
});
router.post('/mini', (0, miniAuth_1.miniAuth)(false), (req, res, next) => {
    const folder = String(req.query.folder || '');
    if (folder === 'orders' && req.miniUser?.userType !== 'customer') {
        return res.status(403).json((0, response_1.BAD_PARAM)('请以农场主身份登录后上传作业录音'));
    }
    const handler = folder === 'orders' ? miniAudioUpload.single('file') : miniUpload.single('file');
    return handler(req, res, next);
}, (req, res) => {
    if (!req.file)
        return res.status(400).json((0, response_1.BAD_PARAM)('未接收到文件 file'));
    const folder = ALLOW_FOLDER.has(String(req.query.folder || '')) ? String(req.query.folder) : 'prep';
    return res.json((0, response_1.ok)({
        url: `/uploads/${folder}/${req.file.filename}`,
        filename: req.file.filename,
        size: req.file.size,
        mimetype: req.file.mimetype,
        originalName: req.file.originalname,
    }));
});
router.post('/multi', adminAuth_1.adminAuth, upload.array('files', 9), (req, res) => {
    const files = req.files || [];
    const folder = ALLOW_FOLDER.has(String(req.query.folder || '')) ? String(req.query.folder) : 'general';
    const list = files.map(f => ({
        url: `/uploads/${folder}/${f.filename}`,
        filename: f.filename,
        size: f.size,
        mimetype: f.mimetype,
        originalName: f.originalname,
    }));
    return res.json((0, response_1.ok)(list));
});
exports.default = router;
