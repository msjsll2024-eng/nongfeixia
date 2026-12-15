'use strict';

const crypto = require('crypto');
if (typeof globalThis.crypto === 'undefined' || !globalThis.crypto) {
  try { globalThis.crypto = Object.create(null); } catch (_) { globalThis.crypto = {}; }
}
if (typeof globalThis.crypto.randomUUID !== 'function') {
  globalThis.crypto.randomUUID = function randomUUID() {
    return crypto.randomUUID();
  };
}
if (typeof globalThis.crypto.getRandomValues !== 'function') {
  globalThis.crypto.getRandomValues = function getRandomValues(typedArray) {
    if (!typedArray || !typedArray.buffer) {
      throw new TypeError('Expected an integer-based TypedArray');
    }
    const bytes = crypto.randomBytes(typedArray.byteLength);
    const bytesPerElement = typedArray.BYTES_PER_ELEMENT || 1;
    for (let i = 0; i < typedArray.length; i++) {
      let v = 0;
      for (let j = 0; j < bytesPerElement; j++) {
        v = (v << 8) | bytes[i * bytesPerElement + j];
      }
      typedArray[i] = v >>> 0;
    }
    return typedArray;
  };
}

try {
  const os = require('os');
  const originalHomedir = os.homedir && os.homedir.bind(os);
  if (originalHomedir) {
    const override = process.env.TARO_HOMEDIR_OVERRIDE;
    os.homedir = function homedirPatched() {
      if (override) return override;
      try {
        const r = originalHomedir();
        if (r) {
          const fs = require('fs');
          try {
            fs.accessSync(r, fs.constants && fs.constants.W_OK ? fs.constants.W_OK : 0);
            return r;
          } catch (_) {}
        }
      } catch (e) {}
      return process.cwd();
    };
  }
} catch (e) {}

try {
  const fs = require('fs');
  const path = require('path');
  const originalMkdirSync = fs.mkdirSync && fs.mkdirSync.bind(fs);
  const originalExistsSync = fs.existsSync && fs.existsSync.bind(fs);
  const fallbackDir = path.join(process.cwd(), '.taro-home-fallback');
  function ensureFallback() {
    try { if (originalExistsSync && !originalExistsSync(fallbackDir)) originalMkdirSync(fallbackDir, { recursive: true }); } catch (_) {}
    return fallbackDir;
  }
  if (originalMkdirSync) {
    fs.mkdirSync = function mkdirSyncPatched(dir, options) {
      try {
        return originalMkdirSync(dir, options);
      } catch (e) {
        const p = String(dir || '');
        if (p.includes('.taro4') || p.includes('.taro-home') || (p.includes('/Users/') && e && e.code === 'EPERM')) {
          return ensureFallback();
        }
        throw e;
      }
    };
  }
  let fse;
  try { fse = require('fs-extra'); } catch (_) { fse = null; }
  if (fse && typeof fse.ensureDirSync === 'function') {
    const origEnsure = fse.ensureDirSync.bind(fse);
    fse.ensureDirSync = function ensureDirSyncPatched(dir) {
      try { return origEnsure(dir); } catch (e) {
        const p = String(dir || '');
        if (p.includes('.taro4') || p.includes('.taro-home') || (p.includes('/Users/') && e && e.code === 'EPERM')) {
          return ensureFallback();
        }
        throw e;
      }
    };
  }
} catch (e) {}

if (!Array.prototype.findLastIndex) {
  Object.defineProperty(Array.prototype, 'findLastIndex', {
    value: function (predicate, thisArg) {
      if (this == null) throw new TypeError('Array.prototype.findLastIndex called on null or undefined');
      if (typeof predicate !== 'function') throw new TypeError('predicate must be a function');
      const list = Object(this);
      const length = list.length >>> 0;
      for (let i = length - 1; i >= 0; i -= 1) {
        if (i in list) {
          const value = list[i];
          if (predicate.call(thisArg, value, i, list)) return i;
        }
      }
      return -1;
    },
    writable: true,
    configurable: true,
  });
}

if (!Array.prototype.findLast) {
  Object.defineProperty(Array.prototype, 'findLast', {
    value: function (predicate, thisArg) {
      if (this == null) throw new TypeError('Array.prototype.findLast called on null or undefined');
      if (typeof predicate !== 'function') throw new TypeError('predicate must be a function');
      const list = Object(this);
      const length = list.length >>> 0;
      for (let i = length - 1; i >= 0; i -= 1) {
        if (i in list) {
          const value = list[i];
          if (predicate.call(thisArg, value, i, list)) return value;
        }
      }
      return undefined;
    },
    writable: true,
    configurable: true,
  });
}
