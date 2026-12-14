export function postStart(instance) {
  const exports = instance.exports;
  exports.__collect();
  if (!exports.check(1)) throw Error("closure lost after collection");
  exports.setup(99);
  exports.__collect();
  exports.churnClosures(5000);
  exports.__collect();
  if (!exports.check(100)) throw Error("closures lost after collections");
  const size = exports.memory.buffer.byteLength;
  for (let i = 0; i < 20; ++i) {
    exports.churnClosures(5000);
    exports.__collect();
  }
  if (exports.memory.buffer.byteLength != size) throw Error("environments are not freed");
  if (!exports.check(100)) throw Error("closures lost after collections");
}
