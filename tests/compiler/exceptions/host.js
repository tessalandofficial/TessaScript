export function postStart(instance) {
  const exports = instance.exports;
  const tag = exports.__error_tag;
  if (!(tag instanceof WebAssembly.Tag)) throw Error("missing error tag export");
  for (let i = 0; i < 10000; ++i) {
    try {
      (i & 1 ? exports.failNested : exports.fail)(i);
      throw Error("did not throw");
    } catch (e) {
      if (!(e instanceof WebAssembly.Exception) || !e.is(tag)) throw e;
      if (i % 1000 == 0 && !exports.hasMessage(e.getArg(tag, 0), i)) throw Error("wrong error");
    }
  }
  if (exports.ok() != 2) throw Error("module broken after caught exceptions");
}
