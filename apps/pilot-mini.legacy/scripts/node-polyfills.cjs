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
