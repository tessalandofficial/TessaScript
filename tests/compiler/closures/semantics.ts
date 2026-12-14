// Closure semantics beyond the acceptance tests. Must match JavaScript.

// shadowing a captured name in an inner block (#9)
function testShadowing(): void {
  let x = 1;
  const outerFn = (): i32 => x;
  let innerFn: () => i32;
  {
    let x = 2;
    innerFn = (): i32 => x;
    x = 3;
  }
  x = 4;
  assert(outerFn() == 4);
  assert(innerFn() == 3);
}
testShadowing();

// do-while and continue: one binding per iteration, header copied before the increment
function testLoops(): void {
  const fns: Array<() => i32> = [];
  let i = 0;
  do { const v = i * 2; fns.push((): i32 => v); } while (++i < 3);
  assert(fns[0]() == 0 && fns[1]() == 2 && fns[2]() == 4);

  const gs: Array<() => i32> = [];
  for (let j = 0; j < 4; j++) {
    if (j == 1) continue;
    gs.push((): i32 => j);
  }
  assert(gs.length == 3 && gs[0]() == 0 && gs[1]() == 2 && gs[2]() == 3);

  // a closure in the header's condition shares the iteration's binding
  const hs: Array<() => i32> = [];
  for (let k = 0; k < 2; k++) {
    hs.push((): i32 => k);
    hs.push((): i32 => k * 10);
  }
  assert(hs[0]() == 0 && hs[1]() == 0 && hs[2]() == 1 && hs[3]() == 10);
}
testLoops();

// bindings in switch cases
function testSwitch(n: i32): () => i32 {
  switch (n) {
    case 0: { let a = 10; return (): i32 => a; }
    default: { let b = 20; return (): i32 => b + n; }
  }
}
assert(testSwitch(0)() == 10);
assert(testSwitch(5)() == 25);

// shared mutable state between closures and the enclosing function
function testShared(): void {
  let count = 0;
  const inc = (): void => { count++; };
  const get = (): i32 => count;
  inc(); inc();
  count += 10;
  inc();
  assert(get() == 13);
  assert(count == 13);
}
testShared();

// captured parameters, modified by the closure
function makeAccumulator(start: i32): (n: i32) => i32 {
  return (n: i32): i32 => { start += n; return start; };
}
function testParams(): void {
  const acc = makeAccumulator(100);
  acc(1);
  assert(acc(2) == 103);
  const other = makeAccumulator(0);
  assert(other(5) == 5);
  assert(acc(0) == 103);
}
testParams();

// nested closures three levels deep, each capturing from all enclosing scopes
function testDeep(): void {
  let a = 1;
  const f = (): () => () => i32 => {
    let b = 10;
    return (): () => i32 => {
      let c = 100;
      return (): i32 => { a++; return a + b + c; };
    };
  };
  const g = f()();
  assert(g() == 112);
  assert(g() == 113);
  assert(a == 3);
}
testDeep();

// named function expressions capturing themselves (recursion) and outer variables
function testRecursion(): void {
  let calls = 0;
  function fact(n: i32): i32 { calls++; return n <= 1 ? 1 : n * fact(n - 1); }
  assert(fact(5) == 120);
  assert(calls == 5);
}
testRecursion();

// `this` captured by arrows in methods, including nested arrows
class Counter {
  value: i32 = 0;
  makeInc(step: i32): () => void {
    return (): void => {
      const twice = (): void => { this.value += step; };
      twice(); twice();
    };
  }
}
function testThis(): void {
  const c = new Counter();
  const inc = c.makeInc(3);
  inc(); inc();
  assert(c.value == 12);
}
testThis();

// closures called by the standard library through indirect calls
function testStdlib(): void {
  const factor = 3;
  let seen = 0;
  const arr: i32[] = [1, 2, 3];
  const mapped = arr.map<i32>((v: i32): i32 => { seen++; return v * factor; });
  assert(mapped[0] == 3 && mapped[2] == 9);
  assert(seen == 3);
  const limit = 4;
  const filtered = mapped.filter((v: i32): bool => v > limit);
  assert(filtered.length == 2);
  let sum = 0;
  arr.forEach((v: i32): void => { sum += v * factor; });
  assert(sum == 18);
}
testStdlib();

// optional parameters (varargs stubs) on closures
function testOptional(): void {
  const base = 7;
  const f = (a: i32, b: i32 = 1): i32 => base + a * b;
  assert(f(2) == 9);
  assert(f(2, 3) == 13);
}
testOptional();

// generic functions creating closures
function makeBox<T>(value: T): () => T {
  return (): T => value;
}
function testGeneric(): void {
  assert(makeBox<i32>(4)() == 4);
  assert(makeBox<string>("s")() == "s");
  assert(makeBox<f64>(0.5)() == 0.5);
}
testGeneric();

// captured variables of every value type
function testTypes(): void {
  let a: i8 = -3;
  let b: u16 = 65535;
  let c: i64 = 0x1_0000_0000;
  let d: f32 = 1.5;
  let e: f64 = 2.25;
  let f: bool = true;
  const g = (): f64 => <f64>a + <f64>b + <f64>c + <f64>d + e + (f ? 1 : 0);
  assert(g() == -3 + 65535 + 4294967296 + 1.5 + 2.25 + 1);
  a = 127; a++; // wraps like a local
  const h = (): i8 => a;
  assert(h() == -128);
}
testTypes();

// non-capturing function expressions are still static
function testStatic(): void {
  const f = (x: i32): i32 => x + 1;
  assert(f(1) == 2);
}
testStatic();

// Engine integration: hosts call closures through a compiled trampoline
let callback: ((n: i32) => i32) | null = null;
export function makeCallback(base: i32): void {
  callback = (n: i32): i32 => base + n;
}
export function callCallback(n: i32): i32 {
  return callback!(n);
}
makeCallback(1000);
assert(callCallback(5) == 1005);
