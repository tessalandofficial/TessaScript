let budget = 1e9;
let exports;
let isStop;

export function preInstantiate(imports, exp) {
  exports = exp;
  imports.env.refuel = () => {
    if (budget <= 0) return 0;
    const amount = Math.min(budget, 10000);
    budget -= amount;
    return amount;
  };
  imports.env.dispatch = () => {
    const saved = budget;
    budget = 20000;
    try {
      exports.holding(0);
    } catch (e) {
      if (!isStop(e)) throw e;
    }
    budget = saved;
  };
}

function stops(name, arg) {
  budget = 20000;
  try {
    exports[name](arg);
  } catch (e) {
    if (isStop(e)) return true;
    throw e;
  }
  return false;
}

export function postStart(instance) {
  const tag = instance.exports.__timeout_tag;
  if (tag) {
    isStop = e => e instanceof WebAssembly.Exception && e.is(tag);
  } else {
    isStop = e => e instanceof WebAssembly.RuntimeError && /unreachable/.test(e.message);
  }
  for (const name of ["spin", "slowFib", "catchIt", "swallow", "sortForever", "closureLoop"]) {
    if (exports[name] && !stops(name)) throw Error(name + " was not stopped");
  }
  // Stopping must not leak shadow stack frames
  for (let i = 0; i < 10000; ++i) {
    if (!stops("holding", i)) throw Error("holding was not stopped");
  }
  // Stopping a nested call must not disturb the frames of the outer call
  for (let i = 0; i < 1000; ++i) {
    budget = 1e9;
    if (exports.outer() != 6) throw Error("outer call disturbed");
  }
  budget = 1e9;
  if (exports.sum(1000) != 499500) throw Error("module broken after stops");
}
