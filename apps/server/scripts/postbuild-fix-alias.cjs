// dist/**/*.js 中残留的 @/xxx → 真实相对路径（tsc-alias 偶尔因 rootDir/outDir 差异漏替换时的双重保险）
const fs = require('fs'); const path = require('path');
const root = path.resolve(__dirname, '..');
const distDir = path.resolve(root, 'dist');
if (!fs.existsSync(distDir)) { console.warn('[postbuild] dist 目录不存在，跳过'); process.exit(0); }
const files = [];
(function walk(dir) {
  for (const n of fs.readdirSync(dir)) {
    const p = path.join(dir, n); const s = fs.statSync(p);
    if (s.isDirectory()) walk(p); else if (/\.c?js(on)?$/.test(n)) files.push(p);
  }
})(distDir);
const PREFIX_REQUIRE = /(require\((['"]))@\/([^'"]+)\2\)/g;
const PREFIX_FROM = /(\bfrom\s+(['"]))@\/([^'"]+)\2/g;
const PREFIX_IMPORT = /(\bimport\s+(['"]))@\/([^'"]+)\2/g;
let total = 0;
function resolvePrefix(jsFileAbs) {
  // @/x → dist/x；根据文件 dist/a/b/c.js 相对于 dist 回溯几次 -> ../../
  const rel = path.relative(path.dirname(jsFileAbs), distDir) || '.';
  if (rel === '.') return './';
  return rel.replace(/\\/g, '/') + '/';
}
for (const f of files) {
  let c = fs.readFileSync(f, 'utf8');
  const prefix = resolvePrefix(f);
  let before = c;
  c = c.replace(PREFIX_REQUIRE, (_, $1, $2, $3) => { total++; return `${$1}${prefix}${$3}${$2})`; });
  c = c.replace(PREFIX_FROM, (_, $1, $2, $3) => { total++; return `${$1}${prefix}${$3}${$2}`; });
  c = c.replace(PREFIX_IMPORT, (_, $1, $2, $3) => { total++; return `${$1}${prefix}${$3}${$2}`; });
  if (c !== before) fs.writeFileSync(f, c);
}
console.log(`[postbuild] replaced ${total} @/ -> relpath across ${files.length} dist files`);
