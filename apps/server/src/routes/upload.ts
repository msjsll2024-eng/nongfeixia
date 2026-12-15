import path from 'path';
import fs from 'fs';
import crypto from 'crypto';
import { Router } from 'express';
import multer from 'multer';
import { ok, BAD_PARAM } from '@/utils/response';
import { adminAuth } from '@/middleware/adminAuth';
import { miniAuth, MiniAuthRequest } from '@/middleware/miniAuth';
const router = Router();

const UPLOAD_DIR = path.resolve(__dirname, '..', '..', 'uploads');
const ALLOW_FOLDER = new Set(['banners', 'avatars', 'reports', 'general', 'prep', 'work', 'orders']);

const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    const folder = (req.query.folder as string) || 'general';
    const sub = ALLOW_FOLDER.has(folder) ? folder : 'general';
    const p = path.join(UPLOAD_DIR, sub);
    fs.mkdirSync(p, { recursive: true });
    cb(null, p);
  },
  filename: (req, file, cb) => {
    const ext = (path.extname(file.originalname) || '').toLowerCase();
    const folder = String(req.query.folder || '');
    const imgExts = ['.jpg', '.jpeg', '.png', '.gif', '.webp', '.bmp'];
    const vidExts = ['.mp4', '.mov', '.avi', '.mkv'];
    const audExts = ['.mp3', '.aac', '.wav', '.m4a', '.amr'];
    let safeExt = '.jpg';
    if (imgExts.includes(ext)) safeExt = ext;
    else if (vidExts.includes(ext)) safeExt = ext;
    else if (audExts.includes(ext)) safeExt = ext;
    const userId = (req as MiniAuthRequest).miniUser?.userId;
    const ownerPrefix = folder === 'orders' && userId ? `${userId}-` : '';
    const name = `${ownerPrefix}${Date.now()}-${crypto.randomBytes(8).toString('hex')}${safeExt}`;
    cb(null, name);
  },
});

const upload = multer({
  storage,
  limits: { fileSize: 100 * 1024 * 1024, files: 20 },
  fileFilter: (req, file, cb) => {
    const t = file.mimetype;
    if (t.startsWith('image/') || t.startsWith('video/') || t.startsWith('audio/')) cb(null, true);
    else cb(new Error('仅支持图片、视频、音频文件'));
  },
});

const miniUpload = multer({
  storage,
  limits: { fileSize: 100 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    const t = file.mimetype;
    if (t.startsWith('image/') || t.startsWith('video/') || t.startsWith('audio/')) cb(null, true);
    else cb(new Error('仅支持图片、视频、音频文件'));
  },
});

const miniAudioUpload = multer({
  storage,
  limits: { fileSize: 3 * 1024 * 1024 },
  fileFilter: (req, file, cb) => {
    if (file.mimetype.startsWith('audio/')) cb(null, true);
    else cb(new Error('作业要求仅支持音频文件'));
  },
});

router.post('/', adminAuth, upload.single('file'), (req, res) => {
  if (!req.file) return res.status(400).json(BAD_PARAM('未接收到文件 file'));
  const folder = ALLOW_FOLDER.has(String(req.query.folder || '')) ? String(req.query.folder) : 'general';
  return res.json(
    ok({
      url: `/uploads/${folder}/${req.file.filename}`,
      filename: req.file.filename,
      size: req.file.size,
      mimetype: req.file.mimetype,
      originalName: req.file.originalname,
    }),
  );
});

router.post('/mini', miniAuth(false), (req: MiniAuthRequest, res, next) => {
  const folder = String(req.query.folder || '');
  if (folder === 'orders' && req.miniUser?.userType !== 'customer') {
    return res.status(403).json(BAD_PARAM('请以农场主身份登录后上传作业录音'));
  }
  const handler = folder === 'orders' ? miniAudioUpload.single('file') : miniUpload.single('file');
  return handler(req, res, next);
}, (req: MiniAuthRequest, res) => {
  if (!req.file) return res.status(400).json(BAD_PARAM('未接收到文件 file'));
  const folder = ALLOW_FOLDER.has(String(req.query.folder || '')) ? String(req.query.folder) : 'prep';
  return res.json(
    ok({
      url: `/uploads/${folder}/${req.file.filename}`,
      filename: req.file.filename,
      size: req.file.size,
      mimetype: req.file.mimetype,
      originalName: req.file.originalname,
    }),
  );
});

router.post('/multi', adminAuth, upload.array('files', 9), (req, res) => {
  const files = (req.files as Express.Multer.File[]) || [];
  const folder = ALLOW_FOLDER.has(String(req.query.folder || '')) ? String(req.query.folder) : 'general';
  const list = files.map(f => ({
    url: `/uploads/${folder}/${f.filename}`,
    filename: f.filename,
    size: f.size,
    mimetype: f.mimetype,
    originalName: f.originalname,
  }));
  return res.json(ok(list));
});

export default router;
