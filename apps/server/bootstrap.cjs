// 启动前注入：(1) module-alias 读 package.json _moduleAliases（@ → dist） (2) dotenv
// 用法：在 dist/index.js 顶部 require('../bootstrap.cjs'); 或 node -r ./bootstrap.cjs dist/index.js
try { require('module-alias/register'); } catch (e) { /* module-alias missing 时跳过 */ }
try { require('dotenv').config(); } catch (e) { /* dotenv missing 时跳过 */ }
