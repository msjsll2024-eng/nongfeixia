'use strict';
const crypto = require('crypto');
function ensure() {
  const ensureOn = (root) => {
    if (!root) return;
    if (!root.crypto) {
      root.crypto = {};
    }
    if (typeof root.crypto !== 'object' || root.crypto === null) {
      try { root.crypto = Object.create(root.crypto); } catch { root.crypto = {}; }
    }
    if (typeof root.crypto.getRandomValues !== 'function') {
      Object.defineProperty(root.crypto, 'getRandomValues', {
        configurable: true, writable: true, enumerable: true,
        value(arr) {
          if (ArrayBuffer.isView(arr)) {
            const len = arr.buffer.byteLength;
            const bytes = crypto.randomBytes(len);
            new Uint8Array(arr.buffer, arr.byteOffset || 0, len).set(bytes);
            return arr;
          }
          throw new TypeError('expected TypedArray');
        },
      });
    }
    if (typeof root.crypto.randomUUID !== 'function') {
      Object.defineProperty(root.crypto, 'randomUUID', {
        configurable: true, writable: true, enumerable: true,
        value() {
          if (typeof crypto.randomUUID === 'function') return crypto.randomUUID();
          return 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => {
            const r = crypto.randomBytes(1)[0] | 0;
            const v = c === 'x' ? (r % 16) : ((r % 4) | 8);
            return v.toString(16);
          });
        },
      });
    }
  };
  [globalThis, typeof global !== 'undefined' ? global : null, typeof window !== 'undefined' ? window : null, typeof self !== 'undefined' ? self : null].forEach(ensureOn);
  try {
    const vm = require('vm');
    if (vm && vm.createContext) {
      const origCreate = vm.createContext;
      vm.createContext = function (sandbox, ...rest) {
        const ctx = origCreate.call(this, sandbox, ...rest);
        ensureOn(ctx);
        return ctx;
      };
    }
  } catch {}
}
ensure();
module.exports = ensure;
