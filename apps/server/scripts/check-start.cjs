process.chdir('/Users/mac/project/AIAPP/nongfeixia/apps/server');
const path = require('path');
const fs = require('fs');
const Module = require('module');

const tsConfig = JSON.parse(fs.readFileSync('tsconfig.json','utf8'));
const baseUrl = path.resolve(tsConfig.compilerOptions.baseUrl || '.');
const paths = tsConfig.compilerOptions.paths || {};
const origResolve = Module._resolveFilename;
Module._resolveFilename = function(request, parent, isMain, options) {
  if (request.startsWith('@/')) {
    const rest = request.slice(2);
    const cands = paths['@/*'] || [];
    for (const pat of cands) {
      const mapped = 'dist/' + (pat.startsWith('src/') ? pat.slice(4) : pat).replace(/\*/g, rest);
      const abs = path.resolve(baseUrl, mapped);
      for (const sfx of ['.js','/index.js']) if (fs.existsSync(abs + sfx)) return origResolve.call(this, abs + sfx, parent, isMain, options);
      if (fs.existsSync(abs)) return origResolve.call(this, abs, parent, isMain, options);
    }
  }
  return origResolve.call(this, request, parent, isMain, options);
};
require('dotenv').config();
const db = require('./dist/db');
const resp = require('./dist/utils/response');
console.log('✅ @/ 别名解析成功：db 导出数=', Object.keys(db).length, ', response.ok typeof=', typeof resp.ok);
const http = require('http');
process.env.PORT = '3098'; process.env.HOST='127.0.0.1';
require('./dist/index');
setTimeout(() => {
  http.get('http://127.0.0.1:3098/api/healthz', (res) => {
    let d = '';
    res.on('data', c => d += c);
    res.on('end', () => {
      console.log('✅ /api/healthz HTTP', res.statusCode, 'body=', d.slice(0, 240));
      process.exit(0);
    });
  }).on('error', e => { console.error('HTTP GET ERR', e.message); process.exit(1); });
}, 1500);
