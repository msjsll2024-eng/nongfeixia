import path from 'path';
const Module = require('module');
const origResolve = Module._resolveFilename;
Module._resolveFilename = function (req: string, parent: any, ...rest: any[]) {
  if (req === '@/db') return path.resolve(__dirname, '..', 'src', 'db.ts');
  if (req.startsWith('@/')) return path.resolve(__dirname, '..', 'src', req.slice(2));
  return origResolve.call(this, req, parent, ...rest);
};
require('../src/db');
require('../src/seed/initial');
console.log('seed ok');
