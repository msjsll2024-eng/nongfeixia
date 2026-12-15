'use strict';
const crypto = require('crypto');
if (!globalThis.crypto) {
  globalThis.crypto = {
    getRandomValues(arr) {
      const out = crypto.randomBytes(arr.buffer.byteLength);
      new Uint8Array(arr.buffer).set(out);
      return arr;
    },
    randomUUID() { return crypto.randomUUID ? crypto.randomUUID() : 'xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'.replace(/[xy]/g, (c) => { const r = (crypto.randomBytes(1)[0] % 16) | 0; const v = c === 'x' ? r : (r & 0x3) | 0x8; return v.toString(16); }); },
  };
}
